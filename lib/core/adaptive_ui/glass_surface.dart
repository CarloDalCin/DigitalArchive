import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/ui_style_controller.dart';

/// Propagates the active [ResolvedUiStyle] and [RenderStyle] across the widget
/// tree so every adaptive component renders consistently.
class AdaptiveUiStyleScope extends InheritedWidget {
  const AdaptiveUiStyleScope({
    super.key,
    required this.style,
    this.renderStyle = RenderStyle.native,
    required super.child,
  });

  final ResolvedUiStyle style;
  final RenderStyle renderStyle;

  static ResolvedUiStyle? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AdaptiveUiStyleScope>()
        ?.style;
  }

  static ResolvedUiStyle of(BuildContext context) {
    final scoped = maybeOf(context);
    if (scoped != null) return scoped;
    final platform = Theme.of(context).platform;
    return (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS)
        ? ResolvedUiStyle.liquidGlass
        : ResolvedUiStyle.material3;
  }

  static RenderStyle renderStyleOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<AdaptiveUiStyleScope>()
            ?.renderStyle ??
        RenderStyle.native;
  }

  @override
  bool updateShouldNotify(covariant AdaptiveUiStyleScope oldWidget) {
    return oldWidget.style != style || oldWidget.renderStyle != renderStyle;
  }
}

/// Tactile fluid spring press animation for Liquid Glass and Fusion surfaces.
/// Automatically disables scale motion when reduced-motion accessibility is on.
class LiquidPressScale extends StatefulWidget {
  const LiquidPressScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.97,
    this.duration = const Duration(milliseconds: 160),
    this.onTap,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;
  final Duration duration;
  final VoidCallback? onTap;

  @override
  State<LiquidPressScale> createState() => _LiquidPressScaleState();
}

class _LiquidPressScaleState extends State<LiquidPressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled && value) return;
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final content = reduceMotion
        ? widget.child
        : AnimatedScale(
            scale: (_pressed && widget.enabled) ? widget.pressedScale : 1.0,
            duration: widget.duration,
            curve: _pressed ? Curves.easeOutCubic : Curves.easeOutBack,
            child: widget.child,
          );

    if (!widget.enabled && widget.onTap == null) {
      return content;
    }

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: widget.enabled ? (_) => _setPressed(true) : null,
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: widget.onTap != null
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.enabled ? widget.onTap : null,
              child: content,
            )
          : content,
    );
  }
}

/// Centralized frosted-glass surface adhering strictly to `adaptive-ui-liquid-m3`:
/// - Single owner of [BackdropFilter] in the entire app
/// - Blur default `18.0`, clamped to `<= 24.0`
/// - Semantic `colorScheme.surface` fill (`0.68–0.78` light / `0.55–0.65` dark)
/// - Specular border `0.8` (`white` @ `0.28` light / `0.14` dark)
/// - Automatic solid `surfaceContainerHigh` fallback when reduced-animations
///   or high-contrast accessibility modes are active.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.padding,
    this.margin,
    this.blurSigma = 18.0,
    this.enableBlur = true,
    this.tintColor,
    this.borderColor,
    this.opacity,
    this.boxShadow,
    this.borderWidth = 0.8,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blurSigma;
  final bool enableBlur;
  final Color? tintColor;
  final Color? borderColor;
  final double? opacity;
  final List<BoxShadow>? boxShadow;
  final double borderWidth;

  static const double maxBlurSigma = 24.0;
  static const double defaultBlurSigma = 18.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final reduceEffects =
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        (MediaQuery.maybeHighContrastOf(context) ?? false);
    final clampedSigma = blurSigma.clamp(0.0, maxBlurSigma);
    final useBlur = enableBlur && !reduceEffects && clampedSigma > 0;

    final shadows = boxShadow ??
        [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: isDark ? 0.26 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ];

    final Widget surface;
    if (reduceEffects) {
      surface = DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: borderRadius,
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
            width: borderWidth,
          ),
        ),
        child: padding != null
            ? Padding(padding: padding!, child: child)
            : child,
      );
    } else {
      final baseTint = tintColor ?? scheme.surface;
      final baseOpacity = (opacity ?? (isDark ? 0.60 : 0.74)).clamp(
        isDark ? 0.55 : 0.68,
        isDark ? 0.65 : 0.78,
      );
      final topColor = baseTint.withValues(
        alpha: (baseOpacity + 0.03).clamp(
          isDark ? 0.55 : 0.68,
          isDark ? 0.65 : 0.78,
        ),
      );
      final bottomColor = baseTint.withValues(
        alpha: (baseOpacity - 0.03).clamp(
          isDark ? 0.55 : 0.68,
          isDark ? 0.65 : 0.78,
        ),
      );
      final rimColor = borderColor ??
          Colors.white.withValues(alpha: isDark ? 0.14 : 0.28);

      surface = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [topColor, bottomColor],
          ),
          border: Border.all(
            color: rimColor,
            width: borderWidth,
          ),
        ),
        child: padding != null
            ? Padding(padding: padding!, child: child)
            : child,
      );
    }

    final clipped = useBlur
        ? ClipRRect(
            borderRadius: borderRadius,
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: clampedSigma,
                sigmaY: clampedSigma,
              ),
              child: surface,
            ),
          )
        : ClipRRect(
            borderRadius: borderRadius,
            child: surface,
          );

    final wrapped = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: shadows,
      ),
      child: clipped,
    );

    if (margin != null) {
      return Padding(padding: margin!, child: wrapped);
    }
    return wrapped;
  }
}
