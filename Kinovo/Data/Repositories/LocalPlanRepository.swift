import Foundation
import SwiftData

@MainActor
final class LocalPlanRepository: PlanRepository {
    private let context: ModelContext
    init(container: ModelContainer) { self.context = container.mainContext }

    func plan(dayKey: String, uid: String) async throws -> DailyPlan? {
        let descriptor = FetchDescriptor<StoredDailyPlan>(predicate: #Predicate { $0.dayKey == dayKey && $0.uid == uid })
        guard let stored = try context.fetch(descriptor).first else { return nil }
        return Blob.decode(DailyPlan.self, from: stored.data)
    }

    func save(_ plan: DailyPlan, uid: String) async throws {
        let key = plan.id
        let descriptor = FetchDescriptor<StoredDailyPlan>(predicate: #Predicate { $0.dayKey == key && $0.uid == uid })
        let data = Blob.encode(plan)
        if let existing = try context.fetch(descriptor).first {
            existing.data = data; existing.statusRaw = plan.status.rawValue; existing.date = plan.date
        } else {
            context.insert(StoredDailyPlan(dayKey: key, uid: uid, date: plan.date,
                                           statusRaw: plan.status.rawValue, data: data))
        }
        try context.save()
    }

    func recent(uid: String, limit: Int) async throws -> [DailyPlan] {
        var descriptor = FetchDescriptor<StoredDailyPlan>(
            predicate: #Predicate { $0.uid == uid },
            sortBy: [SortDescriptor(\.date, order: .reverse)])
        descriptor.fetchLimit = limit
        return try context.fetch(descriptor).compactMap { Blob.decode(DailyPlan.self, from: $0.data) }
    }

    func setStatus(_ status: PlanStatus, dayKey: String, uid: String) async throws {
        let descriptor = FetchDescriptor<StoredDailyPlan>(predicate: #Predicate { $0.dayKey == dayKey && $0.uid == uid })
        guard let stored = try context.fetch(descriptor).first,
              var plan = Blob.decode(DailyPlan.self, from: stored.data) else { return }
        plan.status = status
        stored.statusRaw = status.rawValue
        stored.data = Blob.encode(plan)
        try context.save()
    }
}
