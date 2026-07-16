import SwiftUI

/// A single activity-style ring. Used for the readiness score and workout completion.
/// Animation respects Reduce Motion by falling back to an instantaneous update.
struct ProgressRing: View {
    /// 0...1
    var progress: Double
    var lineWidth: CGFloat = 12
    var tint: Color = KinovoColor.brand
    var track: Color = KinovoColor.separator.opacity(0.4)
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Circle().stroke(track, style: .init(lineWidth: lineWidth, lineCap: .round))
            Circle()
                .trim(from: 0, to: max(0.001, min(1, progress)))
                .stroke(tint, style: .init(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(reduceMotion ? nil : .smooth(duration: 0.6), value: progress)
        }
        .accessibilityElement()
        .accessibilityLabel("Progress")
        .accessibilityValue("\(Int(progress * 100)) percent")
    }
}
