import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/app_providers.dart';

class ProfileViewModel extends StateNotifier<AsyncValue<void>> {
  ProfileViewModel(this.ref) : super(const AsyncValue.data(null));

  final Ref ref;

  Future<void> updateProfile({required String id, required String name, required String phone}) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(userRepositoryProvider).updateUserProfile(id: id, name: name, phone: phone);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final profileViewModelProvider = StateNotifierProvider<ProfileViewModel, AsyncValue<void>>((ref) {
  return ProfileViewModel(ref);
});
