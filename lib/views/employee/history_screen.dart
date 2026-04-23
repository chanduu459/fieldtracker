import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/date_utils.dart';
import '../../viewmodels/attendance_view_model.dart';
import '../../viewmodels/auth_view_model.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_state_view.dart';
import '../../widgets/loading_view.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    final user = ref.read(authViewModelProvider).value;
    if (user != null) {
      Future.microtask(() => ref.read(attendanceViewModelProvider.notifier).loadHistory(user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final historyState = ref.watch(attendanceViewModelProvider);

    return historyState.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorStateView(message: e.toString()),
      data: (history) {
        if (history.isEmpty) {
          return const EmptyStateView(message: 'No attendance history available yet.');
        }

        return ListView.builder(
          itemCount: history.length,
          itemBuilder: (_, i) {
            final item = history[i];
            return ListTile(
              title: Text(formatDate(item.date)),
              subtitle: Text('In: ${item.checkIn == null ? '-' : formatDateTime(item.checkIn!)}\nOut: ${item.checkOut == null ? '-' : formatDateTime(item.checkOut!)}'),
              trailing: Text(item.workHours?.toStringAsFixed(2) ?? '-'),
            );
          },
        );
      },
    );
  }
}
