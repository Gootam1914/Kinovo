import Foundation

/// Builds a concrete workout that fits a set of hard constraints. The composer never asks the
/// person to do more than their context allows; it trims scope, swaps movements, and lowers
/// intensity until the plan genuinely fits.
public struct WorkoutComposer: Sendable {
    public struct Constraints: Sendable {
        public var minutes: Int
        public var difficulty: Difficulty
        public var equipment: [Equipment]
        public var mobilityMode: MobilityMode
        public var avoidRegions: [BodyRegion]
        public var lowImpactOnly: Bool
        public var focus: ExerciseCategory
        public var dislikedNames: [String]

        public init(minutes: Int, difficulty: Difficulty, equipment: [Equipment],
                    mobilityMode: MobilityMode, avoidRegions: [BodyRegion], lowImpactOnly: Bool,
                    focus: ExerciseCategory, dislikedNames: [String] = []) {
            self.minutes = minutes; self.difficulty = difficulty; self.equipment = equipment
            self.mobilityMode = mobilityMode; self.avoidRegions = avoidRegions
            self.lowImpactOnly = lowImpactOnly; self.focus = focus; self.dislikedNames = dislikedNames
        }
    }

    private let library: [Exercise]
    public init(library: [Exercise] = ExerciseCatalog.all) { self.library = library }

    public func compose(_ c: Constraints, title: String, focusText: String) -> Workout {
        let eligible = library.filter { isEligible($0, c) }
        let recovery = c.focus == .recovery || c.focus == .breathing || c.difficulty == .gentle

        // Pick a spread of movements: a warm-up mobility move, main work, and a cooldown.
        var selected: [Exercise] = []
        if let warmup = eligible.first(where: { $0.category == .mobility }) { selected.append(warmup) }

        let mainPool = eligible.filter { $0.category == (recovery ? .recovery : c.focus) }
            .ifEmpty(eligible.filter { $0.category == .strength })
            .ifEmpty(eligible)
        selected.append(contentsOf: dedupedRegions(from: mainPool, limit: recovery ? 3 : 4))

        if let cooldown = eligible.first(where: { $0.category == .breathing || $0.category == .recovery }),
           !selected.contains(where: { $0.id == cooldown.id }) {
            selected.append(cooldown)
        }
        if selected.isEmpty { selected = Array(eligible.prefix(3)) }

        // Fit to time: estimate per-block cost and trim to the minute budget.
        let blocks = prescribe(selected, difficulty: c.difficulty, recovery: recovery)
        var workout = Workout(title: title, focus: focusText,
                              category: recovery ? .recovery : c.focus,
                              difficulty: c.difficulty, blocks: blocks)
        workout = trim(workout, toMinutes: c.minutes)
        return workout
    }

    // MARK: - Eligibility

    private func isEligible(_ ex: Exercise, _ c: Constraints) -> Bool {
        switch c.mobilityMode {
        case .standard: break
        case .seated: if !ex.seatedFriendly { return false }
        case .wheelchair: if !ex.wheelchairFriendly { return false }
        }
        if c.lowImpactOnly && !ex.lowImpact { return false }
        if !c.avoidRegions.isEmpty && !Set(ex.primaryRegions).isDisjoint(with: Set(c.avoidRegions)) { return false }
        // Equipment: allowed if it needs nothing, or everything it needs is available.
        let needs = Set(ex.equipment).subtracting([.none])
        let have = Set(c.equipment)
        if !needs.isEmpty && !(have.contains(.fullGym) || needs.isSubset(of: have)) { return false }
        if ex.difficulty > c.difficulty { return false }
        if c.dislikedNames.contains(where: { ex.name.localizedCaseInsensitiveContains($0) }) { return false }
        return true
    }

    /// Avoids stacking multiple moves that hit the same region so the session stays balanced.
    private func dedupedRegions(from pool: [Exercise], limit: Int) -> [Exercise] {
        var chosen: [Exercise] = []
        var covered = Set<BodyRegion>()
        for ex in pool.sorted(by: { $0.difficulty.rawValue < $1.difficulty.rawValue }) {
            let regions = Set(ex.primaryRegions)
            if chosen.count < limit && (regions.isEmpty || !regions.isSubset(of: covered)) {
                chosen.append(ex); covered.formUnion(regions)
            }
            if chosen.count >= limit { break }
        }
        return chosen
    }

    private func prescribe(_ exercises: [Exercise], difficulty: Difficulty, recovery: Bool) -> [ExercisePrescription] {
        let sets = recovery ? 1 : max(2, difficulty.rawValue - 1)
        return exercises.map { ex in
            switch ex.category {
            case .cardio:
                return ExercisePrescription(exercise: ex, sets: sets, seconds: 40, restSeconds: 20)
            case .strength:
                return ExercisePrescription(exercise: ex, sets: sets, reps: 8 + difficulty.rawValue * 2, restSeconds: 40)
            case .mobility, .balance:
                return ExercisePrescription(exercise: ex, sets: 1, seconds: 40, restSeconds: 10)
            case .recovery, .breathing:
                return ExercisePrescription(exercise: ex, sets: 1, seconds: 60, restSeconds: 0)
            }
        }
    }

    private func trim(_ workout: Workout, toMinutes minutes: Int) -> Workout {
        var w = workout
        while w.estimatedMinutes > minutes && w.blocks.count > 1 {
            // Drop the least essential block (prefer keeping warm-up and cooldown).
            if let idx = w.blocks.indices.dropFirst().dropLast().last ?? w.blocks.indices.dropFirst().last {
                w.blocks.remove(at: idx)
            } else { break }
        }
        // If still over (single dense block), reduce sets.
        while w.estimatedMinutes > minutes {
            var reduced = false
            for i in w.blocks.indices where w.blocks[i].sets > 1 {
                w.blocks[i].sets -= 1; reduced = true
            }
            if !reduced { break }
        }
        return w
    }
}

private extension Array {
    func ifEmpty(_ fallback: @autoclosure () -> [Element]) -> [Element] { isEmpty ? fallback() : self }
}
