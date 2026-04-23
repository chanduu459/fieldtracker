import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/app_providers.dart';
import '../models/app_user.dart';

class AuthViewModel extends StateNotifier<AsyncValue<AppUser?>> {
  AuthViewModel(this.ref) : super(const AsyncValue.loading()) {
    _loadUser();
  }

  final Ref ref;

  Future<void> _loadUser() async {
    try {
      final authUser = ref.read(authServiceProvider).currentAuthUser;
      if (authUser == null) {
        state = const AsyncValue.data(null);
        return;
      }

      final profile = await ref.read(userRepositoryProvider).getById(authUser.id);
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() => _loadUser();

  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(authRepositoryProvider).signIn(email, password);
      await _loadUser();
    } catch (authError, authStack) {
      try {
        final employee = await ref
            .read(userRepositoryProvider)
            .getEmployeeByCredentials(email: email.trim(), password: password.trim());

        if (employee != null) {
          state = AsyncValue.data(employee);
          return;
        }

        state = AsyncValue.error(authError, authStack);
      } catch (fallbackError, fallbackStack) {
        state = AsyncValue.error(fallbackError, fallbackStack);
      }
    }
  }

  Future<void> forgotPassword(String email) => ref.read(authRepositoryProvider).sendResetPasswordEmail(email);

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncValue.data(null);
  }
}

final authViewModelProvider = StateNotifierProvider<AuthViewModel, AsyncValue<AppUser?>>((ref) {
  return AuthViewModel(ref);
});
