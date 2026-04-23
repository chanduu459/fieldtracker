import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/app_user.dart';
import '../../viewmodels/employee_management_view_model.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_state_view.dart';
import '../../widgets/loading_view.dart';
import 'employee_form_screen.dart';

class EmployeeListScreen extends ConsumerWidget {
  const EmployeeListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employeesState = ref.watch(employeeManagementViewModelProvider);

    return employeesState.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorStateView(message: e.toString()),
      data: (employees) {
        return Scaffold(
          body: employees.isEmpty
              ? const EmptyStateView(message: 'No employees found. Create your first employee.')
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: employees.length,
                  itemBuilder: (_, i) => _tile(context, ref, employees[i]),
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EmployeeFormScreen()));
            },
            label: const Text('Add Employee'),
            icon: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _tile(BuildContext context, WidgetRef ref, AppUser employee) {
    return Card(
      child: ListTile(
        title: Text(employee.name),
        subtitle: Text('${employee.email}\n${employee.phone ?? '-'}'),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'edit') {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => EmployeeFormScreen(employee: employee)));
            }
            if (value == 'toggle') {
              await ref.read(employeeManagementViewModelProvider.notifier).toggleActive(employee.id, !employee.active);
            }
            if (value == 'delete') {
              await ref.read(employeeManagementViewModelProvider.notifier).deleteEmployee(employee.id);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'toggle', child: Text(employee.active ? 'Deactivate' : 'Activate')),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}
