import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user.dart';

class UserRepository {
  UserRepository(this._client);

  final SupabaseClient _client;

  Future<AppUser?> getEmployeeByCredentials({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _client.rpc('employee_login', params: {'p_email': email, 'p_password': password});
      final row = _extractFirstRow(result);
      if (row != null) {
        return AppUser.fromMap(row);
      }
    } catch (_) {
      // Fallback for setups that have not yet added the employee_login RPC.
    }

    final result = await _client
        .from(AppConstants.employeesTable)
        .select()
        .eq('email', email)
        .eq('password', password)
        .eq('role', 'employee')
        .eq('active', true)
        .maybeSingle();

    if (result == null) return null;
    return AppUser.fromMap(result);
  }

  Map<String, dynamic>? _extractFirstRow(dynamic result) {
    if (result == null) return null;
    if (result is List && result.isNotEmpty && result.first is Map) {
      return Map<String, dynamic>.from(result.first as Map);
    }
    if (result is Map) {
      return Map<String, dynamic>.from(result);
    }
    return null;
  }

  Future<AppUser?> getById(String id) async {
    final result = await _client.from(AppConstants.usersTable).select().eq('id', id).maybeSingle();
    if (result == null) return null;
    return AppUser.fromMap(result);
  }

  Future<List<AppUser>> getEmployees() async {
    final result = await _client
        .from(AppConstants.employeesTable)
        .select()
        .eq('role', 'employee')
        .order('created_at', ascending: false);

    return result.map((e) => AppUser.fromMap(e)).toList();
  }

  Future<void> createEmployee({
    required String name,
    required String email,
    required String phone,
    required String password,
    required bool active,
  }) async {
    await _client.from(AppConstants.employeesTable).insert({
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
      'role': 'employee',
      'active': active,
    });
  }

  Future<void> updateEmployee({
    required String id,
    required String name,
    required String email,
    required String phone,
    required bool active,
  }) async {
    await _client.from(AppConstants.employeesTable).update({
      'name': name,
      'email': email,
      'phone': phone,
      'active': active,
    }).eq('id', id);
  }

  Future<void> updateUserProfile({
    required String id,
    required String name,
    required String phone,
  }) async {
    await _client.from(AppConstants.usersTable).update({'name': name, 'phone': phone}).eq('id', id);
  }

  Future<void> deleteEmployee(String id) async {
    await _client.from(AppConstants.employeesTable).delete().eq('id', id);
  }

  Future<void> setEmployeeActiveStatus(String id, bool active) async {
    await _client.from(AppConstants.employeesTable).update({'active': active}).eq('id', id);
  }
}
