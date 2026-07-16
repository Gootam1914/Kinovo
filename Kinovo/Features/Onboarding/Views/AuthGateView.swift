import SwiftUI
import AuthenticationServices

/// The welcome / sign-in screen. Leads with the mission, offers Sign in with Apple, email, and
/// a genuinely frictionless "continue as guest" path — because a sign-up wall is itself a barrier.
struct AuthGateView: View {
    @Environment(\.container) private var container
    @State private var isWorking = false
    @State private var errorMessage: String?
    @State private var showEmail = false

    var body: some View {
        VStack(spacing: Spacing.lg) {
            Spacer()
            VStack(spacing: Spacing.sm) {
                Image(systemName: "figure.mind.and.body")
                    .font(.system(size: 64, weight: .light))
                    .foregroundStyle(KinovoColor.brand)
                Text("Kinovo").kinovoFont(KinovoFont.largeTitle())
                Text("Fitness that fits your life.")
                    .kinovoFont(KinovoFont.title())
                    .foregroundStyle(KinovoColor.textSecondary)
                    .multilineTextAlignment(.center)
                Text("We build movement around your real life — your time, energy, body, and equipment. Not the other way around.")
                    .kinovoFont(KinovoFont.body())
                    .foregroundStyle(KinovoColor.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, Spacing.xs)
            }
            .screenPadding()

            Spacer()

            VStack(spacing: Spacing.sm) {
                SignInWithAppleButton(.continue, onRequest: configureApple, onCompletion: handleApple)
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))

                SecondaryButton(title: "Continue with email", systemImage: "envelope") { showEmail = true }
                Button("Continue as guest") { Task { await guest() } }
                    .kinovoFont(KinovoFont.callout())
                    .foregroundStyle(KinovoColor.textSecondary)
                    .frame(minHeight: Layout.minTapTarget)
            }
            .screenPadding()
            .padding(.bottom, Spacing.lg)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(KinovoColor.background)
        .readableWidth()
        .sheet(isPresented: $showEmail) { EmailAuthView() }
        .alert("Couldn't sign in", isPresented: .constant(errorMessage != nil)) {
            Button("OK") { errorMessage = nil }
        } message: { Text(errorMessage ?? "") }
    }

    private func configureApple(_ request: ASAuthorizationAppleIDRequest) {
        request.requestedScopes = [.fullName, .email]
        request.nonce = AppleSignIn.sha256(AppleSignIn.currentNonce())
    }

    private func handleApple(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let auth):
            guard let credential = auth.credential as? ASAuthorizationAppleIDCredential,
                  let tokenData = credential.identityToken,
                  let token = String(data: tokenData, encoding: .utf8) else { return }
            let name = [credential.fullName?.givenName, credential.fullName?.familyName]
                .compactMap { $0 }.joined(separator: " ")
            Task { await signInApple(token: token, name: name.isEmpty ? nil : name) }
        case .failure(let error):
            if (error as? ASAuthorizationError)?.code != .canceled {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func signInApple(token: String, name: String?) async {
        isWorking = true; defer { isWorking = false }
        do { _ = try await container.auth.signInWithApple(idToken: token, nonce: AppleSignIn.lastRawNonce, fullName: name) }
        catch { errorMessage = error.localizedDescription }
    }

    private func guest() async {
        isWorking = true; defer { isWorking = false }
        do { _ = try await container.auth.continueAsGuest() }
        catch { errorMessage = error.localizedDescription }
    }
}
