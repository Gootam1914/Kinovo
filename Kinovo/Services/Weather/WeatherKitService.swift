import Foundation
#if canImport(WeatherKit) && canImport(CoreLocation)
import WeatherKit
import CoreLocation

/// Maps Apple WeatherKit conditions to Kinovo's coarse `WeatherCondition`, which is all the
/// adaptation engine needs (is outdoor training pleasant today?).
final class WeatherKitService: WeatherServing {
    private let service = WeatherService.shared

    func condition(at coordinate: Coordinate) async -> WeatherCondition {
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        do {
            let weather = try await service.weather(for: location, including: .current)
            let tempC = weather.temperature.converted(to: .celsius).value
            if tempC >= 32 { return .hot }
            if tempC <= 0 { return .cold }
            switch weather.condition {
            case .clear, .mostlyClear, .hot: return .clear
            case .cloudy, .mostlyCloudy, .partlyCloudy, .foggy, .haze: return .clouds
            case .rain, .drizzle, .heavyRain, .isolatedThunderstorms, .sunShowers: return .rain
            case .snow, .flurries, .heavySnow, .sleet, .wintryMix, .blizzard: return .snow
            case .thunderstorms, .strongStorms, .tropicalStorm, .hurricane: return .storm
            default: return .unknown
            }
        } catch {
            return .unknown
        }
    }
}
#endif

final class MockWeatherService: WeatherServing {
    private let fixed: WeatherCondition
    init(_ fixed: WeatherCondition = .clear) { self.fixed = fixed }
    func condition(at coordinate: Coordinate) async -> WeatherCondition { fixed }
}
