import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ui_style_controller.dart';
import 'adaptive_platform.dart';
import 'liquid_glass_surface.dart';

/// Grouped list section rendering an optional header/footer with a Material 3
/// [Card], Liquid Glass [CupertinoListSection.insetGrouped], or frosted Fusion
/// [LiquidGlassSurface].
class AdaptiveListSection extends StatelessWidget {
  const AdaptiveListSection({
    super.key,
    this.header,
    this.footer,
    required this.children,
  });

  final String? header;
  final String? footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final style = resolvedUiStyleOf(context);
    if (style == ResolvedUiStyle.liquidGlass) {
      if (children.isEmpty && header == null) {
        if (footer == null) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Text(
            footer!,
            style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
              fontSize: 13,
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
        );
      }

      return CupertinoListSection.insetGrouped(
        header: header != null ? Text(header!) : null,
        footer: footer != null ? Text(footer!) : null,
        children: children.isEmpty ? null : children,
      );
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isFusion = style == ResolvedUiStyle.materialLiquidFusion;
    final isDark = theme.brightness == Brightness.dark;

    Widget? container;
    if (children.isNotEmpty) {
      final column = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              Divider(
                height: 1,
                thickness: 0.5,
                indent: 16,
                endIndent: 16,
                color: isFusion ? adaptiveSeparatorColor(context) : null,
              ),
          ],
        ],
      );

      container = isFusion
          ? LiquidGlassSurface(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              borderRadius: BorderRadius.circular(20),
              blurSigma: 12,
              enableBlur: true,
              tintColor: isDark
                  ? colorScheme.surfaceContainerLow
                  : Colors.white,
              opacity: isDark ? 0.66 : 0.78,
              child: Material(
                type: MaterialType.transparency,
                child: column,
              ),
            )
          : Card(
              clipBehavior: Clip.antiAlias,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: column,
            );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
              child: Text(
                header!,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: isFusion ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
          ?container,
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
              child: Text(
                footer!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Platform-adaptive list row rendering [ListTile] on Material 3 / Fusion and
/// [CupertinoListTile] on Liquid Glass / iOS.
class AdaptiveListTile extends StatelessWidget {
  const AdaptiveListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.additionalInfo,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Widget? additionalInfo;

  @override
  Widget build(BuildContext context) {
    if (isCupertino(context)) {
      return CupertinoListTile(
        title: title,
        subtitle: subtitle,
        leading: leading,
        trailing: trailing,
        additionalInfo: additionalInfo,
        onTap: onTap,
      );
    }

    Widget? effectiveTrailing = trailing;
    if (additionalInfo != null) {
      effectiveTrailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DefaultTextStyle.merge(
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            child: additionalInfo!,
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      );
    }

    return ListTile(
      title: title,
      subtitle: subtitle,
      leading: leading,
      trailing: effectiveTrailing,
      onTap: onTap,
    );
  }
}

/// Style-adaptive card rendering a Material 3 [Card] + [InkWell], a translucent
/// Liquid Glass card with spring press scale, or a frosted Fusion card
/// (without BackdropFilter blur per list row to preserve 60/120fps scrolling).
class AdaptiveCard extends StatelessWidget {
  const AdaptiveCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final effectivePadding = padding ?? const EdgeInsets.all(16);
    final effectiveMargin =
        margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 6);
    final style = resolvedUiStyleOf(context);

    if (style == ResolvedUiStyle.liquidGlass) {
      return _CupertinoTappableCard(
        onTap: onTap,
        padding: effectivePadding,
        margin: effectiveMargin,
        child: child,
      );
    }

    if (style == ResolvedUiStyle.materialLiquidFusion) {
      final theme = Theme.of(context);
      final isDark = theme.brightness == Brightness.dark;
      final scheme = theme.colorScheme;
      final content = Padding(padding: effectivePadding, child: child);

      final glassCard = LiquidGlassSurface(
        margin: effectiveMargin,
        borderRadius: BorderRadius.circular(18),
        enableBlur: false,
        tintColor: isDark ? scheme.surfaceContainerLow : Colors.white,
        opacity: isDark ? 0.72 : 0.82,
        borderColor: isDark
            ? Colors.white.withValues(alpha: 0.14)
            : Colors.white.withValues(alpha: 0.78),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: isDark ? 0.12 : 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
        child: onTap != null
            ? Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: onTap,
                  child: content,
                ),
              )
            : content,
      );

      if (onTap == null) return glassCard;
      return LiquidPressScale(
        pressedScale: 0.975,
        child: glassCard,
      );
    }

    final paddedChild = Padding(padding: effectivePadding, child: child);
    return Card(
      margin: effectiveMargin,
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(onTap: onTap, child: paddedChild)
          : paddedChild,
    );
  }
}

class _CupertinoTappableCard extends StatefulWidget {
  const _CupertinoTappableCard({
    required this.child,
    required this.padding,
    required this.margin,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;

  @override
  State<_CupertinoTappableCard> createState() => _CupertinoTappableCardState();
}

class _CupertinoTappableCardState extends State<_CupertinoTappableCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = _pressed
        ? CupertinoColors.systemGrey5.resolveFrom(context).withValues(alpha: 0.88)
        : adaptiveSurfaceColor(context);
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : adaptiveSeparatorColor(context).withValues(alpha: 0.55);

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      margin: widget.margin,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 0.6),
      ),
      child: widget.child,
    );

    if (widget.onTap == null) {
      return card;
    }

    return Semantics(
      button: true,
      child: LiquidPressScale(
        pressedScale: 0.975,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.onTap,
          child: card,
        ),
      ),
    );
  }
}
