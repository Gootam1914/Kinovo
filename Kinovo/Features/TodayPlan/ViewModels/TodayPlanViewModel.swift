import SwiftUI

/// Manages today's plan detail: the workout timeline, one-tap adaptations (less time, no
/// equipment, sore areas, easier/harder), and per-exercise substitutions.
@Observable
@MainActor
final class TodayPlanViewModel {
    private(set) var state: ViewState<DailyPlan> = .idle
    var isAdapting = false

    private let container: AppContainer
    private let coordinator: PlanCoordinator
    private let uid: String
    private let preferences: Preferences
    private let baseLevel: FitnessLevel
    /// Temporary difficulty shift from the Easier/Harder adaptation chips.
    private var levelOverride: FitnessLevel?

    init(container: AppContainer, uid: String, preferences: Preferences, fitnessLevel: FitnessLevel = .beginner) {
        self.container = container
        self.coordinator = PlanCoordinator(container: container)
        self.uid = uid
        self.preferences = preferences
        self.baseLevel = fitnessLevel
    }

    func load() async {
        if case .loaded = state { return }
        state = .loading
        let plan = await coordinator.todayPlan(uid: uid, preferences: preferences, mood: nil)
        state = .loaded(plan)
    }

    // MARK: - One-tap adaptations

    enum Adaptation { case crunchedTime, noEquipment, soreLegs, soreUpper, easier, harder }

    func apply(_ adaptation: Adaptation) async {
        guard case .loaded(let current) = state else { return }
        isAdapting = true; defer { isAdapting = false }
        Haptics.tap()

        var minutes: Int? = nil
        var sore: [BodyRegion] = current.context.soreRegions
        var prefs = preferences

        switch adaptation {
        case .crunchedTime: minutes = 5
        case .noEquipment: prefs.availableEquipment = [.none]
        case .soreLegs: sore = Array(Set(sore + [.legs, .knees]))
        case .soreUpper: sore = Array(Set(sore + [.shoulders, .arms, .chest]))
        case .easier: levelOverride = easier(levelOverride ?? baseLevel)
        case .harder: levelOverride = harder(levelOverride ?? baseLevel)
        }

        let plan = await coordinator.regenerate(uid: uid, preferences: prefs, mood: current.context.mood,
                                               availableMinutes: minutes ?? current.context.availableMinutes,
                                               soreRegions: sore, painRegions: current.context.reportedPainRegions,
                                               fitnessLevelOverride: levelOverride)
        state = .loaded(plan)
    }

    /// Swaps a single exercise for its best available alternative from the catalog.
    func swap(prescriptionId: UUID, to alternativeId: String) {
        guard case .loaded(var plan) = state,
              var workout = plan.workout,
              let index = workout.blocks.firstIndex(where: { $0.id == prescriptionId }),
              let replacement = ExerciseCatalog.exercise(id: alternativeId) else { return }
        workout.blocks[index].exercise = replacement
        plan.workout = workout
        state = .loaded(plan)
        Haptics.select()
        Task { try? await container.plans.save(plan, uid: uid) }
    }

    /// Convenience used by the alternatives screen: swaps the first block using `fromExerciseId`.
    func swap(fromExerciseId: String, to alternativeId: String) {
        guard case .loaded(let plan) = state,
              let block = plan.workout?.blocks.first(where: { $0.exercise.id == fromExerciseId }) else { return }
        swap(prescriptionId: block.id, to: alternativeId)
    }

    func alternatives(for exercise: Exercise) -> [Exercise] {
        exercise.substitutions.compactMap { ExerciseCatalog.exercise(id: $0) }
    }

    private func easier(_ l: FitnessLevel) -> FitnessLevel {
        switch l { case .advanced: .intermediate; case .intermediate: .returning; default: .beginner }
    }
    private func harder(_ l: FitnessLevel) -> FitnessLevel {
        switch l { case .beginner: .returning; case .returning: .intermediate; default: .advanced }
    }
}
