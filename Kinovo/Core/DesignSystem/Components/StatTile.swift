import SwiftUI

/// Compact metric tile for Home (steps, calories, heart rate, sleep). Reads as a single
/// VoiceOver element: "Steps, 6,240, up from yesterday".
struct StatTile: View {
    let title: String
    let value: String
    var unit: String? = nil
    var systemImage: String
    var tint: Color = KinovoColor.brand
    var caption: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Image(systemName: systemImage)
                .foregroundStyle(tint)
                .imageScale(.large)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value).kinovoFont(KinovoFont.metricSmall())
                if let unit { Text(unit).kinovoFont(KinovoFont.caption()).foregroundStyle(KinovoColor.textSecondary) }
            }
            Text(title).kinovoFont(KinovoFont.caption()).foregroundStyle(KinovoColor.textSecondary)
            if let caption {
                Text(caption).kinovoFont(KinovoFont.caption()).foregroundStyle(KinovoColor.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .kinovoCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title), \(value) \(unit ?? "")\(caption.map { ", \($0)" } ?? "")")
    }
}
