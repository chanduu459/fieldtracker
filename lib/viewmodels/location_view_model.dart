import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:workmanager/workmanager.dart';

import '../core/config/supabase_config.dart';
import '../core/constants/app_constants.dart';
import '../core/providers/app_providers.dart';
import '../models/employee_location.dart';
import '../models/location_permission_state.dart';

class LocationViewState {
  const LocationViewState({
    required this.loading,
    this.permission,
    this.lastSaved,
    this.error,
    this.history = const [],
  });

  final bool loading;
  final LocationPermissionState? permission;
  final EmployeeLocation? lastSaved;
  final String? error;
  final List<EmployeeLocation> history;

  LocationViewState copyWith({
    bool? loading,
    LocationPermissionState? permission,
    EmployeeLocation? lastSaved,
    String? error,
    List<EmployeeLocation>? history,
  }) {
    return LocationViewState(
      loading: loading ?? this.loading,
      permission: permission ?? this.permission,
      lastSaved: lastSaved ?? this.lastSaved,
      error: error,
      history: history ?? this.history,
    );
  }
}

class LocationViewModel extends StateNotifier<LocationViewState> {
  LocationViewModel(this.ref) : super(const LocationViewState(loading: false));

  final Ref ref;
  StreamSubscription<Position>? _streamSubscription;

  Future<void> ensurePermission() async {
    state = state.copyWith(loading: true, error: null);
    final permission = await ref.read(locationServiceProvider).ensureAccess();
    state = state.copyWith(loading: false, permission: permission, error: permission.message);
  }

  Future<void> startLiveTracking(String userId) async {
    await ensurePermission();
    if (!(state.permission?.ok ?? false)) {
      return;
    }

    if (!kIsWeb) {
      final config = resolveSupabaseConfig();

      await Workmanager().registerPeriodicTask(
        'fieldtracker-$userId',
        AppConstants.backgroundLocationTask,
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
        inputData: config == null
            ? null
            : {
                'supabaseUrl': config.url,
                'supabaseAnonKey': config.anonKey,
              },
      );
    }

    _streamSubscription?.cancel();
    _streamSubscription = ref.read(locationServiceProvider).positionStream().listen((position) async {
      if (position.isMocked) {
        state = state.copyWith(error: 'Mock location detected. Please disable fake GPS tools.');
        return;
      }
      await ref.read(locationRepositoryProvider).saveLocation(
            userId: userId,
            latitude: position.latitude,
            longitude: position.longitude,
            address: 'Live update',
            timestamp: DateTime.now(),
          );
      await loadUserHistory(userId);
    });
  }

  Future<void> stopLiveTracking() async {
    await _streamSubscription?.cancel();
    _streamSubscription = null;
    if (!kIsWeb) {
      await Workmanager().cancelByUniqueName(AppConstants.backgroundLocationTask);
    }
  }

  Future<void> saveCurrentLocation(String userId) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final position = await ref.read(locationServiceProvider).currentPosition();
      if (position.isMocked) {
        state = state.copyWith(loading: false, error: 'Mock location detected.');
        return;
      }

      await ref.read(locationRepositoryProvider).saveLocation(
            userId: userId,
            latitude: position.latitude,
            longitude: position.longitude,
            address: 'Manual update',
            timestamp: DateTime.now(),
          );
      await loadUserHistory(userId);
      state = state.copyWith(loading: false, error: null);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> loadUserHistory(String userId) async {
    final history = await ref.read(locationRepositoryProvider).getUserLocations(userId);
    final last = history.isEmpty ? null : history.first;
    state = state.copyWith(history: history, lastSaved: last);
  }

  Future<List<EmployeeLocation>> loadAllLocations() => ref.read(locationRepositoryProvider).getAllLocations();

  @override
  void dispose() {
    _streamSubscription?.cancel();
    super.dispose();
  }
}

final locationViewModelProvider = StateNotifierProvider<LocationViewModel, LocationViewState>((ref) {
  return LocationViewModel(ref);
});
