import Foundation

/// A snapshot of the metrics Kinovo reads from HealthKit to build a `ContextSnapshot`.
public struct HealthSnapshot: Equatable, Sendable {
    public var sleepHours: Double?
    public var restingHeartRate: Double?
    public var hrvMs: Double?
    public var steps: Int
    public var activeCalories: Int
    public var latestHeartRate: Int?
    public init(sleepHours: Double? = nil, restingHeartRate: Double? = nil, hrvMs: Double? = nil,
                steps: Int = 0, activeCalories: Int = 0, latestHeartRate: Int? = nil) {
        self.sleepHours = sleepHours; self.restingHeartRate = restingHeartRate; self.hrvMs = hrvMs
        self.steps = steps; self.activeCalories = activeCalories; self.latestHeartRate = latestHeartRate
    }
}

public protocol HealthServing: Sendable {
    var isAvailable: Bool { get }
    func requestAuthorization() async throws
    func todaySnapshot() async throws -> HealthSnapshot
    /// Live heart-rate stream during a workout (empty on the mock / unsupported devices).
    func heartRateStream() -> AsyncStream<Int>
    func save(workout: ProgressEntry) async throws
}
