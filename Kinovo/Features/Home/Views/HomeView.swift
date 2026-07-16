import SwiftUI

/// The Home dashboard. A warm greeting, today's readiness and recommendation, live health
/// stats, a mood check-in that re-adapts the plan, and gentle coaching nudges.
struct HomeView: View {
    @Environment(\.container) private var container
    @Environment(SessionStore.self) private var session
    @Environment(AppRouter.self) private var router
    @State private var model: HomeViewModel?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                if let model, case .loaded(let data) = model.state {
                    header(name: session.profile?.displayName ?? "there", greeting: model.greeting)
                    ReadinessCard(plan: data.plan) { router.selectedTab = .today }
                    MoodCheckInCard(selected: model.selectedMood) { mood in
                        Task { await model.checkIn(mood: mood) }
                    }
                    StatsGrid(health: data.health, plan: data.plan)
                    if !data.recommendations.isEmpty {
                        InsightsSection(recommendations: data.recommendations)
                    }
                } else {
                    ProgressView().controlSize(.large).frame(maxWidth: .infinity, minHeight: 300)
                }
            }
            .screenPadding()
            .padding(.vertical, Spacing.md)
        }
        .readableWidth()
        .background(KinovoColor.background)
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if model == nil {
                model = HomeViewModel(container: container, uid: uid, preferences: session.preferences)
            }
            await model?.load()
        }
        .refreshable { await model?.refresh() }
    }

    private var uid: String { session.profile?.id ?? "guest" }

    private func header(name: String, greeting: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(greeting).kinovoFont(KinovoFont.subheadline()).foregroundStyle(KinovoColor.textSecondary)
            Text(name).kinovoFont(KinovoFont.largeTitle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack { HomeView() }
        .environment(\.container, AppContainer.preview())
        .environment(SessionStore(container: .preview()))
        .environment(AppRouter())
}
