import SwiftUI

/// Drives the Home dashboard: readiness, today's recommendation, live stats, mood check-in,
/// and coaching nudges. Thin by design — all logic lives in `PlanCoordinator` and the engine.
@Observable
@MainActor
final class HomeViewModel {
    struct Loaded: Equatable {
        var plan: DailyPlan
        var health: HealthSnapshot
        var recommendations: [Recommendation]
    }

    private(set) var state: ViewState<Loaded> = .idle
    var selectedMood: Mood?

    private let container: AppContainer
    private let coordinator: PlanCoordinator
    private let uid: String
    private let preferences: Preferences

    init(container: AppContainer, uid: String, preferences: Preferences) {
        self.container = container
        self.coordinator = PlanCoordinator(container: container)
        self.uid = uid
        self.preferences = preferences
    }

    var greeting: String { container.dateProvider.now.partOfDay(calendar: container.dateProvider.calendar) }

    func load() async {
        if case .loaded = state { return }
        state = .loading
        await refresh()
    }

    func refresh() async {
        let plan = await coordinator.todayPlan(uid: uid, preferences: preferences, mood: selectedMood)
        let health = (try? await container.health.todaySnapshot()) ?? HealthSnapshot()
        let recs = coordinator.recommendations(for: plan, preferences: preferences)
        AppGroupStore.publishReadiness(score: plan.readinessScore, headline: plan.headline)
        state = .loaded(Loaded(plan: plan, health: health, recommendations: recs))
    }

    /// A mood check-in re-runs adaptation immediately — the plan reacts to how you feel now.
    func checkIn(mood: Mood) async {
        selectedMood = mood
        Haptics.success()
        let plan = await coordinator.regenerate(uid: uid, preferences: preferences, mood: mood,
                                               availableMinutes: nil, soreRegions: [], painRegions: [])
        let health = (try? await container.health.todaySnapshot()) ?? HealthSnapshot()
        let recs = coordinator.recommendations(for: plan, preferences: preferences)
        state = .loaded(Loaded(plan: plan, health: health, recommendations: recs))
    }
}
