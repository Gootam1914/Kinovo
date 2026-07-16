import SwiftUI

/// A 4-pt based spacing scale. Using named steps keeps padding consistent and makes
/// global rhythm adjustments a one-line change.
enum Spacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

/// Corner radii. Cards use `.card`, pills use `.pill`.
enum Radius {
    static let sm: CGFloat = 10
    static let card: CGFloat = 20
    static let large: CGFloat = 28
    static let pill: CGFloat = 999
}

/// Minimum interactive target per Apple HIG (44×44 pt).
enum Layout {
    static let minTapTarget: CGFloat = 44
    static let ringSize: CGFloat = 120
    static let contentMaxWidth: CGFloat = 560
}
