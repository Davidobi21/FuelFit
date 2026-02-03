import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service to handle native Google Sign-In flow and exchange tokens with Supabase.
/// This approach avoids the Supabase-hosted OAuth redirect and shows only your app's branding.
class GoogleAuthService {
  // Initialize GoogleSignIn with your Web Client ID from Google Cloud Console
  // You'll need to configure this in your Google Cloud Console OAuth 2.0 credentials
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    // Web Client ID - required for all platforms to exchange tokens with Supabase
    // For web: use clientId, for mobile: use serverClientId
    clientId: kIsWeb
        ? '998545017399-enk6f4qnaq9bm0pmehmhj43msqmfj5up.apps.googleusercontent.com'
        : null,
    serverClientId: kIsWeb
        ? null
        : '998545017399-enk6f4qnaq9bm0pmehmhj43msqmfj5up.apps.googleusercontent.com',
    scopes: [
      'email',
      'profile',
      'openid', // Required to get ID token
    ],
  );

  /// Sign in with Google natively and exchange the token with Supabase
  /// Returns the Supabase User on success, null on cancellation, throws on error
  Future<User?> signInWithGoogle() async {
    try {
      // Trigger the Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      // User cancelled the sign-in
      if (googleUser == null) {
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Get the ID token and access token
      final String? idToken = googleAuth.idToken;
      final String? accessToken = googleAuth.accessToken;

      if (idToken == null) {
        throw Exception('No ID Token found from Google Sign-In. Make sure:\n'
            '1. People API is enabled in Google Cloud Console\n'
            '2. openid scope is included\n'
            '3. Web Client ID is correctly configured');
      }

      // Sign in to Supabase using the Google ID token
      // This is the key method that bypasses Supabase's OAuth redirect
      final AuthResponse response =
          await Supabase.instance.client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      return response.user;
    } on AuthException catch (error) {
      // Supabase auth error
      throw Exception('Supabase auth failed: ${error.message}');
    } catch (error) {
      // Other errors (network, Google Sign-In, etc.)
      throw Exception('Google Sign-In failed: $error');
    }
  }

  /// Sign out from both Google and Supabase
  Future<void> signOut() async {
    await Future.wait([
      _googleSignIn.signOut(),
      Supabase.instance.client.auth.signOut(),
    ]);
  }

  /// Check if user is currently signed in with Google
  Future<bool> isSignedIn() async {
    return await _googleSignIn.isSignedIn();
  }

  /// Get the current Google user (if signed in)
  GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;
}
