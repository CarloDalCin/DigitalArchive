import 'package:material_ui/material_ui.dart';

/// Resolved concrete visual rendering style used across adaptive UI widgets.
enum ResolvedUiStyle {
  material3,
  liquidGlass,
  materialLiquidFusion,
}

/// User-selectable top-level rendering style persisted in `app_preferences`.
///
/// - [native] (default): Material 3 on Android/Linux/Windows; on iOS uses the
///   optional SwiftUI Platform Views bridge for Tab Bar and modal Action Sheets
///   (with automatic fallback to Flutter `GlassSurface` when unavailable).
/// - [fusion]: Hybrid Flutter Material 3 + `GlassSurface` renderer on all
///   platforms.
enum RenderStyle {
  native('native'),
  fusion('fusion');

  const RenderStyle(this.storageValue);

  final String storageValue;

  /// Parses stored preference values, mapping legacy v2.1 values gracefully.
  static RenderStyle fromStorageValue(String? raw) {
    return switch (raw) {
      'fusion' || 'material_liquid_fusion' => RenderStyle.fusion,
      _ => RenderStyle.native,
    };
  }

  /// Resolves the concrete rendering style for the given [platform].
  ResolvedUiStyle resolveForPlatform(TargetPlatform platform) {
    return switch (this) {
      RenderStyle.native =>
        (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS)
            ? ResolvedUiStyle.liquidGlass
            : ResolvedUiStyle.material3,
      RenderStyle.fusion => ResolvedUiStyle.materialLiquidFusion,
    };
  }
}

/// Preference key used inside `app_preferences`.
const String kUiStylePreferenceKey = 'ui_style';
