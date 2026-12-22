import SwiftUI

struct LoginView: View {
    let onContinue: () -> Void
    @State private var username = ""
    @State private var password = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            Image("background-login").resizable().ignoresSafeArea()
            VStack(spacing: 70) {
                Image("pokemon-logo")
                    .resizable().scaledToFit().frame(width: 400).padding(.top, 40)
                    .accessibilityLabel("Pokémon")
                VStack(spacing: 40) {
                    Text("Log in to begin your adventure!")
                        .font(.largeTitle).multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    TextField("Username", text: $username)
                        .textContentType(.username)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .padding().background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 8))
                        .font(.title2)
                    SecureField("Password", text: $password)
                        .textContentType(.password)
                        .padding().background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 8))
                        .font(.title2)
                    if let errorMessage {
                        Text(errorMessage).foregroundStyle(.red).multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Button { Task { await login() } } label: {
                        HStack {
                            if isSubmitting { ProgressView().tint(.white) }
                            Text("Log in").frame(maxWidth: .infinity)
                        }
                        .foregroundStyle(.white).padding().background(.blue, in: RoundedRectangle(cornerRadius: 10))
                        .font(.title2)
                    }
                    .disabled(isSubmitting)
                    Button("Explore as a guest", action: onContinue)
                        .accessibilityIdentifier("guestButton")
                        .disabled(isSubmitting)
                }
                .padding()
                .background(Color.white.opacity(0.95), in: RoundedRectangle(cornerRadius: 20))
                .padding(.horizontal, 30)
                .environment(\.colorScheme, .light)
                Spacer()
            }
        }
    }

    @MainActor
    private func login() async {
        guard !username.trimmingCharacters(in: .whitespaces).isEmpty, !password.isEmpty else {
            errorMessage = "Enter your username and password."
            return
        }
        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }
        do {
            let success = try await AuthenticationService(client: APIClient()).login(
                username: username.trimmingCharacters(in: .whitespaces), password: password)
            if success {
                password = ""
                onContinue()
            } else { errorMessage = "Incorrect username or password." }
        } catch {
            errorMessage = "The school service is unavailable. You can explore as a guest."
        }
    }
}
