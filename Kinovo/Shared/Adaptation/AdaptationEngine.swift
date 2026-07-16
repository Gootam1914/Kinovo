import Foundation

/// The Kinovo brain. Given who the person is, how they like to train, and what today looks
/// like, it produces a `DailyPlan` that removes barriers instead of adding pressure.
///
/// It is deterministic and dependency-light: the same inputs always yield the same plan,
/// which makes the whole system testable. An optional `AdaptationEnhancer` can refine the
/// result (Core ML / Foundation Models / server LLM) without changing this contract.
public struct AdaptationEngine: Sendable {
    private let readiness: ReadinessCalculator
    private let detector: BarrierDetector
    private let composer: WorkoutComposer
    private let enhancer: AdaptationEnhancer?

    public init(readiness: ReadinessCalculator = .init(),
                detector: BarrierDetector = .init(),
                composer: WorkoutComposer = .init(),
                enhancer: AdaptationEnhancer? = nil) {
        self.readiness = readiness; self.detector = detector
        self.composer = composer; self.enhancer = enhancer
    }

    public func makePlan(profile: UserProfile, preferences prefs: Preferences,
                         context ctx: ContextSnapshot, dayKey: String) async -> DailyPlan {
        var read = readiness.evaluate(ctx, sleepTarget: prefs.sleepTargetHours)
        if let enhancer { read = await enhancer.refineReadiness(base: read, context: ctx) }

        let barriers = detector.detect(context: ctx, preferences: prefs, readiness: read)

        // Decide the shape of today from readiness + barriers.
        let decision = decide(read: read, barriers: barriers, context: ctx, preferences: prefs, profile: profile)

        var plan: DailyPlan
        switch decision.status {
        case .rest:
            plan = DailyPlan(id: dayKey, date: ctx.date, readinessScore: read.score, band: read.band,
                             headline: read.band.headline,
                             rationale: decision.rationale, barriersRemoved: barriers,
                             status: .rest, workout: nil, context: ctx)
        default:
            let workout = composer.compose(decision.constraints,
                                           title: decision.title, focusText: decision.focusText)
            plan = DailyPlan(id: dayKey, date: ctx.date, readinessScore: read.score, band: read.band,
                             headline: decision.title, rationale: decision.rationale,
                             barriersRemoved: barriers, status: .planned, workout: workout, context: ctx)
        }

        if let enhancer, let copy = await enhancer.coachingMessage(plan: plan, style: prefs.coachingStyle) {
            plan.rationale = copy
        }
        return plan
    }

    /// Coaching nudges derived from the same context (recovery, hydration, motivation, rest).
    public func recommendations(context ctx: ContextSnapshot, preferences prefs: Preferences,
                                readiness read: ReadinessCalculator.Result) -> [Recommendation] {
        var recs: [Recommendation] = []
        if let sleep = ctx.sleepHours, sleep < prefs.sleepTargetHours - 1.5 {
            recs.append(.init(kind: .recovery, title: "Prioritize rest tonight",
                              message: "You slept about \(Int(sleep))h. Aim for an earlier night — recovery is training too."))
        }
        if read.band == .primed || read.band == .ready {
            recs.append(.init(kind: .hydration, title: "Sip before you start",
                              message: "A glass of water now helps you feel strong through the session."))
        }
        if ctx.consecutiveActiveDays >= 5 {
            recs.append(.init(kind: .rest, title: "A rest day is on the horizon",
                              message: "You've moved \(ctx.consecutiveActiveDays) days straight. Consider a gentle day soon."))
        }
        if ctx.mood == .low || ctx.mood == .drained {
            recs.append(.init(kind: .motivation, title: "Small counts",
                              message: "Showing up for five minutes is a win. We shrank today's plan to meet you where you are."))
        }
        return recs
    }

    // MARK: - Decision logic

    private struct Decision {
        var status: PlanStatus
        var title: String
        var focusText: String
        var rationale: String
        var constraints: WorkoutComposer.Constraints
    }

