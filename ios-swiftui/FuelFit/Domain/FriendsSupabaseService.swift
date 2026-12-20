import Foundation

enum FriendsSupabaseError: LocalizedError {
    case notAuthenticated
    case badResponse(Int, String)
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "Sign in to send a friend request."
        case let .badResponse(status, message):
            return message.isEmpty
                ? "The friends request failed with server status \(status)."
                : "The friends request failed: \(message)"
        case .invalidResponse:
            return "FuelFit could not read the friend request response."
        }
    }
}

actor FriendsSupabaseService {
    private let configuration: AppConfiguration?
    private let decoder = JSONDecoder()

    init(configuration: AppConfiguration? = try? AppConfiguration()) {
        self.configuration = configuration
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)
            let fractional = ISO8601DateFormatter()
            fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = fractional.date(from: value) {
                return date
            }
            let standard = ISO8601DateFormatter()
            standard.formatOptions = [.withInternetDateTime]
            if let date = standard.date(from: value) {
                return date
            }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Invalid Supabase timestamp: \(value)"
            )
        }
    }

    func authenticatedUserID() async -> UUID? {
        guard let value = await currentUserId() else { return nil }
        return UUID(uuidString: value)
    }

    func searchUsers(query: String, limit: Int = 20) async throws -> [FriendProfile] {
        guard let configuration else { return [] }
        let safeQuery = query
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "*", with: "")
            .replacingOccurrences(of: "%", with: "")
            .replacingOccurrences(of: ",", with: " ")
            .replacingOccurrences(of: "(", with: "")
            .replacingOccurrences(of: ")", with: "")
        guard !safeQuery.isEmpty else { return [] }

        var components = URLComponents(url: configuration.supabaseURL.appending(path: "rest/v1/user_profiles"), resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(
                name: "or",
                value: "(username.ilike.*\(safeQuery)*,first_name.ilike.*\(safeQuery)*,last_name.ilike.*\(safeQuery)*)"
            ),
            URLQueryItem(name: "limit", value: "\(limit)")
        ]
        guard let url = components?.url else { return [] }
        var request = URLRequest(url: url)
        await applyHeaders(to: &request, configuration: configuration)
        return try await decodeProfiles(request)
    }

    func sendFriendRequest(to friendUserId: String) async throws -> FriendRelationship {
        guard let configuration,
              let userId = await currentUserId()
        else { throw FriendsSupabaseError.notAuthenticated }
        var request = URLRequest(url: configuration.supabaseURL.appending(path: "rest/v1/friends"))
        request.httpMethod = "POST"
        await applyHeaders(to: &request, configuration: configuration)
        request.setValue("return=representation", forHTTPHeaderField: "Prefer")
        request.httpBody = try? JSONEncoder().encode([
            "user_id": userId,
            "friend_user_id": friendUserId,
            "status": "pending"
        ])
        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? -1
        guard (200..<300).contains(status) else {
            throw FriendsSupabaseError.badResponse(
                status,
                String(data: data, encoding: .utf8) ?? ""
            )
        }
        guard let relationship = try decoder
            .decode([FriendRelationshipDTO].self, from: data)
            .first?
            .toFriendRelationship
        else { throw FriendsSupabaseError.invalidResponse }
        return relationship
    }

    func updateFriendStatus(friendId: String, status: FriendRelationship.Status) async -> Bool {
        guard let configuration else { return false }
        var components = URLComponents(url: configuration.supabaseURL.appending(path: "rest/v1/friends"), resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "id", value: "eq.\(friendId)")]
        guard let url = components?.url else { return false }
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        await applyHeaders(to: &request, configuration: configuration)
        request.setValue("return=minimal", forHTTPHeaderField: "Prefer")
        request.httpBody = try? JSONEncoder().encode(["status": status.rawValue])
        return await isSuccess(request)
    }

    func removeFriend(friendId: String) async -> Bool {
        guard let configuration else { return false }
        var components = URLComponents(url: configuration.supabaseURL.appending(path: "rest/v1/friends"), resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "id", value: "eq.\(friendId)")]
        guard let url = components?.url else { return false }
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        await applyHeaders(to: &request, configuration: configuration)
        request.setValue("return=minimal", forHTTPHeaderField: "Prefer")
        return await isSuccess(request)
    }

    private func decodeProfiles(_ request: URLRequest) async throws -> [FriendProfile] {
        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? -1
        guard status == 200 else {
            throw FriendsSupabaseError.badResponse(
                status,
                String(data: data, encoding: .utf8) ?? ""
            )
        }
        return try decoder.decode([UserProfileDTO].self, from: data).map(\.toFriendProfile)
    }

    private func isSuccess(_ request: URLRequest) async -> Bool {
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            guard let status = (response as? HTTPURLResponse)?.statusCode else { return false }
            return (200..<300).contains(status)
        } catch {
            return false
        }
    }

    private func applyHeaders(to request: inout URLRequest, configuration: AppConfiguration) async {
        request.setValue(configuration.supabaseKey, forHTTPHeaderField: "apikey")
        let accessToken: String
        if let client = SupabaseService.shared.client,
           let session = try? await client.auth.session {
            accessToken = session.accessToken
        } else {
            accessToken = configuration.supabaseKey
        }
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
    }

    private func currentUserId() async -> String? {
        guard let client = SupabaseService.shared.client,
              let session = try? await client.auth.session
        else { return nil }
        return session.user.id.uuidString
    }
}

private struct FriendRelationshipDTO: Codable {
    var id: String?
    var userId: String
    var friendUserId: String
    var status: String
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case friendUserId = "friend_user_id"
        case status
        case createdAt = "created_at"
    }

    var toFriendRelationship: FriendRelationship? {
        guard
            let id = id.flatMap(UUID.init(uuidString:)),
            let user = UUID(uuidString: userId),
            let friend = UUID(uuidString: friendUserId),
            let status = FriendRelationship.Status(rawValue: status)
        else { return nil }
        return FriendRelationship(id: id, userId: user, friendUserId: friend, status: status, createdAt: createdAt ?? .now)
    }
}

struct UserProfileDTO: Codable {
    var id: String?
    var firstName: String?
    var lastName: String?
    var fullName: String?
    var username: String?
    var avatarUrl: String?
    var profilePictureUrl: String?
    var streakDays: Int?
    var calories: Int?
    var calorieGoal: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case firstName = "first_name"
        case lastName = "last_name"
        case fullName = "full_name"
        case username
        case avatarUrl = "avatar_url"
        case profilePictureUrl = "profile_picture_url"
        case streakDays = "streak_days"
        case calories
        case calorieGoal = "calorie_goal"
    }

    var toFriendProfile: FriendProfile {
        let joinedName = [firstName, lastName]
            .compactMap { value in
                let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                return trimmed.isEmpty ? nil : trimmed
            }
            .joined(separator: " ")

        FriendProfile(
            id: UUID(uuidString: id ?? "") ?? UUID(),
            displayName: fullName ?? (joinedName.isEmpty ? nil : joinedName) ?? username ?? "FuelFit user",
            username: username ?? "user",
            avatarURL: profilePictureUrl ?? avatarUrl,
            streakDays: streakDays ?? 0,
            sharedCalories: calories,
            sharedGoal: calorieGoal
        )
    }
}
