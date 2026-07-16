import SwiftUI
import AVKit

/// Full exercise detail: instructions, an accessible video player with captions when available,
/// accessibility flags, and equipment. Falls back to a clean illustration when no video exists.
struct ExerciseDetailView: View {
    let exerciseId: String
    private var exercise: Exercise? { ExerciseCatalog.exercise(id: exerciseId) }

    var body: some View {
        ScrollView {
            if let exercise {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    videoOrPlaceholder(for: exercise)
                    Text(exercise.name).kinovoFont(KinovoFont.largeTitle())
                    HStack(spacing: Spacing.xs) {
                        Chip(title: exercise.category.rawValue.capitalized)
                        Chip(title: exercise.difficulty.label)
                        if exercise.seatedFriendly { Chip(title: "Seated OK", systemImage: "figure.seated.side") }
                        if exercise.wheelchairFriendly { Chip(title: "Wheelchair OK", systemImage: "figure.roll") }
                    }
                    if !exercise.instructions.isEmpty {
                        SectionHeader(title: "How to")
                        ForEach(Array(exercise.instructions.enumerated()), id: \.offset) { i, step in
                            HStack(alignment: .top, spacing: Spacing.xs) {
                                Text("\(i + 1)").kinovoFont(KinovoFont.headline()).foregroundStyle(KinovoColor.brand)
                                Text(step).kinovoFont(KinovoFont.body())
                            }
                        }
                    }
                }
                .screenPadding()
                .padding(.vertical, Spacing.md)
            } else {
                ContentUnavailableView("Exercise not found", systemImage: "questionmark")
            }
        }
        .readableWidth()
        .background(KinovoColor.background)
        .navigationTitle("Exercise").navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder private func videoOrPlaceholder(for exercise: Exercise) -> some View {
        if let url = exercise.videoURL {
            VideoPlayer(player: AVPlayer(url: url))
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
                .accessibilityLabel("Instructional video for \(exercise.name)")
        } else {
            RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                .fill(KinovoColor.brandSoft)
                .frame(height: 180)
                .overlay(Image(systemName: "figure.strengthtraining.traditional")
                    .font(.system(size: 56)).foregroundStyle(KinovoColor.brand))
                .accessibilityHidden(true)
        }
    }
}

struct AlternativesView: View {
    let exerciseId: String
    let model: TodayPlanViewModel?
    @Environment(\.dismiss) private var dismiss
    private var exercise: Exercise? { ExerciseCatalog.exercise(id: exerciseId) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("Swap this movement").kinovoFont(KinovoFont.title())
                Text("Pick any alternative that trains the same pattern.")
                    .kinovoFont(KinovoFont.subheadline()).foregroundStyle(KinovoColor.textSecondary)
                ForEach(model?.alternatives(for: exercise ?? placeholder) ?? []) { alt in
                    Button {
                        model?.swap(fromExerciseId: exerciseId, to: alt.id)
                        dismiss()
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(alt.name).kinovoFont(KinovoFont.headline())
                                Text(alt.difficulty.label).kinovoFont(KinovoFont.caption())
                                    .foregroundStyle(KinovoColor.textSecondary)
                            }
                            Spacer()
                            Image(systemName: "arrow.right.circle.fill").foregroundStyle(KinovoColor.brand)
                        }.kinovoCard()
                    }.buttonStyle(.plain)
                }
            }
            .screenPadding().padding(.vertical, Spacing.md)
        }
        .background(KinovoColor.background)
        .navigationTitle("Alternatives").navigationBarTitleDisplayMode(.inline)
    }
    private var placeholder: Exercise { Exercise(id: "", name: "", category: .strength) }
}

struct RationaleView: View {
    let plan: DailyPlan
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Why today looks like this").kinovoFont(KinovoFont.largeTitle())
                Text(plan.rationale).kinovoFont(KinovoFont.body())
                if !plan.barriersRemoved.isEmpty {
                    SectionHeader(title: "What we worked around")
                    ForEach(plan.barriersRemoved) { barrier in
                        Label(barrier.explanation, systemImage: "checkmark.circle.fill")
                            .kinovoFont(KinovoFont.body())
                            .foregroundStyle(KinovoColor.textPrimary)
                    }
                }
                SectionHeader(title: "Readiness")
                Text("Your readiness today is \(plan.readinessScore)/100 — \(plan.band.headline.lowercased()). This blends your sleep, heart-rate signals, recent activity, and how you told us you feel.")
                    .kinovoFont(KinovoFont.body()).foregroundStyle(KinovoColor.textSecondary)
            }
            .screenPadding().padding(.vertical, Spacing.md)
        }
        .readableWidth()
        .background(KinovoColor.background)
        .navigationTitle("Why this plan").navigationBarTitleDisplayMode(.inline)
    }
}
