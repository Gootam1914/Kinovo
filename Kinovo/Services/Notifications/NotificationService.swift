import Foundation
#if canImport(UserNotifications)
import UserNotifications

/// Gentle, opt-in local reminders. Notifications are intentionally kind — the app never nags.
final class NotificationService: NotificationServing {
    private let center = UNUserNotificationCenter.current()

    func requestAuthorization() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func schedule(_ reminder: LocalReminder) async {
        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.body
        content.sound = .default
        var comps = DateComponents(); comps.hour = reminder.hour; comps.minute = reminder.minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let request = UNNotificationRequest(identifier: reminder.id, content: content, trigger: trigger)
        try? await center.add(request)
    }

    func cancel(id: String) async { center.removePendingNotificationRequests(withIdentifiers: [id]) }
    func cancelAll() async { center.removeAllPendingNotificationRequests() }
}
#endif

final class MockNotificationService: NotificationServing {
    func requestAuthorization() async -> Bool { true }
    func schedule(_ reminder: LocalReminder) async {}
    func cancel(id: String) async {}
    func cancelAll() async {}
}
