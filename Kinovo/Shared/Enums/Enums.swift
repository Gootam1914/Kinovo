import Foundation

// MARK: - Person & goals

public enum FitnessLevel: String, Codable, CaseIterable, Sendable, Identifiable {
    case beginner, returning, intermediate, advanced
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .beginner: "New to this"
        case .returning: "Getting back into it"
        case .intermediate: "Comfortable"
        case .advanced: "Experienced"
        }
    }
}

public enum Goal: String, Codable, CaseIterable, Sendable, Identifiable {
    case moveMore, buildStrength, loseWeight, improveMobility
    case reduceStress, betterSleep, recoverFromInjury, stayConsistent
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .moveMore: "Move more"
        case .buildStrength: "Build strength"
        case .loseWeight: "Manage weight"
        case .improveMobility: "Improve mobility"
        case .reduceStress: "Reduce stress"
        case .betterSleep: "Sleep better"
        case .recoverFromInjury: "Recover from injury"
        case .stayConsistent: "Stay consistent"
        }
    }
    public var symbol: String {
        switch self {
        case .moveMore: "figure.walk"
        case .buildStrength: "dumbbell"
        case .loseWeight: "scalemass"
        case .improveMobility: "figure.flexibility"
        case .reduceStress: "leaf"
        case .betterSleep: "bed.double"
        case .recoverFromInjury: "bandage"
        case .stayConsistent: "flame"
        }
    }
}

public enum Equipment: String, Codable, CaseIterable, Sendable, Identifiable {
    case none, dumbbells, kettlebell, resistanceBands, pullUpBar
    case bench, yogaMat, jumpRope, stationaryBike, treadmill, fullGym, chair
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .none: "No equipment"
        case .dumbbells: "Dumbbells"
        case .kettlebell: "Kettlebell"
        case .resistanceBands: "Resistance bands"
        case .pullUpBar: "Pull-up bar"
        case .bench: "Bench"
        case .yogaMat: "Yoga mat"
        case .jumpRope: "Jump rope"
        case .stationaryBike: "Stationary bike"
        case .treadmill: "Treadmill"
        case .fullGym: "Full gym"
        case .chair: "A sturdy chair"
        }
    }
}

public enum WorkoutLocation: String, Codable, CaseIterable, Sendable, Identifiable {
    case home, apartment, gym, outdoors, hotel, office
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .home: "Home"
        case .apartment: "Apartment"
        case .gym: "Gym"
        case .outdoors: "Outdoors"
        case .hotel: "Traveling / hotel"
        case .office: "Office"
        }
    }
    /// Apartment workouts avoid jumping/impact to respect neighbors and floors.
    public var prefersLowImpact: Bool { self == .apartment || self == .hotel || self == .office }
}

public enum BudgetTier: String, Codable, CaseIterable, Sendable {
    case free, minimal, flexible
}

public enum CoachingStyle: String, Codable, CaseIterable, Sendable, Identifiable {
    case gentle, encouraging, direct, dataDriven
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .gentle: "Gentle & patient"
        case .encouraging: "Warm & encouraging"
        case .direct: "Direct & concise"
        case .dataDriven: "Data-driven"
        }
    }
}

// MARK: - Accessibility & health context

public enum MobilityMode: String, Codable, CaseIterable, Sendable {
    /// Standard, seated (mobility-limited), and wheelchair-user modes drive exercise filtering.
    case standard, seated, wheelchair
}

public enum BodyRegion: String, Codable, CaseIterable, Sendable, Identifiable {
    case neck, shoulders, back, chest, arms, core, hips, legs, knees, ankles, wrists
    public var id: String { rawValue }
}

// MARK: - Exercises

public enum ExerciseCategory: String, Codable, CaseIterable, Sendable {
    case strength, cardio, mobility, balance, recovery, breathing
}

public enum Difficulty: Int, Codable, CaseIterable, Sendable, Comparable {
    case gentle = 1, easy = 2, moderate = 3, challenging = 4, intense = 5
    public static func < (lhs: Difficulty, rhs: Difficulty) -> Bool { lhs.rawValue < rhs.rawValue }
    public var label: String {
        switch self {
        case .gentle: "Gentle"; case .easy: "Easy"; case .moderate: "Moderate"
        case .challenging: "Challenging"; case .intense: "Intense"
        }
    }
}

// MARK: - Daily plan & state

public enum PlanStatus: String, Codable, Sendable {
    case planned, active, completed, skipped, rest
}

public enum ReadinessBand: String, Codable, Sendable {
    case rest, recover, moderate, ready, primed
    public var headline: String {
        switch self {
        case .rest: "Rest is the plan"
        case .recover: "Let's recover"
        case .moderate: "Take it steady"
        case .ready: "You're ready"
        case .primed: "You're primed"
        }
    }
}

public enum Mood: String, Codable, CaseIterable, Sendable, Identifiable {
    case drained, low, okay, good, great
    public var id: String { rawValue }
    public var emoji: String {
        switch self { case .drained: "😮‍💨"; case .low: "😐"; case .okay: "🙂"; case .good: "😊"; case .great: "🤩" }
    }
    public var label: String {
        switch self { case .drained: "Drained"; case .low: "Low"; case .okay: "Okay"; case .good: "Good"; case .great: "Great" }
    }
}

public enum WeatherCondition: String, Codable, Sendable {
    case clear, clouds, rain, snow, storm, hot, cold, unknown
    public var isOutdoorFriendly: Bool {
        switch self { case .clear, .clouds: true; default: false }
    }
}

// MARK: - Barriers (the core concept)

/// A barrier is anything preventing someone from exercising today. The adaptation engine's
/// job is to detect these and remove them — never to push through them.
public enum Barrier: String, Codable, CaseIterable, Sendable, Identifiable {
    case poorSleep, lowEnergy, soreness, pain, noTime, badWeather
    case noEquipment, noGymAccess, traveling, lowMotivation, highStress, illness
    public var id: String { rawValue }
    public var explanation: String {
        switch self {
        case .poorSleep: "You didn't sleep much"
        case .lowEnergy: "Your energy is low today"
        case .soreness: "You're still sore"
        case .pain: "You reported pain"
        case .noTime: "Your day is packed"
        case .badWeather: "The weather isn't cooperating"
        case .noEquipment: "You don't have equipment today"
        case .noGymAccess: "The gym isn't an option"
        case .traveling: "You're away from home"
        case .lowMotivation: "Motivation is running low"
        case .highStress: "Stress is high"
        case .illness: "You're not feeling well"
        }
    }
}

public enum RecommendationKind: String, Codable, Sendable {
    case workout, recovery, rest, swap, nutrition, motivation, hydration
}
