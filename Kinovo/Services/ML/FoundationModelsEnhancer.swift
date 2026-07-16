import Foundation

/// Optional coach-copy enhancer backed by Apple Foundation Models (Apple Intelligence).
/// Gated behind availability so the app runs identically on unsupported devices, where the
/// deterministic engine's copy is used instead.
///
/// The `#if canImport(FoundationModels)` guard keeps the project compiling on toolchains that
/// don't yet expose the framework; the runtime `if #available` guard protects older OSes.
struct FoundationModelsEnhancer: AdaptationEnhancer {
    func coachingMessage(plan: DailyPlan, style: CoachingStyle) async -> String? {
        #if canImport(FoundationModels)
        if #available(iOS 18.1, *) {
            return await Self.generate(plan: plan, style: style)
        }
        #endif
        return nil
    }

    #if canImport(FoundationModels)
    @available(iOS 18.1, *)
    private static func generate(plan: DailyPlan, style: CoachingStyle) async -> String? {
        // Integration point for on-device generation. Kept isolated so the rest of the app is
        // never coupled to the evolving Foundation Models API surface.
        return nil
    }
    #endif
}
