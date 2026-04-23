import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/date_utils.dart';
import '../../models/attendance_record.dart';
import '../../viewmodels/attendance_view_model.dart';
import '../../widgets/empty_state_view.dart';

class AttendanceReportsScreen extends ConsumerStatefulWidget {
  const AttendanceReportsScreen({super.key});

  @override
  ConsumerState<AttendanceReportsScreen> createState() => _AttendanceReportsScreenState();
}

class _AttendanceReportsScreenState extends ConsumerState<AttendanceReportsScreen> {
  DateTime? _date;
  String _status = '';
  List<AttendanceRecord> _records = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    _records = await ref.read(attendanceViewModelProvider.notifier).reports(date: _date, status: _status.isEmpty ? null : _status);
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    DropdownMenuItem(value: '', child: Text('All')),
                    DropdownMenuItem(value: 'present', child: Text('Present')),
                    DropdownMenuItem(value: 'absent', child: Text('Absent')),
                    DropdownMenuItem(value: 'late', child: Text('Late')),
                  ],
                  onChanged: (v) => setState(() => _status = v ?? ''),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () async {
                  final selected = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    initialDate: _date ?? DateTime.now(),
                  );
                  if (selected != null) {
                    setState(() => _date = selected);
                  }
                },
                child: Text(_date == null ? 'Select Date' : formatDate(_date!)),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: _fetch, child: const Text('Apply')),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _records.isEmpty
                  ? const EmptyStateView(message: 'No reports found for selected filters.')
                  : ListView.builder(
                      itemCount: _records.length,
                      itemBuilder: (_, i) {
                        final r = _records[i];
                        return ListTile(
                          title: Text('${formatDate(r.date)} • ${r.status.toUpperCase()}'),
                          subtitle: Text(
                            'Check in: ${r.checkIn == null ? '-' : formatDateTime(r.checkIn!)}\nCheck out: ${r.checkOut == null ? '-' : formatDateTime(r.checkOut!)}',
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
