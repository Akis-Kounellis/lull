import Foundation
import HealthKit
import Observation

/// Reads sleep stages and overnight vitals from HealthKit. Read only: Lull
/// writes nothing to Health and sends nothing off the device.
@MainActor
@Observable
final class HealthStore {
    @ObservationIgnored private let store = HKHealthStore()

    /// Newest night first.
    private(set) var nights: [SleepNight] = []
    private(set) var vitals: [VitalKind: VitalReading] = [:]
    private(set) var isLoading = false
    private(set) var isSample = false
    let isAvailable = HKHealthStore.isHealthDataAvailable()

    var lastNight: SleepNight? { nights.first }

    /// Sample data for SwiftUI previews.
    static var preview: HealthStore {
        let store = HealthStore()
        store.nights = SampleData.nights
        store.vitals = SampleData.vitals
        store.isSample = true
        return store
    }

    private static let quantityIDs: [VitalKind: HKQuantityTypeIdentifier] = [
        .heartRate: .heartRate,
        .respiratoryRate: .respiratoryRate,
        .bloodOxygen: .oxygenSaturation,
        .wristTemperature: .appleSleepingWristTemperature,
        .hrv: .heartRateVariabilitySDNN,
    ]

    private static var readTypes: Set<HKObjectType> {
        var set: Set<HKObjectType> = [HKCategoryType(.sleepAnalysis)]
        for id in quantityIDs.values { set.insert(HKQuantityType(id)) }
        return set
    }

    func requestAuthorization() async {
        guard isAvailable else { return }
        try? await store.requestAuthorization(toShare: [], read: Self.readTypes)
    }

    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        let fetched = (try? await fetchNights(days: 29)) ?? []
        #if targetEnvironment(simulator)
        if fetched.isEmpty {
            nights = SampleData.nights
            vitals = SampleData.vitals
            isSample = true
            return
        }
        #endif
        nights = fetched
        isSample = false
        var result: [VitalKind: VitalReading] = [:]
        for kind in VitalKind.allCases {
            if let reading = try? await reading(for: kind, nights: fetched) { result[kind] = reading }
        }
        vitals = result
    }

    // MARK: Sleep

    private func fetchNights(days: Int) async throws -> [SleepNight] {
        let from = Calendar.current.date(byAdding: .day, value: -days, to: .now) ?? .now
        let predicate = HKQuery.predicateForSamples(withStart: from, end: .now)
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.categorySample(type: HKCategoryType(.sleepAnalysis), predicate: predicate)],
            sortDescriptors: [SortDescriptor(\.startDate)]
        )
        let samples = try await descriptor.result(for: store)

        let segments: [StageSegment] = samples.compactMap { sample in
            guard let value = HKCategoryValueSleepAnalysis(rawValue: sample.value) else { return nil }
            let stage: SleepStage
            switch value {
            case .awake: stage = .awake
            case .asleepREM: stage = .rem
            case .asleepCore: stage = .core
            case .asleepDeep: stage = .deep
            default: return nil // in bed, or asleep without a stage
            }
            return StageSegment(stage: stage, start: sample.startDate, end: sample.endDate)
        }

        // A gap of more than 3 hours starts a new night.
        var groups: [[StageSegment]] = []
        for segment in segments {
            if let last = groups.last?.last, segment.start.timeIntervalSince(last.end) < 3 * 3600 {
                groups[groups.count - 1].append(segment)
            } else {
                groups.append([segment])
            }
        }
        let found = groups
            .map { SleepNight(segments: $0) }
            .filter { $0.asleepMinutes >= 60 }
        return Array(found.reversed())
    }

    // MARK: Vitals

    private func reading(for kind: VitalKind, nights: [SleepNight]) async throws -> VitalReading? {
        guard let id = Self.quantityIDs[kind], let oldest = nights.last else { return nil }
        let predicate = HKQuery.predicateForSamples(withStart: oldest.start, end: .now)
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: HKQuantityType(id), predicate: predicate)],
            sortDescriptors: [SortDescriptor(\.startDate)]
        )
        let samples = try await descriptor.result(for: store)

        // Average of the samples taken during each night, newest night first.
        var perNight: [WeekPoint] = []
        for night in nights {
            let values = samples
                .filter { $0.startDate >= night.start && $0.startDate <= night.end }
                .map { Self.value($0.quantity, kind: kind) }
            guard !values.isEmpty else { continue }
            perNight.append(WeekPoint(date: night.end, value: values.reduce(0, +) / Double(values.count)))
        }
        guard let latest = perNight.first else { return nil }
        let history = Array(perNight.dropFirst())

        if kind == .wristTemperature {
            // Shown as the change from the person's own baseline, like the Health app.
            guard history.count >= 5 else {
                return VitalReading(kind: kind, value: 0, absolute: latest.value, week: [], usual: nil)
            }
            let baseline = history.map(\.value).reduce(0, +) / Double(history.count)
            let deviations = perNight.map { WeekPoint(date: $0.date, value: $0.value - baseline) }
            return VitalReading(
                kind: kind,
                value: latest.value - baseline,
                absolute: latest.value,
                week: Array(deviations.prefix(7).reversed()),
                usual: Self.usualRange(deviations.dropFirst().map(\.value))
            )
        }

        return VitalReading(
            kind: kind,
            value: latest.value,
            absolute: nil,
            week: Array(perNight.prefix(7).reversed()),
            usual: Self.usualRange(history.map(\.value))
        )
    }

    /// The person's usual range: mean ± 2 standard deviations of earlier nights.
    /// Needs 7 nights, like the Vitals app.
    private static func usualRange(_ values: [Double]) -> ClosedRange<Double>? {
        guard values.count >= 7 else { return nil }
        let mean = values.reduce(0, +) / Double(values.count)
        let variance = values.map { ($0 - mean) * ($0 - mean) }.reduce(0, +) / Double(values.count - 1)
        let spread = max(2 * variance.squareRoot(), abs(mean) * 0.02)
        return (mean - spread)...(mean + spread)
    }

    private static func value(_ quantity: HKQuantity, kind: VitalKind) -> Double {
        switch kind {
        case .heartRate, .respiratoryRate:
            return quantity.doubleValue(for: .count().unitDivided(by: .minute()))
        case .bloodOxygen:
            return quantity.doubleValue(for: .percent()) * 100
        case .wristTemperature:
            return quantity.doubleValue(for: .degreeCelsius())
        case .hrv:
            return quantity.doubleValue(for: .secondUnit(with: .milli))
        }
    }
}
