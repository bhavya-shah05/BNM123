
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../config/supabase_config.dart';

class AuthService {
  static final supabase = Supabase.instance.client;
  static bool _googleInitialized = false;

  static bool get _supportsNativeGoogleSignIn =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  static Future<void> initializeGoogle() async {
    if (_googleInitialized || !_supportsNativeGoogleSignIn) return;
    if (SupabaseConfig.googleWebClientId.isEmpty) return;

    try {
      if (kIsWeb) {
        await GoogleSignIn.instance.initialize(
          clientId: SupabaseConfig.googleWebClientId,
        );
      } else {
        await GoogleSignIn.instance.initialize(
          serverClientId: SupabaseConfig.googleWebClientId,
        );
      }
      _googleInitialized = true;
    } catch (_) {
      // Avoid blocking app startup if Google Sign-In fails to initialize on this device.
    }
  }

  static Future<void> signInWithGoogle() async {
    if (!_supportsNativeGoogleSignIn ||
        !GoogleSignIn.instance.supportsAuthenticate()) {
      await supabase.auth.signInWithOAuth(OAuthProvider.google);
      return;
    }

    if (!_googleInitialized) {
      await initializeGoogle();
      if (!_googleInitialized) {
        throw Exception(
          'Google Sign-In is not configured (missing GOOGLE_WEB_CLIENT_ID in .env).',
        );
      }
    }

    final googleUser = await GoogleSignIn.instance.authenticate();

    final scopes = ['email', 'profile'];
    String? accessToken;
    try {
      final authorization =
          await googleUser.authorizationClient.authorizationForScopes(scopes) ??
          await googleUser.authorizationClient.authorizeScopes(scopes);
      accessToken = authorization.accessToken;
    } catch (_) {
      // accessToken is optional for Supabase signInWithIdToken when idToken is present.
    }

    final idToken = googleUser.authentication.idToken;

    if (idToken == null) {
      throw Exception('Google ID Token not found');
    }

    await supabase.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );
  }

  static Future<void> signInWithEmail(
    String email,
    String password,
  ) async {
    await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signUpWithEmail(
    String email,
    String password,
  ) async {
    await supabase.auth.signUp(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    await supabase.auth.signOut();

    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}
