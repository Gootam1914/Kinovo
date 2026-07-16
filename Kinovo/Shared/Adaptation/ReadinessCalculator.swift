import Foundation

/// Computes a 0–100 readiness score from a context snapshot. The score is a transparent,
/// weighted blend of recovery signals — never a black box. Missing signals are treated as
/// neutral so the score degrades gracefully when HealthKit data is unavailable.
public struct ReadinessCalculator: Sendable {
    public init() {}

    public struct Result: Equatable, Sendable {
        public let score: Int
        public let band: ReadinessBand
    }

    public func evaluate(_ ctx: ContextSnapshot, sleepTarget: Double = 8) -> Result {
        var score = 70.0   // neutral baseline

        // Sleep: the single strongest recovery signal.
        if let sleep = ctx.sleepHours {
            let ratio = sleep / sleepTarget
            score += (ratio - 1) * 40          // −40…+ toward full/short sleep
            if sleep < 5 { score -= 10 }       // extra penalty for very short nights
        }

        // Heart-rate variability: higher is better-recovered.
        if let hrv = ctx.hrvMs {
            score += ((hrv - 55) / 55) * 15    // centered on a typical ~55ms
        }

        // Resting heart rate: elevated RHR suggests fatigue or illness.
        if let rhr = ctx.restingHeartRate {
            score += (60 - rhr) * 0.4
        }

        // Subjective mood.
        switch ctx.mood {
        case .drained: score -= 18
        case .low: score -= 8
        case .okay: break
        case .good: score += 6
        case .great: score += 12
        case nil: break
        }

        // Soreness and pain reduce readiness (pain more so).
        score -= Double(ctx.soreRegions.count) * 4
        score -= Double(ctx.reportedPainRegions.count) * 9

        // Overreaching guardrail: many consecutive days without rest.
        if ctx.consecutiveActiveDays >= 6 { score -= 12 }

        // Illness dominates everything.
        if ctx.feelingUnwell { score = min(score, 25) }

        let clamped = Int(max(0, min(100, score.rounded())))
        return Result(score: clamped, band: band(for: clamped, unwell: ctx.feelingUnwell))
    }

    private func band(for score: Int, unwell: Bool) -> ReadinessBand {
        if unwell || score < 25 { return .rest }
        switch score {
        case ..<45: return .recover
        case ..<65: return .moderate
        case ..<85: return .ready
        default: return .primed
        }
    }
}
