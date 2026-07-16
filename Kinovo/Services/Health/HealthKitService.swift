import Foundation
#if canImport(HealthKit)
import HealthKit

/// Real HealthKit integration. Reads sleep, resting HR, HRV, steps, and active energy, and
/// writes completed workouts back to Health. All reads are best-effort: a missing permission
/// yields `nil` for that field rather than failing the whole snapshot.
final class HealthKitService: HealthServing {
    private let store = HKHealthStore()
    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    private var readTypes: Set<HKObjectType> {
        var types: Set<HKObjectType> = []
        if let hr = HKObjectType.quantityType(forIdentifier: .heartRate) { types.insert(hr) }
        if let rhr = HKObjectType.quantityType(forIdentifier: .restingHeartRate) { types.insert(rhr) }
        if let hrv = HKObjectType.quantityType(forIdentifier: .heartRateVariabilitySDNN) { types.insert(hrv) }
        if let steps = HKObjectType.quantityType(forIdentifier: .stepCount) { types.insert(steps) }
        if let energy = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) { types.insert(energy) }
        if let sleep = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) { types.insert(sleep) }
        return types
    }

    private var writeTypes: Set<HKSampleType> {
        var types: Set<HKSampleType> = [HKObjectType.workoutType()]
        if let energy = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) { types.insert(energy) }
        return types
    }

    func requestAuthorization() async throws {
        guard isAvailable else { throw KinovoError.healthUnavailable }
        try await store.requestAuthorization(toShare: writeTypes, read: readTypes)
    }

    func todaySnapshot() async throws -> HealthSnapshot {
        async let steps = sumQuantity(.stepCount, unit: .count(), since: startOfToday)
        async let energy = sumQuantity(.activeEnergyBurned, unit: .kilocalorie(), since: startOfToday)
        async let rhr = latestQuantity(.restingHeartRate, unit: HKUnit.count().unitDivided(by: .minute()))
        async let hrv = latestQuantity(.heartRateVariabilitySDNN, unit: HKUnit.secondUnit(with: .milli))
        async let sleep = lastNightSleepHours()
        return HealthSnapshot(
            sleepHours: await sleep,
            restingHeartRate: await rhr,
            hrvMs: await hrv,
            steps: Int((await steps) ?? 0),
            activeCalories: Int((await energy) ?? 0),
            latestHeartRate: nil)
    }

    func heartRateStream() -> AsyncStream<Int> {
        AsyncStream { continuation in
            guard let hrType = HKObjectType.quantityType(forIdentifier: .heartRate) else {
                continuation.finish(); return
            }
            let query = HKAnchoredObjectQuery(type: hrType, predicate: nil,
                                              anchor: nil, limit: HKObjectQueryNoLimit) { _, samples, _, _, _ in
                Self.emit(samples, into: continuation)
            }
            query.updateHandler = { _, samples, _, _, _ in Self.emit(samples, into: continuation) }
            store.execute(query)
            continuation.onTermination = { [weak store] _ in store?.stop(query) }
        }
    }

    private static func emit(_ samples: [HKSample]?, into c: AsyncStream<Int>.Continuation) {
        let unit = HKUnit.count().unitDivided(by: .minute())
        for case let s as HKQuantitySample in (samples ?? []) {
            c.yield(Int(s.quantity.doubleValue(for: unit)))
        }
    }

    func save(workout entry: ProgressEntry) async throws {
        let workout = HKWorkout(activityType: .functionalStrengthTraining,
                                start: entry.date,
                                end: entry.date.addingTimeInterval(TimeInterval(entry.durationSec)),
                                duration: TimeInterval(entry.durationSec),
                                totalEnergyBurned: HKQuantity(unit: .kilocalorie(), doubleValue: Double(entry.activeCalories)),
                                totalDistance: nil, metadata: nil)
        try await store.save(workout)
    }

    // MARK: - Helpers

    private var startOfToday: Date { Calendar.current.startOfDay(for: Date()) }

    private func sumQuantity(_ id: HKQuantityTypeIdentifier, unit: HKUnit, since: Date) async -> Double? {
        guard let type = HKObjectType.quantityType(forIdentifier: id) else { return nil }
        let predicate = HKQuery.predicateForSamples(withStart: since, end: Date())
        return await withCheckedContinuation { cont in
            let q = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate,
                                      options: .cumulativeSum) { _, stats, _ in
                cont.resume(returning: stats?.sumQuantity()?.doubleValue(for: unit))
            }
            store.execute(q)
        }
    }

    private func latestQuantity(_ id: HKQuantityTypeIdentifier, unit: HKUnit) async -> Double? {
        guard let type = HKObjectType.quantityType(forIdentifier: id) else { return nil }
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        return await withCheckedContinuation { cont in
            let q = HKSampleQuery(sampleType: type, predicate: nil, limit: 1, sortDescriptors: [sort]) { _, samples, _ in
                let value = (samples?.first as? HKQuantitySample)?.quantity.doubleValue(for: unit)
                cont.resume(returning: value)
            }
            store.execute(q)
        }
    }

    private func lastNightSleepHours() async -> Double? {
        guard let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return nil }
        let start = Calendar.current.date(byAdding: .hour, value: -18, to: Date()) ?? Date()
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date())
        return await withCheckedContinuation { cont in
            let q = HKSampleQuery(sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit,
                                  sortDescriptors: nil) { _, samples, _ in
                let asleep = (samples as? [HKCategorySample] ?? []).filter { sample in
                    HKCategoryValueSleepAnalysis.allAsleepValues.map(\.rawValue).contains(sample.value)
                }
                let seconds = asleep.reduce(0.0) { $0 + $1.endDate.timeIntervalSince($1.startDate) }
                cont.resume(returning: seconds > 0 ? seconds / 3600 : nil)
            }
            store.execute(q)
        }
    }
}
#endif
