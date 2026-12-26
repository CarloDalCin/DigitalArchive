import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/ui_style_controller.dart';

/// Propagates the active [ResolvedUiStyle] across the widget tree so every
/// adaptive component renders Material 3, Liquid Glass, or Fusion consistently.
class AdaptiveUiStyleScope extends InheritedWidget {
  const AdaptiveUiStyleScope({
    super.key,
    required this.style,
    required super.child,
  });

  final ResolvedUiStyle style;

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

  @override
  bool updateShouldNotify(covariant AdaptiveUiStyleScope oldWidget) {
    return oldWidget.style != style;
  }
}

/// Tactile fluid spring press animation for Liquid Glass and Fusion surfaces.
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
    final content = AnimatedScale(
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

/// Reusable frosted glass container with optional [BackdropFilter] blur,
/// subtle gradient tint, luminous specular rim border, and soft ambient shadow.
class LiquidGlassSurface extends StatelessWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.padding,
    this.margin,
    this.blurSigma = 14.0,
    this.enableBlur = true,
    this.tintColor,
    this.borderColor,
    this.opacity,
    this.boxShadow,
    this.borderWidth = 0.85,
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final baseTint = tintColor ??
        (isDark ? theme.colorScheme.surfaceContainerHigh : Colors.white);
    final effectiveOpacity = opacity ?? (isDark ? 0.64 : 0.76);
    final topColor = baseTint.withValues(
      alpha: (effectiveOpacity + (isDark ? 0.08 : 0.12)).clamp(0.0, 0.96),
    );
    final bottomColor = baseTint.withValues(
      alpha: (effectiveOpacity - 0.06).clamp(0.0, 0.92),
    );
    final rimColor = borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.16)
            : Colors.white.withValues(alpha: 0.72));
    final shadows = boxShadow ??
        [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ];

    Widget surface = DecoratedBox(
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

    if (enableBlur && blurSigma > 0) {
      surface = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: surface,
        ),
      );
    } else {
      surface = ClipRRect(
        borderRadius: borderRadius,
        child: surface,
      );
    }

    final wrapped = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: shadows,
      ),
      child: surface,
    );

    if (margin != null) {
      return Padding(padding: margin!, child: wrapped);
    }
    return wrapped;
  }
}
