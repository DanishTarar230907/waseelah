import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/composition_root.dart';

/// English / Urdu (RTL) switch, persisted in SharedPreferences.
final localeProvider = NotifierProvider<LocaleController, Locale>(LocaleController.new);

class LocaleController extends Notifier<Locale> {
  static const _key = 'pref.locale';

  @override
  Locale build() => Locale(ref.read(sharedPreferencesProvider).getString(_key) ?? 'en');

  Future<void> toggle() async {
    final next = state.languageCode == 'en' ? const Locale('ur') : const Locale('en');
    state = next;
    await ref.read(sharedPreferencesProvider).setString(_key, next.languageCode);
  }
}
