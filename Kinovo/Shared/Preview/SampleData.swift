import Foundation

/// Deterministic sample data for SwiftUI previews, unit tests, and offline-first bootstrapping.
public enum SampleData {
    public static let profile = UserProfile(
        id: "preview-uid", displayName: "Sam", age: 34, heightCm: 172, weightKg: 74,
        fitnessLevel: .returning, goals: [.moveMore, .reduceStress, .stayConsistent])

    public static let preferences = Preferences(
        preferredDurationMin: 20, preferredTimes: [7, 18], location: .home,
        availableEquipment: [.resistanceBands, .yogaMat], budget: .free,
        favoriteActivities: ["Walking", "Yoga"], dislikedExercises: ["Burpee"],
        mobilityMode: .standard, sleepTargetHours: 8, weeklyAvailability: [2,3,4,6],
        typicalStress: 3, coachingStyle: .encouraging)

    public static let goodMorning = ContextSnapshot(
        sleepHours: 7.6, restingHeartRate: 56, hrvMs: 62, mood: .good,
        availableMinutes: 20, location: .home, availableEquipment: [.resistanceBands, .yogaMat],
        weather: .clear, consecutiveActiveDays: 2, daysSinceLastWorkout: 1)

    public static let toughMorning = ContextSnapshot(
        sleepHours: 4.5, restingHeartRate: 68, hrvMs: 38, soreRegions: [.legs],
        mood: .low, availableMinutes: 6, location: .apartment, availableEquipment: [.none],
        weather: .rain, consecutiveActiveDays: 5, daysSinceLastWorkout: 0)

    public static func samplePlan() async -> DailyPlan {
        await AdaptationEngine().makePlan(profile: profile, preferences: preferences,
                                          context: goodMorning, dayKey: "2026-07-14")
    }

    public static let locations: [CommunityLocation] = [
        CommunityLocation(name: "Riverside Loop", type: .walkingTrail, latitude: 37.7719, longitude: -122.4312,
                          accessibility: .init(wheelchairAccessible: true, hasLighting: true, hasWater: true, hasShade: true, hasRestrooms: true),
                          crowdEstimate: "Quiet mornings", safetyNotes: "Well-lit, patrolled.", ratingAvg: 4.7, ratingCount: 128, verified: true),
        CommunityLocation(name: "Eastside Outdoor Gym", type: .outdoorGym, latitude: 37.7649, longitude: -122.4194,
                          accessibility: .init(wheelchairAccessible: true, hasShade: true),
                          crowdEstimate: "Busy after 5pm", ratingAvg: 4.2, ratingCount: 54),
        CommunityLocation(name: "Lincoln Park Track", type: .runningTrack, latitude: 37.7841, longitude: -122.4001,
                          accessibility: .init(hasLighting: true, hasWater: true, hasRestrooms: true),
                          crowdEstimate: "Moderate", ratingAvg: 4.5, ratingCount: 89, verified: true)
    ]

    public static let achievements: [Achievement] = [
        Achievement(key: "first-workout", title: "First step", detail: "Complete your first session", symbol: "figure.walk", target: 1, progressValue: 1, unlockedAt: .init()),
        Achievement(key: "week-streak", title: "Seven days", detail: "A full week of showing up", symbol: "flame.fill", target: 7, progressValue: 4),
        Achievement(key: "early-bird", title: "Early bird", detail: "Five morning workouts", symbol: "sunrise.fill", target: 5, progressValue: 2)
    ]
}
