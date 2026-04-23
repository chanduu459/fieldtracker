import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/attendance_view_model.dart';
import '../../widgets/app_card.dart';

class EmployeeDashboardScreen extends ConsumerStatefulWidget {
  const EmployeeDashboardScreen({super.key});

  @override
  ConsumerState<EmployeeDashboardScreen> createState() => _EmployeeDashboardScreenState();
}

class _EmployeeDashboardScreenState extends ConsumerState<EmployeeDashboardScreen> {
  int _totalDays = 0;
  double _workedHours = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = ref.read(authViewModelProvider).value;
    if (user == null) return;
    final history = await ref.read(attendanceViewModelProvider.notifier).reports(userId: user.id);
    _totalDays = history.length;
    _workedHours = history.fold(0, (sum, e) => sum + (e.workHours ?? 0));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authViewModelProvider).value;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Hello, ${user?.name ?? 'Employee'}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text('Your personal attendance and location overview'),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 170,
                child: AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Attendance Days'),
                    const SizedBox(height: 8),
                    Text('$_totalDays', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  ]),
                ),
              ),
              SizedBox(
                width: 170,
                child: AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Worked Hours'),
                    const SizedBox(height: 8),
                    Text(_workedHours.toStringAsFixed(1), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
