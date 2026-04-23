import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../models/employee_location.dart';
import '../../viewmodels/location_view_model.dart';
import '../../widgets/empty_state_view.dart';

class LiveTrackingMapScreen extends ConsumerStatefulWidget {
  const LiveTrackingMapScreen({super.key});

  @override
  ConsumerState<LiveTrackingMapScreen> createState() => _LiveTrackingMapScreenState();
}

class _LiveTrackingMapScreenState extends ConsumerState<LiveTrackingMapScreen> {
  bool _loading = true;
  List<EmployeeLocation> _locations = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _locations = await ref.read(locationViewModelProvider.notifier).loadAllLocations();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_locations.isEmpty) {
      return const EmptyStateView(message: 'No employee location updates found.');
    }

    final markers = _locations
        .map(
          (e) => Marker(
            markerId: MarkerId(e.id),
            position: LatLng(e.latitude, e.longitude),
            infoWindow: InfoWindow(title: e.userId, snippet: e.timestamp.toIso8601String()),
          ),
        )
        .toSet();

    final first = _locations.first;

    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(target: LatLng(first.latitude, first.longitude), zoom: 12),
          markers: markers,
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
        ),
        Positioned(
          right: 16,
          top: 16,
          child: FloatingActionButton.small(onPressed: _load, child: const Icon(Icons.refresh)),
        ),
      ],
    );
  }
}
