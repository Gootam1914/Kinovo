import Foundation
#if canImport(ActivityKit)
import ActivityKit

/// Bridges ViewModel state to an ActivityKit Live Activity. Safe to call on Simulator and on
/// devices where Live Activities are disabled — it simply becomes a no-op.
final class LiveActivityService: LiveActivityServing {
    private var activity: Activity<WorkoutActivityAttributes>?

    func start(workoutId: String, state: WorkoutActivityState) async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = WorkoutActivityAttributes(workoutId: workoutId)
        let content = ActivityContent(state: state.toContentState(), staleDate: nil)
        activity = try? Activity.request(attributes: attributes, content: content, pushType: nil)
    }

    func update(_ state: WorkoutActivityState) async {
        await activity?.update(ActivityContent(state: state.toContentState(), staleDate: nil))
    }

    func end() async {
        await activity?.end(nil, dismissalPolicy: .immediate)
        activity = nil
    }
}

private extension WorkoutActivityState {
    func toContentState() -> WorkoutActivityAttributes.ContentState {
        .init(workoutTitle: workoutTitle, currentExercise: currentExercise, nextExercise: nextExercise,
              heartRate: heartRate, activeCalories: activeCalories, elapsedSeconds: elapsedSeconds,
              totalSeconds: totalSeconds, isPaused: isPaused, completedBlocks: completedBlocks,
              totalBlocks: totalBlocks)
    }
}
#endif

final class MockLiveActivityService: LiveActivityServing {
    func start(workoutId: String, state: WorkoutActivityState) async {}
    func update(_ state: WorkoutActivityState) async {}
    func end() async {}
}
