import Foundation

/// The person's plan for a single day: a readiness read, the recommended action, the
/// barriers the engine removed, and (usually) a workout tailored to today.
public struct DailyPlan: Codable, Equatable, Sendable, Identifiable {
    public var id: String                 // dayKey, e.g. "2026-07-14"
    public var date: Date
    public var readinessScore: Int        // 0...100
    public var band: ReadinessBand
    public var headline: String
    public var rationale: String
    public var barriersRemoved: [Barrier]
    public var status: PlanStatus
    public var workout: Workout?
    public var context: ContextSnapshot

    public init(id: String, date: Date, readinessScore: Int, band: ReadinessBand,
                headline: String, rationale: String, barriersRemoved: [Barrier] = [],
                status: PlanStatus = .planned, workout: Workout? = nil, context: ContextSnapshot) {
        self.id = id; self.date = date; self.readinessScore = readinessScore; self.band = band
        self.headline = headline; self.rationale = rationale; self.barriersRemoved = barriersRemoved
        self.status = status; self.workout = workout; self.context = context
    }
}
