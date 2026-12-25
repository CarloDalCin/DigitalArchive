import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/core_database.dart';

/// User-selectable app language preference persisted in [CoreDatabase].
enum AppLocalePreference {
  system('system', null),
  italian('it', Locale('it')),
  english('en', Locale('en'));

  const AppLocalePreference(this.storageValue, this.locale);

  final String storageValue;
  final Locale? locale;

  static AppLocalePreference fromStorageValue(String? raw) {
    return AppLocalePreference.values.firstWhere(
      (p) => p.storageValue == raw,
      orElse: () => AppLocalePreference.system,
    );
  }
}

/// Preference key used inside `app_preferences`.
const String kLocalePreferenceKey = 'locale_override';

/// Supported core app locales.
const List<Locale> kSupportedAppLocales = [
  Locale('en'),
  Locale('it'),
];

/// Resolves the effective [Locale] given a user preference and the OS/platform locale.
Locale resolveEffectiveLocale(
  AppLocalePreference preference,
  Locale platformLocale,
) {
  if (preference.locale != null) {
    return preference.locale!;
  }
  for (final supported in kSupportedAppLocales) {
    if (supported.languageCode.toLowerCase() ==
        platformLocale.languageCode.toLowerCase()) {
      return supported;
    }
  }
  return const Locale('en');
}

/// Riverpod notifier managing [AppLocalePreference] backed by [CoreDatabase].
class LocalePreferenceController extends Notifier<AppLocalePreference> {
  LocalePreferenceController({
    required this.coreDatabase,
    required this.initialPreference,
  });

  final CoreDatabase coreDatabase;
  final AppLocalePreference initialPreference;

  @override
  AppLocalePreference build() => initialPreference;

  Future<void> setPreference(AppLocalePreference preference) async {
    state = preference;
    await coreDatabase.setPreference(
      kLocalePreferenceKey,
      preference.storageValue,
    );
  }
}
