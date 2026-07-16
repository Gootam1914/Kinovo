import UIKit

/// Thin wrapper over UIFeedbackGenerator. Centralizing haptics lets us respect a future
/// "reduce haptics" preference and keeps call sites expressive.
enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func select() { UISelectionFeedbackGenerator().selectionChanged() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func warning() { UINotificationFeedbackGenerator().notificationOccurred(.warning) }
    static func soft() { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
}
