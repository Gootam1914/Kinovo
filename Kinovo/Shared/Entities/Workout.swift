import Foundation

/// A concrete, ordered set of exercise prescriptions with time and energy estimates.
public struct Workout: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var title: String
    public var focus: String
    public var category: ExerciseCategory
    public var difficulty: Difficulty
    public var blocks: [ExercisePrescription]

    public init(id: String = UUID().uuidString, title: String, focus: String,
                category: ExerciseCategory = .strength, difficulty: Difficulty = .moderate,
                blocks: [ExercisePrescription] = []) {
        self.id = id; self.title = title; self.focus = focus
        self.category = category; self.difficulty = difficulty; self.blocks = blocks
    }

    public var equipmentNeeded: [Equipment] {
        Array(Set(blocks.flatMap { $0.exercise.equipment })).filter { $0 != .none }.sorted { $0.rawValue < $1.rawValue }
    }

    /// Rough duration estimate from work + rest across all sets.
    public var estimatedMinutes: Int {
        let seconds = blocks.reduce(0) { total, block in
            let workPerSet = block.seconds ?? (block.reps.map { $0 * 3 } ?? 30)
            return total + block.sets * (workPerSet + block.restSeconds)
        }
        return max(1, Int((Double(seconds) / 60).rounded()))
    }

    /// Simple MET-based calorie estimate; refined later by HealthKit during a live session.
    public func estimatedCalories(weightKg: Double = 70) -> Int {
        let met: Double
        switch category {
        case .cardio: met = 7; case .strength: met = 5; case .mobility, .balance: met = 3
        case .recovery, .breathing: met = 2
        }
        let hours = Double(estimatedMinutes) / 60
        return Int((met * weightKg * hours).rounded())
    }
}
