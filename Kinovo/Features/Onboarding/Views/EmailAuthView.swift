import SwiftUI

/// Compact email sign-in / register sheet.
struct EmailAuthView: View {
    @Environment(\.container) private var container
    @Environment(\.dismiss) private var dismiss
    @State private var isRegister = false
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var error: String?
    @State private var working = false

    var body: some View {
        NavigationStack {
            Form {
                if isRegister {
                    TextField("Your name", text: $name).textContentType(.name)
                }
                TextField("Email", text: $email)
                    .textContentType(.emailAddress).keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                SecureField("Password", text: $password)
                    .textContentType(isRegister ? .newPassword : .password)
                if let error { Text(error).foregroundStyle(KinovoColor.error).kinovoFont(KinovoFont.caption()) }
                Section {
                    PrimaryButton(title: isRegister ? "Create account" : "Sign in", isLoading: working,
                                  isEnabled: isValid) { Task { await submit() } }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                Button(isRegister ? "I already have an account" : "Create a new account") {
                    withAnimation { isRegister.toggle() }
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .navigationTitle(isRegister ? "Create account" : "Sign in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
        }
    }

    private var isValid: Bool {
        email.contains("@") && password.count >= 6 && (!isRegister || !name.isEmpty)
    }

    private func submit() async {
        working = true; defer { working = false }
        do {
            if isRegister {
                _ = try await container.auth.register(email: email, password: password, displayName: name)
            } else {
                _ = try await container.auth.signIn(email: email, password: password)
            }
            dismiss()
        } catch { self.error = error.localizedDescription }
    }
}
