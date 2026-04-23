import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';
import '../models/attendance_record.dart';

class AttendanceRepository {
  AttendanceRepository(this._client);

  final SupabaseClient _client;

  Future<AttendanceRecord?> getTodayRecord(String userId) async {
    final today = ymd(DateTime.now());
    final result = await _client
        .from(AppConstants.attendanceTable)
        .select()
        .eq('user_id', userId)
        .eq('date', today)
        .maybeSingle();

    if (result == null) return null;
    return AttendanceRecord.fromMap(result);
  }

  Future<void> checkIn(String userId, {String status = 'present'}) async {
    final existing = await getTodayRecord(userId);
    if (existing != null) {
      throw Exception('Already checked in for today.');
    }

    await _client.from(AppConstants.attendanceTable).insert({
      'user_id': userId,
      'date': ymd(DateTime.now()),
      'check_in': DateTime.now().toUtc().toIso8601String(),
      'status': status,
    });
  }

  Future<void> checkOut(String userId) async {
    final today = ymd(DateTime.now());
    final existing = await getTodayRecord(userId);

    if (existing == null) {
      throw Exception('Please check in first.');
    }

    if (existing.checkOut != null) {
      throw Exception('Already checked out today.');
    }

    final checkOut = DateTime.now();
    final checkIn = existing.checkIn ?? checkOut;
    final workHours = checkOut.difference(checkIn).inMinutes / 60;

    await _client.from(AppConstants.attendanceTable).update({
      'check_out': checkOut.toUtc().toIso8601String(),
      'work_hours': workHours,
    }).eq('user_id', userId).eq('date', today);
  }

  Future<List<AttendanceRecord>> history(String userId) async {
    final result = await _client
        .from(AppConstants.attendanceTable)
        .select()
        .eq('user_id', userId)
        .order('date', ascending: false);
    return result.map((e) => AttendanceRecord.fromMap(e)).toList();
  }

  Future<List<AttendanceRecord>> allReports({String? userId, DateTime? date, String? status}) async {
    PostgrestFilterBuilder query = _client.from(AppConstants.attendanceTable).select();

    if (userId != null && userId.isNotEmpty) {
      query = query.eq('user_id', userId);
    }
    if (date != null) {
      query = query.eq('date', ymd(date));
    }
    if (status != null && status.isNotEmpty) {
      query = query.eq('status', status);
    }

    final result = await query.order('date', ascending: false);
    return result.map((e) => AttendanceRecord.fromMap(e)).toList();
  }
}
