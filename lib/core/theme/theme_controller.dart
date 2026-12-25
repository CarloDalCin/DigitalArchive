import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// User-selectable appearance theme applied uniformly on Material 3 and Cupertino.
enum AppThemePreference {
  system('system'),
  light('light'),
  dark('dark');

  const AppThemePreference(this.storageValue);

  final String storageValue;

  static AppThemePreference fromStorageValue(String? raw) {
    return AppThemePreference.values.firstWhere(
      (t) => t.storageValue == raw,
      orElse: () => AppThemePreference.system,
    );
  }

  ThemeMode get materialThemeMode => switch (this) {
    AppThemePreference.system => ThemeMode.system,
    AppThemePreference.light => ThemeMode.light,
    AppThemePreference.dark => ThemeMode.dark,
  };

  Brightness? get cupertinoBrightness => switch (this) {
    AppThemePreference.system => null,
    AppThemePreference.light => Brightness.light,
    AppThemePreference.dark => Brightness.dark,
  };
}

/// Preference key used inside `app_preferences`.
const String kThemePreferenceKey = 'theme_override';
