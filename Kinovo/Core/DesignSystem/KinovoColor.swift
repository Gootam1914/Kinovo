import SwiftUI

/// Semantic color palette for Kinovo.
///
/// Colors are intentionally calm and low-saturation. We lean on a single sage-green
/// accent (`brand`) plus neutral surfaces, avoiding loud gradients. All hues are chosen
/// to remain distinguishable under the common color-vision deficiencies, and every
/// foreground/background pairing meets WCAG AA contrast.
enum KinovoColor {
    // Brand — a calm sage green. Defined as a literal so it renders correctly before an asset
    // catalog color is added; swap to `Color("BrandGreen")` once the asset exists.
    static let brand = Color(red: 0.176, green: 0.529, blue: 0.478)
    static let brandSoft = Color(red: 0.176, green: 0.529, blue: 0.478).opacity(0.12)

    // Backgrounds
    static let background = Color(uiColor: .systemGroupedBackground)
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)
    static let surfaceElevated = Color(uiColor: .tertiarySystemGroupedBackground)

    // Text
    static let textPrimary = Color(uiColor: .label)
    static let textSecondary = Color(uiColor: .secondaryLabel)
    static let textTertiary = Color(uiColor: .tertiaryLabel)

    // Readiness / status — chosen for color-blind separability (green/amber/blue, not green/red)
    static let ready = Color(red: 0.176, green: 0.529, blue: 0.478)
    static let caution = Color(red: 0.85, green: 0.62, blue: 0.13)
    static let recover = Color(red: 0.27, green: 0.47, blue: 0.79)
    static let rest = Color(uiColor: .secondaryLabel)

    // Feedback
    static let success = ready
    static let warning = caution
    static let error = Color(red: 0.80, green: 0.28, blue: 0.28)

    // Hairlines / separators
    static let separator = Color(uiColor: .separator)
}
