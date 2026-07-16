import SwiftUI

@Observable
@MainActor
final class ProgressViewModel {
    struct Loaded: Equatable {
        var summary: ProgressSummary
        var history: [ProgressEntry]
        var achievements: [Achievement]
    }
    private(set) var state: ViewState<Loaded> = .idle

    private let container: AppContainer
    private let uid: String
    init(container: AppContainer, uid: String) { self.container = container; self.uid = uid }

    func load() async {
        state = .loading
        let summary = (try? await container.progress.summary(uid: uid)) ?? ProgressSummary()
        let history = (try? await container.progress.history(uid: uid, limit: 60)) ?? []
        let loaded = Loaded(summary: summary, history: history, achievements: SampleData.achievements)
        state = history.isEmpty && summary.totalWorkouts == 0
            ? .loaded(loaded)   // still show the empty-but-encouraging state below
            : .loaded(loaded)
    }

    /// Aggregates minutes exercised per day for the last 7 days for the weekly chart.
    func weeklyMinutes(from history: [ProgressEntry], calendar: Calendar = .current) -> [(day: Date, minutes: Int)] {
        let today = calendar.startOfDay(for: Date())
        return (0..<7).reversed().map { offset in
            let day = calendar.date(byAdding: .day, value: -offset, to: today) ?? today
            let minutes = history
                .filter { calendar.isDate($0.date, inSameDayAs: day) }
                .reduce(0) { $0 + $1.durationSec } / 60
            return (day, minutes)
        }
    }
}
