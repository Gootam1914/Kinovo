import Foundation

/// One completed session, logged to progress and (optionally) mirrored to HealthKit.
public struct ProgressEntry: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var date: Date
    public var workoutTitle: String
    public var durationSec: Int
    public var activeCalories: Int
    public var avgHeartRate: Double?
    public var perceivedEffort: Int?      // 1...10
    public var notes: String

    public init(id: String = UUID().uuidString, date: Date = .init(), workoutTitle: String,
                durationSec: Int, activeCalories: Int, avgHeartRate: Double? = nil,
                perceivedEffort: Int? = nil, notes: String = "") {
        self.id = id; self.date = date; self.workoutTitle = workoutTitle
        self.durationSec = durationSec; self.activeCalories = activeCalories
        self.avgHeartRate = avgHeartRate; self.perceivedEffort = perceivedEffort; self.notes = notes
    }
}

/// Denormalized aggregate maintained by a Cloud Function; read cheaply by the Progress tab.
public struct ProgressSummary: Codable, Equatable, Sendable {
    public var weeklyConsistency: Double   // 0...1 of planned days completed this week
    public var monthlyMinutes: Int
    public var adaptiveFitnessScore: Int   // 0...100 trend of consistency + readiness
    public var totalWorkouts: Int
    public init(weeklyConsistency: Double = 0, monthlyMinutes: Int = 0,
                adaptiveFitnessScore: Int = 0, totalWorkouts: Int = 0) {
        self.weeklyConsistency = weeklyConsistency; self.monthlyMinutes = monthlyMinutes
        self.adaptiveFitnessScore = adaptiveFitnessScore; self.totalWorkouts = totalWorkouts
    }
}

public struct Streak: Codable, Equatable, Sendable {
    public var current: Int
    public var longest: Int
    public var lastActiveDate: Date?
    public var freezeTokens: Int
    public init(current: Int = 0, longest: Int = 0, lastActiveDate: Date? = nil, freezeTokens: Int = 2) {
        self.current = current; self.longest = longest
        self.lastActiveDate = lastActiveDate; self.freezeTokens = freezeTokens
    }
}
