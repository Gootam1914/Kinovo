import Foundation
import SwiftData

/// Owns the SwiftData `ModelContainer`. A single shared container is created for the app and
/// an in-memory one for previews/tests, injected through the DI container.
enum PersistenceController {
    static let schema = Schema([
        StoredProfile.self, StoredPreferences.self, StoredDailyPlan.self,
        StoredProgressEntry.self, StoredFavoriteLocation.self
    ])

    static func makeContainer(inMemory: Bool = false) -> ModelContainer {
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        do {
            return try ModelContainer(for: schema, configurations: config)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
}

/// Small JSON helper shared by repositories for blob encode/decode.
enum Blob {
    private static let encoder: JSONEncoder = {
        let e = JSONEncoder(); e.dateEncodingStrategy = .iso8601; return e
    }()
    private static let decoder: JSONDecoder = {
        let d = JSONDecoder(); d.dateDecodingStrategy = .iso8601; return d
    }()
    static func encode<T: Encodable>(_ value: T) -> Data { (try? encoder.encode(value)) ?? Data() }
    static func decode<T: Decodable>(_ type: T.Type, from data: Data) -> T? { try? decoder.decode(type, from: data) }
}
