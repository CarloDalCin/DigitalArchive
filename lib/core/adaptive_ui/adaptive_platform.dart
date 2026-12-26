import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ui_style_controller.dart';
import 'liquid_glass_surface.dart';

/// Returns the active resolved UI style for the current subtree.
ResolvedUiStyle resolvedUiStyleOf(BuildContext context) {
  return AdaptiveUiStyleScope.of(context);
}

/// Returns `true` when the active style renders native Cupertino / Liquid Glass
/// widgets and conventions.
bool isCupertino(BuildContext context) {
  return resolvedUiStyleOf(context) == ResolvedUiStyle.liquidGlass;
}

/// Alias highlighting Liquid Glass styling checks.
bool isLiquidGlass(BuildContext context) => isCupertino(context);

/// Returns `true` when the active style renders the Material 3 × Liquid Glass
/// fusion theme.
bool isMaterialLiquidFusion(BuildContext context) {
  return resolvedUiStyleOf(context) == ResolvedUiStyle.materialLiquidFusion;
}

/// Primary elevated/card surface color adapted for the active UI style.
Color adaptiveSurfaceColor(BuildContext context) {
  final style = resolvedUiStyleOf(context);
  if (style == ResolvedUiStyle.liquidGlass) {
    return CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context)
        .withValues(alpha: 0.86);
  }
  final scheme = Theme.of(context).colorScheme;
  if (style == ResolvedUiStyle.materialLiquidFusion) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return scheme.surfaceContainerLow.withValues(alpha: isDark ? 0.76 : 0.84);
  }
  return scheme.surfaceContainerLow;
}

/// Grouped screen background color adapted for the active UI style.
Color adaptiveGroupedBackgroundColor(BuildContext context) {
  if (isCupertino(context)) {
    return CupertinoColors.systemGroupedBackground.resolveFrom(context);
  }
  return Theme.of(context).colorScheme.surface;
}

/// Primary accent/action color adapted for the active UI style.
Color adaptivePrimaryColor(BuildContext context) {
  if (isCupertino(context)) {
    return CupertinoDynamicColor.resolve(
      CupertinoTheme.of(context).primaryColor,
      context,
    );
  }
  return Theme.of(context).colorScheme.primary;
}

/// Secondary label/subtitle text color adapted for the active UI style.
Color adaptiveSecondaryTextColor(BuildContext context) {
  if (isCupertino(context)) {
    return CupertinoColors.secondaryLabel.resolveFrom(context);
  }
  return Theme.of(context).colorScheme.onSurfaceVariant;
}

/// Hairline separator/divider color adapted for the active UI style.
Color adaptiveSeparatorColor(BuildContext context) {
  final style = resolvedUiStyleOf(context);
  if (style == ResolvedUiStyle.liquidGlass) {
    return CupertinoColors.separator.resolveFrom(context);
  }
  final scheme = Theme.of(context).colorScheme;
  if (style == ResolvedUiStyle.materialLiquidFusion) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? Colors.white.withValues(alpha: 0.14)
        : scheme.outlineVariant.withValues(alpha: 0.55);
  }
  return scheme.outlineVariant;
}

/// Shows a brief, non-blocking feedback message.
///
/// On Material platforms this uses [ScaffoldMessenger.showSnackBar] (with a
/// sleek translucent rounded pill in Fusion mode). On Liquid Glass / Cupertino
/// platforms this renders a pure non-blocking frosted overlay pill.
void showAdaptiveFeedbackBanner(BuildContext context, String message) {
  final style = resolvedUiStyleOf(context);
  if (style != ResolvedUiStyle.liquidGlass) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger != null) {
      final isFusion = style == ResolvedUiStyle.materialLiquidFusion;
      final scheme = Theme.of(context).colorScheme;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              message,
              style: isFusion
                  ? TextStyle(
                      fontWeight: FontWeight.w600,
                      color: scheme.onInverseSurface,
                    )
                  : null,
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: isFusion
                ? scheme.inverseSurface.withValues(alpha: 0.88)
                : null,
            shape: isFusion
                ? RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  )
                : null,
          ),
        );
      return;
    }
  }

  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) {
    return;
  }

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (overlayContext) => _AdaptiveToastPill(
      message: message,
      onComplete: () {
        if (entry.mounted) {
          entry.remove();
        }
      },
    ),
  );
  overlay.insert(entry);
}

class _AdaptiveToastPill extends StatefulWidget {
  const _AdaptiveToastPill({
    required this.message,
    required this.onComplete,
  });

  final String message;
  final VoidCallback onComplete;

  @override
  State<_AdaptiveToastPill> createState() => _AdaptiveToastPillState();
}

class _AdaptiveToastPillState extends State<_AdaptiveToastPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _opacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 10,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 75,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 15,
      ),
    ]).animate(_controller);
    _controller.addStatusListener(_handleStatusChanged);
    _controller.forward();
  }

  void _handleStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatusChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaPadding = MediaQuery.maybePaddingOf(context) ?? EdgeInsets.zero;
    final viewInsets = MediaQuery.maybeViewInsetsOf(context) ?? EdgeInsets.zero;
    final brightness = CupertinoTheme.brightnessOf(context);
    final backgroundColor = brightness == Brightness.dark
        ? CupertinoColors.secondarySystemBackground
            .resolveFrom(context)
            .withValues(alpha: 0.94)
        : const Color(0xE61C1C1E);
    final textStyle = CupertinoTheme.of(context).textTheme.textStyle.copyWith(
          color: CupertinoColors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.none,
        );

    return Positioned(
      left: 24,
      right: 24,
      bottom: viewInsets.bottom + mediaPadding.bottom + 24,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _opacity,
          child: Center(
            child: Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: CupertinoColors.white.withValues(alpha: 0.12),
                    width: 0.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: CupertinoColors.black.withValues(alpha: 0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  widget.message,
                  style: textStyle,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
