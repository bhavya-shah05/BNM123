
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../config/supabase_config.dart';

class AuthService {
  static final supabase = Supabase.instance.client;

  static Future<void> initializeGoogle() async {
    await GoogleSignIn.instance.initialize(
      serverClientId: SupabaseConfig.googleWebClientId,
    );
  }

  static Future<void> signInWithGoogle() async {
    final googleUser =
        await GoogleSignIn.instance.authenticate();

    final scopes = ['email', 'profile'];

    final authorization =
        await googleUser.authorizationClient.authorizationForScopes(scopes) ??
        await googleUser.authorizationClient.authorizeScopes(scopes);

    final idToken = googleUser.authentication.idToken;

    if (idToken == null) {
      throw Exception('Google ID Token not found');
    }

    await supabase.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: authorization.accessToken,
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
