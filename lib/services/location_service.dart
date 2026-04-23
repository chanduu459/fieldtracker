import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/location_permission_state.dart';

class LocationService {
  Future<LocationPermissionState> ensureAccess() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const LocationPermissionState(
        locationEnabled: false,
        permissionGranted: false,
        isMock: false,
        message: 'Location service is disabled. Please enable GPS.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      await openAppSettings();
      return const LocationPermissionState(
        locationEnabled: true,
        permissionGranted: false,
        isMock: false,
        message: 'Location permission permanently denied. Opened settings.',
      );
    }

    if (permission == LocationPermission.denied) {
      return const LocationPermissionState(
        locationEnabled: true,
        permissionGranted: false,
        isMock: false,
        message: 'Location permission is required for attendance tracking.',
      );
    }

    return const LocationPermissionState(
      locationEnabled: true,
      permissionGranted: true,
      isMock: false,
      message: 'Location access granted.',
    );
  }

  Future<Position> currentPosition() {
    return Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
  }

  Stream<Position> positionStream({Duration interval = const Duration(minutes: 3)}) {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 10,
        timeLimit: interval,
      ),
    );
  }

  Future<void> openDeviceLocationSettings() async {
    await Geolocator.openLocationSettings();
  }
}
