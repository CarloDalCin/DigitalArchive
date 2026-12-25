import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/adaptive_ui/adaptive_ui.dart';
import '../core/localization/locale_controller.dart';
import '../features/home/home_screen.dart';
import '../features/plugin_store/plugin_store_screen.dart';
import '../features/settings/settings_screen.dart';
import '../l10n/app_localizations.dart';
import 'providers.dart';

const Color _seedColor = Color(0xFF1D4ED8);

/// Root adaptive application rendering [CupertinoApp] on iOS/macOS and
/// Material 3 [MaterialApp] on Android.
///
/// Pass [platformOverride] in widget tests to verify both native shells.
class DigitalArchiveApp extends ConsumerWidget {
  const DigitalArchiveApp({
    super.key,
    this.platformOverride,
  });

  final TargetPlatform? platformOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preference = ref.watch(localePreferenceProvider);
    final effectivePlatform = platformOverride ?? defaultTargetPlatform;
    final useCupertino = effectivePlatform == TargetPlatform.iOS ||
        effectivePlatform == TargetPlatform.macOS;

    const delegates = <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ];

    Locale? resolveLocale(
      List<Locale>? deviceLocales,
      Iterable<Locale> supported,
    ) {
      final firstDevice = (deviceLocales != null && deviceLocales.isNotEmpty)
          ? deviceLocales.first
          : const Locale('en');
      return resolveEffectiveLocale(preference, firstDevice);
    }

    if (useCupertino) {
      return CupertinoApp(
        title: 'Digital Archive',
        debugShowCheckedModeBanner: false,
        theme: const CupertinoThemeData(
          primaryColor: _seedColor,
        ),
        locale: preference.locale,
        supportedLocales: kSupportedAppLocales,
        localizationsDelegates: delegates,
        localeListResolutionCallback: resolveLocale,
        home: Theme(
          data: ThemeData(platform: effectivePlatform),
          child: const _RootShell(),
        ),
      );
    }

    return MaterialApp(
      title: 'Digital Archive',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        platform: effectivePlatform,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        platform: effectivePlatform,
      ),
      themeMode: ThemeMode.system,
      locale: preference.locale,
      supportedLocales: kSupportedAppLocales,
      localizationsDelegates: delegates,
      localeListResolutionCallback: resolveLocale,
      home: const _RootShell(),
    );
  }
}

class _RootShell extends ConsumerWidget {
  const _RootShell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final currentIndex = ref.watch(rootTabIndexProvider);

    return AdaptiveTabScaffold(
      currentIndex: currentIndex,
      onIndexChanged: (index) =>
          ref.read(rootTabIndexProvider.notifier).selectTab(index),
      items: [
        AdaptiveTabItem(
          label: l10n.tabLibrary,
          materialIcon: Icons.collections_bookmark_outlined,
          materialSelectedIcon: Icons.collections_bookmark,
          cupertinoIcon: CupertinoIcons.collections,
          cupertinoSelectedIcon: CupertinoIcons.collections_solid,
          builder: (_) => const HomeScreen(),
        ),
        AdaptiveTabItem(
          label: l10n.tabStore,
          materialIcon: Icons.storefront_outlined,
          materialSelectedIcon: Icons.storefront,
          cupertinoIcon: CupertinoIcons.bag,
          cupertinoSelectedIcon: CupertinoIcons.bag_fill,
          builder: (_) => const PluginStoreScreen(),
        ),
        AdaptiveTabItem(
          label: l10n.tabSettings,
          materialIcon: Icons.settings_outlined,
          materialSelectedIcon: Icons.settings,
          cupertinoIcon: CupertinoIcons.settings,
          cupertinoSelectedIcon: CupertinoIcons.settings_solid,
          builder: (_) => const SettingsScreen(),
        ),
      ],
    );
  }
}