    private func decide(read: ReadinessCalculator.Result, barriers: [Barrier],
                        context ctx: ContextSnapshot, preferences prefs: Preferences,
                        profile: UserProfile) -> Decision {
        let minutes = clampMinutes(ctx.availableMinutes ?? prefs.preferredDurationMin, barriers: barriers)
        let equipment = ctx.availableEquipment ?? prefs.availableEquipment
        let location = ctx.location ?? prefs.location
        let avoid = Array(Set(ctx.soreRegions + ctx.reportedPainRegions))
        let lowImpact = prefs.lowImpactOnly || location.prefersLowImpact
            || barriers.contains(.poorSleep) || ctx.reportedPainRegions.isEmpty == false

        // Full rest recommendation.
        if read.band == .rest || ctx.feelingUnwell {
            let why = ctx.feelingUnwell
                ? "You told us you're not feeling well. The kindest, fastest way back is to let your body recover today."
                : "Your recovery signals are low. Pushing now would cost more than it gives — today's plan is rest."
            return Decision(status: .rest, title: "Rest day", focusText: "Recovery",
                            rationale: why,
                            constraints: baseConstraints(minutes: minutes, difficulty: .gentle,
                                                          equipment: equipment, prefs: prefs,
                                                          avoid: avoid, lowImpact: true, focus: .breathing))
        }

        // Recovery / mobility session when readiness is low or soreness/pain present.
        if read.band == .recover || !ctx.reportedPainRegions.isEmpty {
            return Decision(status: .planned, title: "Gentle reset", focusText: "Mobility & breathing",
                            rationale: rationale(read: read, barriers: barriers, minutes: minutes,
                                                 fallback: "We kept it light so you can move without setting recovery back."),
                            constraints: baseConstraints(minutes: minutes, difficulty: .gentle,
                                                          equipment: equipment, prefs: prefs,
                                                          avoid: avoid, lowImpact: true, focus: .mobility))
        }

        // Choose focus, steering away from sore areas.
        let focus = chooseFocus(goals: profile.goals, avoid: avoid, band: read.band)
        let difficulty = mapDifficulty(band: read.band, level: profile.fitnessLevel)
        let title = titleFor(focus: focus, minutes: minutes, barriers: barriers)

        return Decision(status: .planned, title: title, focusText: focusTitle(focus),
                        rationale: rationale(read: read, barriers: barriers, minutes: minutes,
                                             fallback: "Built around your day: \(minutes) minutes, \(equipmentText(equipment)), \(location.title.lowercased())."),
                        constraints: baseConstraints(minutes: minutes, difficulty: difficulty,
                                                      equipment: equipment, prefs: prefs,
                                                      avoid: avoid, lowImpact: lowImpact, focus: focus))
    }

    private func baseConstraints(minutes: Int, difficulty: Difficulty, equipment: [Equipment],
                                 prefs: Preferences, avoid: [BodyRegion], lowImpact: Bool,
                                 focus: ExerciseCategory) -> WorkoutComposer.Constraints {
        WorkoutComposer.Constraints(minutes: minutes, difficulty: difficulty, equipment: equipment,
                                    mobilityMode: prefs.mobilityMode, avoidRegions: avoid,
                                    lowImpactOnly: lowImpact, focus: focus,
                                    dislikedNames: prefs.dislikedExercises)
    }

    private func clampMinutes(_ requested: Int, barriers: [Barrier]) -> Int {
        if barriers.contains(.noTime) { return max(5, min(requested, 7)) }
        return max(5, min(requested, 90))
    }

    private func chooseFocus(goals: [Goal], avoid: [BodyRegion], band: ReadinessBand) -> ExerciseCategory {
        // If legs are sore, don't program a leg-heavy strength day — nudge toward cardio/upper.
        if avoid.contains(.legs) || avoid.contains(.knees) { return .cardio }
        if goals.contains(.reduceStress) && band != .primed { return .mobility }
        if goals.contains(.buildStrength) { return .strength }
        if goals.contains(.moveMore) || goals.contains(.loseWeight) { return .cardio }
        return .strength
    }

    private func mapDifficulty(band: ReadinessBand, level: FitnessLevel) -> Difficulty {
        let base: Difficulty
        switch level {
        case .beginner: base = .easy
        case .returning: base = .easy
        case .intermediate: base = .moderate
        case .advanced: base = .challenging
        }
        switch band {
        case .primed: return Difficulty(rawValue: min(5, base.rawValue + 1)) ?? base
        case .ready: return base
        case .moderate: return Difficulty(rawValue: max(1, base.rawValue - 1)) ?? base
        default: return .gentle
        }
    }

    private func titleFor(focus: ExerciseCategory, minutes: Int, barriers: [Barrier]) -> String {
        if barriers.contains(.noTime) { return "\(minutes)-minute reset" }
        switch focus {
        case .strength: return "Strength, \(minutes) min"
        case .cardio: return "Cardio flow, \(minutes) min"
        case .mobility: return "Mobility, \(minutes) min"
        case .balance: return "Balance & control"
        case .recovery, .breathing: return "Recovery, \(minutes) min"
        }
    }

    private func focusTitle(_ f: ExerciseCategory) -> String {
        switch f {
        case .strength: "Full-body strength"; case .cardio: "Heart & lungs"
        case .mobility: "Move & loosen"; case .balance: "Stability"
        case .recovery: "Recovery"; case .breathing: "Breathe"
        }
    }

    private func equipmentText(_ e: [Equipment]) -> String {
        let real = e.filter { $0 != .none }
        return real.isEmpty ? "no equipment" : real.map(\.title).joined(separator: " + ").lowercased()
    }

    private func rationale(read: ReadinessCalculator.Result, barriers: [Barrier], minutes: Int, fallback: String) -> String {
        guard let top = barriers.first else { return fallback }
        let removed = barriers.prefix(2).map { $0.explanation.lowercased() }.joined(separator: " and ")
        return "\(top.explanation.capitalizedFirst) — so we adapted: \(removed) shouldn't stop you. Today is \(minutes) minutes, on your terms."
    }
}

private extension String {
    var capitalizedFirst: String { isEmpty ? self : prefix(1).uppercased() + dropFirst() }
}
