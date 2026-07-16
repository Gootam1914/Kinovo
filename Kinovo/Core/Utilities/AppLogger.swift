import OSLog

/// Centralized, category-scoped logging. Using `Logger` keeps logs private-by-default
/// and viewable in Console/Instruments without shipping print statements.
enum AppLog {
    private static let subsystem = "org.kinovo.app"
    static let app = Logger(subsystem: subsystem, category: "app")
    static let auth = Logger(subsystem: subsystem, category: "auth")
    static let health = Logger(subsystem: subsystem, category: "health")
    static let data = Logger(subsystem: subsystem, category: "data")
    static let adaptation = Logger(subsystem: subsystem, category: "adaptation")
    static let liveActivity = Logger(subsystem: subsystem, category: "liveActivity")
}
