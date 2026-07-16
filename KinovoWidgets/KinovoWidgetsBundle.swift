import WidgetKit
import SwiftUI

/// Widget bundle entry point. Groups the Live Activity (in-workout) with the home-screen
/// readiness widget.
@main
struct KinovoWidgetsBundle: WidgetBundle {
    var body: some Widget {
        ReadinessWidget()
        if #available(iOS 16.1, *) {
            WorkoutLiveActivity()
        }
    }
}
