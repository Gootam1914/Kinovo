import SwiftUI

/// Home dashboard building blocks. Each is a small, reusable, fully-accessible card.

/// Maps a readiness band to a calm, color-blind-safe tint.
extension ReadinessBand {
    var tint: Color {
        switch self {
        case .rest: KinovoColor.rest; case .recover: KinovoColor.recover
        case .moderate: KinovoColor.caution; case .ready, .primed: KinovoColor.ready
        }
    }
}

struct ReadinessCard: View {
    let plan: DailyPlan
    let onTap: () -> Void

    var body: some View {
        Button(action: { Haptics.tap(); onTap() }) {
            HStack(spacing: Spacing.md) {
                ZStack {
                    ProgressRing(progress: Double(plan.readinessScore) / 100, lineWidth: 10, tint: plan.band.tint)
                        .frame(width: 84, height: 84)
                    VStack(spacing: 0) {
                        Text("\(plan.readinessScore)").kinovoFont(KinovoFont.metricSmall())
                        Text("ready").kinovoFont(KinovoFont.caption()).foregroundStyle(KinovoColor.textSecondary)
                    }
                }
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(plan.band.headline).kinovoFont(KinovoFont.headline()).foregroundStyle(plan.band.tint)
                    Text(plan.headline).kinovoFont(KinovoFont.title())
                    Text(plan.rationale)
                        .kinovoFont(KinovoFont.subheadline())
                        .foregroundStyle(KinovoColor.textSecondary)
                        .lineLimit(3).multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .kinovoCard(padding: Spacing.md)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Readiness \(plan.readinessScore) out of 100. \(plan.band.headline). \(plan.headline).")
        .accessibilityHint("Opens today's plan")
    }
}

struct MoodCheckInCard: View {
    let selected: Mood?
    let onSelect: (Mood) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("How are you feeling?").kinovoFont(KinovoFont.headline())
            Text("Your plan adapts to your answer.")
                .kinovoFont(KinovoFont.caption()).foregroundStyle(KinovoColor.textSecondary)
            HStack(spacing: Spacing.xs) {
                ForEach(Mood.allCases) { mood in
                    Button { onSelect(mood) } label: {
                        VStack(spacing: 4) {
                            Text(mood.emoji).font(.system(size: 28))
                            Text(mood.label).kinovoFont(KinovoFont.caption())
                                .foregroundStyle(selected == mood ? KinovoColor.brand : KinovoColor.textSecondary)
                        }
                        .frame(maxWidth: .infinity, minHeight: Layout.minTapTarget)
                        .padding(.vertical, Spacing.xs)
                        .background(selected == mood ? KinovoColor.brandSoft : Color.clear,
                                    in: RoundedRectangle(cornerRadius: Radius.sm))
                    }
                    .accessibilityLabel(mood.label)
                    .accessibilityAddTraits(selected == mood ? [.isButton, .isSelected] : .isButton)
                }
            }
        }
        .kinovoCard()
    }
}

struct StatsGrid: View {
    let health: HealthSnapshot
    let plan: DailyPlan
    private let columns = [GridItem(.flexible(), spacing: Spacing.sm), GridItem(.flexible(), spacing: Spacing.sm)]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title: "Today")
            LazyVGrid(columns: columns, spacing: Spacing.sm) {
                StatTile(title: "Steps", value: Format.integer(health.steps), systemImage: "figure.walk", tint: KinovoColor.ready)
                StatTile(title: "Active energy", value: "\(health.activeCalories)", unit: "kcal", systemImage: "flame.fill", tint: KinovoColor.caution)
                StatTile(title: "Resting HR", value: health.restingHeartRate.map { "\(Int($0))" } ?? "—", unit: "bpm", systemImage: "heart.fill", tint: KinovoColor.error)
                StatTile(title: "Sleep", value: health.sleepHours.map { String(format: "%.1f", $0) } ?? "—", unit: "hrs", systemImage: "bed.double.fill", tint: KinovoColor.recover)
            }
        }
    }
}

struct InsightsSection: View {
    let recommendations: [Recommendation]
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title: "For you")
            ForEach(recommendations) { rec in
                HStack(alignment: .top, spacing: Spacing.sm) {
                    Image(systemName: symbol(for: rec.kind))
                        .foregroundStyle(KinovoColor.brand).frame(width: 26)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(rec.title).kinovoFont(KinovoFont.headline())
                        Text(rec.message).kinovoFont(KinovoFont.subheadline())
                            .foregroundStyle(KinovoColor.textSecondary)
                    }
                }
                .kinovoCard()
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func symbol(for kind: RecommendationKind) -> String {
        switch kind {
        case .workout: "figure.run"; case .recovery: "moon.zzz.fill"; case .rest: "bed.double.fill"
        case .swap: "arrow.triangle.2.circlepath"; case .nutrition: "fork.knife"
        case .motivation: "sparkles"; case .hydration: "drop.fill"
        }
    }
}
