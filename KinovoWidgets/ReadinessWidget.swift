import WidgetKit
import SwiftUI
import KinovoShared

/// Home-screen widget showing today's readiness at a glance. Reads a small snapshot shared via
/// the app group; falls back to sample data in previews.
struct ReadinessEntry: TimelineEntry {
    let date: Date
    let score: Int
    let headline: String
}

struct ReadinessProvider: TimelineProvider {
    func placeholder(in context: Context) -> ReadinessEntry {
        ReadinessEntry(date: .now, score: 78, headline: "You're ready")
    }
    func getSnapshot(in context: Context, completion: @escaping (ReadinessEntry) -> Void) {
        completion(SharedStore.readinessEntry())
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<ReadinessEntry>) -> Void) {
        let entry = SharedStore.readinessEntry()
        let next = Calendar.current.date(byAdding: .hour, value: 3, to: .now) ?? .now
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

struct ReadinessWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "ReadinessWidget", provider: ReadinessProvider()) { entry in
            ReadinessWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Readiness")
        .description("Today's readiness and recommendation.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct ReadinessWidgetView: View {
    let entry: ReadinessEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "figure.mind.and.body").foregroundStyle(.green)
                Spacer()
                Text("\(entry.score)").font(.system(.largeTitle, design: .rounded, weight: .bold).monospacedDigit())
            }
            Spacer()
            Text(entry.headline).font(.headline)
            Text("Tap to see today's plan").font(.caption).foregroundStyle(.secondary)
        }
        .widgetURL(URL(string: "kinovo://plan/today"))
    }
}

/// Bridges a tiny readiness snapshot from the app to widgets via the shared app group.
enum SharedStore {
    private static let suite = UserDefaults(suiteName: "group.org.kinovo.shared")
    static func writeReadiness(score: Int, headline: String) {
        suite?.set(score, forKey: "readiness.score")
        suite?.set(headline, forKey: "readiness.headline")
    }
    static func readinessEntry() -> ReadinessEntry {
        let score = suite?.integer(forKey: "readiness.score") ?? 0
        let headline = suite?.string(forKey: "readiness.headline") ?? "Check in on Kinovo"
        return ReadinessEntry(date: .now, score: score == 0 ? 72 : score, headline: headline)
    }
}
