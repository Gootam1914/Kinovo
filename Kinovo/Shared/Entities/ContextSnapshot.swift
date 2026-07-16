import Foundation

/// A point-in-time picture of the person's day. This is the *only* input to the adaptation
/// engine, which makes plan generation a pure, testable function of context.
public struct ContextSnapshot: Codable, Equatable, Sendable {
    public var date: Date
    public var sleepHours: Double?
    public var restingHeartRate: Double?
    public var hrvMs: Double?
    public var soreRegions: [BodyRegion]
    public var reportedPainRegions: [BodyRegion]
    public var mood: Mood?
    public var availableMinutes: Int?
    public var location: WorkoutLocation?
    public var availableEquipment: [Equipment]?
    public var weather: WeatherCondition
    public var consecutiveActiveDays: Int
    public var daysSinceLastWorkout: Int
    public var isTraveling: Bool
    public var feelingUnwell: Bool

    public init(date: Date = .init(), sleepHours: Double? = nil, restingHeartRate: Double? = nil,
                hrvMs: Double? = nil, soreRegions: [BodyRegion] = [], reportedPainRegions: [BodyRegion] = [],
                mood: Mood? = nil, availableMinutes: Int? = nil, location: WorkoutLocation? = nil,
                availableEquipment: [Equipment]? = nil, weather: WeatherCondition = .unknown,
                consecutiveActiveDays: Int = 0, daysSinceLastWorkout: Int = 0,
                isTraveling: Bool = false, feelingUnwell: Bool = false) {
        self.date = date; self.sleepHours = sleepHours; self.restingHeartRate = restingHeartRate
        self.hrvMs = hrvMs; self.soreRegions = soreRegions; self.reportedPainRegions = reportedPainRegions
        self.mood = mood; self.availableMinutes = availableMinutes; self.location = location
        self.availableEquipment = availableEquipment; self.weather = weather
        self.consecutiveActiveDays = consecutiveActiveDays; self.daysSinceLastWorkout = daysSinceLastWorkout
        self.isTraveling = isTraveling; self.feelingUnwell = feelingUnwell
    }
}
