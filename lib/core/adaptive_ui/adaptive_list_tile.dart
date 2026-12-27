import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ui_style_controller.dart';
import 'adaptive_platform.dart';
import 'glass_surface.dart';

/// Grouped list section rendering clean semantic rounded containers without
/// per-section `BackdropFilter` blur (preserving scroll FPS and legibility per
/// `adaptive-ui-liquid-m3`).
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isLiquid = style == ResolvedUiStyle.liquidGlass;
    final isFusion = style == ResolvedUiStyle.materialLiquidFusion;
    final isElevatedRounded = isLiquid || isFusion;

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
                color: isElevatedRounded
                    ? colorScheme.outlineVariant.withValues(alpha: 0.35)
                    : null,
              ),
          ],
        ],
      );

      if (isElevatedRounded) {
        container = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                width: 0.7,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: isFusion
                  ? Material(
                      type: MaterialType.transparency,
                      child: column,
                    )
                  : column,
            ),
          ),
        );
      } else {
        container = Card(
          clipBehavior: Clip.antiAlias,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: column,
        );
      }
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
                style: (theme.textTheme.titleSmall ?? const TextStyle()).copyWith(
                  color: colorScheme.primary,
                  fontWeight: isElevatedRounded ? FontWeight.w700 : FontWeight.w600,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ?container,
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
              child: Text(
                footer!,
                style: (theme.textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colorScheme.onSurfaceVariant,
                  decoration: TextDecoration.none,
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
    final scheme = Theme.of(context).colorScheme;
    if (isCupertino(context)) {
      return CupertinoListTile(
        backgroundColor: Colors.transparent,
        backgroundColorActivated:
            scheme.surfaceContainerHighest.withValues(alpha: 0.65),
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
            style: TextStyle(color: scheme.onSurfaceVariant),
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

/// Style-adaptive card rendering a crisp semantic container (no `BackdropFilter`
/// blur on list/card items) with tactile [LiquidPressScale] on Liquid Glass and
/// Fusion modes.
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
      return _SemanticPressCard(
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

      final card = Padding(
        padding: effectiveMargin,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.35),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: scheme.shadow.withValues(alpha: isDark ? 0.18 : 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: onTap != null
                ? Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: onTap,
                      child: content,
                    ),
                  )
                : content,
          ),
        ),
      );

      if (onTap == null) return card;
      return LiquidPressScale(
        pressedScale: 0.975,
        child: card,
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

class _SemanticPressCard extends StatefulWidget {
  const _SemanticPressCard({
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
  State<_SemanticPressCard> createState() => _SemanticPressCardState();
}

class _SemanticPressCardState extends State<_SemanticPressCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final backgroundColor =
        _pressed ? scheme.surfaceContainerHighest : scheme.surfaceContainerLow;
    final borderColor = scheme.outlineVariant.withValues(alpha: 0.35);

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      margin: widget.margin,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 0.7),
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
