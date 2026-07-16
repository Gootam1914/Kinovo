import Foundation

public enum LocationType: String, Codable, CaseIterable, Sendable, Identifiable {
    case walkingTrail, outdoorGym, basketballCourt, park, soccerField
    case runningTrack, communityCenter, publicRecreation
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .walkingTrail: "Walking trail"; case .outdoorGym: "Outdoor gym"
        case .basketballCourt: "Basketball court"; case .park: "Park"
        case .soccerField: "Soccer field"; case .runningTrack: "Running track"
        case .communityCenter: "Community center"; case .publicRecreation: "Recreation space"
        }
    }
    public var symbol: String {
        switch self {
        case .walkingTrail: "figure.walk"; case .outdoorGym: "dumbbell"
        case .basketballCourt: "basketball"; case .park: "tree"
        case .soccerField: "soccerball"; case .runningTrack: "figure.run"
        case .communityCenter: "building.2"; case .publicRecreation: "sportscourt"
        }
    }
}

public struct LocationAccessibility: Codable, Equatable, Sendable {
    public var wheelchairAccessible: Bool
    public var hasLighting: Bool
    public var hasWater: Bool
    public var hasShade: Bool
    public var hasRestrooms: Bool
    public init(wheelchairAccessible: Bool = false, hasLighting: Bool = false, hasWater: Bool = false,
                hasShade: Bool = false, hasRestrooms: Bool = false) {
        self.wheelchairAccessible = wheelchairAccessible; self.hasLighting = hasLighting
        self.hasWater = hasWater; self.hasShade = hasShade; self.hasRestrooms = hasRestrooms
    }
}

public struct CommunityLocation: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var name: String
    public var type: LocationType
    public var latitude: Double
    public var longitude: Double
    public var accessibility: LocationAccessibility
    public var crowdEstimate: String
    public var safetyNotes: String
    public var ratingAvg: Double
    public var ratingCount: Int
    public var photoURLs: [URL]
    public var verified: Bool

    public init(id: String = UUID().uuidString, name: String, type: LocationType,
                latitude: Double, longitude: Double,
                accessibility: LocationAccessibility = .init(), crowdEstimate: String = "Usually quiet",
                safetyNotes: String = "", ratingAvg: Double = 0, ratingCount: Int = 0,
                photoURLs: [URL] = [], verified: Bool = false) {
        self.id = id; self.name = name; self.type = type
        self.latitude = latitude; self.longitude = longitude
        self.accessibility = accessibility; self.crowdEstimate = crowdEstimate
        self.safetyNotes = safetyNotes; self.ratingAvg = ratingAvg; self.ratingCount = ratingCount
        self.photoURLs = photoURLs; self.verified = verified
    }
}

public struct LocationReview: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var authorName: String
    public var rating: Int
    public var text: String
    public var createdAt: Date
    public init(id: String = UUID().uuidString, authorName: String, rating: Int,
                text: String, createdAt: Date = .init()) {
        self.id = id; self.authorName = authorName; self.rating = rating
        self.text = text; self.createdAt = createdAt
    }
}
