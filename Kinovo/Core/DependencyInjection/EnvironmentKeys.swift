import SwiftUI

/// Exposes the DI container through the SwiftUI environment. Views read it to build their
/// ViewModels via `makeViewModel`, keeping construction out of the views themselves.
private struct AppContainerKey: EnvironmentKey {
    // The real container is always injected at the root. This default only materializes in
    // previews/tests, which run on the main actor, so assuming isolation here is safe.
    static let defaultValue: AppContainer = MainActor.assumeIsolated { AppContainer.preview() }
}

extension EnvironmentValues {
    var container: AppContainer {
        get { self[AppContainerKey.self] }
        set { self[AppContainerKey.self] = newValue }
    }
}
