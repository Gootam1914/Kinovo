import Foundation

public struct LocalReminder: Sendable {
    public let id: String
    public let title: String
    public let body: String
    public let hour: Int
    public let minute: Int
    public init(id: String, title: String, body: String, hour: Int, minute: Int) {
        self.id = id; self.title = title; self.body = body; self.hour = hour; self.minute = minute
    }
}

public protocol NotificationServing: Sendable {
    func requestAuthorization() async -> Bool
    func schedule(_ reminder: LocalReminder) async
    func cancel(id: String) async
    func cancelAll() async
}
