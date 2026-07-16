import Foundation
import SwiftData

/// Serves sample locations (seeded/offline) and persists favorites locally. The production
/// implementation queries Firestore by geohash; the API is identical so the swap is invisible.
@MainActor
final class LocalCommunityRepository: CommunityRepository {
    private let context: ModelContext
    init(container: ModelContainer) { self.context = container.mainContext }

    func locations(near: Coordinate, types: [LocationType]) async throws -> [CommunityLocation] {
        let all = SampleData.locations
        guard !types.isEmpty else { return all }
        return all.filter { types.contains($0.type) }
    }

    func favorites(uid: String) async throws -> [CommunityLocation] {
        let descriptor = FetchDescriptor<StoredFavoriteLocation>(predicate: #Predicate { $0.uid == uid })
        return try context.fetch(descriptor).compactMap { Blob.decode(CommunityLocation.self, from: $0.data) }
    }

    func toggleFavorite(_ location: CommunityLocation, uid: String) async throws {
        let id = location.id
        let descriptor = FetchDescriptor<StoredFavoriteLocation>(predicate: #Predicate { $0.id == id && $0.uid == uid })
        if let existing = try context.fetch(descriptor).first {
            context.delete(existing)
        } else {
            context.insert(StoredFavoriteLocation(id: id, uid: uid, data: Blob.encode(location)))
        }
        try context.save()
    }

    func reviews(locationId: String) async throws -> [LocationReview] {
        [
            LocationReview(authorName: "Maya", rating: 5, text: "Flat, shaded, and the water fountains work. Perfect for my morning walk."),
            LocationReview(authorName: "Devon", rating: 4, text: "Wheelchair accessible entrance on the north side. Well lit at dusk.")
        ]
    }
}
