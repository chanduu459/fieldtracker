import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/app_providers.dart';
import '../models/dashboard_metrics.dart';

final adminDashboardProvider = FutureProvider<DashboardMetrics>((ref) {
  return ref.read(dashboardRepositoryProvider).adminMetrics();
});
