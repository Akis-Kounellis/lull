import Foundation

/// The same night shown in the design: 11:18 PM to 6:58 AM, 7h 16m asleep.
/// Used in SwiftUI previews and in the Simulator, which has no sleep data.
enum SampleData {
    static let pattern: [(SleepStage, Int)] = [
        (.awake, 6), (.core, 20), (.deep, 26), (.core, 12), (.rem, 8),
        (.core, 30), (.deep, 18), (.core, 20), (.rem, 14), (.awake, 3),
        (.core, 30), (.deep, 9), (.core, 25), (.rem, 18), (.awake, 4),
        (.core, 36), (.deep, 3), (.core, 28), (.rem, 22), (.core, 46),
        (.awake, 3), (.core, 40), (.rem, 31), (.awake, 8),
    ]

    static func night(endingDaysAgo days: Int, shift: Int = 0) -> SleepNight {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let morning = calendar.date(byAdding: .day, value: -days, to: today) ?? today
        var t = calendar.date(byAdding: .minute, value: -42 + shift, to: morning) ?? morning // 11:18 PM
        var segments: [StageSegment] = []
        for (stage, minutes) in pattern {
            let end = t.addingTimeInterval(Double(minutes) * 60)
            segments.append(StageSegment(stage: stage, start: t, end: end))
            t = end
        }
        return SleepNight(segments: segments)
    }

    static let nights: [SleepNight] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13].map {
        night(endingDaysAgo: $0, shift: [0, 12, -8, 25, 4, -15, 30, 6, 0, 18, -5, 10, 40, 2][$0])
    }

    static var vitals: [VitalKind: VitalReading] {
        let days = (0..<7).map { Calendar.current.date(byAdding: .day, value: -6 + $0, to: .now) ?? .now }
        func week(_ values: [Double]) -> [WeekPoint] { zip(days, values).map { WeekPoint(date: $0, value: $1) } }
        return [
            .heartRate: VitalReading(kind: .heartRate, value: 54, absolute: nil,
                                     week: week([55, 53, 56, 52, 54, 57, 54]), usual: 50...58),
            .respiratoryRate: VitalReading(kind: .respiratoryRate, value: 14.2, absolute: nil,
                                           week: week([14.0, 14.6, 13.9, 14.4, 14.8, 14.1, 14.2]), usual: 13.5...15.5),
            .bloodOxygen: VitalReading(kind: .bloodOxygen, value: 96, absolute: nil,
                                       week: week([97, 96, 95, 97, 96, 96, 96]), usual: 94...98),
            .wristTemperature: VitalReading(kind: .wristTemperature, value: 0.3, absolute: 34.8,
                                            week: week([-0.1, 0, 0.1, -0.2, 0, 0.2, 0.3]), usual: -0.4...0.4),
            .hrv: VitalReading(kind: .hrv, value: 58, absolute: nil,
                               week: week([46, 49, 43, 51, 47, 52, 58]), usual: 40...55),
        ]
    }
}
