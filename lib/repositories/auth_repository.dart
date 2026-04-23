import '../services/auth_service.dart';

class AuthRepository {
  AuthRepository(this._authService);

  final AuthService _authService;

  Future<void> signIn(String email, String password) => _authService.signIn(email, password);
  Future<void> signOut() => _authService.signOut();
  Future<void> sendResetPasswordEmail(String email) => _authService.sendResetPasswordEmail(email);
}
