import Foundation

/// Detects the barriers standing between the person and movement today. This is the core of
/// Kinovo's philosophy: we name what's in the way so the composer can design around it.
public struct BarrierDetector: Sendable {
    public init() {}

    public func detect(context ctx: ContextSnapshot, preferences prefs: Preferences,
                       readiness: ReadinessCalculator.Result) -> [Barrier] {
        var barriers: [Barrier] = []

        if let sleep = ctx.sleepHours, sleep < prefs.sleepTargetHours - 1.5 { barriers.append(.poorSleep) }
        if readiness.band == .recover || readiness.band == .rest { barriers.append(.lowEnergy) }
        if !ctx.soreRegions.isEmpty { barriers.append(.soreness) }
        if !ctx.reportedPainRegions.isEmpty { barriers.append(.pain) }

        let minutes = ctx.availableMinutes ?? prefs.preferredDurationMin
        if minutes <= 7 { barriers.append(.noTime) }

        let location = ctx.location ?? prefs.location
        if location == .outdoors && !ctx.weather.isOutdoorFriendly && ctx.weather != .unknown {
            barriers.append(.badWeather)
        }
        if ctx.isTraveling || location == .hotel { barriers.append(.traveling) }

        let equipment = ctx.availableEquipment ?? prefs.availableEquipment
        if equipment.isEmpty || equipment == [.none] { barriers.append(.noEquipment) }
        if location != .gym && prefs.location == .gym { barriers.append(.noGymAccess) }

        if ctx.mood == .low || ctx.mood == .drained { barriers.append(.lowMotivation) }
        if prefs.typicalStress >= 4 { barriers.append(.highStress) }
        if ctx.feelingUnwell { barriers.append(.illness) }

        // De-duplicate while preserving detection order.
        var seen = Set<Barrier>()
        return barriers.filter { seen.insert($0).inserted }
    }
}
