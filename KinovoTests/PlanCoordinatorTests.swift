import XCTest
import KinovoShared
@testable import Kinovo

/// App-layer integration tests using the fully-mocked preview container.
@MainActor
final class PlanCoordinatorTests: XCTestCase {
    func testTodayPlanIsGeneratedAndPersisted() async throws {
        let container = AppContainer.preview()
        let coordinator = PlanCoordinator(container: container)
        try await container.users.savePreferences(SampleData.preferences, uid: "preview-uid")

        let plan = await coordinator.todayPlan(uid: "preview-uid", preferences: SampleData.preferences, mood: .good)
        XCTAssertFalse(plan.headline.isEmpty)

        let dayKey = container.dateProvider.dayKey()
        let persisted = try await container.plans.plan(dayKey: dayKey, uid: "preview-uid")
        XCTAssertNotNil(persisted)
        XCTAssertEqual(persisted?.id, plan.id)
    }

    func testAdaptationRegeneratesPlan() async throws {
        let container = AppContainer.preview()
        let coordinator = PlanCoordinator(container: container)
        let base = await coordinator.regenerate(uid: "u", preferences: SampleData.preferences, mood: .good,
                                                availableMinutes: 30, soreRegions: [], painRegions: [])
        let crunched = await coordinator.regenerate(uid: "u", preferences: SampleData.preferences, mood: .good,
                                                    availableMinutes: 5, soreRegions: [], painRegions: [])
        XCTAssertLessThanOrEqual(crunched.workout?.estimatedMinutes ?? 0, base.workout?.estimatedMinutes ?? 999)
    }
}

@MainActor
final class ProgressSummaryTests: XCTestCase {
    func testSummaryAggregatesRecordedEntries() async throws {
        let container = AppContainer.preview()
        try await container.progress.record(
            ProgressEntry(workoutTitle: "Test", durationSec: 1200, activeCalories: 150), uid: "u")
        let summary = try await container.progress.summary(uid: "u")
        XCTAssertEqual(summary.totalWorkouts, 1)
        XCTAssertGreaterThan(summary.monthlyMinutes, 0)
    }
}
