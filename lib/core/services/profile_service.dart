import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

class ProfileService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Save profile data to both local storage and Supabase
  Future<void> saveProfile({
    required String firstName,
    required String lastName,
    required String username,
    int? avatarColor,
    String? profilePictureUrl,
  }) async {
    final userId = _supabase.auth.currentUser?.id;

    // Save to local storage (SharedPreferences)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('firstName', firstName);
    await prefs.setString('lastName', lastName);
    await prefs.setString('username', username);
    if (avatarColor != null) {
      await prefs.setInt('avatarColor', avatarColor);
    }
    if (profilePictureUrl != null) {
      await prefs.setString('profilePictureUrl', profilePictureUrl);
    }

    // Save to Supabase if user is authenticated
    if (userId != null) {
      try {
        // Check if profile exists
        final existingProfile = await _supabase
            .from('user_profiles')
            .select()
            .eq('id', userId)
            .maybeSingle();

        final profileData = {
          'first_name': firstName,
          'last_name': lastName,
          'username': username,
          'avatar_color': avatarColor,
          'profile_picture_url': profilePictureUrl,
          'updated_at': DateTime.now().toIso8601String(),
        };

        if (existingProfile == null) {
          // Create new profile
          await _supabase.from('user_profiles').insert({
            'id': userId,
            ...profileData,
          });
        } else {
          // Update existing profile
          await _supabase
              .from('user_profiles')
              .update(profileData)
              .eq('id', userId);
        }
      } catch (e) {
        print('Error saving profile to Supabase: $e');
        // Continue anyway - data is saved locally
      }
    }
  }

  /// Load profile data from Supabase and sync to local storage
  Future<Map<String, dynamic>?> loadProfile() async {
    final userId = _supabase.auth.currentUser?.id;

    if (userId == null) {
      // Load from local storage only
      return await _loadLocalProfile();
    }

    try {
      // Try to load from Supabase first
      final response = await _supabase
          .from('user_profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response != null) {
        // Sync to local storage
        final prefs = await SharedPreferences.getInstance();
        if (response['first_name'] != null) {
          await prefs.setString('firstName', response['first_name']);
        }
        if (response['last_name'] != null) {
          await prefs.setString('lastName', response['last_name']);
        }
        if (response['username'] != null) {
          await prefs.setString('username', response['username']);
        }
        if (response['avatar_color'] != null) {
          await prefs.setInt('avatarColor', response['avatar_color']);
        }
        if (response['profile_picture_url'] != null) {
          await prefs.setString(
              'profilePictureUrl', response['profile_picture_url']);
        }

        return {
          'firstName': response['first_name'],
          'lastName': response['last_name'],
          'username': response['username'],
          'avatarColor': response['avatar_color'],
          'profilePictureUrl': response['profile_picture_url'],
        };
      }
    } catch (e) {
      print('Error loading profile from Supabase: $e');
    }

    // Fallback to local storage
    return await _loadLocalProfile();
  }

  /// Load profile from local storage only
  Future<Map<String, dynamic>?> _loadLocalProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final firstName = prefs.getString('firstName');
    final lastName = prefs.getString('lastName');
    final username = prefs.getString('username');
    final avatarColor = prefs.getInt('avatarColor');
    final profilePictureUrl = prefs.getString('profilePictureUrl');

    if (firstName == null && lastName == null && username == null) {
      return null;
    }

    return {
      'firstName': firstName,
      'lastName': lastName,
      'username': username,
      'avatarColor': avatarColor,
      'profilePictureUrl': profilePictureUrl,
    };
  }

  /// Upload profile picture to Supabase Storage
  Future<String?> uploadProfilePicture(XFile imageFile) async {
    final userId = _supabase.auth.currentUser?.id;

    if (userId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final fileExt = imageFile.path.split('.').last;
      final fileName = '$userId/profile.$fileExt';
      final filePath = fileName;

      // Read file as bytes
      final bytes = await imageFile.readAsBytes();

      // Upload to Supabase Storage
      await _supabase.storage
          .from('profile-pictures')
          .uploadBinary(filePath, bytes,
              fileOptions: const FileOptions(
                upsert: true,
              ));

      // Get public URL with cache-busting timestamp
      final publicUrl =
          _supabase.storage.from('profile-pictures').getPublicUrl(filePath);

      // Add timestamp to bust cache
      final urlWithTimestamp =
          '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';

      return urlWithTimestamp;
    } catch (e) {
      print('Error uploading profile picture: $e');
      rethrow;
    }
  }

  /// Pick and upload profile picture
  Future<String?> pickAndUploadProfilePicture() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image == null) return null;

      return await uploadProfilePicture(image);
    } catch (e) {
      print('Error picking and uploading profile picture: $e');
      rethrow;
    }
  }

  /// Check if username is available
  Future<bool> isUsernameAvailable(String username) async {
    try {
      final userId = _supabase.auth.currentUser?.id;

      var query =
          _supabase.from('user_profiles').select('id').eq('username', username);

      // Exclude current user if authenticated
      if (userId != null) {
        query = query.neq('id', userId);
      }

      final response = await query.maybeSingle();

      return response == null;
    } catch (e) {
      print('Error checking username availability: $e');
      // If there's an error, assume it's available (fallback)
      return true;
    }
  }

  /// Clear profile data (for logout)
  Future<void> clearProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('firstName');
    await prefs.remove('lastName');
    await prefs.remove('username');
    await prefs.remove('avatarColor');
    await prefs.remove('profilePictureUrl');
  }
}
