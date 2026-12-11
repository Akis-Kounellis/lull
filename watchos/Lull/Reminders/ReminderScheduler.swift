import Foundation
import UserNotifications

/// The daily breathing reminder, a set number of minutes before the app's bedtime.
enum ReminderScheduler {
    static let identifier = "lull.breathing.reminder"

    static func requestAuthorization() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
    }

    static func schedule(at minutes: Int, bedtime: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Guided Breathing"
        content.body = "1 minute of breathing before bed at \(RoutineSettings.timeText(bedtime))."
        content.sound = .default

        var when = DateComponents()
        when.hour = minutes / 60
        when.minute = minutes % 60
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: true)
        )
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        center.add(request) { _ in }
    }
}
