import SwiftUI

/// Building blocks for the Today's Plan screen.

struct PlanSummaryHeader: View {
    let plan: DailyPlan
    let onWhy: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack {
                Text(plan.band.headline).kinovoFont(KinovoFont.subheadline())
                    .foregroundStyle(plan.band.tint)
                Spacer()
                Button(action: onWhy) {
                    Label("Why this?", systemImage: "info.circle").kinovoFont(KinovoFont.caption())
                }.foregroundStyle(KinovoColor.brand)
            }
            Text(plan.headline).kinovoFont(KinovoFont.largeTitle())
            if !plan.barriersRemoved.isEmpty {
                Text("Adapted around: " + plan.barriersRemoved.prefix(3).map { $0.explanation.lowercased() }.joined(separator: ", "))
                    .kinovoFont(KinovoFont.subheadline())
                    .foregroundStyle(KinovoColor.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct RestDayCard: View {
    let plan: DailyPlan
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Image(systemName: "moon.zzz.fill").font(.system(size: 40)).foregroundStyle(KinovoColor.recover)
            Text("Today is for recovery").kinovoFont(KinovoFont.title())
            Text(plan.rationale).kinovoFont(KinovoFont.body()).foregroundStyle(KinovoColor.textSecondary)
            Text("Rest is training too. We'll check in with you tomorrow.")
                .kinovoFont(KinovoFont.subheadline()).foregroundStyle(KinovoColor.textTertiary)
        }
        .kinovoCard(padding: Spacing.lg)
    }
}

struct AdaptationBar: View {
    let isBusy: Bool
    let onTap: (TodayPlanViewModel.Adaptation) -> Void
    private let options: [(String, String, TodayPlanViewModel.Adaptation)] = [
        ("Less time", "timer", .crunchedTime),
        ("No equipment", "figure.strengthtraining.functional", .noEquipment),
        ("Sore legs", "figure.walk", .soreLegs),
        ("Sore arms", "figure.arms.open", .soreUpper),
        ("Easier", "minus.circle", .easier),
        ("Harder", "plus.circle", .harder)
    ]
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(spacing: Spacing.xxs) {
                Text("Adapt in one tap").kinovoFont(KinovoFont.headline())
                if isBusy { ProgressView().controlSize(.small) }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.xs) {
                    ForEach(options, id: \.0) { option in
                        Chip(title: option.0, systemImage: option.1) { onTap(option.2) }
                    }
                }
            }
            .scrollClipDisabled()
        }
    }
}

struct WorkoutMetaRow: View {
    let workout: Workout
    let weightKg: Double
    var body: some View {
        HStack(spacing: Spacing.md) {
            metaItem("clock", Format.duration(minutes: workout.estimatedMinutes))
            metaItem("flame", "\(workout.estimatedCalories(weightKg: weightKg)) kcal")
            metaItem("dumbbell", workout.equipmentNeeded.isEmpty ? "No equipment" : "\(workout.equipmentNeeded.count) items")
            metaItem("gauge.medium", workout.difficulty.label)
        }
        .frame(maxWidth: .infinity)
        .kinovoCard()
    }
    private func metaItem(_ icon: String, _ text: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).foregroundStyle(KinovoColor.brand)
            Text(text).kinovoFont(KinovoFont.caption()).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

struct ExerciseTimelineCard: View {
    let index: Int
    let prescription: ExercisePrescription
    let onDetail: () -> Void
    let onAlternatives: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            Text("\(index)")
                .kinovoFont(KinovoFont.headline())
                .frame(width: 32, height: 32)
                .background(KinovoColor.brandSoft, in: Circle())
                .foregroundStyle(KinovoColor.brand)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(prescription.exercise.name).kinovoFont(KinovoFont.headline())
                Text(prescription.prescriptionText + " · rest \(prescription.restSeconds)s")
                    .kinovoFont(KinovoFont.subheadline()).foregroundStyle(KinovoColor.textSecondary)
                HStack(spacing: Spacing.sm) {
                    Button("Details", action: onDetail).kinovoFont(KinovoFont.caption())
                    if !prescription.exercise.substitutions.isEmpty {
                        Button("Swap", action: onAlternatives).kinovoFont(KinovoFont.caption())
                    }
                }
                .foregroundStyle(KinovoColor.brand)
                .padding(.top, 2)
            }
            Spacer(minLength: 0)
        }
        .kinovoCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Exercise \(index): \(prescription.exercise.name), \(prescription.prescriptionText)")
    }
}
