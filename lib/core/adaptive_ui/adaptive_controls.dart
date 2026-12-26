import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ui_style_controller.dart';
import 'adaptive_platform.dart';
import 'liquid_glass_surface.dart';

/// Visual style variants for [AdaptiveButton].
enum AdaptiveButtonVariant {
  primary,
  secondary,
  destructive,
  text,
}

/// Platform-adaptive toggle switch.
class AdaptiveSwitch extends StatelessWidget {
  const AdaptiveSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (isCupertino(context)) {
      return CupertinoSwitch(
        value: value,
        onChanged: onChanged,
      );
    }

    return Switch(
      value: value,
      onChanged: onChanged,
    );
  }
}

/// Platform-adaptive button supporting primary, secondary, destructive, and text
/// variants.
class AdaptiveButton extends StatelessWidget {
  const AdaptiveButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AdaptiveButtonVariant.primary,
    this.icon,
    this.cupertinoIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AdaptiveButtonVariant variant;
  final IconData? icon;
  final IconData? cupertinoIcon;

  @override
  Widget build(BuildContext context) {
    final style = resolvedUiStyleOf(context);
    if (style == ResolvedUiStyle.liquidGlass) {
      final effectiveIcon = cupertinoIcon ?? icon;
      final child = effectiveIcon == null
          ? Text(label, overflow: TextOverflow.ellipsis)
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(effectiveIcon, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(label, overflow: TextOverflow.ellipsis),
                ),
              ],
            );

      final button = switch (variant) {
        AdaptiveButtonVariant.primary => CupertinoButton.filled(
          onPressed: onPressed,
          child: child,
        ),
        AdaptiveButtonVariant.secondary => CupertinoButton.tinted(
          onPressed: onPressed,
          child: child,
        ),
        AdaptiveButtonVariant.destructive => CupertinoButton.filled(
          color: CupertinoColors.systemRed.resolveFrom(context),
          foregroundColor: CupertinoColors.white,
          onPressed: onPressed,
          child: child,
        ),
        AdaptiveButtonVariant.text => CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          onPressed: onPressed,
          child: child,
        ),
      };
      return LiquidPressScale(
        enabled: onPressed != null,
        pressedScale: 0.96,
        child: button,
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    if (style == ResolvedUiStyle.materialLiquidFusion) {
      return _FusionBoldButton(
        label: label,
        onPressed: onPressed,
        variant: variant,
        icon: icon,
        colorScheme: colorScheme,
      );
    }

    return switch (variant) {
      AdaptiveButtonVariant.primary => icon != null
          ? FilledButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(label),
            )
          : FilledButton(
              onPressed: onPressed,
              child: Text(label),
            ),
      AdaptiveButtonVariant.secondary => icon != null
          ? FilledButton.tonalIcon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(label),
            )
          : FilledButton.tonal(
              onPressed: onPressed,
              child: Text(label),
            ),
      AdaptiveButtonVariant.destructive => icon != null
          ? FilledButton.icon(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
              ),
              icon: Icon(icon),
              label: Text(label),
            )
          : FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
              ),
              child: Text(label),
            ),
      AdaptiveButtonVariant.text => icon != null
          ? TextButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(label),
            )
          : TextButton(
              onPressed: onPressed,
              child: Text(label),
            ),
    };
  }
}

