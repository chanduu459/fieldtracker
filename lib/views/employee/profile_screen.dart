import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/profile_view_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authViewModelProvider).value;
    if (user == null) {
      return const Center(child: Text('No user data'));
    }

    if (!_initialized) {
      _name.text = user.name;
      _phone.text = user.phone ?? '';
      _initialized = true;
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 42)),
            const SizedBox(height: 16),
            AppTextField(controller: _name, label: 'Name'),
            const SizedBox(height: 12),
            AppTextField(controller: _phone, label: 'Phone'),
            const SizedBox(height: 12),
            AppButton(
              label: 'Update Profile',
              onPressed: () async {
                await ref
                    .read(profileViewModelProvider.notifier)
                    .updateProfile(id: user.id, name: _name.text.trim(), phone: _phone.text.trim());
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
                await ref.read(authViewModelProvider.notifier).refresh();
              },
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Logout',
              icon: Icons.logout,
              onPressed: () => ref.read(authViewModelProvider.notifier).signOut(),
            ),
          ],
        ),
      ),
    );
  }
}
