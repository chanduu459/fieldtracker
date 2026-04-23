import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../viewmodels/auth_view_model.dart';
import '../../views/admin/admin_home_screen.dart';
import '../../views/auth/login_screen.dart';
import '../../views/employee/employee_home_screen.dart';
import '../../views/splash_screen.dart';

class RootGate extends ConsumerWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authViewModelProvider);

    return authState.when(
      loading: () => const SplashScreen(),
      error: (error, _) => Scaffold(body: Center(child: Text(error.toString()))),
      data: (user) {
        if (user == null) {
          return const LoginScreen();
        }
        if (user.isAdmin) {
          return const AdminHomeScreen();
        }
        return const EmployeeHomeScreen();
      },
    );
  }
}
