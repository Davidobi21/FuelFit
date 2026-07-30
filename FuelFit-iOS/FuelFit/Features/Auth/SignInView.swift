import SwiftUI

struct SignInView: View {
    @Environment(AuthenticationStore.self) private var authStore
    var onAuthenticated: (() -> Void)?
    @State private var email = ""
    @State private var password = ""
    @State private var isCreatingAccount = false
    @State private var isPasswordVisible = false
    @FocusState private var focusedField: Field?

    private enum Field {
        case email
        case password
    }

    var body: some View {
        @Bindable var authStore = authStore

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Spacer(minLength: 42)
                    Image("BrandLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 72, height: 72)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .accessibilityLabel("FuelFit logo")
                    VStack(alignment: .leading, spacing: 8) {
                        Text(isCreatingAccount ? "Start your FuelFit journey" : "Welcome back")
                            .font(.largeTitle.bold())
                        Text(isCreatingAccount ? "Create an account to keep your progress in sync." : "Sign in to continue tracking your day.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }

                    FuelFitGlassCard {
                        VStack(spacing: 16) {
                            TextField("Email address", text: $email)
                                .textContentType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                .autocorrectionDisabled()
                                .focused($focusedField, equals: .email)
                                .submitLabel(.next)
                                .onSubmit { focusedField = .password }

                            HStack(spacing: 8) {
                                Group {
                                    if isPasswordVisible {
                                        TextField("Password", text: $password)
                                    } else {
                                        SecureField("Password", text: $password)
                                    }
                                }
                                .textContentType(isCreatingAccount ? .newPassword : .password)
                                .focused($focusedField, equals: .password)
                                .submitLabel(.go)
                                .onSubmit { submit() }

                                Button(isPasswordVisible ? "Hide" : "Show") {
                                    isPasswordVisible.toggle()
                                }
                                .font(.subheadline.weight(.semibold))
                                .accessibilityLabel(isPasswordVisible ? "Hide password" : "Show password")
                            }
                        }
                        .textFieldStyle(.roundedBorder)
                    }

                    if let confirmationMessage = authStore.confirmationMessage {
                        Label(confirmationMessage, systemImage: "checkmark.circle.fill")
                            .foregroundStyle(FuelFitTheme.accent)
                            .font(.subheadline)
                    }

                    if let errorMessage = authStore.errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.primary)
                            .font(.subheadline)
                            .accessibilityAddTraits(.isStaticText)
                    }

                    Button(action: submit) {
                        Group {
                            if authStore.isWorking {
                                ProgressView()
                            } else {
                                Text(isCreatingAccount ? "Create account" : "Sign in")
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 50)
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(authStore.isWorking || email.isEmpty || password.isEmpty)

                    Button(isCreatingAccount ? "Already have an account? Sign in" : "New to FuelFit? Create an account") {
                        authStore.clearMessages()
                        isCreatingAccount.toggle()
                    }
                    .frame(maxWidth: .infinity)
                    .font(.subheadline.weight(.semibold))

                    if !isCreatingAccount {
                        Button("Forgot password?") {
                            guard !email.isEmpty else {
                                authStore.errorMessage = "Enter your email address first, then tap Forgot password."
                                focusedField = .email
                                return
                            }
                            Task { await authStore.resetPassword(email: email) }
                        }
                        .frame(maxWidth: .infinity)
                        .font(.subheadline.weight(.semibold))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .background(FuelFitTheme.flutterCanvas)
            .navigationBarTitleDisplayMode(.inline)
        }
        .onChange(of: authStore.state) { _, state in
            if case .signedIn = state {
                onAuthenticated?()
            }
        }
    }

    private func submit() {
        guard !email.isEmpty, !password.isEmpty else { return }
        Task {
            if isCreatingAccount {
                await authStore.signUp(email: email, password: password)
            } else {
                await authStore.signIn(email: email, password: password)
            }
        }
    }
}
