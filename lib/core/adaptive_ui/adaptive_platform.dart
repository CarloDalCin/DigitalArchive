import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ui_style_controller.dart';
import 'glass_surface.dart';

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
  final scheme = Theme.of(context).colorScheme;
  if (style == ResolvedUiStyle.liquidGlass ||
      style == ResolvedUiStyle.materialLiquidFusion) {
    return scheme.surfaceContainerLow;
  }
  return scheme.surfaceContainerLow;
}

/// Grouped screen background color adapted for the active UI style.
Color adaptiveGroupedBackgroundColor(BuildContext context) {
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
  return Theme.of(context).colorScheme.onSurfaceVariant;
}

/// Hairline separator/divider color adapted for the active UI style.
Color adaptiveSeparatorColor(BuildContext context) {
  final style = resolvedUiStyleOf(context);
  final scheme = Theme.of(context).colorScheme;
  if (style == ResolvedUiStyle.liquidGlass ||
      style == ResolvedUiStyle.materialLiquidFusion) {
    return scheme.outlineVariant.withValues(alpha: 0.35);
  }
  return scheme.outlineVariant;
}

/// Semantic destructive/error color from the active Material 3 [ColorScheme].
Color adaptiveErrorColor(BuildContext context) {
  return Theme.of(context).colorScheme.error;
}

/// Semantic success/owned color harmonized with the active [ColorScheme].
Color adaptiveSuccessColor(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return Color.alphaBlend(
    scheme.primary.withValues(alpha: 0.12),
    scheme.tertiary,
  );
}

/// Semantic warning container color for notices and disabled/deprecated states.
Color adaptiveWarningContainerColor(BuildContext context) {
  return Theme.of(context).colorScheme.tertiaryContainer;
}

/// Semantic warning foreground color with high contrast on its container.
Color adaptiveWarningForegroundColor(BuildContext context) {
  return Theme.of(context).colorScheme.onTertiaryContainer;
}

/// Semantic duplicate/quantity badge container color.
Color adaptiveDuplicateContainerColor(BuildContext context) {
  return Theme.of(context).colorScheme.primaryContainer;
}

/// Semantic duplicate/quantity badge foreground color.
Color adaptiveDuplicateForegroundColor(BuildContext context) {
  return Theme.of(context).colorScheme.onPrimaryContainer;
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
    final scheme = Theme.of(context).colorScheme;
    final backgroundColor = scheme.inverseSurface.withValues(alpha: 0.94);
    final textStyle = CupertinoTheme.of(context).textTheme.textStyle.copyWith(
          color: scheme.onInverseSurface,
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
                    color: scheme.onInverseSurface.withValues(alpha: 0.14),
                    width: 0.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.shadow.withValues(alpha: 0.22),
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
