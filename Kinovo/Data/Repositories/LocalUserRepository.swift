import Foundation
import SwiftData

/// SwiftData-backed user + preferences store. Runs on the main actor because it uses the
/// container's main `ModelContext`; a background context can be introduced later for bulk sync.
@MainActor
final class LocalUserRepository: UserRepository {
    private let context: ModelContext
    init(container: ModelContainer) { self.context = container.mainContext }

    func profile(uid: String) async throws -> UserProfile? {
        let descriptor = FetchDescriptor<StoredProfile>(predicate: #Predicate { $0.uid == uid })
        guard let stored = try context.fetch(descriptor).first else { return nil }
        return Blob.decode(UserProfile.self, from: stored.data)
    }

    func save(_ profile: UserProfile) async throws {
        let uid = profile.id
        let descriptor = FetchDescriptor<StoredProfile>(predicate: #Predicate { $0.uid == uid })
        let data = Blob.encode(profile)
        if let existing = try context.fetch(descriptor).first {
            existing.data = data; existing.updatedAt = .init()
        } else {
            context.insert(StoredProfile(uid: uid, data: data))
        }
        try context.save()
    }

    func preferences(uid: String) async throws -> Preferences {
        let descriptor = FetchDescriptor<StoredPreferences>(predicate: #Predicate { $0.uid == uid })
        guard let stored = try context.fetch(descriptor).first,
              let prefs = Blob.decode(Preferences.self, from: stored.data) else { return .default }
        return prefs
    }

    func savePreferences(_ prefs: Preferences, uid: String) async throws {
        let descriptor = FetchDescriptor<StoredPreferences>(predicate: #Predicate { $0.uid == uid })
        let data = Blob.encode(prefs)
        if let existing = try context.fetch(descriptor).first {
            existing.data = data
        } else {
            context.insert(StoredPreferences(uid: uid, data: data))
        }
        try context.save()
    }
}
