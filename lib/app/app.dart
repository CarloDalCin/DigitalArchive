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

/// Root adaptive application honoring both locale/theme preferences and the
/// user-selectable UI style (Native Device default, Material 3, Liquid Glass,
/// or Material 3 × Liquid Glass Fusion).
class DigitalArchiveApp extends ConsumerWidget {
  const DigitalArchiveApp({
    super.key,
    this.platformOverride,
  });

  final TargetPlatform? platformOverride;

  ThemeData _buildMaterialTheme({
    required Brightness brightness,
    required TargetPlatform platform,
    required bool isFusion,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
    );
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      platform: platform,
    );
    if (!isFusion) return base;

    final boldText = base.textTheme.copyWith(
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );

    return base.copyWith(
      textTheme: boldText,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow.withValues(
          alpha: brightness == Brightness.dark ? 0.74 : 0.84,
        ),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localePref = ref.watch(localePreferenceProvider);
    final themePref = ref.watch(themePreferenceProvider);
    final uiStylePref = ref.watch(uiStylePreferenceProvider);
    final effectivePlatform = platformOverride ?? defaultTargetPlatform;
    final resolvedStyle = uiStylePref.resolveForPlatform(effectivePlatform);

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
      return resolveEffectiveLocale(localePref, firstDevice);
    }

    if (resolvedStyle == ResolvedUiStyle.liquidGlass) {
      final cupertinoBrightness = themePref.cupertinoBrightness;
      final platformBrightness =
          MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light;
      final resolvedBrightness = cupertinoBrightness ?? platformBrightness;

      return CupertinoApp(
        key: const ValueKey('cupertino_app'),
        title: 'Digital Archive',
        debugShowCheckedModeBanner: false,
        theme: CupertinoThemeData(
          primaryColor: _seedColor,
          brightness: cupertinoBrightness,
        ),
        locale: localePref.locale,
        supportedLocales: kSupportedAppLocales,
        localizationsDelegates: delegates,
        localeListResolutionCallback: resolveLocale,
        builder: (context, child) => AdaptiveUiStyleScope(
          style: resolvedStyle,
          renderStyle: uiStylePref,
          child: Theme(
            data: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: _seedColor,
                brightness: resolvedBrightness,
              ),
              useMaterial3: true,
              platform: TargetPlatform.iOS,
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
        home: const _RootShell(),
      );
    }

    final isFusion = resolvedStyle == ResolvedUiStyle.materialLiquidFusion;
    return MaterialApp(
      key: const ValueKey('material_app'),
      title: 'Digital Archive',
      debugShowCheckedModeBanner: false,
      theme: _buildMaterialTheme(
        brightness: Brightness.light,
        platform: effectivePlatform == TargetPlatform.iOS ||
                effectivePlatform == TargetPlatform.macOS
            ? TargetPlatform.android
            : effectivePlatform,
        isFusion: isFusion,
      ),
      darkTheme: _buildMaterialTheme(
        brightness: Brightness.dark,
        platform: effectivePlatform == TargetPlatform.iOS ||
                effectivePlatform == TargetPlatform.macOS
            ? TargetPlatform.android
            : effectivePlatform,
        isFusion: isFusion,
      ),
      themeMode: themePref.materialThemeMode,
      locale: localePref.locale,
      supportedLocales: kSupportedAppLocales,
      localizationsDelegates: delegates,
      localeListResolutionCallback: resolveLocale,
      builder: (context, child) => AdaptiveUiStyleScope(
        style: resolvedStyle,
        renderStyle: uiStylePref,
        child: child ?? const SizedBox.shrink(),
      ),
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
          sfSymbol: 'rectangle.stack',
          selectedSfSymbol: 'rectangle.stack.fill',
          builder: (_) => const HomeScreen(),
        ),
        AdaptiveTabItem(
          label: l10n.tabStore,
          materialIcon: Icons.storefront_outlined,
          materialSelectedIcon: Icons.storefront,
          cupertinoIcon: CupertinoIcons.bag,
          cupertinoSelectedIcon: CupertinoIcons.bag_fill,
          sfSymbol: 'bag',
          selectedSfSymbol: 'bag.fill',
          builder: (_) => const PluginStoreScreen(),
        ),
        AdaptiveTabItem(
          label: l10n.tabSettings,
          materialIcon: Icons.settings_outlined,
          materialSelectedIcon: Icons.settings,
          cupertinoIcon: CupertinoIcons.settings,
          cupertinoSelectedIcon: CupertinoIcons.settings_solid,
          sfSymbol: 'gearshape',
          selectedSfSymbol: 'gearshape.fill',
          builder: (_) => const SettingsScreen(),
        ),
      ],
    );
  }
}
