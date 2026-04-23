import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConfig {
  const SupabaseConfig({required this.url, required this.anonKey});

  final String url;
  final String anonKey;
}

SupabaseConfig? resolveSupabaseConfig({Map<String, dynamic>? inputData}) {
  const definedUrl = String.fromEnvironment('SUPABASE_URL');
  const definedAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  final inputUrl = (inputData?['supabaseUrl'] as String?)?.trim() ?? '';
  final inputAnonKey = (inputData?['supabaseAnonKey'] as String?)?.trim() ?? '';

  final envUrl = dotenv.isInitialized ? (dotenv.maybeGet('SUPABASE_URL')?.trim() ?? '') : '';
  final envAnonKey = dotenv.isInitialized ? (dotenv.maybeGet('SUPABASE_ANON_KEY')?.trim() ?? '') : '';

  final resolvedUrl = _firstNonEmpty(definedUrl, inputUrl, envUrl);
  final resolvedAnonKey = _firstNonEmpty(definedAnonKey, inputAnonKey, envAnonKey);

  if (resolvedUrl == null || resolvedAnonKey == null) {
    return null;
  }

  return SupabaseConfig(url: resolvedUrl, anonKey: resolvedAnonKey);
}

String? _firstNonEmpty(String first, String second, String third) {
  if (first.isNotEmpty) return first;
  if (second.isNotEmpty) return second;
  if (third.isNotEmpty) return third;
  return null;
}