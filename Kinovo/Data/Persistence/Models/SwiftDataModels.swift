import Foundation
import SwiftData

/// Local source of truth. Complex nested value types (Workout, ContextSnapshot) are stored as
/// Codable JSON blobs to keep the schema small and migrations simple, while scalar fields used
/// for querying/sorting (dayKey, date, status) stay first-class columns.

@Model
final class StoredProfile {
    @Attribute(.unique) var uid: String
    var data: Data
    var updatedAt: Date
    init(uid: String, data: Data, updatedAt: Date = .init()) {
        self.uid = uid; self.data = data; self.updatedAt = updatedAt
    }
}

@Model
final class StoredPreferences {
    @Attribute(.unique) var uid: String
    var data: Data
    init(uid: String, data: Data) { self.uid = uid; self.data = data }
}

@Model
final class StoredDailyPlan {
    @Attribute(.unique) var dayKey: String
    var uid: String
    var date: Date
    var statusRaw: String
    var data: Data
    init(dayKey: String, uid: String, date: Date, statusRaw: String, data: Data) {
        self.dayKey = dayKey; self.uid = uid; self.date = date
        self.statusRaw = statusRaw; self.data = data
    }
}

@Model
final class StoredProgressEntry {
    @Attribute(.unique) var id: String
    var uid: String
    var date: Date
    var data: Data
    init(id: String, uid: String, date: Date, data: Data) {
        self.id = id; self.uid = uid; self.date = date; self.data = data
    }
}

@Model
final class StoredFavoriteLocation {
    @Attribute(.unique) var id: String
    var uid: String
    var data: Data
    init(id: String, uid: String, data: Data) { self.id = id; self.uid = uid; self.data = data }
}
