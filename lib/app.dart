import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/view/root_gate.dart';

class FieldTrackerApp extends ConsumerWidget {
  const FieldTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'FieldTracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const RootGate(),
    );
  }
}
