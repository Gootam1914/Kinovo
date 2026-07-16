import Foundation
#if canImport(ActivityKit)
import ActivityKit

/// Shared Live Activity contract for an in-progress workout. Defined in KinovoShared so the
/// app (which starts/updates the activity) and the widget extension (which renders it) agree
/// on the exact shape without duplicating types.
public struct WorkoutActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var workoutTitle: String
        public var currentExercise: String
        public var nextExercise: String?
        public var heartRate: Int?
        public var activeCalories: Int
        public var elapsedSeconds: Int
        public var totalSeconds: Int
        public var isPaused: Bool
        public var completedBlocks: Int
        public var totalBlocks: Int

        public init(workoutTitle: String, currentExercise: String, nextExercise: String? = nil,
                    heartRate: Int? = nil, activeCalories: Int = 0, elapsedSeconds: Int = 0,
                    totalSeconds: Int, isPaused: Bool = false, completedBlocks: Int = 0, totalBlocks: Int) {
            self.workoutTitle = workoutTitle; self.currentExercise = currentExercise
            self.nextExercise = nextExercise; self.heartRate = heartRate
            self.activeCalories = activeCalories; self.elapsedSeconds = elapsedSeconds
            self.totalSeconds = totalSeconds; self.isPaused = isPaused
            self.completedBlocks = completedBlocks; self.totalBlocks = totalBlocks
        }

        public var fractionComplete: Double {
            guard totalSeconds > 0 else { return 0 }
            return min(1, Double(elapsedSeconds) / Double(totalSeconds))
        }
        public var remainingSeconds: Int { max(0, totalSeconds - elapsedSeconds) }
    }

    public var workoutId: String
    public init(workoutId: String) { self.workoutId = workoutId }
}
#endif
