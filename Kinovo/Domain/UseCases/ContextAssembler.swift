import Foundation

/// Assembles a `ContextSnapshot` from live device signals, the person's preferences, their
/// recent history, and today's self-reported mood/time. This is the bridge between the app's
/// services and the pure adaptation engine.
@MainActor
struct ContextAssembler {
    let health: HealthServing
    let weather: WeatherServing
    let location: LocationServing
    let dateProvider: DateProviding

    func assemble(preferences: Preferences,
                  mood: Mood?,
                  availableMinutes: Int?,
                  soreRegions: [BodyRegion],
                  painRegions: [BodyRegion],
                  recentPlans: [DailyPlan]) async -> ContextSnapshot {
        let snapshot = (try? await health.todaySnapshot()) ?? HealthSnapshot()

        // Weather only matters when the person plans to be outdoors.
        var condition: WeatherCondition = .unknown
        if preferences.location == .outdoors {
            if let coord = try? await location.currentCoordinate() {
                condition = await weather.condition(at: coord)
            }
        }

        let (consecutive, daysSince) = streak(from: recentPlans)

        return ContextSnapshot(
            date: dateProvider.now,
            sleepHours: snapshot.sleepHours,
            restingHeartRate: snapshot.restingHeartRate,
            hrvMs: snapshot.hrvMs,
            soreRegions: soreRegions,
            reportedPainRegions: painRegions,
            mood: mood,
            availableMinutes: availableMinutes,
            location: preferences.location,
            availableEquipment: preferences.availableEquipment,
            weather: condition,
            consecutiveActiveDays: consecutive,
            daysSinceLastWorkout: daysSince,
            isTraveling: preferences.location == .hotel,
            feelingUnwell: mood == .drained && (snapshot.restingHeartRate ?? 0) > 75)
    }

    /// Derives an active-day streak and days-since-last-workout from recent completed plans.
    private func streak(from plans: [DailyPlan]) -> (consecutive: Int, daysSince: Int) {
        let cal = dateProvider.calendar
        let completedDays = Set(plans.filter { $0.status == .completed }
            .map { cal.startOfDay(for: $0.date) })
        var consecutive = 0
        var dayCursor = cal.startOfDay(for: dateProvider.now)
        // Count backwards while each prior day was completed.
        while completedDays.contains(cal.date(byAdding: .day, value: -1, to: dayCursor) ?? dayCursor) {
            consecutive += 1
            dayCursor = cal.date(byAdding: .day, value: -1, to: dayCursor) ?? dayCursor
        }
        let last = completedDays.max()
        let daysSince = last.map { cal.dateComponents([.day], from: $0, to: dateProvider.now).day ?? 0 } ?? 99
        return (consecutive, daysSince)
    }
}
