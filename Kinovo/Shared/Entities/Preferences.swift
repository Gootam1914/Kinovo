import Foundation

/// Everything the person told us about how exercise has to fit their life. This is the
/// primary input the adaptation engine personalizes around.
public struct Preferences: Codable, Equatable, Sendable {
    public var preferredDurationMin: Int
    public var preferredTimes: [Int]          // hours of day, 0...23
    public var location: WorkoutLocation
    public var availableEquipment: [Equipment]
    public var budget: BudgetTier
    public var favoriteActivities: [String]
    public var dislikedExercises: [String]
    public var mobilityMode: MobilityMode
    public var injuries: [Injury]
    public var medicalNotes: String
    public var sleepTargetHours: Double
    public var weeklyAvailability: [Int]      // weekdays 1...7 the person can train
    public var typicalStress: Int             // 1...5
    public var coachingStyle: CoachingStyle
    public var lowImpactOnly: Bool

    public init(preferredDurationMin: Int = 20, preferredTimes: [Int] = [7],
                location: WorkoutLocation = .home, availableEquipment: [Equipment] = [.none],
                budget: BudgetTier = .free, favoriteActivities: [String] = [],
                dislikedExercises: [String] = [], mobilityMode: MobilityMode = .standard,
                injuries: [Injury] = [], medicalNotes: String = "", sleepTargetHours: Double = 8,
                weeklyAvailability: [Int] = [2,3,4,5,6], typicalStress: Int = 3,
                coachingStyle: CoachingStyle = .encouraging, lowImpactOnly: Bool = false) {
        self.preferredDurationMin = preferredDurationMin; self.preferredTimes = preferredTimes
        self.location = location; self.availableEquipment = availableEquipment; self.budget = budget
        self.favoriteActivities = favoriteActivities; self.dislikedExercises = dislikedExercises
        self.mobilityMode = mobilityMode; self.injuries = injuries; self.medicalNotes = medicalNotes
        self.sleepTargetHours = sleepTargetHours; self.weeklyAvailability = weeklyAvailability
        self.typicalStress = typicalStress; self.coachingStyle = coachingStyle
        self.lowImpactOnly = lowImpactOnly
    }

    public static let `default` = Preferences()
}
