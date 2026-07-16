import Foundation

/// Immutable-by-preference snapshot of who the person is. Pure value type; the app maps
/// this to/from SwiftData and Firestore.
public struct UserProfile: Codable, Equatable, Sendable, Identifiable {
    public var id: String            // Firebase Auth uid
    public var displayName: String
    public var age: Int?
    public var heightCm: Double?
    public var weightKg: Double?
    public var fitnessLevel: FitnessLevel
    public var goals: [Goal]
    public var createdAt: Date
    public var updatedAt: Date

    public init(id: String, displayName: String, age: Int? = nil, heightCm: Double? = nil,
                weightKg: Double? = nil, fitnessLevel: FitnessLevel = .beginner,
                goals: [Goal] = [], createdAt: Date = .init(), updatedAt: Date = .init()) {
        self.id = id; self.displayName = displayName; self.age = age
        self.heightCm = heightCm; self.weightKg = weightKg
        self.fitnessLevel = fitnessLevel; self.goals = goals
        self.createdAt = createdAt; self.updatedAt = updatedAt
    }
}

/// A past or ongoing injury the plan must work around.
public struct Injury: Codable, Equatable, Sendable, Identifiable {
    public var id: UUID
    public var region: BodyRegion
    public var note: String
    public var isActive: Bool
    public init(id: UUID = UUID(), region: BodyRegion, note: String = "", isActive: Bool = true) {
        self.id = id; self.region = region; self.note = note; self.isActive = isActive
    }
}
