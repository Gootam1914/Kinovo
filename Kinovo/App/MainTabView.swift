import SwiftUI

/// The five-tab shell. Each tab hosts its own NavigationStack bound to the router so state is
/// preserved across tab switches. The active workout is presented as a full-screen cover.
struct MainTabView: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var router = router
        TabView(selection: $router.selectedTab) {
            NavigationStack(path: $router.homePath) { HomeView() }
                .tabItem { Label(AppTab.home.title, systemImage: AppTab.home.symbol) }
                .tag(AppTab.home)

            NavigationStack(path: $router.planPath) { TodayPlanView() }
                .tabItem { Label(AppTab.today.title, systemImage: AppTab.today.symbol) }
                .tag(AppTab.today)

            NavigationStack(path: $router.progressPath) { ProgressView2() }
                .tabItem { Label(AppTab.progress.title, systemImage: AppTab.progress.symbol) }
                .tag(AppTab.progress)

            NavigationStack(path: $router.communityPath) { CommunityView() }
                .tabItem { Label(AppTab.community.title, systemImage: AppTab.community.symbol) }
                .tag(AppTab.community)

            NavigationStack(path: $router.profilePath) { ProfileView() }
                .tabItem { Label(AppTab.profile.title, systemImage: AppTab.profile.symbol) }
                .tag(AppTab.profile)
        }
        .fullScreenCover(isPresented: $router.activeWorkoutPresented) {
            WorkoutSessionView()
        }
    }
}
