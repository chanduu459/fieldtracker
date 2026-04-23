import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';
import '../models/dashboard_metrics.dart';

class DashboardRepository {
  DashboardRepository(this._client);

  final SupabaseClient _client;

  Future<DashboardMetrics> adminMetrics() async {
    final today = ymd(DateTime.now());

    final employees = await _client.from(AppConstants.employeesTable).select('id,active').eq('role', 'employee');
    final attendance = await _client.from(AppConstants.attendanceTable).select('status,check_in').eq('date', today);

    final totalEmployees = employees.length;
    final activeEmployees = employees.where((e) => e['active'] == true).length;
    final presentToday = attendance.where((e) => (e['status'] as String?) == 'present').length;
    final absentToday = totalEmployees - presentToday;
    final lateCheckIns = attendance.where((e) {
      final checkIn = DateTime.tryParse((e['check_in'] ?? '').toString());
      return checkIn != null && checkIn.hour >= 10;
    }).length;

    return DashboardMetrics(
      totalEmployees: totalEmployees,
      presentToday: absentToday < 0 ? 0 : presentToday,
      absentToday: absentToday < 0 ? 0 : absentToday,
      lateCheckIns: lateCheckIns,
      activeEmployees: activeEmployees,
    );
  }
}
