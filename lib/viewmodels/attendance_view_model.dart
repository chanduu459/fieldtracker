import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/app_providers.dart';
import '../models/attendance_record.dart';

class AttendanceViewModel extends StateNotifier<AsyncValue<List<AttendanceRecord>>> {
  AttendanceViewModel(this.ref) : super(const AsyncValue.loading());

  final Ref ref;

  Future<void> loadHistory(String userId) async {
    state = const AsyncValue.loading();
    try {
      final data = await ref.read(attendanceRepositoryProvider).history(userId);
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<AttendanceRecord?> getToday(String userId) {
    return ref.read(attendanceRepositoryProvider).getTodayRecord(userId);
  }

  Future<void> checkIn(String userId) => ref.read(attendanceRepositoryProvider).checkIn(userId);
  Future<void> checkOut(String userId) => ref.read(attendanceRepositoryProvider).checkOut(userId);

  Future<List<AttendanceRecord>> reports({String? userId, DateTime? date, String? status}) {
    return ref.read(attendanceRepositoryProvider).allReports(userId: userId, date: date, status: status);
  }
}

final attendanceViewModelProvider =
    StateNotifierProvider<AttendanceViewModel, AsyncValue<List<AttendanceRecord>>>((ref) {
  return AttendanceViewModel(ref);
});
