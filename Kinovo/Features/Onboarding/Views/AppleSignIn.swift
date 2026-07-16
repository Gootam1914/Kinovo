import Foundation
import CryptoKit

/// Nonce generation + hashing for Sign in with Apple, per Firebase's recommended flow.
enum AppleSignIn {
    private(set) static var lastRawNonce: String = ""

    static func currentNonce(length: Int = 32) -> String {
        let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var remaining = length
        while remaining > 0 {
            let randoms: [UInt8] = (0..<16).map { _ in UInt8.random(in: 0...255) }
            for random in randoms where remaining > 0 {
                if random < charset.count { result.append(charset[Int(random)]); remaining -= 1 }
            }
        }
        lastRawNonce = result
        return result
    }

    static func sha256(_ input: String) -> String {
        SHA256.hash(data: Data(input.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}
