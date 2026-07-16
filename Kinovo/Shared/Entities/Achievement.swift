import Foundation

public struct Achievement: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var key: String
    public var title: String
    public var detail: String
    public var symbol: String
    public var target: Int
    public var progressValue: Int
    public var unlockedAt: Date?
    public var isUnlocked: Bool { unlockedAt != nil }

    public init(id: String = UUID().uuidString, key: String, title: String, detail: String,
                symbol: String, target: Int, progressValue: Int = 0, unlockedAt: Date? = nil) {
        self.id = id; self.key = key; self.title = title; self.detail = detail
        self.symbol = symbol; self.target = target; self.progressValue = progressValue
        self.unlockedAt = unlockedAt
    }
}

/// A coaching nudge produced by the adaptation engine (or a future LLM).
public struct Recommendation: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var kind: RecommendationKind
    public var title: String
    public var message: String
    public var createdAt: Date
    public init(id: String = UUID().uuidString, kind: RecommendationKind, title: String,
                message: String, createdAt: Date = .init()) {
        self.id = id; self.kind = kind; self.title = title
        self.message = message; self.createdAt = createdAt
    }
}
