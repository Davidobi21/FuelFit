import Foundation
import Observation
import OSLog
import Supabase

@MainActor
@Observable
final class AuthenticationStore {
    private static let logger = Logger(subsystem: "com.davidobi.fuelfit", category: "Auth")

    enum State: Equatable {
        case loading
        case signedOut
        case signedIn(email: String)
        case configurationError(message: String)
    }

    private let service: SupabaseService
    private let client: SupabaseClient?
    private var authEventsTask: Task<Void, Never>?

    private(set) var state: State = .loading
    private(set) var isWorking = false
    var errorMessage: String?
    var confirmationMessage: String?

    init(service: SupabaseService = .shared) {
        self.service = service
        client = service.client

        guard let client else {
            state = .configurationError(message: service.configurationError?.localizedDescription ?? "Supabase has not been configured.")
            Self.logger.error("Auth store unavailable: \(service.configurationError?.localizedDescription ?? "Supabase has not been configured.", privacy: .public)")
            return
        }

        authEventsTask = Task { [weak self, client] in
            for await (event, session) in client.auth.authStateChanges {
                guard !Task.isCancelled else { return }
                Self.logger.info("Auth state event: \(String(describing: event), privacy: .public), has session: \(session != nil, privacy: .public)")
                self?.updateState(for: session)
            }
        }
    }

    func signIn(email: String, password: String) async {
        await performAuthAction("email sign in", email: email) {
            guard let client = self.client else { return }
            try await client.auth.signIn(email: email, password: password)
        }
    }

    func signUp(email: String, password: String) async {
        await performAuthAction("email sign up", email: email) {
            guard let client = self.client else { return }
            let response = try await client.auth.signUp(email: email, password: password)
            Self.logger.info("Email sign up response for \(Self.redactedEmail(email), privacy: .public), session returned: \(response.session != nil, privacy: .public)")
            if response.session == nil {
                self.confirmationMessage = "Check your inbox to confirm your email, then sign in."
            }
        }
    }

    func signOut() async {
        await performAuthAction("sign out") {
            guard let client = self.client else { return }
            try await client.auth.signOut()
        }
    }

    func resetPassword(email: String) async {
        await performAuthAction("password reset", email: email) {
            guard let client = self.client else { return }
            try await client.auth.resetPasswordForEmail(
                email,
                redirectTo: URL(string: "com.davidobi.fuelfit://reset-password")
            )
            self.confirmationMessage = "Check your inbox for a password-reset link."
        }
    }

    func signInWithOAuth(provider: Provider) async {
        await performAuthAction("OAuth sign in \(String(describing: provider))") {
            guard let client = self.client else { return }
            try await client.auth.signInWithOAuth(
                provider: provider,
                redirectTo: URL(string: "com.davidobi.fuelfit://login-callback")
            )
        }
    }

    func deleteAccount() async {
        await performAuthAction("delete account") {
            guard let client = self.client else { return }
            let _: DeleteAccountResponse = try await client.functions.invoke(
                "delete-account",
                options: FunctionInvokeOptions(
                    method: .delete,
                    body: DeleteAccountRequest(requestedAt: ISO8601DateFormatter().string(from: .now))
                )
            )
            try await client.auth.signOut()
            self.confirmationMessage = "Your FuelFit account has been deleted."
        }
    }

    func clearMessages() {
        errorMessage = nil
        confirmationMessage = nil
    }

    private func performAuthAction(
        _ actionName: String,
        email: String? = nil,
        _ action: @escaping @MainActor () async throws -> Void
    ) async {
        errorMessage = nil
        confirmationMessage = nil
        isWorking = true
        defer { isWorking = false }

        if let email {
            Self.logger.info("Starting auth action: \(actionName, privacy: .public), email: \(Self.redactedEmail(email), privacy: .public)")
        } else {
            Self.logger.info("Starting auth action: \(actionName, privacy: .public)")
        }

        do {
            try await action()
            Self.logger.info("Auth action succeeded: \(actionName, privacy: .public)")
        } catch {
            Self.logger.error("Auth action failed: \(actionName, privacy: .public), error: \(error.localizedDescription, privacy: .public)")
            if Self.looksLikeInvalidAPIKey(error) {
                let check = await service.checkAuthConfiguration()
                Self.logger.error(
                    "Invalid API key diagnostic for \(actionName, privacy: .public): \(check.logDescription, privacy: .public)"
                )
                if check.statusCode == 200 {
                    errorMessage = "The Supabase key is valid, but this app build used stale Auth configuration. Delete the app from the device, clean the Xcode build folder, rebuild, and try again."
                } else {
                    errorMessage = "Supabase Auth rejected this app build's API key. Check Config/Secrets.xcconfig and rebuild the app."
                }
            } else {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func updateState(for session: Session?) {
        guard let session else {
            state = .signedOut
            return
        }
        state = .signedIn(email: session.user.email ?? "FuelFit member")
        Task { await synchronizeProfile(for: session) }
    }

    private static func redactedEmail(_ email: String) -> String {
        let parts = email.split(separator: "@", maxSplits: 1).map(String.init)
        guard parts.count == 2, let first = parts[0].first else { return "redacted" }
        return "\(first)***@\(parts[1])"
    }

    private static func looksLikeInvalidAPIKey(_ error: Error) -> Bool {
        error.localizedDescription.localizedCaseInsensitiveContains("invalid api key")
    }

    private func synchronizeProfile(for session: Session) async {
        guard
            let client,
            let data = UserDefaults.standard.data(forKey: "onboardingDraft"),
            let draft = try? JSONDecoder().decode(OnboardingDraft.self, from: data)
        else { return }

        let discoveryProfile = UserProfileUpsertPayload(
            id: session.user.id.uuidString,
            firstName: session.user.email?.split(separator: "@").first.map(String.init),
            username: session.user.email?.split(separator: "@").first.map(String.init)
        )
        do {
            try await client.from("user_profiles").upsert(discoveryProfile).execute()
            let profile = OnboardingProfilePayload(
                id: session.user.id.uuidString,
                email: session.user.email ?? "",
                heightCm: draft.heightCentimetres,
                weightKg: draft.weightKilograms,
                birthday: ISO8601DateFormatter().string(from: draft.birthday),
                gender: draft.gender,
                goal: draft.goal,
                activityLevel: draft.activity,
                usesImperialUnits: !draft.usesMetric
            )
            _ = try? await client.from("profiles").upsert(profile).execute()
        } catch {
            // Local onboarding remains valid offline; the next authenticated session retries this sync.
        }
    }
}

private struct UserProfileUpsertPayload: Encodable {
    let id: String
    let firstName: String?
    let username: String?

    enum CodingKeys: String, CodingKey {
        case id
        case firstName = "first_name"
        case username
    }
}

private struct OnboardingProfilePayload: Encodable {
    let id: String
    let email: String
    let heightCm: Double
    let weightKg: Double
    let birthday: String
    let gender: String
    let goal: String
    let activityLevel: String
    let usesImperialUnits: Bool

    enum CodingKeys: String, CodingKey {
        case id, email, gender, goal, birthday
        case heightCm = "height_cm"
        case weightKg = "weight_kg"
        case activityLevel = "activity_level"
        case usesImperialUnits = "uses_imperial_units"
    }
}

private struct DeleteAccountRequest: Encodable {
    let requestedAt: String

    enum CodingKeys: String, CodingKey {
        case requestedAt = "requested_at"
    }
}

private struct DeleteAccountResponse: Decodable {
    let ok: Bool
}
