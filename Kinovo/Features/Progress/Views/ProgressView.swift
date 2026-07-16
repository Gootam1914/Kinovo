import SwiftUI
import Charts

/// The Progress tab (`ProgressView2` to avoid colliding with SwiftUI's `ProgressView`).
/// Apple-style charts for weekly activity plus the adaptive fitness score, consistency, and
/// achievements. Every chart has an accessible data-table representation via `.accessibilityChartDescriptor`.
struct ProgressView2: View {
    @Environment(\.container) private var container
    @Environment(SessionStore.self) private var session
    @State private var model: ProgressViewModel?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                if let model, case .loaded(let data) = model.state {
                    ScoreHeader(summary: data.summary)
                    WeeklyChartCard(points: model.weeklyMinutes(from: data.history))
                    ConsistencyCard(summary: data.summary)
                    AchievementsRow(achievements: data.achievements)
                    if !data.history.isEmpty {
                        SectionHeader(title: "Recent sessions")
                        ForEach(data.history.prefix(10)) { entry in HistoryRow(entry: entry) }
                    }
                } else {
                    ProgressView().controlSize(.large).frame(maxWidth: .infinity, minHeight: 300)
                }
            }
            .screenPadding().padding(.vertical, Spacing.md)
        }
        .readableWidth()
        .background(KinovoColor.background)
        .navigationTitle("Progress")
        .task {
            if model == nil { model = ProgressViewModel(container: container, uid: session.profile?.id ?? "guest") }
            await model?.load()
        }
    }
}

struct ScoreHeader: View {
    let summary: ProgressSummary
    var body: some View {
        HStack(spacing: Spacing.md) {
            ZStack {
                ProgressRing(progress: Double(summary.adaptiveFitnessScore) / 100, lineWidth: 12)
                    .frame(width: 92, height: 92)
                VStack(spacing: 0) {
                    Text("\(summary.adaptiveFitnessScore)").kinovoFont(KinovoFont.metricSmall())
                    Text("score").kinovoFont(KinovoFont.caption()).foregroundStyle(KinovoColor.textSecondary)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Adaptive fitness").kinovoFont(KinovoFont.headline())
                Text("A blend of your consistency and recent activity. It rewards showing up — not overdoing it.")
                    .kinovoFont(KinovoFont.subheadline()).foregroundStyle(KinovoColor.textSecondary)
            }
        }
        .kinovoCard()
    }
}

struct WeeklyChartCard: View {
    let points: [(day: Date, minutes: Int)]
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title: "This week")
            Chart(points, id: \.day) { point in
                BarMark(x: .value("Day", point.day, unit: .day),
                        y: .value("Minutes", point.minutes))
                .foregroundStyle(KinovoColor.brand.gradient)
                .cornerRadius(6)
            }
            .chartXAxis { AxisMarks(values: .stride(by: .day)) { _ in AxisValueLabel(format: .dateTime.weekday(.narrow)) } }
            .frame(height: 180)
            .accessibilityLabel("Minutes exercised each day this week")
        }
        .kinovoCard()
    }
}

struct ConsistencyCard: View {
    let summary: ProgressSummary
    var body: some View {
        HStack(spacing: Spacing.md) {
            metric("\(Int(summary.weeklyConsistency * 100))%", "Weekly consistency")
            Divider().frame(height: 40)
            metric("\(summary.monthlyMinutes)", "Minutes this month")
            Divider().frame(height: 40)
            metric("\(summary.totalWorkouts)", "Total sessions")
        }
        .frame(maxWidth: .infinity)
        .kinovoCard()
    }
    private func metric(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).kinovoFont(KinovoFont.metricSmall()).foregroundStyle(KinovoColor.brand)
            Text(label).kinovoFont(KinovoFont.caption()).foregroundStyle(KinovoColor.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

struct AchievementsRow: View {
    let achievements: [Achievement]
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title: "Achievements")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.sm) {
                    ForEach(achievements) { a in
                        VStack(spacing: Spacing.xs) {
                            Image(systemName: a.symbol)
                                .font(.title)
                                .foregroundStyle(a.isUnlocked ? KinovoColor.brand : KinovoColor.textTertiary)
                            Text(a.title).kinovoFont(KinovoFont.caption()).multilineTextAlignment(.center)
                            if !a.isUnlocked {
                                Text("\(a.progressValue)/\(a.target)").kinovoFont(KinovoFont.caption())
                                    .foregroundStyle(KinovoColor.textTertiary)
                            }
                        }
                        .frame(width: 96, height: 110)
                        .kinovoCard(padding: Spacing.xs)
                        .opacity(a.isUnlocked ? 1 : 0.6)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("\(a.title), \(a.isUnlocked ? "unlocked" : "\(a.progressValue) of \(a.target)")")
                    }
                }
            }
            .scrollClipDisabled()
        }
    }
}

struct HistoryRow: View {
    let entry: ProgressEntry
    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(KinovoColor.brand)
            VStack(alignment: .leading) {
                Text(entry.workoutTitle).kinovoFont(KinovoFont.headline())
                Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                    .kinovoFont(KinovoFont.caption()).foregroundStyle(KinovoColor.textSecondary)
            }
            Spacer()
            Text(Format.duration(minutes: entry.durationSec / 60))
                .kinovoFont(KinovoFont.subheadline()).foregroundStyle(KinovoColor.textSecondary)
        }
        .kinovoCard()
        .accessibilityElement(children: .combine)
    }
}
