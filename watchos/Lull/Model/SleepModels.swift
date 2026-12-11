import Foundation

enum SleepStage: String, CaseIterable, Identifiable, Sendable {
    case awake, rem, core, deep
    var id: String { rawValue }

    var title: String {
        switch self {
        case .awake: "Awake"
        case .rem: "REM"
        case .core: "Core"
        case .deep: "Deep"
        }
    }
}

struct StageSegment: Identifiable, Sendable {
    let id = UUID()
    let stage: SleepStage
    let start: Date
    let end: Date
    var minutes: Double { end.timeIntervalSince(start) / 60 }
}

/// One night of sleep, built from Apple Watch sleep stage samples in HealthKit.
struct SleepNight: Sendable {
    let segments: [StageSegment]

    var start: Date { segments.first?.start ?? .now }
    var end: Date { segments.last?.end ?? .now }

    func minutes(_ stage: SleepStage) -> Double {
        segments.filter { $0.stage == stage }.reduce(0) { $0 + $1.minutes }
    }
    var asleepMinutes: Double { minutes(.rem) + minutes(.core) + minutes(.deep) }
    var awakeMinutes: Double { minutes(.awake) }
}

enum VitalKind: String, CaseIterable, Identifiable, Hashable, Sendable {
    case heartRate, respiratoryRate, bloodOxygen, wristTemperature, hrv
    var id: String { rawValue }

    var title: String {
        switch self {
        case .heartRate: "Heart Rate"
        case .respiratoryRate: "Respiratory Rate"
        case .bloodOxygen: "Blood Oxygen"
        case .wristTemperature: "Wrist Temperature"
        case .hrv: "HRV"
        }
    }

    var unit: String {
        switch self {
        case .heartRate: "bpm"
        case .respiratoryRate: "br/min"
        case .bloodOxygen: "%"
        case .wristTemperature: "°C"
        case .hrv: "ms"
        }
    }

    var note: String {
        switch self {
        case .heartRate: "Measured while you sleep, as often as every 5 seconds."
        case .respiratoryRate: "Breaths per minute, measured while you sleep."
        case .bloodOxygen: "Most people read 95–100%. Slightly lower in sleep is expected."
        case .wristTemperature: "Shaded band is your usual range. This is not a body temperature."
        case .hrv: "Variation between heartbeats (SDNN), sampled up to every 5 min."
        }
    }

    /// Spoken unit for VoiceOver.
    var spokenUnit: String {
        switch self {
        case .heartRate: "beats per minute"
        case .respiratoryRate: "breaths per minute"
        case .bloodOxygen: "percent"
        case .wristTemperature: "degrees from your usual"
        case .hrv: "milliseconds"
        }
    }
}

enum VitalStatus: String, Sendable {
    case typical = "Typical", high = "High", low = "Low", learning = "Learning"
}

struct WeekPoint: Identifiable, Sendable {
    var id: Date { date }
    let date: Date
    let value: Double
}

/// Last night's value for one vital, the last 7 nights and the person's usual range.
struct VitalReading: Identifiable, Sendable {
    var id: VitalKind { kind }
    let kind: VitalKind
    /// For wrist temperature this is the change from the person's baseline.
    let value: Double
    /// Absolute wrist temperature, only for `.wristTemperature`.
    let absolute: Double?
    let week: [WeekPoint]
    let usual: ClosedRange<Double>?

    var status: VitalStatus {
        guard let usual else { return .learning }
        if value > usual.upperBound { return .high }
        if value < usual.lowerBound { return .low }
        return .typical
    }

    var formatted: String {
        switch kind {
        case .respiratoryRate: value.formatted(.number.precision(.fractionLength(1)))
        case .wristTemperature: (value >= 0 ? "+" : "") + value.formatted(.number.precision(.fractionLength(1)))
        default: value.formatted(.number.precision(.fractionLength(0)))
        }
    }
}
