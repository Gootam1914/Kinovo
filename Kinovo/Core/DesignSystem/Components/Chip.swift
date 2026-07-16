import SwiftUI

/// Selectable pill used for equipment, goals, filters, and tags. Fully accessible as a
/// toggle with a clear selected state that does not rely on color alone (adds a checkmark).
struct Chip: View {
    let title: String
    var systemImage: String? = nil
    var isSelected: Bool = false
    var action: (() -> Void)? = nil

    var body: some View {
        let content = HStack(spacing: Spacing.xxs) {
            if isSelected { Image(systemName: "checkmark") }
            else if let systemImage { Image(systemName: systemImage) }
            Text(title)
        }
        .kinovoFont(KinovoFont.subheadline().weight(.medium))
        .padding(.horizontal, Spacing.sm)
        .padding(.vertical, Spacing.xs)
        .frame(minHeight: Layout.minTapTarget)
        .foregroundStyle(isSelected ? .white : KinovoColor.textPrimary)
        .background(isSelected ? KinovoColor.brand : KinovoColor.surfaceElevated,
                    in: Capsule(style: .continuous))

        Group {
            if let action {
                Button { Haptics.select(); action() } label: { content }
            } else {
                content
            }
        }
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
