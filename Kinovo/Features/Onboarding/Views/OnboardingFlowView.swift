import SwiftUI

/// The onboarding container: a progress bar, the current step, and Back/Continue controls.
/// Steps slide horizontally (respecting Reduce Motion) and every control is a large tap target.
struct OnboardingFlowView: View {
    @Environment(SessionStore.self) private var session
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var model: OnboardingViewModel
    @State private var isSaving = false

    init(uid: String) {
        _model = State(initialValue: OnboardingViewModel(uid: uid, suggestedName: "Athlete"))
    }

    var body: some View {
        VStack(spacing: 0) {
            if model.step != .welcome {
                ProgressView(value: model.progress)
                    .tint(KinovoColor.brand)
                    .padding(.horizontal, Spacing.md)
                    .padding(.top, Spacing.sm)
                    .accessibilityLabel("Onboarding progress")
            }

            ScrollView {
                currentStep
                    .screenPadding()
                    .padding(.vertical, Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(reduceMotion ? .opacity : .asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)))
                    .id(model.step)
            }
            .readableWidth()

            controls
        }
        .background(KinovoColor.background)
        .animation(reduceMotion ? nil : .smooth, value: model.step)
    }

    @ViewBuilder private var currentStep: some View {
        switch model.step {
        case .welcome: OnboardingWelcomeStep()
        case .basics: OnboardingBasicsStep(model: model)
        case .goals: OnboardingGoalsStep(model: model)
        case .equipment: OnboardingEquipmentStep(model: model)
        case .location: OnboardingLocationStep(model: model)
        case .accessibility: OnboardingAccessibilityStep(model: model)
        case .schedule: OnboardingScheduleStep(model: model)
        case .coaching: OnboardingCoachingStep(model: model)
        case .summary: OnboardingSummaryStep(model: model)
        }
    }

    private var controls: some View {
        HStack(spacing: Spacing.sm) {
            if model.step != .welcome {
                SecondaryButton(title: "Back") { model.back() }
                    .frame(maxWidth: 120)
            }
            PrimaryButton(title: model.step == .summary ? "Start" : "Continue",
                          isLoading: isSaving, isEnabled: model.canAdvance) {
                if model.step == .summary { Task { await finish() } } else { model.next() }
            }
        }
        .screenPadding()
        .padding(.vertical, Spacing.sm)
        .background(.bar)
    }

    private func finish() async {
        isSaving = true; defer { isSaving = false }
        await session.completeOnboarding(profile: model.buildProfile(),
                                         preferences: model.buildPreferences())
    }
}
