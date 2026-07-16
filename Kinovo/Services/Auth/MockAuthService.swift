import Foundation

/// In-memory auth for previews, tests, and local development before Firebase is wired.
@MainActor
final class MockAuthService: AuthServing {
    private(set) var state: AuthState
    private var continuations: [UUID: AsyncStream<AuthState>.Continuation] = [:]

    init(initial: AuthState = .signedOut) { self.state = initial }

    func stateStream() -> AsyncStream<AuthState> {
        AsyncStream { continuation in
            let id = UUID()
            continuations[id] = continuation
            continuation.yield(state)
            continuation.onTermination = { [weak self] _ in
                Task { @MainActor in self?.continuations[id] = nil }
            }
        }
    }

    private func set(_ new: AuthState) {
        state = new
        for c in continuations.values { c.yield(new) }
    }

    func signInWithApple(idToken: String, nonce: String, fullName: String?) async throws -> AuthUser {
        let user = AuthUser(uid: "apple-uid", displayName: fullName ?? "Athlete", email: nil)
        set(.signedIn(user)); return user
    }
    func signIn(email: String, password: String) async throws -> AuthUser {
        let user = AuthUser(uid: "email-uid", displayName: nil, email: email)
        set(.signedIn(user)); return user
    }
    func register(email: String, password: String, displayName: String) async throws -> AuthUser {
        let user = AuthUser(uid: "new-uid", displayName: displayName, email: email)
        set(.signedIn(user)); return user
    }
    func continueAsGuest() async throws -> AuthUser {
        let user = AuthUser(uid: "guest-\(UUID().uuidString.prefix(8))", isAnonymous: true)
        set(.signedIn(user)); return user
    }
    func linkApple(idToken: String, nonce: String) async throws -> AuthUser {
        guard case .signedIn(let u) = state else { throw KinovoError.notAuthenticated }
        let upgraded = AuthUser(uid: u.uid, displayName: u.displayName, email: u.email, isAnonymous: false)
        set(.signedIn(upgraded)); return upgraded
    }
    func signOut() throws { set(.signedOut) }
}
