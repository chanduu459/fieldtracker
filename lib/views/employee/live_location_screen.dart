import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/location_view_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/empty_state_view.dart';

class LiveLocationScreen extends ConsumerStatefulWidget {
  const LiveLocationScreen({super.key});

  @override
  ConsumerState<LiveLocationScreen> createState() => _LiveLocationScreenState();
}

class _LiveLocationScreenState extends ConsumerState<LiveLocationScreen> {
  @override
  void initState() {
    super.initState();
    final user = ref.read(authViewModelProvider).value;
    if (user != null) {
      Future.microtask(() async {
        await ref.read(locationViewModelProvider.notifier).ensurePermission();
        await ref.read(locationViewModelProvider.notifier).loadUserHistory(user.id);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authViewModelProvider).value;
    final locationState = ref.watch(locationViewModelProvider);

    if (user == null) return const EmptyStateView(message: 'User not available');

    final markers = locationState.history
        .take(40)
        .map(
          (e) => Marker(
            markerId: MarkerId(e.id),
            position: LatLng(e.latitude, e.longitude),
            infoWindow: InfoWindow(title: e.address ?? 'Saved location'),
          ),
        )
        .toSet();

    final center = locationState.lastSaved;

    return SafeArea(
      child: Column(
        children: [
          if ((locationState.error ?? '').isNotEmpty)
            Container(
              width: double.infinity,
              color: Colors.amber.shade100,
              padding: const EdgeInsets.all(10),
              child: Text(locationState.error!),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Save Current Location',
                    icon: Icons.my_location,
                    onPressed: () => ref.read(locationViewModelProvider.notifier).saveCurrentLocation(user.id),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: 'Start Live',
                    icon: Icons.play_arrow,
                    onPressed: () => ref.read(locationViewModelProvider.notifier).startLiveTracking(user.id),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: center == null
                ? const EmptyStateView(message: 'No location records yet. Save your first location.')
                : GoogleMap(
                    initialCameraPosition: CameraPosition(target: LatLng(center.latitude, center.longitude), zoom: 14),
                    markers: markers,
                    myLocationEnabled: true,
                  ),
          ),
        ],
      ),
    );
  }
}
