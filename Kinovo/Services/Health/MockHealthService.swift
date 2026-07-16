import Foundation

/// Deterministic health data for previews, tests, and Simulator (which has no Health data).
final class MockHealthService: HealthServing {
    var isAvailable: Bool { true }
    private let snapshot: HealthSnapshot
    init(snapshot: HealthSnapshot = HealthSnapshot(sleepHours: 7.4, restingHeartRate: 57, hrvMs: 60,
                                                    steps: 4820, activeCalories: 260, latestHeartRate: 96)) {
        self.snapshot = snapshot
    }
    func requestAuthorization() async throws {}
    func todaySnapshot() async throws -> HealthSnapshot { snapshot }
    func heartRateStream() -> AsyncStream<Int> {
        AsyncStream { continuation in
            let task = Task {
                var hr = 92
                while !Task.isCancelled {
                    hr = max(78, min(150, hr + Int.random(in: -4...6)))
                    continuation.yield(hr)
                    try? await Task.sleep(for: .seconds(2))
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
    func save(workout: ProgressEntry) async throws {}
}
