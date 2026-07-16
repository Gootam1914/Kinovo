import Foundation

/// Authenticated identity, framework-agnostic. The Firebase implementation lives in
/// Data/Remote; a mock powers previews and guest mode.
public struct AuthUser: Equatable, Sendable {
    public let uid: String
    public let displayName: String?
    public let email: String?
    public let isAnonymous: Bool
    public init(uid: String, displayName: String? = nil, email: String? = nil, isAnonymous: Bool = false) {
        self.uid = uid; self.displayName = displayName; self.email = email; self.isAnonymous = isAnonymous
    }
}

public enum AuthState: Equatable, Sendable {
    case unknown
    case signedOut
    case signedIn(AuthUser)
}

@MainActor
public protocol AuthServing: AnyObject, Sendable {
    var state: AuthState { get }
    /// Emits on every auth change; the RootView drives navigation from this stream.
    func stateStream() -> AsyncStream<AuthState>
    func signInWithApple(idToken: String, nonce: String, fullName: String?) async throws -> AuthUser
    func signIn(email: String, password: String) async throws -> AuthUser
    func register(email: String, password: String, displayName: String) async throws -> AuthUser
    func continueAsGuest() async throws -> AuthUser
    /// Upgrades a guest account to a permanent one without losing local data.
    func linkApple(idToken: String, nonce: String) async throws -> AuthUser
    func signOut() throws
}
