import SwiftUI

/// Holds the onboarding draft and step progression. Kept thin: it only mutates a draft profile
/// and preferences and hands the result to the SessionStore to persist.
@Observable
@MainActor
final class OnboardingViewModel {
    enum Step: Int, CaseIterable {
        case welcome, basics, goals, equipment, location, accessibility, schedule, coaching, summary
        var title: String {
            switch self {
            case .welcome: "Welcome"; case .basics: "About you"; case .goals: "Your goals"
            case .equipment: "Equipment"; case .location: "Where you'll move"
            case .accessibility: "Your body"; case .schedule: "Your time"
            case .coaching: "Coaching"; case .summary: "You're set"
            }
        }
    }

    let uid: String
    var step: Step = .welcome

    // Draft profile
    var name: String
    var age = 30.0
    var heightCm = 170.0
    var weightKg = 70.0
    var fitnessLevel: FitnessLevel = .beginner
    var goals: Set<Goal> = []

    // Draft preferences
    var equipment: Set<Equipment> = [.none]
    var location: WorkoutLocation = .home
    var mobilityMode: MobilityMode = .standard
    var injuries: Set<BodyRegion> = []
    var lowImpactOnly = false
    var durationMin = 20.0
    var preferredHour = 7.0
    var availability: Set<Int> = [2, 3, 4, 5, 6]
    var sleepTargetHours = 8.0
    var stress = 3.0
    var coachingStyle: CoachingStyle = .encouraging

    init(uid: String, suggestedName: String) {
        self.uid = uid
        self.name = suggestedName == "Athlete" ? "" : suggestedName
    }

    var progress: Double { Double(step.rawValue) / Double(Step.allCases.count - 1) }
    var canAdvance: Bool {
        switch step {
        case .basics: !name.trimmingCharacters(in: .whitespaces).isEmpty
        case .goals: !goals.isEmpty
        default: true
        }
    }

    func next() {
        Haptics.select()
        if let nextStep = Step(rawValue: step.rawValue + 1) { step = nextStep }
    }
    func back() {
        Haptics.tap()
        if let prev = Step(rawValue: step.rawValue - 1) { step = prev }
    }

    func toggle<T: Hashable>(_ value: T, in set: inout Set<T>) {
        if set.contains(value) { set.remove(value) } else { set.insert(value) }
    }

    func buildProfile() -> UserProfile {
        UserProfile(id: uid, displayName: name.isEmpty ? "Athlete" : name,
                    age: Int(age), heightCm: heightCm, weightKg: weightKg,
                    fitnessLevel: fitnessLevel, goals: Array(goals))
    }

    func buildPreferences() -> Preferences {
        Preferences(preferredDurationMin: Int(durationMin), preferredTimes: [Int(preferredHour)],
                    location: location,
                    availableEquipment: equipment.isEmpty ? [.none] : Array(equipment),
                    budget: .free, favoriteActivities: [], dislikedExercises: [],
                    mobilityMode: mobilityMode,
                    injuries: injuries.map { Injury(region: $0) },
                    medicalNotes: "", sleepTargetHours: sleepTargetHours,
                    weeklyAvailability: Array(availability).sorted(),
                    typicalStress: Int(stress), coachingStyle: coachingStyle,
                    lowImpactOnly: lowImpactOnly || mobilityMode != .standard)
    }
}
