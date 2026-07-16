import Foundation
#if canImport(FirebaseAuth)
import FirebaseAuth

/// Firebase-backed authentication. Bridges Firebase's `AuthStateDidChange` callback into an
/// `AsyncStream`, supports Sign in with Apple, email/password, anonymous guest, and guest→Apple
/// account linking so people never lose progress when they upgrade.
@MainActor
final class FirebaseAuthService: AuthServing {
    private(set) var state: AuthState = .unknown
    private var handle: AuthStateDidChangeListenerHandle?
    private var continuations: [UUID: AsyncStream<AuthState>.Continuation] = [:]

    init() {
        handle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self else { return }
            self.state = user.map { .signedIn(Self.map($0)) } ?? .signedOut
            for c in self.continuations.values { c.yield(self.state) }
        }
    }

    deinit { if let handle { Auth.auth().removeStateDidChangeListener(handle) } }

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

    func signInWithApple(idToken: String, nonce: String, fullName: String?) async throws -> AuthUser {
        let credential = OAuthProvider.appleCredential(withIDToken: idToken, rawNonce: nonce, fullName: nil)
        let result = try await Auth.auth().signIn(with: credential)
        if let fullName, result.user.displayName == nil {
            let request = result.user.createProfileChangeRequest()
            request.displayName = fullName
            try? await request.commitChanges()
        }
        return Self.map(result.user)
    }

    func signIn(email: String, password: String) async throws -> AuthUser {
        Self.map(try await Auth.auth().signIn(withEmail: email, password: password).user)
    }

    func register(email: String, password: String, displayName: String) async throws -> AuthUser {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        let request = result.user.createProfileChangeRequest()
        request.displayName = displayName
        try? await request.commitChanges()
        return Self.map(result.user)
    }

    func continueAsGuest() async throws -> AuthUser {
        Self.map(try await Auth.auth().signInAnonymously().user)
    }

    func linkApple(idToken: String, nonce: String) async throws -> AuthUser {
        guard let user = Auth.auth().currentUser else { throw KinovoError.notAuthenticated }
        let credential = OAuthProvider.appleCredential(withIDToken: idToken, rawNonce: nonce, fullName: nil)
        return Self.map(try await user.link(with: credential).user)
    }

    func signOut() throws { try Auth.auth().signOut() }

    private static func map(_ user: User) -> AuthUser {
        AuthUser(uid: user.uid, displayName: user.displayName, email: user.email, isAnonymous: user.isAnonymous)
    }
}
#endif
