import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:workmanager/workmanager.dart';

import '../core/config/supabase_config.dart';
import '../core/constants/app_constants.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != AppConstants.backgroundLocationTask) {
      return true;
    }

    try {
      final config = resolveSupabaseConfig(inputData: inputData);

      if (config == null) {
        return true;
      }

      await Supabase.initialize(url: config.url, anonKey: config.anonKey);
      final client = Supabase.instance.client;

      final user = client.auth.currentUser;
      if (user == null) {
        return true;
      }

      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return true;
      }

      final position = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));

      await client.from(AppConstants.locationsTable).insert({
        'user_id': user.id,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'address': 'Auto background update',
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (_) {
      return true;
    }

    return true;
  });
}
