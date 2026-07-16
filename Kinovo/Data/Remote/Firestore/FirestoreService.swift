import Foundation
#if canImport(FirebaseFirestore)
import FirebaseFirestore

/// Thin, typed wrapper over Firestore document paths used by Kinovo. Repositories compose this
/// with the local SwiftData store to implement offline-first reads and background sync.
///
/// Firestore's own offline persistence is left enabled, so reads succeed without connectivity
/// and writes queue automatically.
struct FirestoreService {
    let db = Firestore.firestore()

    func userDoc(_ uid: String) -> DocumentReference { db.collection("users").document(uid) }
    func preferencesDoc(_ uid: String) -> DocumentReference {
        userDoc(uid).collection("preferences").document("current")
    }
    func dayDoc(uid: String, dayKey: String) -> DocumentReference {
        db.collection("dailyPlans").document(uid).collection("days").document(dayKey)
    }
    func progressCollection(_ uid: String) -> CollectionReference {
        db.collection("progress").document(uid).collection("entries")
    }
    var exerciseLibrary: CollectionReference { db.collection("exerciseLibrary") }
    var communityLocations: CollectionReference { db.collection("communityLocations") }

    func set<T: Encodable>(_ value: T, at ref: DocumentReference, merge: Bool = true) async throws {
        try ref.setData(from: value, merge: merge)
    }

    func get<T: Decodable>(_ type: T.Type, at ref: DocumentReference) async throws -> T? {
        let snapshot = try await ref.getDocument()
        guard snapshot.exists else { return nil }
        return try snapshot.data(as: T.self)
    }
}
#endif
