import SwiftUI

/// Runs a live workout: a per-exercise timer, heart-rate + calorie tracking, and a Live
/// Activity that mirrors state to the Lock Screen and Dynamic Island. Logs a `ProgressEntry`
/// on completion and writes it to HealthKit.
@Observable
@MainActor
final class WorkoutSessionViewModel {
    enum Phase: Equatable { case notStarted, running, paused, finished }

    private(set) var phase: Phase = .notStarted
    private(set) var currentIndex = 0
    private(set) var elapsedInBlock = 0
    private(set) var totalElapsed = 0
    private(set) var heartRate: Int?
    private(set) var activeCalories = 0

    let workout: Workout
    private let container: AppContainer
    private let uid: String
    private let weightKg: Double

    private var ticker: Task<Void, Never>?
    private var hrTask: Task<Void, Never>?
    private let startDate = Date()

    init(workout: Workout, container: AppContainer, uid: String, weightKg: Double) {
        self.workout = workout; self.container = container; self.uid = uid; self.weightKg = weightKg
    }

    var current: ExercisePrescription? { workout.blocks[safe: currentIndex] }
    var next: ExercisePrescription? { workout.blocks[safe: currentIndex + 1] }
    var totalSeconds: Int { max(1, workout.estimatedMinutes * 60) }
    var fractionComplete: Double { min(1, Double(totalElapsed) / Double(totalSeconds)) }
    var blockTarget: Int { current?.seconds ?? (current?.reps.map { $0 * 3 } ?? 40) }

    func start() {
        guard phase == .notStarted else { return }
        phase = .running
        Haptics.success()
        startHeartRate()
        startTicker()
        Task { await pushActivity(started: true) }
    }

    func togglePause() {
        phase = phase == .running ? .paused : .running
        Haptics.tap()
        Task { await pushActivity(started: false) }
    }

    func skip() {
        Haptics.select()
        advance()
    }

    func finish() async {
        ticker?.cancel(); hrTask?.cancel()
        phase = .finished
        Haptics.success()
        let entry = ProgressEntry(date: startDate, workoutTitle: workout.title,
                                  durationSec: totalElapsed, activeCalories: activeCalories,
                                  avgHeartRate: heartRate.map(Double.init))
        try? await container.progress.record(entry, uid: uid)
        try? await container.health.save(workout: entry)
        let dayKey = container.dateProvider.dayKey()
        try? await container.plans.setStatus(.completed, dayKey: dayKey, uid: uid)
        await container.liveActivity.end()
    }

    func cancel() {
        ticker?.cancel(); hrTask?.cancel()
        Task { await container.liveActivity.end() }
    }

    // MARK: - Private

    private func startTicker() {
        ticker = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard let self, self.phase == .running else { continue }
                self.tick()
            }
        }
    }

    private func tick() {
        elapsedInBlock += 1
        totalElapsed += 1
        // Rough live calorie accrual from category MET.
        activeCalories = Int(Double(totalElapsed) / 60.0 * metPerMinute() )
        if elapsedInBlock >= blockTarget + (current?.restSeconds ?? 0) {
            advance()
        }
        Task { await pushActivity(started: false) }
    }

    private func advance() {
        elapsedInBlock = 0
        if currentIndex + 1 < workout.blocks.count {
            currentIndex += 1
        } else {
            Task { await finish() }
        }
    }

    private func metPerMinute() -> Double {
        switch workout.category {
        case .cardio: 7 * weightKg / 60; case .strength: 5 * weightKg / 60
        default: 3 * weightKg / 60
        }
    }

    private func startHeartRate() {
        hrTask = Task { [weak self] in
            guard let self else { return }
            for await bpm in container.health.heartRateStream() {
                if Task.isCancelled { break }
                self.heartRate = bpm
            }
        }
    }

    private func pushActivity(started: Bool) async {
        let state = WorkoutActivityState(
            workoutTitle: workout.title,
            currentExercise: current?.exercise.name ?? "Done",
            nextExercise: next?.exercise.name,
            heartRate: heartRate, activeCalories: activeCalories,
            elapsedSeconds: totalElapsed, totalSeconds: totalSeconds,
            isPaused: phase == .paused,
            completedBlocks: currentIndex, totalBlocks: workout.blocks.count)
        if started {
            await container.liveActivity.start(workoutId: workout.id, state: state)
        } else {
            await container.liveActivity.update(state)
        }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}
