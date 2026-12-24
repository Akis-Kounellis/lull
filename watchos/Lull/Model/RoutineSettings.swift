import Foundation
import Observation

/// The app's own bedtime routine. Apps can't read or set the sleep schedule in
/// Apple's Sleep app, so Lull keeps its own times here.
@MainActor
@Observable
final class RoutineSettings {
    private let defaults = UserDefaults.standard

    /// Minutes after midnight. Default 11:15 PM.
    var bedtimeMinutes: Int {
        didSet { defaults.set(bedtimeMinutes, forKey: "bedtimeMinutes"); reschedule() }
    }
    /// Minutes after midnight. Default 6:45 AM.
    var wakeMinutes: Int {
        didSet { defaults.set(wakeMinutes, forKey: "wakeMinutes") }
    }
    /// Breathing reminder, minutes before bedtime. Default 35.
    var reminderLead: Int {
        didSet { defaults.set(reminderLead, forKey: "reminderLead"); reschedule() }
    }

    nonisolated static let reminderOptions = [10, 15, 20, 25, 30, 35, 40, 45, 60]

    init() {
        bedtimeMinutes = defaults.object(forKey: "bedtimeMinutes") as? Int ?? 23 * 60 + 15
        wakeMinutes = defaults.object(forKey: "wakeMinutes") as? Int ?? 6 * 60 + 45
        reminderLead = defaults.object(forKey: "reminderLead") as? Int ?? 35
    }

    var timeInBedMinutes: Int { (wakeMinutes - bedtimeMinutes + 1440) % 1440 }
    var reminderMinutes: Int { (bedtimeMinutes - reminderLead + 1440) % 1440 }

    // MARK: Date bridges for DatePicker

    var bedtimeDate: Date {
        get { Self.date(from: bedtimeMinutes) }
        set { bedtimeMinutes = Self.minutes(from: newValue) }
    }
    var wakeDate: Date {
        get { Self.date(from: wakeMinutes) }
        set { wakeMinutes = Self.minutes(from: newValue) }
    }

    nonisolated static func date(from minutes: Int) -> Date {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
    }
    nonisolated static func minutes(from date: Date) -> Int {
        let c = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }
    nonisolated static func timeText(_ minutes: Int) -> String {
        date(from: minutes).formatted(date: .omitted, time: .shortened)
    }
    nonisolated static func durationText(_ minutes: Int) -> String {
        let h = minutes / 60, m = minutes % 60
        return h > 0 ? "\(h)h \(m)m" : "\(m) min"
    }

    private func reschedule() {
        ReminderScheduler.schedule(at: reminderMinutes, bedtime: bedtimeMinutes)
    }
}
