import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_constants.dart';
import '../models/employee_location.dart';

class LocationRepository {
  LocationRepository(this._client);

  final SupabaseClient _client;

  Future<void> saveLocation({
    required String userId,
    required double latitude,
    required double longitude,
    String? address,
    required DateTime timestamp,
  }) async {
    await _client.from(AppConstants.locationsTable).insert({
      'user_id': userId,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'timestamp': timestamp.toUtc().toIso8601String(),
    });
  }

  Future<List<EmployeeLocation>> getUserLocations(String userId) async {
    final result = await _client
        .from(AppConstants.locationsTable)
        .select()
        .eq('user_id', userId)
        .order('timestamp', ascending: false)
        .limit(200);
    return result.map((e) => EmployeeLocation.fromMap(e)).toList();
  }

  Future<List<EmployeeLocation>> getAllLocations() async {
    final result = await _client
        .from(AppConstants.locationsTable)
        .select()
        .order('timestamp', ascending: false)
        .limit(500);
    return result.map((e) => EmployeeLocation.fromMap(e)).toList();
  }
}
