import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';
import 'package:opennutritracker/core/services/google_auth_service.dart';

class EmailSignInDialog extends StatefulWidget {
  final Function(User user) onSuccess;

  const EmailSignInDialog({
    super.key,
    required this.onSuccess,
  });

  @override
  State<EmailSignInDialog> createState() => _EmailSignInDialogState();
}

class _EmailSignInDialogState extends State<EmailSignInDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _googleAuthService = GoogleAuthService();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (response.user != null) {
        if (mounted) {
          Navigator.of(context).pop();
          widget.onSuccess(response.user!);
        }
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    try {
      setState(() => _isLoading = true);

      User? user;

      // On web, use Supabase OAuth (has redirect but works reliably)
      // On mobile, use native Google Sign-In (no redirect, better UX)
      if (kIsWeb) {
        // Web: Use Supabase OAuth flow
        await Supabase.instance.client.auth.signInWithOAuth(
          OAuthProvider.google,
        );
        // On web, the page will redirect, so we don't need to handle the response here
        return;
      } else {
        // Mobile: Use native Google Sign-In (no Supabase redirect!)
        user = await _googleAuthService.signInWithGoogle();
      }

      if (user != null && mounted) {
        Navigator.of(context).pop();
        widget.onSuccess(user);
      } else if (mounted) {
        // User cancelled the sign-in
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sign-in cancelled')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign-in failed: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleAppleSignIn() async {
    try {
      setState(() => _isLoading = true);

      final response = await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: kIsWeb
            ? null
            : 'com.opennutritracker.ont.opennutritracker://login-callback',
      );

      if (kIsWeb) {
        await Future.delayed(const Duration(seconds: 1));
      }

      final user = Supabase.instance.client.auth.currentUser;

      if (user != null && mounted) {
        Navigator.of(context).pop();
        widget.onSuccess(user);
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign-in failed: ${error.message}')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
            context.responsive.radius(20, min: 18, max: 22)),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sign In',
                      style: TextStyle(
                        fontSize:
                            context.responsive.fontSize(28, min: 21, max: 32),
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1C1C1C),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                context.responsive.heightBox(8, min: 6, max: 9),
                Text(
                  'Welcome back! Sign in to continue',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                    color: Colors.grey[600],
                  ),
                ),
                context.responsive.heightBox(24, min: 20, max: 27),
                // Email field
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    hintText: 'Enter your email',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                          context.responsive.radius(12, min: 10, max: 13)),
                    ),
                    filled: true,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                context.responsive.heightBox(16, min: 12, max: 18),
                // Password field
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Enter your password',
                    prefixIcon: Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                          context.responsive.radius(12, min: 10, max: 13)),
                    ),
                    filled: true,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                ),
                context.responsive.heightBox(24, min: 20, max: 27),
                // Sign in button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSignIn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF1C1C1C),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(28, min: 26, max: 30)),
                      ),
                      disabledBackgroundColor: Colors.grey[300],
                    ),
                    child: _isLoading
                        ? SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            'Sign In',
                            style: TextStyle(
                              fontSize: context.responsive
                                  .fontSize(18, min: 13, max: 20),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                context.responsive.heightBox(16, min: 12, max: 18),
                // Forgot password link
                Center(
                  child: TextButton(
                    onPressed: () {
                      // TODO: Implement forgot password
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Forgot password coming soon!')),
                      );
                    },
                    child: Text(
                      'Forgot password?',
                      style: TextStyle(
                        fontSize:
                            context.responsive.fontSize(14, min: 10, max: 16),
                        color: Color(0xFF1C1C1C),
                      ),
                    ),
                  ),
                ),
                context.responsive.heightBox(24, min: 20, max: 27),
                // Divider with "OR"
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey[300])),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'OR',
                        style: TextStyle(
                          fontSize:
                              context.responsive.fontSize(14, min: 10, max: 16),
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: Colors.grey[300])),
                  ],
                ),
                context.responsive.heightBox(24, min: 20, max: 27),
                // Apple Sign In button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _handleAppleSignIn,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Color(0xFF1C1C1C), width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(28, min: 26, max: 30)),
                      ),
                    ),
                    icon: Icon(Icons.apple, color: Color(0xFF1C1C1C), size: 24),
                    label: Text(
                      'Sign in with Apple',
                      style: TextStyle(
                        fontSize:
                            context.responsive.fontSize(16, min: 12, max: 18),
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1C1C1C),
                      ),
                    ),
                  ),
                ),
                context.responsive.heightBox(12, min: 9, max: 13),
                // Google Sign In button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _handleGoogleSignIn,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Color(0xFF1C1C1C), width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(28, min: 26, max: 30)),
                      ),
                    ),
                    icon: Icon(Icons.g_mobiledata,
                        color: Color(0xFF1C1C1C), size: 32),
                    label: Text(
                      'Sign in with Google',
                      style: TextStyle(
                        fontSize:
                            context.responsive.fontSize(16, min: 12, max: 18),
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1C1C1C),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
