import Foundation

/// Orchestrates the daily plan lifecycle: build context, generate a plan with the engine,
/// persist it, and expose adaptation actions. Both Home and Today's Plan depend on this, which
/// keeps their ViewModels thin and their behavior consistent.
@MainActor
final class PlanCoordinator {
    private let container: AppContainer
    private let assembler: ContextAssembler

    init(container: AppContainer) {
        self.container = container
        self.assembler = ContextAssembler(health: container.health, weather: container.weather,
                                          location: container.location, dateProvider: container.dateProvider)
    }

    /// Returns today's plan, generating and saving one if none exists yet.
    func todayPlan(uid: String, preferences: Preferences, mood: Mood?) async -> DailyPlan {
        let dayKey = container.dateProvider.dayKey()
        if let existing = try? await container.plans.plan(dayKey: dayKey, uid: uid),
           existing.status != .planned || mood == nil {
            return existing
        }
        return await regenerate(uid: uid, preferences: preferences, mood: mood,
                                availableMinutes: nil, soreRegions: [], painRegions: [])
    }

    /// Rebuilds today's plan with fresh inputs (used by mood check-ins and one-tap adaptations).
    func regenerate(uid: String, preferences: Preferences, mood: Mood?,
                    availableMinutes: Int?, soreRegions: [BodyRegion], painRegions: [BodyRegion],
                    fitnessLevelOverride: FitnessLevel? = nil) async -> DailyPlan {
        let dayKey = container.dateProvider.dayKey()
        var profile = (try? await container.users.profile(uid: uid)) ?? UserProfile(id: uid, displayName: "Athlete")
        // "Easier"/"Harder" adaptations temporarily shift the effective difficulty.
        if let fitnessLevelOverride { profile.fitnessLevel = fitnessLevelOverride }
        let recent = (try? await container.plans.recent(uid: uid, limit: 14)) ?? []
        let context = await assembler.assemble(preferences: preferences, mood: mood,
                                               availableMinutes: availableMinutes,
                                               soreRegions: soreRegions, painRegions: painRegions,
                                               recentPlans: recent)
        let plan = await container.engine.makePlan(profile: profile, preferences: preferences,
                                                   context: context, dayKey: dayKey)
        try? await container.plans.save(plan, uid: uid)
        return plan
    }

    func recommendations(for plan: DailyPlan, preferences: Preferences) -> [Recommendation] {
        let read = ReadinessCalculator().evaluate(plan.context, sleepTarget: preferences.sleepTargetHours)
        return container.engine.recommendations(context: plan.context, preferences: preferences, readiness: read)
    }

    func setStatus(_ status: PlanStatus, dayKey: String, uid: String) async {
        try? await container.plans.setStatus(status, dayKey: dayKey, uid: uid)
    }
}
