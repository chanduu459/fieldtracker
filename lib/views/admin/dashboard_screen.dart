import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../viewmodels/dashboard_view_model.dart';
import '../../widgets/app_card.dart';
import '../../widgets/error_state_view.dart';
import '../../widgets/loading_view.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsState = ref.watch(adminDashboardProvider);

    return metricsState.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorStateView(message: e.toString()),
      data: (metrics) {
        final values = [
          metrics.totalEmployees.toDouble(),
          metrics.presentToday.toDouble(),
          metrics.absentToday.toDouble(),
          metrics.lateCheckIns.toDouble(),
          metrics.activeEmployees.toDouble(),
        ];
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _metric('Total Employees', metrics.totalEmployees, Icons.groups_2_outlined),
                  _metric('Present Today', metrics.presentToday, Icons.check_circle_outline),
                  _metric('Absent Today', metrics.absentToday, Icons.cancel_outlined),
                  _metric('Late Check-ins', metrics.lateCheckIns, Icons.timer_outlined),
                  _metric('Active Employees', metrics.activeEmployees, Icons.bolt_outlined),
                ],
              ),
              const SizedBox(height: 20),
              AppCard(
                child: SizedBox(
                  height: 240,
                  child: BarChart(
                    BarChartData(
                      barGroups: List.generate(values.length, (i) {
                        return BarChartGroupData(
                          x: i,
                          barRods: [BarChartRodData(toY: values[i], width: 22)],
                        );
                      }),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _metric(String title, int count, IconData icon) {
    return SizedBox(
      width: 170,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon),
            const SizedBox(height: 10),
            Text('$count', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            Text(title),
          ],
        ),
      ),
    );
  }
}
