import ActivityKit
import WidgetKit
import SwiftUI
import KinovoShared

/// Live Activity for an in-progress workout. Renders on the Lock Screen and across all three
/// Dynamic Island presentations (compact, minimal, expanded). Uses shared
/// `WorkoutActivityAttributes` so it always matches what the app sends.
@available(iOS 16.1, *)
struct WorkoutLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutActivityAttributes.self) { context in
            LockScreenView(state: context.state)
                .activityBackgroundTint(Color.black.opacity(0.35))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    islandMetric(icon: "heart.fill", value: context.state.heartRate.map { "\($0)" } ?? "—", tint: .red)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    islandMetric(icon: "flame.fill", value: "\(context.state.activeCalories)", tint: .orange)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        Text(context.state.currentExercise).font(.headline).lineLimit(1)
                        if let next = context.state.nextExercise {
                            Text("Next: \(next)").font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                        }
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(value: context.state.fractionComplete)
                        .tint(.green)
                        .overlay(alignment: .trailing) {
                            Text(timerText(context.state.remainingSeconds)).font(.caption2.monospacedDigit())
                                .offset(y: -14)
                        }
                }
            } compactLeading: {
                Image(systemName: "figure.run").foregroundStyle(.green)
            } compactTrailing: {
                Text(timerText(context.state.remainingSeconds)).font(.caption2.monospacedDigit())
            } minimal: {
                Image(systemName: "figure.run").foregroundStyle(.green)
            }
            .widgetURL(URL(string: "kinovo://plan/today"))
        }
    }

    private func islandMetric(icon: String, value: String, tint: Color) -> some View {
        Label(value, systemImage: icon).foregroundStyle(tint).font(.headline.monospacedDigit())
    }
    private func timerText(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

@available(iOS 16.1, *)
struct LockScreenView: View {
    let state: WorkoutActivityAttributes.ContentState
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(state.workoutTitle, systemImage: "figure.run").font(.headline)
                Spacer()
                Text(state.isPaused ? "Paused" : "\(state.completedBlocks + 1)/\(state.totalBlocks)")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            Text(state.currentExercise).font(.title3.bold())
            ProgressView(value: state.fractionComplete).tint(.green)
            HStack(spacing: 16) {
                Label(state.heartRate.map { "\($0) bpm" } ?? "—", systemImage: "heart.fill").foregroundStyle(.red)
                Label("\(state.activeCalories) kcal", systemImage: "flame.fill").foregroundStyle(.orange)
                Spacer()
                Text(String(format: "%02d:%02d", state.remainingSeconds / 60, state.remainingSeconds % 60))
                    .font(.headline.monospacedDigit())
            }
            .font(.caption)
        }
        .padding()
    }
}
