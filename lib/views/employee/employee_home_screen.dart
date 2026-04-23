import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'attendance_screen.dart';
import 'employee_dashboard_screen.dart';
import 'live_location_screen.dart';
import '../../viewmodels/auth_view_model.dart';

class EmployeeHomeScreen extends ConsumerStatefulWidget {
  const EmployeeHomeScreen({super.key});

  @override
  ConsumerState<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends ConsumerState<EmployeeHomeScreen> {
  int _index = 0;

  final _pages = const [
    EmployeeDashboardScreen(),
    AttendanceScreen(),
    LiveLocationScreen(),
  ];

  final _titles = const ['Employee Dashboard', 'Attendance', 'Live Tracking'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => ref.read(authViewModelProvider.notifier).signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.how_to_reg_outlined), label: 'Attendance'),
          NavigationDestination(icon: Icon(Icons.location_on_outlined), label: 'Tracking'),
        ],
      ),
    );
  }
}
