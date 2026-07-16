import Foundation

/// A single movement in the shared exercise library. Accessibility flags let the engine
/// filter for seated / wheelchair / low-impact needs without special-casing UI.
public struct Exercise: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var name: String
    public var category: ExerciseCategory
    public var primaryRegions: [BodyRegion]
    public var equipment: [Equipment]
    public var difficulty: Difficulty
    public var seatedFriendly: Bool
    public var wheelchairFriendly: Bool
    public var lowImpact: Bool
    public var instructions: [String]
    public var videoURL: URL?
    public var captionsURL: URL?
    /// IDs of exercises that train the same pattern, ordered best-first, for one-tap swaps.
    public var substitutions: [String]

    public init(id: String, name: String, category: ExerciseCategory,
                primaryRegions: [BodyRegion] = [], equipment: [Equipment] = [.none],
                difficulty: Difficulty = .moderate, seatedFriendly: Bool = false,
                wheelchairFriendly: Bool = false, lowImpact: Bool = true,
                instructions: [String] = [], videoURL: URL? = nil, captionsURL: URL? = nil,
                substitutions: [String] = []) {
        self.id = id; self.name = name; self.category = category
        self.primaryRegions = primaryRegions; self.equipment = equipment
        self.difficulty = difficulty; self.seatedFriendly = seatedFriendly
        self.wheelchairFriendly = wheelchairFriendly; self.lowImpact = lowImpact
        self.instructions = instructions; self.videoURL = videoURL
        self.captionsURL = captionsURL; self.substitutions = substitutions
    }
}

/// A prescription of an exercise within a workout: how much of it to do.
public struct ExercisePrescription: Codable, Equatable, Sendable, Identifiable {
    public var id: UUID
    public var exercise: Exercise
    public var sets: Int
    public var reps: Int?
    public var seconds: Int?          // for timed holds / cardio intervals
    public var restSeconds: Int

    public init(id: UUID = UUID(), exercise: Exercise, sets: Int = 1, reps: Int? = nil,
                seconds: Int? = nil, restSeconds: Int = 30) {
        self.id = id; self.exercise = exercise; self.sets = sets
        self.reps = reps; self.seconds = seconds; self.restSeconds = restSeconds
    }

    public var prescriptionText: String {
        if let reps { return "\(sets) × \(reps)" }
        if let seconds { return "\(sets) × \(seconds)s" }
        return "\(sets) set\(sets == 1 ? "" : "s")"
    }
}
