import Foundation

final class FriendsSupabaseService {
    private let configuration: AppConfiguration?
    private let decoder = JSONDecoder()

    init(configuration: AppConfiguration? = try? AppConfiguration()) {
        self.configuration = configuration
        decoder.dateDecodingStrategy = .iso8601
    }

    func searchUsers(query: String, limit: Int = 20) async -> [FriendProfile] {
        guard let configuration else { return [] }
        var components = URLComponents(url: configuration.supabaseURL.appending(path: "rest/v1/user_profiles"), resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "or", value: "(username.ilike.*\(query)*,full_name.ilike.*\(query)*)"),
            URLQueryItem(name: "limit", value: "\(limit)")
        ]
        guard let url = components?.url else { return [] }
        var request = URLRequest(url: url)
        await applyHeaders(to: &request, configuration: configuration)
        return await decodeProfiles(request)
    }

    func sendFriendRequest(to friendUserId: String) async -> FriendRelationship? {
        guard let configuration,
              let userId = await currentUserId()
        else { return nil }
        var request = URLRequest(url: configuration.supabaseURL.appending(path: "rest/v1/friends"))
        request.httpMethod = "POST"
        await applyHeaders(to: &request, configuration: configuration)
        request.setValue("return=representation", forHTTPHeaderField: "Prefer")
        request.httpBody = try? JSONEncoder().encode([
            "user_id": userId,
            "friend_user_id": friendUserId,
            "status": "pending"
        ])
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let status = (response as? HTTPURLResponse)?.statusCode, (200..<300).contains(status) else { return nil }
            return try decoder.decode([FriendRelationshipDTO].self, from: data).first?.toFriendRelationship
        } catch {
            return nil
        }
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

    private func decodeProfiles(_ request: URLRequest) async -> [FriendProfile] {
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return [] }
            return try decoder.decode([UserProfileDTO].self, from: data).map(\.toFriendProfile)
        } catch {
            return []
        }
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
    var fullName: String?
    var username: String?
    var avatarUrl: String?
    var streakDays: Int?
    var calories: Int?
    var calorieGoal: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case fullName = "full_name"
        case username
        case avatarUrl = "avatar_url"
        case streakDays = "streak_days"
        case calories
        case calorieGoal = "calorie_goal"
    }

    var toFriendProfile: FriendProfile {
        FriendProfile(
            id: UUID(uuidString: id ?? "") ?? UUID(),
            displayName: fullName ?? username ?? "FuelFit user",
            username: username ?? "user",
            avatarURL: avatarUrl,
            streakDays: streakDays ?? 0,
            sharedCalories: calories,
            sharedGoal: calorieGoal
        )
    }
}
