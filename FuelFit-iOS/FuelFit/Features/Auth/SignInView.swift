import SwiftUI

struct SignInView: View {
    @Environment(AuthenticationStore.self) private var authStore
    @Environment(\.dismiss) private var dismiss
    var onAuthenticated: (() -> Void)?
    @State private var email = ""
    @State private var password = ""
    @State private var isCreatingAccount = false
    @State private var isPasswordVisible = false
    @State private var isEmailFormVisible = false
    @FocusState private var focusedField: Field?

    private enum Field {
        case email
        case password
    }

    var body: some View {
        @Bindable var authStore = authStore

        VStack(spacing: 0) {
            sheetHeader
            Divider()
                .overlay(Color.black.opacity(0.08))

            if isEmailFormVisible {
                emailForm(authStore: authStore)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                authChoiceContent(authStore: authStore)
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.white)
        .presentationBackground(Color.white)
        .onChange(of: authStore.state) { _, state in
            if case .signedIn = state {
                onAuthenticated?()
            }
        }
    }

    private var sheetHeader: some View {
        ZStack {
            Text(isEmailFormVisible ? (isCreatingAccount ? "Create account" : "Sign In") : "Sign In")
                .font(.system(size: 32, weight: .black))
                .foregroundStyle(.black)

            HStack {
                if isEmailFormVisible {
                    Button {
                        withAnimation(.snappy(duration: 0.22)) {
                            isEmailFormVisible = false
                        }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .black))
                            .foregroundStyle(.black.opacity(0.72))
                            .frame(width: 56, height: 56)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Back to sign in options")
                }

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .black))
                        .foregroundStyle(.black.opacity(0.56))
                        .frame(width: 56, height: 56)
                        .background(Color.white, in: Circle())
                }
                .buttonStyle(.plain)
                .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 4)
                .accessibilityLabel("Close sign in")
            }
            .padding(.horizontal, 28)
        }
        .frame(height: 118)
    }

    private func authChoiceContent(authStore: AuthenticationStore) -> some View {
        VStack(spacing: 22) {
            Spacer(minLength: 38)

            Button {
                Task { await authStore.signInWithOAuth(provider: .apple) }
            } label: {
                HStack(spacing: 22) {
                    Image(systemName: "apple.logo")
                        .font(.system(size: 38, weight: .semibold))
                    Text("Sign in with Apple")
                        .font(.system(size: 25, weight: .black))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 74)
                .background(Color.black, in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(authStore.isWorking)

            Button {
                Task { await authStore.signInWithOAuth(provider: .google) }
            } label: {
                HStack(spacing: 24) {
                    GoogleGlyph()
                        .frame(width: 42, height: 42)
                    Text("Sign in with Google")
                        .font(.system(size: 25, weight: .black))
                }
                .foregroundStyle(Color.black.opacity(0.86))
                .frame(maxWidth: .infinity, minHeight: 72)
                .background(Color.white, in: Capsule())
                .overlay(Capsule().stroke(Color.black.opacity(0.14), lineWidth: 1.4))
            }
            .buttonStyle(.plain)
            .disabled(authStore.isWorking)

            Button {
                withAnimation(.snappy(duration: 0.22)) {
                    isEmailFormVisible = true
                }
                focusedField = .email
            } label: {
                HStack(spacing: 24) {
                    Image(systemName: "envelope")
                        .font(.system(size: 34, weight: .regular))
                        .frame(width: 42, height: 42)
                    Text("Continue with email")
                        .font(.system(size: 25, weight: .black))
                }
                .foregroundStyle(Color.black.opacity(0.86))
                .frame(maxWidth: .infinity, minHeight: 72)
                .background(Color.white, in: Capsule())
                .overlay(Capsule().stroke(Color.black.opacity(0.14), lineWidth: 1.4))
            }
            .buttonStyle(.plain)

            if let errorMessage = authStore.errorMessage {
                Text(errorMessage)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }

            privacyCopy
                .padding(.top, 4)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            Spacer(minLength: 20)
        }
        .padding(.horizontal, 42)
    }

    private func emailForm(authStore: AuthenticationStore) -> some View {
        ScrollView {
            VStack(spacing: 18) {
                Spacer(minLength: 26)

                VStack(spacing: 14) {
                    TextField("Email address", text: $email)
                        .textContentType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                        .focused($focusedField, equals: .email)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .password }
                        .padding(.horizontal, 18)
                        .frame(minHeight: 58)
                        .background(Color.black.opacity(0.04), in: RoundedRectangle(cornerRadius: 18, style: .continuous))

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
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(.black)
                        .accessibilityLabel(isPasswordVisible ? "Hide password" : "Show password")
                    }
                    .padding(.horizontal, 18)
                    .frame(minHeight: 58)
                    .background(Color.black.opacity(0.04), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }

                if let confirmationMessage = authStore.confirmationMessage {
                    Label(confirmationMessage, systemImage: "checkmark.circle.fill")
                        .foregroundStyle(FuelFitTheme.accent)
                        .font(.subheadline.weight(.semibold))
                }

                if let errorMessage = authStore.errorMessage {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                        .font(.subheadline.weight(.semibold))
                        .accessibilityAddTraits(.isStaticText)
                }

                Button(action: submit) {
                    Group {
                        if authStore.isWorking {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text(isCreatingAccount ? "Create account" : "Sign in")
                                .font(.system(size: 20, weight: .black))
                        }
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 62)
                    .background(Color.black, in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(authStore.isWorking || email.isEmpty || password.isEmpty)
                .opacity(authStore.isWorking || email.isEmpty || password.isEmpty ? 0.45 : 1)

                Button(isCreatingAccount ? "Already have an account? Sign in" : "New to FuelFit? Create an account") {
                    authStore.clearMessages()
                    isCreatingAccount.toggle()
                }
                .frame(maxWidth: .infinity)
                .font(.subheadline.weight(.black))
                .foregroundStyle(.black)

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
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(.black.opacity(0.70))
                }
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 28)
        }
    }

    private var privacyCopy: Text {
        Text("We will collect personal information from and about you and use it for various purposes, including to customize your experience. Read more in our ")
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(Color.black.opacity(0.45))
        + Text("Privacy Policy")
            .font(.system(size: 17, weight: .black))
            .foregroundColor(Color.black.opacity(0.55))
            .underline()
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

private struct GoogleGlyph: View {
    var body: some View {
        ZStack {
            Text("G")
                .font(.system(size: 38, weight: .black))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 0.26, green: 0.52, blue: 0.96),
                            Color(red: 0.91, green: 0.26, blue: 0.21),
                            Color(red: 0.98, green: 0.75, blue: 0.18),
                            Color(red: 0.20, green: 0.66, blue: 0.33)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .accessibilityHidden(true)
    }
}
