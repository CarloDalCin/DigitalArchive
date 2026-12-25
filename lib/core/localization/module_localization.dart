import 'dart:ui';

/// Contract implemented by each [CollectionModule] to supply its own translations
/// and allow third-party language packs to register additional locales at runtime.
abstract interface class ModuleLocalizationProvider {
  /// Default language of the module when neither the active locale nor English matches.
  Locale get baseLocale;

  /// All locales currently registered by this module.
  Set<Locale> get supportedLocales;

  /// Returns the localized string for [key] in [locale], or `null` if missing.
  String? lookup(Locale locale, String key);

  /// Registers or overrides translations for [locale] at runtime.
  void registerTranslations(Locale locale, Map<String, String> entries);
}

/// Reusable in-memory implementation of [ModuleLocalizationProvider].
class MapModuleLocalizationProvider implements ModuleLocalizationProvider {
  MapModuleLocalizationProvider({
    required this.baseLocale,
    Map<Locale, Map<String, String>> initialTranslations = const {},
  }) : _translations = {} {
    initialTranslations.forEach((locale, entries) {
      registerTranslations(locale, entries);
    });
  }

  @override
  final Locale baseLocale;

  final Map<String, Map<String, String>> _translations;
  final Map<String, Locale> _localesByTag = {};

  static String normalizeTag(Locale locale) {
    final country = locale.countryCode;
    if (country != null && country.isNotEmpty) {
      return '${locale.languageCode.toLowerCase()}_${country.toUpperCase()}';
    }
    return locale.languageCode.toLowerCase();
  }

  @override
  Set<Locale> get supportedLocales => Set.unmodifiable(_localesByTag.values);

  @override
  String? lookup(Locale locale, String key) {
    final tag = normalizeTag(locale);
    return _translations[tag]?[key];
  }

  @override
  void registerTranslations(Locale locale, Map<String, String> entries) {
    final tag = normalizeTag(locale);
    _localesByTag[tag] = locale;
    final bucket = _translations.putIfAbsent(tag, () => <String, String>{});
    bucket.addAll(entries);
  }
}

/// Resolves localized strings from a module using a deterministic fallback chain:
///
/// 1. Exact `activeLocale` (e.g. `it_IT`)
/// 2. Language-only `activeLocale.languageCode` (e.g. `it`)
/// 3. English (`Locale('en')`)
/// 4. Module's `baseLocale` (exact, then language-only)
/// 5. Raw [key]
class FederatedLocalizer {
  const FederatedLocalizer();

  static const Locale _englishFallback = Locale('en');

  String translate(
    ModuleLocalizationProvider provider,
    Locale activeLocale,
    String key,
  ) {
    final candidates = <Locale>[
      activeLocale,
      if (activeLocale.countryCode != null &&
          activeLocale.countryCode!.isNotEmpty)
        Locale(activeLocale.languageCode),
      _englishFallback,
      provider.baseLocale,
      if (provider.baseLocale.countryCode != null &&
          provider.baseLocale.countryCode!.isNotEmpty)
        Locale(provider.baseLocale.languageCode),
    ];

    final visited = <String>{};
    for (final candidate in candidates) {
      final tag = MapModuleLocalizationProvider.normalizeTag(candidate);
      if (!visited.add(tag)) continue;
      final value = provider.lookup(candidate, key);
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }

    return key;
  }
}
