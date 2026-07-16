import SwiftUI

/// The full-screen active workout. Big, glanceable timer and exercise name, live heart rate and
/// calories, a progress ring, and large pause/skip/finish controls. Designed to be readable at
/// arm's length and fully operable with VoiceOver.
struct WorkoutSessionView: View {
    @Environment(\.container) private var container
    @Environment(SessionStore.self) private var session
    @Environment(AppRouter.self) private var router
    @Environment(\.dismiss) private var dismiss
    @State private var model: WorkoutSessionViewModel?

    var body: some View {
        ZStack {
            KinovoColor.background.ignoresSafeArea()
            if let model {
                content(model)
            } else {
                ContentUnavailableView("No active workout", systemImage: "figure.run")
            }
        }
        .task {
            if model == nil, case .loaded(let plan) = await currentPlanState(), let workout = plan.workout {
                model = WorkoutSessionViewModel(workout: workout, container: container,
                                                uid: session.profile?.id ?? "guest",
                                                weightKg: session.profile?.weightKg ?? 70)
            }
        }
    }

    private func currentPlanState() async -> ViewState<DailyPlan> {
        let uid = session.profile?.id ?? "guest"
        let key = container.dateProvider.dayKey()
        if let plan = try? await container.plans.plan(dayKey: key, uid: uid) { return .loaded(plan) }
        return .empty
    }

    @ViewBuilder private func content(_ model: WorkoutSessionViewModel) -> some View {
        VStack(spacing: Spacing.lg) {
            HStack {
                Button("Close") { model.cancel(); router.endWorkout(); dismiss() }
                    .foregroundStyle(KinovoColor.textSecondary)
                Spacer()
                Text(model.workout.title).kinovoFont(KinovoFont.headline())
                Spacer()
                Color.clear.frame(width: 44)
            }
            .padding(.horizontal, Spacing.md)

            Spacer()

            ZStack {
                ProgressRing(progress: model.fractionComplete, lineWidth: 16)
                    .frame(width: 240, height: 240)
                VStack(spacing: Spacing.xs) {
                    Text(model.current?.exercise.name ?? "Complete")
                        .kinovoFont(KinovoFont.title()).multilineTextAlignment(.center)
                    Text(Format.timer(model.totalElapsed)).kinovoFont(KinovoFont.metric())
                    if let reps = model.current?.prescriptionText {
                        Text(reps).kinovoFont(KinovoFont.headline()).foregroundStyle(KinovoColor.textSecondary)
                    }
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(model.current?.exercise.name ?? "Complete"), elapsed \(model.totalElapsed / 60) minutes")

            if let next = model.next {
                Text("Next: \(next.exercise.name)")
                    .kinovoFont(KinovoFont.subheadline()).foregroundStyle(KinovoColor.textSecondary)
            }

            HStack(spacing: Spacing.xl) {
                liveMetric("heart.fill", model.heartRate.map { "\($0)" } ?? "—", "bpm", KinovoColor.error)
                liveMetric("flame.fill", "\(model.activeCalories)", "kcal", KinovoColor.caution)
            }

            Spacer()

            controls(model)
        }
        .padding(.vertical, Spacing.lg)
        .onChange(of: model.phase) { _, phase in
            if phase == .finished { router.endWorkout(); dismiss() }
        }
    }

    private func liveMetric(_ icon: String, _ value: String, _ unit: String, _ tint: Color) -> some View {
        VStack(spacing: 2) {
            Image(systemName: icon).foregroundStyle(tint)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value).kinovoFont(KinovoFont.metricSmall())
                Text(unit).kinovoFont(KinovoFont.caption()).foregroundStyle(KinovoColor.textSecondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(value) \(unit)")
    }

    @ViewBuilder private func controls(_ model: WorkoutSessionViewModel) -> some View {
        if model.phase == .notStarted {
            PrimaryButton(title: "Begin", systemImage: "play.fill") { model.start() }.screenPadding()
        } else {
            HStack(spacing: Spacing.md) {
                circleButton("forward.fill", "Skip") { model.skip() }
                circleButton(model.phase == .paused ? "play.fill" : "pause.fill",
                             model.phase == .paused ? "Resume" : "Pause", primary: true) { model.togglePause() }
                circleButton("checkmark", "Finish") { Task { await model.finish() } }
            }
            .screenPadding()
        }
    }

    private func circleButton(_ icon: String, _ label: String, primary: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title2)
                .frame(width: primary ? 76 : 60, height: primary ? 76 : 60)
                .foregroundStyle(primary ? .white : KinovoColor.textPrimary)
                .background(primary ? KinovoColor.brand : KinovoColor.surfaceElevated, in: Circle())
        }
        .accessibilityLabel(label)
    }
}
