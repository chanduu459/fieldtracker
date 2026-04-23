import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/app_providers.dart';
import '../models/app_user.dart';

class EmployeeManagementViewModel extends StateNotifier<AsyncValue<List<AppUser>>> {
  EmployeeManagementViewModel(this.ref) : super(const AsyncValue.loading()) {
    fetch();
  }

  final Ref ref;

  Future<void> fetch() async {
    state = const AsyncValue.loading();
    try {
      final employees = await ref.read(userRepositoryProvider).getEmployees();
      state = AsyncValue.data(employees);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createEmployee({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    await ref
        .read(userRepositoryProvider)
        .createEmployee(name: name, email: email, phone: phone, password: password, active: true);
    await fetch();
  }

  Future<void> updateEmployee({
    required String id,
    required String name,
    required String email,
    required String phone,
    required bool active,
  }) async {
    await ref.read(userRepositoryProvider).updateEmployee(
      id: id,
      name: name,
      email: email,
      phone: phone,
      active: active,
    );
    await fetch();
  }

  Future<void> toggleActive(String id, bool active) async {
    await ref.read(userRepositoryProvider).setEmployeeActiveStatus(id, active);
    await fetch();
  }

  Future<void> deleteEmployee(String id) async {
    await ref.read(userRepositoryProvider).deleteEmployee(id);
    await fetch();
  }
}

final employeeManagementViewModelProvider =
    StateNotifierProvider<EmployeeManagementViewModel, AsyncValue<List<AppUser>>>((ref) {
  return EmployeeManagementViewModel(ref);
});
