import SwiftUI

@Observable
@MainActor
final class ProfileViewModel {
    var notificationsEnabled = false
    var healthConnected = false

    private let container: AppContainer
    init(container: AppContainer) { self.container = container }

    func requestNotifications() async {
        notificationsEnabled = await container.notifications.requestAuthorization()
        if notificationsEnabled {
            await container.notifications.schedule(
                LocalReminder(id: "daily-move", title: "A gentle nudge",
                              body: "Two minutes is enough to start. Your plan is ready when you are.",
                              hour: 8, minute: 30))
        }
    }

    func connectHealth() async {
        do { try await container.health.requestAuthorization(); healthConnected = true }
        catch { healthConnected = false }
    }
}
