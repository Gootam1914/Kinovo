import Foundation

public protocol LiveActivityServing: Sendable {
    func start(workoutId: String, state: WorkoutActivityState) async
    func update(_ state: WorkoutActivityState) async
    func end() async
}

/// A framework-neutral mirror of the Live Activity content so ViewModels don't import ActivityKit.
public struct WorkoutActivityState: Sendable, Equatable {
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
}
