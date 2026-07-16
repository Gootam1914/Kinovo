import Foundation

/// Typed navigation destinations. Each tab pushes values of its own route enum onto its
/// NavigationStack path, keeping navigation compile-checked and deep-linkable.
enum HomeRoute: Hashable { case moodCheckIn, insightDetail(String) }

enum PlanRoute: Hashable {
    case exerciseDetail(exerciseId: String)
    case alternatives(exerciseId: String)
    case rationale
}

enum ProgressRoute: Hashable { case history, achievements, workoutDetail(entryId: String) }

enum CommunityRoute: Hashable { case locationDetail(locationId: String), favorites }

enum ProfileRoute: Hashable {
    case editGoals, editEquipment, editPreferences, privacy
    case notifications, connectedDevices, aiPersonalization
}

/// The five main tabs.
enum AppTab: Int, CaseIterable, Identifiable {
    case home, today, progress, community, profile
    var id: Int { rawValue }
    var title: String {
        switch self {
        case .home: "Home"; case .today: "Today"; case .progress: "Progress"
        case .community: "Community"; case .profile: "Profile"
        }
    }
    var symbol: String {
        switch self {
        case .home: "house.fill"; case .today: "figure.run"; case .progress: "chart.bar.fill"
        case .community: "map.fill"; case .profile: "person.fill"
        }
    }
}
