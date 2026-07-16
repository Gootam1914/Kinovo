import SwiftUI
import SwiftData
#if canImport(FirebaseCore)
import FirebaseCore
#endif

/// Application entry point. Builds the composition root, seeds the environment, and hands off
/// to `RootView`, which decides what the person should see based on session phase.
@main
struct KinovoApp: App {
    @State private var container: AppContainer
    @State private var session: SessionStore
    @State private var router = AppRouter()

    init() {
        AppBootstrap.configure()
        let container = AppContainer.live()
        _container = State(initialValue: container)
        _session = State(initialValue: SessionStore(container: container))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.container, container)
                .environment(session)
                .environment(router)
                .modelContainer(container.modelContainer)
                .tint(KinovoColor.brand)
                .task { session.start() }
                .onOpenURL { router.handle(deepLink: $0) }
        }
    }
}

/// Framework configuration that must run before the first view (Firebase, appearance).
enum AppBootstrap {
    static func configure() {
        #if canImport(FirebaseCore)
        FirebaseApp.configure()
        #endif
    }
}
