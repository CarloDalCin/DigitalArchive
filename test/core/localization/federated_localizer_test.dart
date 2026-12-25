import 'dart:ui';

import 'package:digital_archive/core/localization/module_localization.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const localizer = FederatedLocalizer();

  group('FederatedLocalizer', () {
    test('returns exact locale match when available', () {
      final provider = MapModuleLocalizationProvider(
        baseLocale: const Locale('en'),
        initialTranslations: {
          const Locale('en'): const {'title': 'Coins'},
          const Locale('it'): const {'title': 'Monete'},
          const Locale('it', 'IT'): const {'title': 'Monete (IT)'},
        },
      );

      expect(
        localizer.translate(provider, const Locale('it', 'IT'), 'title'),
        'Monete (IT)',
      );
    });

    test('falls back from region locale to language-only locale', () {
      final provider = MapModuleLocalizationProvider(
        baseLocale: const Locale('en'),
        initialTranslations: {
          const Locale('en'): const {'title': 'Coins'},
          const Locale('it'): const {'title': 'Monete'},
        },
      );

      expect(
        localizer.translate(provider, const Locale('it', 'CH'), 'title'),
        'Monete',
      );
    });

    test('falls back to English when active locale is missing', () {
      final provider = MapModuleLocalizationProvider(
        baseLocale: const Locale('de'),
        initialTranslations: {
          const Locale('de'): const {'title': 'Münzen'},
          const Locale('en'): const {'title': 'Coins'},
        },
      );

      expect(
        localizer.translate(provider, const Locale('it'), 'title'),
        'Coins',
      );
    });

    test('falls back to module baseLocale when active and English are missing', () {
      final provider = MapModuleLocalizationProvider(
        baseLocale: const Locale('de'),
        initialTranslations: {
          const Locale('de'): const {'title': 'Seltene Münze'},
        },
      );

      expect(
        localizer.translate(provider, const Locale('it'), 'title'),
        'Seltene Münze',
      );
    });

    test('returns raw key when no locale defines a translation', () {
      final provider = MapModuleLocalizationProvider(
        baseLocale: const Locale('en'),
        initialTranslations: {
          const Locale('en'): const {'known': 'Known'},
        },
      );

      expect(
        localizer.translate(provider, const Locale('it'), 'missing.key'),
        'missing.key',
      );
    });

    test('supports registering new language packs at runtime', () {
      final provider = MapModuleLocalizationProvider(
        baseLocale: const Locale('en'),
        initialTranslations: {
          const Locale('en'): const {'title': 'Coins'},
        },
      );

      expect(
        localizer.translate(provider, const Locale('fr'), 'title'),
        'Coins',
      );

      provider.registerTranslations(
        const Locale('fr'),
        const {'title': 'Pièces'},
      );

      expect(provider.supportedLocales, contains(const Locale('fr')));
      expect(
        localizer.translate(provider, const Locale('fr'), 'title'),
        'Pièces',
      );
    });
  });
}
