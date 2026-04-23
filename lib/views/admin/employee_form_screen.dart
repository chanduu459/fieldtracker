import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/app_user.dart';
import '../../viewmodels/employee_management_view_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class EmployeeFormScreen extends ConsumerStatefulWidget {
  const EmployeeFormScreen({super.key, this.employee});

  final AppUser? employee;

  @override
  ConsumerState<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends ConsumerState<EmployeeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _name;
  late TextEditingController _email;
  late TextEditingController _phone;
  late TextEditingController _password;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.employee?.name ?? '');
    _email = TextEditingController(text: widget.employee?.email ?? '');
    _phone = TextEditingController(text: widget.employee?.phone ?? '');
    _password = TextEditingController();
    _active = widget.employee?.active ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final vm = ref.read(employeeManagementViewModelProvider.notifier);
    if (widget.employee == null) {
      await vm.createEmployee(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        password: _password.text,
      );
    } else {
      await vm.updateEmployee(
        id: widget.employee!.id,
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        active: _active,
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.employee == null ? 'Add Employee' : 'Edit Employee')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(controller: _name, label: 'Name', validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              AppTextField(
                controller: _email,
                label: 'Email',
                validator: (v) => (v == null || !v.contains('@')) ? 'Valid email required' : null,
              ),
              const SizedBox(height: 12),
              AppTextField(controller: _phone, label: 'Phone', validator: (v) => v!.isEmpty ? 'Required' : null),
              if (widget.employee == null) ...[
                const SizedBox(height: 12),
                AppTextField(
                  controller: _password,
                  label: 'Password',
                  obscureText: true,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    if (v.length < 6) return 'Minimum 6 characters';
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Active employee'),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
              const SizedBox(height: 16),
              AppButton(label: 'Save Employee', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
