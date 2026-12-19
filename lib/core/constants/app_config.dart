import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Runtime configuration read from the bundled `.env` file (never hard-coded, never committed).
final class AppConfig {
  const AppConfig({required this.supabaseUrl, required this.supabaseAnonKey});

  final String supabaseUrl;
  final String supabaseAnonKey;

  static const _placeholderUrl = 'YOUR-PROJECT-REF';
  static const _placeholderKey = 'YOUR-ANON-PUBLIC-KEY';

  bool get isConfigured =>
      supabaseUrl.startsWith('http') &&
      !supabaseUrl.contains(_placeholderUrl) &&
      supabaseAnonKey.isNotEmpty &&
      supabaseAnonKey != _placeholderKey;

  /// Loads `.env`; a missing or placeholder file yields an unconfigured config so the app can show setup help instead of crashing.
  static Future<AppConfig> load() async {
    try {
      await dotenv.load();
    } catch (_) {
      return const AppConfig(supabaseUrl: '', supabaseAnonKey: '');
    }
    return AppConfig(
      supabaseUrl: dotenv.maybeGet('SUPABASE_URL')?.trim() ?? '',
      supabaseAnonKey: dotenv.maybeGet('SUPABASE_ANON_KEY')?.trim() ?? '',
    );
  }
}
