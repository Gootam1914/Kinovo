import SwiftUI

/// Typography scale built on SF Pro (the system font), so Dynamic Type, optical sizing,
/// and accessibility text weights are honored automatically. We expose semantic roles
/// rather than raw sizes so screens stay consistent and rescale correctly.
enum KinovoFont {
    static func largeTitle() -> Font { .system(.largeTitle, design: .rounded, weight: .bold) }
    static func title() -> Font { .system(.title2, design: .rounded, weight: .semibold) }
    static func headline() -> Font { .system(.headline, design: .rounded, weight: .semibold) }
    static func body() -> Font { .system(.body, design: .default) }
    static func callout() -> Font { .system(.callout, design: .default) }
    static func subheadline() -> Font { .system(.subheadline, design: .default) }
    static func caption() -> Font { .system(.caption, design: .default) }
    /// For big numeric readouts (readiness score, timer). Monospaced digits prevent jitter.
    static func metric() -> Font { .system(.largeTitle, design: .rounded, weight: .bold).monospacedDigit() }
    static func metricSmall() -> Font { .system(.title3, design: .rounded, weight: .semibold).monospacedDigit() }
}

extension View {
    /// Applies a semantic Kinovo font role.
    func kinovoFont(_ font: Font) -> some View { self.font(font) }
}
