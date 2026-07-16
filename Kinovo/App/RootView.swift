import SwiftUI

/// Top-level router. Cross-fades between the launch state, auth gate, onboarding, and the
/// main tab bar as the session phase changes. Respects Reduce Motion.
struct RootView: View {
    @Environment(SessionStore.self) private var session
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            switch session.phase {
            case .launching:
                LaunchView()
            case .signedOut:
                AuthGateView()
            case .onboarding(let uid):
                OnboardingFlowView(uid: uid)
            case .ready:
                MainTabView()
            }
        }
        .animation(reduceMotion ? nil : .smooth, value: session.phase)
    }
}

/// Minimal, calm launch state shown while auth resolves.
struct LaunchView: View {
    var body: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: "figure.mind.and.body")
                .font(.system(size: 56, weight: .light))
                .foregroundStyle(KinovoColor.brand)
            Text("Kinovo").kinovoFont(KinovoFont.largeTitle())
            Text("Fitness that fits your life.")
                .kinovoFont(KinovoFont.subheadline())
                .foregroundStyle(KinovoColor.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(KinovoColor.background)
    }
}
