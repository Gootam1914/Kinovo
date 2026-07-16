import SwiftUI

extension View {
    /// Constrains content width on large screens for comfortable reading measure.
    func readableWidth() -> some View {
        frame(maxWidth: Layout.contentMaxWidth).frame(maxWidth: .infinity)
    }

    /// Standard screen horizontal insets.
    func screenPadding() -> some View { padding(.horizontal, Spacing.md) }

    /// Conditionally applies a transform. Handy for availability-gated modifiers.
    @ViewBuilder func applyIf<T: View>(_ condition: Bool, _ transform: (Self) -> T) -> some View {
        if condition { transform(self) } else { self }
    }
}
