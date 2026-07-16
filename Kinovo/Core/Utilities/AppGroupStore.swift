import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

/// Writes a small readiness snapshot to the shared app group so the home-screen widget and the
/// app agree, and triggers a widget refresh. Mirrors `SharedStore` in the widget target.
enum AppGroupStore {
    private static let suite = UserDefaults(suiteName: "group.org.kinovo.shared")

    static func publishReadiness(score: Int, headline: String) {
        suite?.set(score, forKey: "readiness.score")
        suite?.set(headline, forKey: "readiness.headline")
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadTimelines(ofKind: "ReadinessWidget")
        #endif
    }
}
