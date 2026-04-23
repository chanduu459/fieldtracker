import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/date_utils.dart';
import '../../viewmodels/attendance_view_model.dart';
import '../../viewmodels/auth_view_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  bool _busy = true;
  String _status = 'Not checked in';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = ref.read(authViewModelProvider).value;
    if (user == null) return;
    final today = await ref.read(attendanceViewModelProvider.notifier).getToday(user.id);
    if (!mounted) return;

    setState(() {
      _busy = false;
      if (today == null) {
        _status = 'Not checked in';
      } else if (today.checkOut == null) {
        _status = 'Checked in at ${formatDateTime(today.checkIn!)}';
      } else {
        _status = 'Checked out at ${formatDateTime(today.checkOut!)}';
      }
    });
  }

  Future<void> _checkIn() async {
    final user = ref.read(authViewModelProvider).value;
    if (user == null) return;
    try {
      await ref.read(attendanceViewModelProvider.notifier).checkIn(user.id);
      await _load();
    } catch (e) {
      _show(e.toString());
    }
  }

  Future<void> _checkOut() async {
    final user = ref.read(authViewModelProvider).value;
    if (user == null) return;
    try {
      await ref.read(attendanceViewModelProvider.notifier).checkOut(user.id);
      await _load();
    } catch (e) {
      _show(e.toString());
    }
  }

  void _show(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (_busy) return const Center(child: CircularProgressIndicator());

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(child: Text(_status)),
            const SizedBox(height: 16),
            AppButton(label: 'Check In', icon: Icons.login, onPressed: _checkIn),
            const SizedBox(height: 12),
            AppButton(label: 'Check Out', icon: Icons.logout, onPressed: _checkOut),
          ],
        ),
      ),
    );
  }
}
