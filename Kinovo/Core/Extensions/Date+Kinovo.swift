import Foundation

extension Date {
    /// Greeting-appropriate part of day.
    func partOfDay(calendar: Calendar = .current) -> String {
        switch calendar.component(.hour, from: self) {
        case 5..<12: "Good morning"
        case 12..<17: "Good afternoon"
        case 17..<22: "Good evening"
        default: "Hello"
        }
    }
}
