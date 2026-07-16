import Foundation

/// Placeholder for a trained Core ML readiness model. Until a model ships, this returns the
/// deterministic score unchanged, so behavior is identical and fully testable. When a
/// `.mlmodel` is added, load it here and blend its prediction with the heuristic.
struct CoreMLReadinessEnhancer: AdaptationEnhancer {
    func refineReadiness(base: ReadinessCalculator.Result, context: ContextSnapshot) async -> ReadinessCalculator.Result {
        base
    }
}
