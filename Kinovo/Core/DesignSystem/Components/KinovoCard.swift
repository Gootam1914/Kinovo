import SwiftUI

/// The foundational surface used across Kinovo: a rounded, softly shadowed container.
/// Shadows are subtle and disabled under Reduce Transparency to keep contrast crisp.
struct KinovoCard<Content: View>: View {
    var padding: CGFloat = Spacing.md
    @ViewBuilder var content: Content
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(KinovoColor.surface, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
            .shadow(color: reduceTransparency ? .clear : .black.opacity(0.05),
                    radius: 12, x: 0, y: 4)
    }
}

extension View {
    /// Wraps any view in the standard Kinovo card surface.
    func kinovoCard(padding: CGFloat = Spacing.md) -> some View {
        KinovoCard(padding: padding) { self }
    }
}
