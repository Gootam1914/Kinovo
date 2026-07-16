import SwiftUI

/// Consistent section title with optional trailing action. Marked as a header for VoiceOver.
struct SectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .kinovoFont(KinovoFont.headline())
                .foregroundStyle(KinovoColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .kinovoFont(KinovoFont.callout())
                    .foregroundStyle(KinovoColor.brand)
            }
        }
    }
}
