import SwiftUI

/// Primary call-to-action. Full-width, large tap target, honors Dynamic Type, and
/// provides a light haptic on tap. Includes a loading state to prevent double submits.
struct PrimaryButton: View {
    let title: String
    var systemImage: String? = nil
    var isLoading: Bool = false
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: Spacing.xs) {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    if let systemImage { Image(systemName: systemImage) }
                    Text(title)
                }
            }
            .kinovoFont(KinovoFont.headline())
            .frame(maxWidth: .infinity, minHeight: Layout.minTapTarget)
            .padding(.vertical, Spacing.xs)
            .foregroundStyle(.white)
            .background(KinovoColor.brand, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
            .opacity(isEnabled && !isLoading ? 1 : 0.5)
        }
        .disabled(!isEnabled || isLoading)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
    }
}

/// Secondary, quieter action used for one-tap adaptations and alternatives.
struct SecondaryButton: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.select()
            action()
        } label: {
            HStack(spacing: Spacing.xs) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title)
            }
            .kinovoFont(KinovoFont.callout().weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: Layout.minTapTarget)
            .foregroundStyle(KinovoColor.brand)
            .background(KinovoColor.brandSoft, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        }
        .accessibilityAddTraits(.isButton)
    }
}
