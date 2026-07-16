import Foundation
import SwiftData

@MainActor
final class LocalProgressRepository: ProgressRepository {
    private let context: ModelContext
    private let calendar = Calendar.current
    init(container: ModelContainer) { self.context = container.mainContext }

    func record(_ entry: ProgressEntry, uid: String) async throws {
        context.insert(StoredProgressEntry(id: entry.id, uid: uid, date: entry.date, data: Blob.encode(entry)))
        try context.save()
    }

    func history(uid: String, limit: Int) async throws -> [ProgressEntry] {
        var descriptor = FetchDescriptor<StoredProgressEntry>(
            predicate: #Predicate { $0.uid == uid },
            sortBy: [SortDescriptor(\.date, order: .reverse)])
        descriptor.fetchLimit = limit
        return try context.fetch(descriptor).compactMap { Blob.decode(ProgressEntry.self, from: $0.data) }
    }

    func summary(uid: String) async throws -> ProgressSummary {
        let entries = try await history(uid: uid, limit: 500)
        let now = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        let monthAgo = calendar.date(byAdding: .day, value: -30, to: now) ?? now
        let thisWeek = entries.filter { $0.date >= weekAgo }
        let thisMonthMinutes = entries.filter { $0.date >= monthAgo }.reduce(0) { $0 + $1.durationSec } / 60
        let plannedDays = 5.0
        let consistency = min(1, Double(thisWeek.count) / plannedDays)
        // Adaptive fitness score: a smooth blend of recent volume and consistency.
        let volumeScore = min(60, thisMonthMinutes / 10)
        let score = Int(consistency * 40) + volumeScore
        return ProgressSummary(weeklyConsistency: consistency, monthlyMinutes: thisMonthMinutes,
                               adaptiveFitnessScore: min(100, score), totalWorkouts: entries.count)
    }
}
