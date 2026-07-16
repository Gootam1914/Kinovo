import SwiftUI

/// Today's plan: readiness recap, adaptation shortcuts, the exercise timeline, and a start
/// button. Rest days show a calm recovery state instead of a workout.
struct TodayPlanView: View {
    @Environment(\.container) private var container
    @Environment(SessionStore.self) private var session
    @Environment(AppRouter.self) private var router
    @State private var model: TodayPlanViewModel?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                ViewStateContainer(state: model?.state ?? .loading,
                                   emptyTitle: "No plan yet",
                                   emptyMessage: "Check in on Home to generate today's plan.") { plan in
                    content(for: plan)
                }
            }
            .screenPadding()
            .padding(.vertical, Spacing.md)
        }
        .readableWidth()
        .background(KinovoColor.background)
        .navigationTitle("Today")
        .navigationDestination(for: PlanRoute.self) { route in
            switch route {
            case .exerciseDetail(let id): ExerciseDetailView(exerciseId: id)
            case .alternatives(let id): AlternativesView(exerciseId: id, model: model)
            case .rationale: if case .loaded(let plan) = model?.state { RationaleView(plan: plan) }
            }
        }
        .task {
            if model == nil {
                model = TodayPlanViewModel(container: container, uid: session.profile?.id ?? "guest",
                                           preferences: session.preferences,
                                           fitnessLevel: session.profile?.fitnessLevel ?? .beginner)
            }
            await model?.load()
        }
    }

    @ViewBuilder private func content(for plan: DailyPlan) -> some View {
        PlanSummaryHeader(plan: plan) { router.planPath.append(.rationale) }

        if plan.status == .rest || plan.workout == nil {
            RestDayCard(plan: plan)
        } else if let workout = plan.workout {
            AdaptationBar(isBusy: model?.isAdapting ?? false) { adaptation in
                Task { await model?.apply(adaptation) }
            }
            WorkoutMetaRow(workout: workout, weightKg: session.profile?.weightKg ?? 70)
            SectionHeader(title: "Your session")
            ForEach(Array(workout.blocks.enumerated()), id: \.element.id) { index, block in
                ExerciseTimelineCard(index: index + 1, prescription: block,
                                     onDetail: { router.planPath.append(.exerciseDetail(exerciseId: block.exercise.id)) },
                                     onAlternatives: { router.planPath.append(.alternatives(exerciseId: block.exercise.id)) })
            }
            PrimaryButton(title: "Start workout", systemImage: "play.fill") { router.startWorkout() }
                .padding(.top, Spacing.xs)
        }
    }
}
