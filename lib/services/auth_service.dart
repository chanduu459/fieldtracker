import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client;

  AuthService(this._client);

  User? get currentAuthUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<void> signIn(String email, String password) async {
    await _client.auth.signInWithPassword(email: email.trim(), password: password.trim());
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> sendResetPasswordEmail(String email) async {
    await _client.auth.resetPasswordForEmail(email.trim());
  }
}
