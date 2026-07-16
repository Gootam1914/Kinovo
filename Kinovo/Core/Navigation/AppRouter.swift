import SwiftUI

/// Holds one navigation path per tab plus the selected tab, so deep state survives tab
/// switches. Deep links and notification taps resolve here into concrete navigation.
@Observable
@MainActor
final class AppRouter {
    var selectedTab: AppTab = .home
    var homePath: [HomeRoute] = []
    var planPath: [PlanRoute] = []
    var progressPath: [ProgressRoute] = []
    var communityPath: [CommunityRoute] = []
    var profilePath: [ProfileRoute] = []

    /// Presented full-screen workout session (nil when not training).
    var activeWorkoutPresented = false

    func handle(deepLink url: URL) {
        guard url.scheme == "kinovo", let host = url.host() else { return }
        switch host {
        case "plan":
            selectedTab = .today
        case "location":
            selectedTab = .community
            let id = url.pathComponents.last ?? ""
            if !id.isEmpty { communityPath = [.locationDetail(locationId: id)] }
        case "progress":
            selectedTab = .progress
        default:
            break
        }
    }

    func startWorkout() { activeWorkoutPresented = true }
    func endWorkout() { activeWorkoutPresented = false }
}
