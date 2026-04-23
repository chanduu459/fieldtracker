import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:workmanager/workmanager.dart';

import 'app.dart';
import 'core/config/supabase_config.dart';
import 'services/location_background_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _loadDotEnv();

  final config = resolveSupabaseConfig();

  if (config == null) {
    runApp(const MissingConfigApp());
    return;
  }

  await Supabase.initialize(url: config.url, anonKey: config.anonKey);
  if (!kIsWeb) {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  }

  runApp(const ProviderScope(child: FieldTrackerApp()));
}

Future<void> _loadDotEnv() async {
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // Keep startup resilient when .env is unavailable (e.g. CI or prod builds).
  }
}

class MissingConfigApp extends StatelessWidget {
  const MissingConfigApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Missing Supabase configuration. Add SUPABASE_URL and SUPABASE_ANON_KEY to .env or pass them with --dart-define.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
