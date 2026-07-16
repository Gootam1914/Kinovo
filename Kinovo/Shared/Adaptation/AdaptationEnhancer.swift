import Foundation

/// Optional plug-in that can refine the engine's deterministic output. Concrete
/// implementations (a Core ML readiness model, an on-device Foundation Models coach, or a
/// server LLM) live in the app layer and are injected. The engine works fully without one.
public protocol AdaptationEnhancer: Sendable {
    /// Optionally adjust the readiness score (e.g. a trained model correcting the heuristic).
    func refineReadiness(base: ReadinessCalculator.Result, context: ContextSnapshot) async -> ReadinessCalculator.Result

    /// Optionally rewrite the coaching copy in the person's preferred voice.
    func coachingMessage(plan: DailyPlan, style: CoachingStyle) async -> String?
}

public extension AdaptationEnhancer {
    func refineReadiness(base: ReadinessCalculator.Result, context: ContextSnapshot) async -> ReadinessCalculator.Result { base }
    func coachingMessage(plan: DailyPlan, style: CoachingStyle) async -> String? { nil }
}
