import Foundation

public protocol WeatherServing: Sendable {
    func condition(at coordinate: Coordinate) async -> WeatherCondition
}
