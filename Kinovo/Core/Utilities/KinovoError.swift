import Foundation

/// A single typed error surface for the app. Services and repositories translate their
/// low-level failures into these cases so the UI can present friendly, actionable copy.
enum KinovoError: LocalizedError, Equatable {
    case notAuthenticated
    case network
    case permissionDenied(String)
    case notFound
    case healthUnavailable
    case decoding
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .notAuthenticated: "You're signed out. Sign back in to continue."
        case .network: "We couldn't reach the network. Check your connection and try again."
        case .permissionDenied(let what): "Kinovo needs permission for \(what) to do this."
        case .notFound: "We couldn't find what you were looking for."
        case .healthUnavailable: "Health data isn't available on this device."
        case .decoding: "We received something unexpected. Please try again."
        case .unknown(let message): message
        }
    }
}