class _FusionBoldButton extends StatelessWidget {
  const _FusionBoldButton({
    required this.label,
    required this.onPressed,
    required this.variant,
    required this.colorScheme,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AdaptiveButtonVariant variant;
  final ColorScheme colorScheme;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    if (variant == AdaptiveButtonVariant.text) {
      return LiquidPressScale(
        enabled: enabled,
        pressedScale: 0.95,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 19),
                const SizedBox(width: 6),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
      );
    }

    final (bg, fg, shadowColor) = switch (variant) {
      AdaptiveButtonVariant.primary => (
        colorScheme.primary,
        colorScheme.onPrimary,
        colorScheme.primary,
      ),
      AdaptiveButtonVariant.secondary => (
        colorScheme.primaryContainer.withValues(alpha: 0.92),
        colorScheme.onPrimaryContainer,
        colorScheme.primary,
      ),
      AdaptiveButtonVariant.destructive => (
        colorScheme.error,
        colorScheme.onError,
        colorScheme.error,
      ),
      AdaptiveButtonVariant.text => (
        Colors.transparent,
        colorScheme.primary,
        Colors.transparent,
      ),
    };

    final effectiveBg = enabled
        ? bg
        : colorScheme.onSurface.withValues(alpha: 0.12);
    final effectiveFg = enabled
        ? fg
        : colorScheme.onSurface.withValues(alpha: 0.38);

    return LiquidPressScale(
      enabled: enabled,
      pressedScale: 0.955,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: effectiveBg,
          border: Border.all(
            color: enabled
                ? Colors.white.withValues(alpha: 0.28)
                : Colors.transparent,
            width: 0.9,
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: shadowColor.withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ]
              : const [],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: effectiveFg,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.15,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 19, color: effectiveFg),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(label, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Platform-adaptive icon button using a pure [CupertinoButton] on iOS/macOS
/// and [IconButton] on Android.
class AdaptiveIconButton extends StatelessWidget {
  const AdaptiveIconButton({
    super.key,
    required this.icon,
    this.cupertinoIcon,
    required this.onPressed,
    this.tooltip,
    this.color,
    this.size,
  });

  final IconData icon;
  final IconData? cupertinoIcon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;
  final double? size;

  @override
  Widget build(BuildContext context) {
    if (isCupertino(context)) {
      final button = CupertinoButton(
        padding: const EdgeInsets.all(6),
        minimumSize: const Size(32, 32),
        onPressed: onPressed,
        child: Icon(
          cupertinoIcon ?? icon,
          size: size ?? 22,
          color: color,
        ),
      );
      if (tooltip != null) {
        return Semantics(
          label: tooltip,
          button: true,
          enabled: onPressed != null,
          child: button,
        );
      }
      return button;
    }

    return IconButton(
      icon: Icon(icon, size: size),
      color: color,
      tooltip: tooltip,
      onPressed: onPressed,
    );
  }
}

/// Platform-adaptive segmented control using [SegmentedButton] on Android and
/// [CupertinoSlidingSegmentedControl] on iOS/macOS.
class AdaptiveSegmentedControl<T extends Object> extends StatelessWidget {
  const AdaptiveSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  }) : assert(
          segments.length >= 2,
          'AdaptiveSegmentedControl requires at least 2 segments.',
        );

  final Map<T, String> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final style = resolvedUiStyleOf(context);
    if (style == ResolvedUiStyle.liquidGlass) {
      return CupertinoSlidingSegmentedControl<T>(
        groupValue: selected,
        children: {
          for (final entry in segments.entries)
            entry.key: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                entry.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        },
        onValueChanged: (value) {
          if (value != null) {
            onChanged(value);
          }
        },
      );
    }

    if (style == ResolvedUiStyle.materialLiquidFusion) {
      final entries = segments.entries.toList(growable: false);
      final selectedIdx = entries.indexWhere((e) => e.key == selected);
      final safeIdx = selectedIdx < 0 ? 0 : selectedIdx;
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final isDark = theme.brightness == Brightness.dark;

      return LiquidGlassSurface(
        borderRadius: BorderRadius.circular(20),
        blurSigma: 10,
        enableBlur: true,
        padding: const EdgeInsets.all(4),
        tintColor: scheme.surfaceContainerHighest,
        opacity: isDark ? 0.64 : 0.72,
        boxShadow: const [],
        child: LayoutBuilder(
          builder: (context, constraints) {
            final segmentWidth = constraints.maxWidth / entries.length;
            return SizedBox(
              height: 40,
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    left: segmentWidth * safeIdx,
                    top: 0,
                    bottom: 0,
                    width: segmentWidth,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                          width: 0.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.28),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < entries.length; i++)
                        Expanded(
                          child: LiquidPressScale(
                            pressedScale: 0.94,
                            onTap: () => onChanged(entries[i].key),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                child: Text(
                                  entries[i].value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: i == safeIdx
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: i == safeIdx
                                        ? scheme.onPrimary
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    return SegmentedButton<T>(
      segments: [
        for (final entry in segments.entries)
          ButtonSegment<T>(
            value: entry.key,
            label: Text(
              entry.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (selection) {
        if (selection.isNotEmpty) {
          onChanged(selection.first);
        }
      },
    );
  }
}

/// Platform-adaptive indeterminate activity spinner.
class AdaptiveProgressIndicator extends StatelessWidget {
  const AdaptiveProgressIndicator({
    super.key,
    this.color,
    this.size,
  });

  final Color? color;
  final double? size;

  @override
  Widget build(BuildContext context) {
    if (isCupertino(context)) {
      return CupertinoActivityIndicator(
        color: color,
        radius: size != null ? size! / 2 : 10.0,
      );
    }

    final indicator = CircularProgressIndicator(color: color);
    if (size != null) {
      return SizedBox(
        width: size,
        height: size,
        child: indicator,
      );
    }
    return indicator;
  }
}

/// Platform-adaptive determinate horizontal progress bar.
///
/// Renders [LinearProgressIndicator] on Android and a pure rounded track with a
/// [FractionallySizedBox] fill on iOS/macOS.
class AdaptiveProgressBar extends StatelessWidget {
  const AdaptiveProgressBar({
    super.key,
    required this.value,
    this.color,
    this.height = 6.0,
  });

  final double value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    if (isCupertino(context)) {
      final fillColor = color ?? adaptivePrimaryColor(context);
      final trackColor = CupertinoColors.systemFill.resolveFrom(context);
      final radius = BorderRadius.circular(height / 2);

      return SizedBox(
        height: height,
        child: ClipRRect(
          borderRadius: radius,
          child: ColoredBox(
            color: trackColor,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: clamped,
                heightFactor: 1.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: radius,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return LinearProgressIndicator(
      value: clamped,
      color: color,
      minHeight: height,
      borderRadius: BorderRadius.circular(height / 2),
    );
  }
}

/// Platform-adaptive selectable filter chip.
///
/// Renders [FilterChip] on Android and a pure Cupertino pill button on
/// iOS/macOS.
class AdaptiveChip extends StatelessWidget {
  const AdaptiveChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.avatar,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Widget? avatar;

  @override
  Widget build(BuildContext context) {
    final style = resolvedUiStyleOf(context);
    if (style == ResolvedUiStyle.liquidGlass) {
      final primaryColor = adaptivePrimaryColor(context);
      final backgroundColor = selected
          ? primaryColor
          : CupertinoColors.tertiarySystemFill
                .resolveFrom(context)
                .withValues(alpha: 0.78);
      final foregroundColor = selected
          ? CupertinoColors.white
          : CupertinoColors.label.resolveFrom(context);
      final borderColor = selected
          ? primaryColor
          : CupertinoColors.separator.resolveFrom(context).withValues(alpha: 0.5);

      return Semantics(
        button: true,
        selected: selected,
        enabled: onSelected != null,
        child: LiquidPressScale(
          enabled: onSelected != null,
          pressedScale: 0.94,
          child: CupertinoButton(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            borderRadius: BorderRadius.circular(999),
            onPressed: onSelected == null ? null : () => onSelected!(!selected),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: borderColor, width: 0.6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (avatar != null) ...[
                    IconTheme(
                      data: IconThemeData(color: foregroundColor, size: 16),
                      child: avatar!,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: CupertinoTheme.of(context).textTheme.textStyle
                        .copyWith(
                          fontSize: 13,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: foregroundColor,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (style == ResolvedUiStyle.materialLiquidFusion) {
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final isDark = theme.brightness == Brightness.dark;
      final bg = selected
          ? scheme.primary
          : scheme.surfaceContainerHigh.withValues(alpha: isDark ? 0.68 : 0.78);
      final fg = selected ? scheme.onPrimary : scheme.onSurface;
      final border = selected
          ? Colors.white.withValues(alpha: 0.30)
          : adaptiveSeparatorColor(context);

      return Semantics(
        button: true,
        selected: selected,
        enabled: onSelected != null,
        child: LiquidPressScale(
          enabled: onSelected != null,
          pressedScale: 0.94,
          onTap: onSelected == null ? null : () => onSelected!(!selected),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: border, width: 0.8),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: scheme.primary.withValues(alpha: 0.28),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : const [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (avatar != null) ...[
                  IconTheme(
                    data: IconThemeData(color: fg, size: 16),
                    child: avatar!,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      avatar: avatar,
    );
  }
}

/// Platform-adaptive text field rendering [TextField] on Android and
/// [CupertinoTextField] (with an optional label above) on iOS/macOS.
class AdaptiveTextField extends StatelessWidget {
  const AdaptiveTextField({
    super.key,
    this.controller,
    this.placeholder,
    this.label,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.onChanged,
  });

  final TextEditingController? controller;
  final String? placeholder;
  final String? label;
  final TextInputType? keyboardType;
  final int? maxLines;
  final int? minLines;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (isCupertino(context)) {
      final field = CupertinoTextField(
        controller: controller,
        placeholder: placeholder,
        keyboardType: keyboardType,
        maxLines: maxLines,
        minLines: minLines,
        onChanged: onChanged,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: CupertinoColors.tertiarySystemBackground.resolveFrom(context),
          border: Border.all(
            color: CupertinoColors.separator.resolveFrom(context),
            width: 0.5,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
      );

      if (label == null) {
        return field;
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              label!,
              style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
            ),
          ),
          field,
        ],
      );
    }

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      minLines: minLines,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: placeholder,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

/// Platform-neutral pill badge with zero Material widget dependency.
class AdaptiveBadge extends StatelessWidget {
  const AdaptiveBadge({
    super.key,
    required this.label,
    this.color,
    this.textColor,
  });

  final String label;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final primary = adaptivePrimaryColor(context);
    final backgroundColor = color ?? primary.withValues(alpha: 0.14);
    final foregroundColor = textColor ?? primary;
    final baseStyle = isCupertino(context)
        ? CupertinoTheme.of(context).textTheme.textStyle
        : (Theme.of(context).textTheme.labelSmall ?? const TextStyle());

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: baseStyle.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: foregroundColor,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// Platform-adaptive horizontal divider.
///
/// Renders [Divider] on Android and a 0.5px [CupertinoColors.separator]
/// [Container] on iOS/macOS.
class AdaptiveDivider extends StatelessWidget {
  const AdaptiveDivider({
    super.key,
    this.height,
    this.thickness,
    this.indent = 0,
    this.endIndent = 0,
    this.color,
  });

  final double? height;
  final double? thickness;
  final double indent;
  final double endIndent;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (isCupertino(context)) {
      final lineHeight = thickness ?? 0.5;
      final verticalMargin = height != null
          ? ((height! - lineHeight).clamp(0.0, double.infinity)) / 2
          : 0.0;
      return Padding(
        padding: EdgeInsetsDirectional.only(
          start: indent,
          end: endIndent,
          top: verticalMargin,
          bottom: verticalMargin,
        ),
        child: Container(
          height: lineHeight,
          color: color ?? CupertinoColors.separator.resolveFrom(context),
        ),
      );
    }

    return Divider(
      height: height,
      thickness: thickness,
      indent: indent,
      endIndent: endIndent,
      color: color,
    );
  }
}

/// Shows a platform-adaptive confirmation dialog returning `true` when the user
/// confirms and `false` otherwise.
Future<bool> showAdaptiveConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool isDestructive = false,
}) async {
  final style = resolvedUiStyleOf(context);
  if (style == ResolvedUiStyle.liquidGlass) {
    final result = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: isDestructive,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: isDestructive,
            isDefaultAction: !isDestructive,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  if (style == ResolvedUiStyle.materialLiquidFusion) {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final scheme = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh.withValues(
                    alpha: isDark ? 0.84 : 0.90,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(
                      alpha: isDark ? 0.16 : 0.72,
                    ),
                    width: 0.9,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AdaptiveButton(
                          label: cancelLabel,
                          variant: AdaptiveButtonVariant.text,
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(false),
                        ),
                        const SizedBox(width: 8),
                        AdaptiveButton(
                          label: confirmLabel,
                          variant: isDestructive
                              ? AdaptiveButtonVariant.destructive
                              : AdaptiveButtonVariant.primary,
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(true),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    return result ?? false;
  }

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final colorScheme = Theme.of(dialogContext).colorScheme;
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            style: isDestructive
                ? FilledButton.styleFrom(
                    backgroundColor: colorScheme.error,
                    foregroundColor: colorScheme.onError,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Shows a platform-adaptive date picker returning the chosen [DateTime] or
/// `null` if cancelled.
Future<DateTime?> showAdaptiveDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  String? doneLabel,
  String? cancelLabel,
}) {
  final effectiveFirst = firstDate ?? DateTime(1900);
  final effectiveLast = lastDate ?? DateTime(2100);
  final effectiveInitial = initialDate.isBefore(effectiveFirst)
      ? effectiveFirst
      : initialDate.isAfter(effectiveLast)
          ? effectiveLast
          : initialDate;

  if (isCupertino(context)) {
    DateTime selectedDate = effectiveInitial;
    return showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (popupContext) => Container(
        color: CupertinoColors.systemBackground.resolveFrom(popupContext),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.of(popupContext).pop(),
                    child: Text(cancelLabel ?? 'Cancel'),
                  ),
                  CupertinoButton(
                    onPressed: () => Navigator.of(popupContext).pop(selectedDate),
                    child: Text(
                      doneLabel ?? 'Done',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              Container(
                height: 0.5,
                color: CupertinoColors.separator.resolveFrom(popupContext),
              ),
              SizedBox(
                height: 216,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: effectiveInitial,
                  minimumDate: effectiveFirst,
                  maximumDate: effectiveLast,
                  onDateTimeChanged: (date) => selectedDate = date,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  return showDatePicker(
    context: context,
    initialDate: effectiveInitial,
    firstDate: effectiveFirst,
    lastDate: effectiveLast,
    confirmText: doneLabel,
    cancelText: cancelLabel,
  );
}
