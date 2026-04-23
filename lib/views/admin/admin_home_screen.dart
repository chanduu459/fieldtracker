import 'package:flutter/material.dart';

import 'attendance_reports_screen.dart';
import 'dashboard_screen.dart';
import 'employee_list_screen.dart';
import 'live_tracking_map_screen.dart';
import 'settings_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _index = 0;

  final _pages = const [
    AdminDashboardScreen(),
    EmployeeListScreen(),
    AttendanceReportsScreen(),
    LiveTrackingMapScreen(),
    AdminSettingsScreen(),
  ];

  final _titles = const ['Dashboard', 'Employees', 'Attendance Reports', 'Live Tracking', 'Settings'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.group_outlined), label: 'Employees'),
          NavigationDestination(icon: Icon(Icons.event_note_outlined), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.location_on_outlined), label: 'Tracking'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}
