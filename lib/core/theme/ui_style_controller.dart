import 'package:material_ui/material_ui.dart';

/// Resolved concrete visual rendering style used across adaptive UI widgets.
enum ResolvedUiStyle {
  material3,
  liquidGlass,
  materialLiquidFusion,
}

/// User-selectable interface style preference persisted in `app_preferences`.
enum AppUiStylePreference {
  nativeDevice('native'),
  material3('material3'),
  liquidGlass('liquid_glass'),
  materialLiquidFusion('material_liquid_fusion');

  const AppUiStylePreference(this.storageValue);

  final String storageValue;

  static AppUiStylePreference fromStorageValue(String? raw) {
    return AppUiStylePreference.values.firstWhere(
      (s) => s.storageValue == raw,
      orElse: () => AppUiStylePreference.nativeDevice,
    );
  }

  /// Resolves the concrete rendering style for the given [platform].
  ResolvedUiStyle resolveForPlatform(TargetPlatform platform) {
    return switch (this) {
      AppUiStylePreference.nativeDevice =>
        (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS)
            ? ResolvedUiStyle.liquidGlass
            : ResolvedUiStyle.material3,
      AppUiStylePreference.material3 => ResolvedUiStyle.material3,
      AppUiStylePreference.liquidGlass => ResolvedUiStyle.liquidGlass,
      AppUiStylePreference.materialLiquidFusion =>
        ResolvedUiStyle.materialLiquidFusion,
    };
  }
}

/// Preference key used inside `app_preferences`.
const String kUiStylePreferenceKey = 'ui_style';
