import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:opennutritracker/features/friends/domain/entity/friend_entity.dart';

class FriendsDataSource {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get current user's friends (accepted)
  Future<List<FriendWithProfile>> getFriends() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('friends')
          .select('*, user_profiles!friends_friend_user_id_fkey(*)')
          .or('user_id.eq.$userId,friend_user_id.eq.$userId')
          .eq('status', 'accepted');

      final List<FriendWithProfile> friends = [];
      for (var item in response as List) {
        final friend = FriendEntity.fromJson(item);
        final profileData = item['user_profiles'];

        if (profileData != null) {
          final profile = UserProfileEntity.fromJson(profileData);
          friends.add(FriendWithProfile(friend: friend, profile: profile));
        }
      }

      return friends;
    } catch (e) {
      print('Error getting friends: $e');
      rethrow;
    }
  }

  // Get pending friend requests (received)
  Future<List<FriendWithProfile>> getPendingRequests() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('friends')
          .select('*, user_profiles!friends_user_id_fkey(*)')
          .eq('friend_user_id', userId)
          .eq('status', 'pending');

      final List<FriendWithProfile> requests = [];
      for (var item in response as List) {
        final friend = FriendEntity.fromJson(item);
        final profileData = item['user_profiles'];

        if (profileData != null) {
          final profile = UserProfileEntity.fromJson(profileData);
          requests.add(FriendWithProfile(friend: friend, profile: profile));
        }
      }

      return requests;
    } catch (e) {
      print('Error getting pending requests: $e');
      rethrow;
    }
  }

  // Search users by username
  Future<List<UserProfileEntity>> searchUsers(String query) async {
    try {
      final response = await _supabase
          .from('user_profiles')
          .select()
          .ilike('username', '%$query%')
          .limit(20);

      return (response as List)
          .map((item) => UserProfileEntity.fromJson(item))
          .toList();
    } catch (e) {
      print('Error searching users: $e');
      rethrow;
    }
  }

  // Send friend request
  Future<void> sendFriendRequest(String friendUserId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _supabase.from('friends').insert({
        'user_id': userId,
        'friend_user_id': friendUserId,
        'status': 'pending',
      });
    } catch (e) {
      print('Error sending friend request: $e');
      rethrow;
    }
  }

  // Accept friend request
  Future<void> acceptFriendRequest(String friendId) async {
    try {
      await _supabase
          .from('friends')
          .update({'status': 'accepted'}).eq('id', friendId);
    } catch (e) {
      print('Error accepting friend request: $e');
      rethrow;
    }
  }

  // Reject friend request
  Future<void> rejectFriendRequest(String friendId) async {
    try {
      await _supabase
          .from('friends')
          .update({'status': 'rejected'}).eq('id', friendId);
    } catch (e) {
      print('Error rejecting friend request: $e');
      rethrow;
    }
  }

  // Remove friend
  Future<void> removeFriend(String friendId) async {
    try {
      await _supabase.from('friends').delete().eq('id', friendId);
    } catch (e) {
      print('Error removing friend: $e');
      rethrow;
    }
  }

  // Get or create user profile
  Future<UserProfileEntity> getOrCreateUserProfile({
    required String userId,
    String? firstName,
    String? lastName,
    String? username,
  }) async {
    try {
      // Try to get existing profile
      final response = await _supabase
          .from('user_profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response != null) {
        return UserProfileEntity.fromJson(response);
      }

      // Create new profile
      final newProfile = await _supabase
          .from('user_profiles')
          .insert({
            'id': userId,
            'first_name': firstName,
            'last_name': lastName,
            'username': username,
          })
          .select()
          .single();

      return UserProfileEntity.fromJson(newProfile);
    } catch (e) {
      print('Error getting or creating user profile: $e');
      rethrow;
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    String? firstName,
    String? lastName,
    String? username,
    String? avatarUrl,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final updates = <String, dynamic>{};
      if (firstName != null) updates['first_name'] = firstName;
      if (lastName != null) updates['last_name'] = lastName;
      if (username != null) updates['username'] = username;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      await _supabase.from('user_profiles').update(updates).eq('id', userId);
    } catch (e) {
      print('Error updating user profile: $e');
      rethrow;
    }
  }

  // Get suggested friends (users who are not already friends)
  Future<List<UserProfileEntity>> getSuggestedFriends() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      // Get all user profiles except current user and existing friends
      final response = await _supabase
          .from('user_profiles')
          .select()
          .neq('id', userId)
          .limit(10);

      return (response as List)
          .map((item) => UserProfileEntity.fromJson(item))
          .toList();
    } catch (e) {
      print('Error getting suggested friends: $e');
      rethrow;
    }
  }
}
