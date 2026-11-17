import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeKey = 'themeMode';
const _languageKey = 'language';

class AppSettings {
  const AppSettings({this.themeMode = ThemeMode.system, this.language = 'nl'});

  final ThemeMode themeMode;
  final String language;

  Locale get locale => Locale(language);

  AppSettings copyWith({ThemeMode? themeMode, String? language}) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    language: language ?? this.language,
  );
}

/// Preferences are stored on the device only; they are personal, not per household.
class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return AppSettings(
      themeMode:
          ThemeMode.values.asNameMap()[prefs.getString(_themeKey)] ??
          ThemeMode.system,
      language: prefs.getString(_languageKey) ?? 'nl',
    );
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    ref.read(sharedPreferencesProvider).setString(_themeKey, mode.name);
  }

  void setLanguage(String language) {
    state = state.copyWith(language: language);
    ref.read(sharedPreferencesProvider).setString(_languageKey, language);
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in main()'),
);

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
