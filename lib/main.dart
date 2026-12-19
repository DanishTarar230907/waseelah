import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/constants/app_config.dart';
import 'core/di/composition_root.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/setup_required_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = await AppConfig.load();

  // Keep the app runnable even before the backend is configured: show setup help instead of crashing.
  if (!config.isConfigured) {
    runApp(MaterialApp(debugShowCheckedModeBanner: false, theme: AppTheme.light(), home: const SetupRequiredPage()));
    return;
  }

  // ignore: deprecated_member_use -- the legacy anon JWT key is still what the Supabase dashboard shows by default
  await Supabase.initialize(url: config.supabaseUrl, anonKey: config.supabaseAnonKey);
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)], child: const WaseelahApp()));
}
