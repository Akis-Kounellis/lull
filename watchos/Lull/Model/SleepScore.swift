import Foundation

/// Lull's own sleep score, 0–100.
///
/// Apple does not let apps read the Sleep Score shown in Apple's Sleep app, so
/// this is a separate calculation from the same HealthKit sleep stage data.
/// It can differ from Apple's number, so it is always labelled as Lull's.
///
/// - 50 points: time asleep compared with the time in bed set in Routine.
/// - 30 points: sleep efficiency (asleep / (asleep + awake)).
/// - 20 points: how close sleep started to the planned bedtime.
enum SleepScore {
    static func score(for night: SleepNight, timeInBedMinutes: Int, bedtimeMinutes: Int, calendar: Calendar = .current) -> Int {
        let goal = Double(timeInBedMinutes)
        let duration = goal > 0 ? min(1, night.asleepMinutes / goal) : 0
        let total = night.asleepMinutes + night.awakeMinutes
        let efficiency = total > 0 ? night.asleepMinutes / total : 0

        let start = calendar.dateComponents([.hour, .minute], from: night.start)
        let startMinutes = (start.hour ?? 0) * 60 + (start.minute ?? 0)
        var drift = abs(startMinutes - bedtimeMinutes)
        drift = min(drift, 1440 - drift)
        let timing = drift <= 30 ? 1 : max(0, 1 - Double(drift - 30) / 90)

        let value = 50 * duration + 30 * efficiency + 20 * timing
        return Int(value.rounded())
    }

    static func label(for score: Int) -> String {
        switch score {
        case 80...: "Restful"
        case 60..<80: "Fair"
        default: "Restless"
        }
    }
}
