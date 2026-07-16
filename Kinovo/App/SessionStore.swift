import SwiftUI
import OSLog

/// App-wide session state: who's signed in, their profile and preferences, and whether they've
/// finished onboarding. Owns the subscription to the auth stream and drives top-level routing.
@Observable
@MainActor
final class SessionStore {
    enum Phase: Equatable { case launching, signedOut, onboarding(uid: String), ready(uid: String) }

    private(set) var phase: Phase = .launching
    private(set) var profile: UserProfile?
    private(set) var preferences: Preferences = .default

    private let container: AppContainer
    private var authTask: Task<Void, Never>?

    init(container: AppContainer) { self.container = container }

    func start() {
        authTask?.cancel()
        authTask = Task { [weak self] in
            guard let self else { return }
            for await state in container.auth.stateStream() {
                await self.handle(state)
            }
        }
    }

    private func handle(_ state: AuthState) async {
        switch state {
        case .unknown:
            phase = .launching
        case .signedOut:
            profile = nil
            phase = .signedOut
        case .signedIn(let user):
            await load(uid: user.uid, fallbackName: user.displayName ?? "Athlete")
        }
    }

    private func load(uid: String, fallbackName: String) async {
        do {
            preferences = try await container.users.preferences(uid: uid)
            if let existing = try await container.users.profile(uid: uid) {
                profile = existing
                phase = .ready(uid: uid)
            } else {
                profile = UserProfile(id: uid, displayName: fallbackName)
                phase = .onboarding(uid: uid)
            }
        } catch {
            AppLog.app.error("Session load failed: \(error.localizedDescription)")
            phase = .onboarding(uid: uid)
        }
    }

    /// Persists the onboarding result and advances to the main app.
    func completeOnboarding(profile: UserProfile, preferences: Preferences) async {
        do {
            try await container.users.save(profile)
            try await container.users.savePreferences(preferences, uid: profile.id)
            self.profile = profile
            self.preferences = preferences
            phase = .ready(uid: profile.id)
        } catch {
            AppLog.app.error("Onboarding save failed: \(error.localizedDescription)")
        }
    }

    func refreshPreferences() async {
        guard case .ready(let uid) = phase else { return }
        preferences = (try? await container.users.preferences(uid: uid)) ?? preferences
    }

    func signOut() { try? container.auth.signOut() }
}
