import Foundation

/// Domain-facing data APIs. Feature ViewModels depend only on these protocols, never on
/// SwiftData or Firestore, so storage can change without touching features.

public protocol UserRepository: Sendable {
    func profile(uid: String) async throws -> UserProfile?
    func save(_ profile: UserProfile) async throws
    func preferences(uid: String) async throws -> Preferences
    func savePreferences(_ prefs: Preferences, uid: String) async throws
}

public protocol PlanRepository: Sendable {
    func plan(dayKey: String, uid: String) async throws -> DailyPlan?
    func save(_ plan: DailyPlan, uid: String) async throws
    func recent(uid: String, limit: Int) async throws -> [DailyPlan]
    func setStatus(_ status: PlanStatus, dayKey: String, uid: String) async throws
}

public protocol ProgressRepository: Sendable {
    func record(_ entry: ProgressEntry, uid: String) async throws
    func history(uid: String, limit: Int) async throws -> [ProgressEntry]
    func summary(uid: String) async throws -> ProgressSummary
}

public protocol CommunityRepository: Sendable {
    func locations(near: Coordinate, types: [LocationType]) async throws -> [CommunityLocation]
    func favorites(uid: String) async throws -> [CommunityLocation]
    func toggleFavorite(_ location: CommunityLocation, uid: String) async throws
    func reviews(locationId: String) async throws -> [LocationReview]
}
