import Foundation

/// Abstracts "now" so time-dependent logic (readiness, plan rollover, greetings) is
/// deterministic in tests. Inject a fixed provider to freeze the clock.
protocol DateProviding: Sendable {
    var now: Date { get }
    var calendar: Calendar { get }
}

struct SystemDateProvider: DateProviding {
    var now: Date { Date() }
    var calendar: Calendar { .autoupdatingCurrent }
}

struct FixedDateProvider: DateProviding {
    let now: Date
    var calendar: Calendar = .init(identifier: .gregorian)
}

extension DateProviding {
    /// Firestore day-document key, e.g. "2026-07-14".
    func dayKey(for date: Date? = nil) -> String {
        let f = DateFormatter()
        f.calendar = calendar
        f.locale = .init(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = calendar.timeZone
        return f.string(from: date ?? now)
    }
}
