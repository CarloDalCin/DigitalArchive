import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ui_style_controller.dart';
import 'adaptive_platform.dart';
import 'glass_surface.dart';
import 'native_ios/native_ios_bridge.dart';
import 'native_ios/native_ios_tab_bar.dart';

/// Describes a top-level tab inside an [AdaptiveTabScaffold].
class AdaptiveTabItem {
  const AdaptiveTabItem({
    required this.label,
    required this.materialIcon,
    this.materialSelectedIcon,
    required this.cupertinoIcon,
    this.cupertinoSelectedIcon,
    this.sfSymbol = 'circle',
    this.selectedSfSymbol,
    required this.builder,
  });

  final String label;
  final IconData materialIcon;
  final IconData? materialSelectedIcon;
  final IconData cupertinoIcon;
  final IconData? cupertinoSelectedIcon;
  final String sfSymbol;
  final String? selectedSfSymbol;
  final WidgetBuilder builder;
}

/// Top-level tab scaffold rendering a Material 3 [NavigationBar], the optional
/// native SwiftUI [NativeIosTabBar] on iOS when available, or the shared
/// floating frosted pill dock ([_FloatingGlassNavDock]) using [GlassSurface].
class AdaptiveTabScaffold extends StatelessWidget {
  const AdaptiveTabScaffold({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onIndexChanged,
  }) : assert(items.length >= 2, 'AdaptiveTabScaffold requires at least 2 tabs.'),
       assert(
         currentIndex >= 0 && currentIndex < items.length,
         'currentIndex must be within [0, items.length).',
       );

  final List<AdaptiveTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onIndexChanged;

  @override
  Widget build(BuildContext context) {
    final style = resolvedUiStyleOf(context);
    final mq = MediaQuery.of(context);
    const dockClearance = 86.0;

    if (style == ResolvedUiStyle.liquidGlass ||
        style == ResolvedUiStyle.materialLiquidFusion) {
      final isFusion = style == ResolvedUiStyle.materialLiquidFusion;
      final reduceMotion =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;

      final bodyStack = MediaQuery(
        data: mq.copyWith(
          padding: mq.padding.copyWith(
            bottom: mq.padding.bottom + dockClearance,
          ),
        ),
        child: IndexedStack(
          index: currentIndex,
          children: [
            for (var i = 0; i < items.length; i++)
              reduceMotion
                  ? items[i].builder(context)
                  : AnimatedOpacity(
                      opacity: currentIndex == i ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      child: AnimatedScale(
                        scale: currentIndex == i ? 1.0 : 0.985,
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        child: items[i].builder(context),
                      ),
                    ),
          ],
        ),
      );

      final fallbackDock = _FloatingGlassNavDock(
        items: items,
        currentIndex: currentIndex,
        onIndexChanged: onIndexChanged,
        useCupertinoIcons: !isFusion,
      );

      final dock = SafeArea(
        top: false,
        child: !isFusion
            ? NativeIosTabBar(
                tabs: [
                  for (final item in items)
                    NativeIosTabSpec(
                      label: item.label,
                      sfSymbol: item.sfSymbol,
                      selectedSfSymbol: item.selectedSfSymbol,
                    ),
                ],
                selectedIndex: currentIndex,
                onSelected: onIndexChanged,
                fallback: fallbackDock,
              )
            : fallbackDock,
      );

      if (!isFusion) {
        return CupertinoPageScaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: _ambientSurfaceDecoration(context, isFusion: false),
                  child: bodyStack,
                ),
              ),
              Positioned(left: 0, right: 0, bottom: 0, child: dock),
            ],
          ),
        );
      }

      return Scaffold(
        extendBody: true,
        backgroundColor: Colors.transparent,
        body: DecoratedBox(
          decoration: _ambientSurfaceDecoration(context, isFusion: true),
          child: bodyStack,
        ),
        bottomNavigationBar: dock,
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: [
          for (final item in items) item.builder(context),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onIndexChanged,
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: Icon(item.materialIcon),
              selectedIcon: item.materialSelectedIcon != null
                  ? Icon(item.materialSelectedIcon)
                  : null,
              label: item.label,
            ),
        ],
      ),
    );
  }
}

class _FloatingGlassNavDock extends StatelessWidget {
  const _FloatingGlassNavDock({
    required this.items,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.useCupertinoIcons,
  });

  final List<AdaptiveTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onIndexChanged;
  final bool useCupertinoIcons;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final count = items.length;
    final alignX = count <= 1 ? 0.0 : -1.0 + (2.0 * currentIndex) / (count - 1);

    final indicatorColor = useCupertinoIcons
        ? scheme.primary.withValues(alpha: isDark ? 0.24 : 0.14)
        : scheme.primaryContainer.withValues(alpha: isDark ? 0.90 : 0.94);
    final selectedFg =
        useCupertinoIcons ? scheme.primary : scheme.onPrimaryContainer;
    final unselectedFg = scheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: GlassSurface(
        borderRadius: BorderRadius.circular(999),
        blurSigma: GlassSurface.defaultBlurSigma,
        enableBlur: true,
        padding: const EdgeInsets.all(6),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: isDark ? 0.18 : 0.10),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: scheme.shadow.withValues(alpha: isDark ? 0.30 : 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        child: SizedBox(
          height: 56,
          child: Stack(
            children: [
              AnimatedAlign(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 340),
                curve: Curves.easeOutCubic,
                alignment: Alignment(alignX, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / count,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: indicatorColor,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(
                          alpha: isDark ? 0.14 : 0.28,
                        ),
                        width: 0.8,
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < count; i++)
                    Expanded(
                      child: LiquidPressScale(
                        pressedScale: 0.93,
                        onTap: () => onIndexChanged(i),
                        child: Semantics(
                          button: true,
                          selected: currentIndex == i,
                          label: items[i].label,
                          child: Center(
                            child: DefaultTextStyle(
                              style: (theme.textTheme.labelSmall ??
                                      const TextStyle())
                                  .copyWith(
                                fontSize: 11.5,
                                fontWeight: currentIndex == i
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: currentIndex == i
                                    ? selectedFg
                                    : unselectedFg,
                                decoration: TextDecoration.none,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _resolveIcon(items[i], currentIndex == i),
                                    size: 22,
                                    color: currentIndex == i
                                        ? selectedFg
                                        : unselectedFg,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    items[i].label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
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
        ),
      ),
    );
  }

  IconData _resolveIcon(AdaptiveTabItem item, bool selected) {
    if (useCupertinoIcons) {
      return selected
          ? (item.cupertinoSelectedIcon ?? item.cupertinoIcon)
          : item.cupertinoIcon;
    }
    return selected
        ? (item.materialSelectedIcon ?? item.materialIcon)
        : item.materialIcon;
  }
}

BoxDecoration _ambientSurfaceDecoration(
  BuildContext context, {
  required bool isFusion,
}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final isDark = theme.brightness == Brightness.dark;
  final primaryAlpha = isFusion ? (isDark ? 0.11 : 0.06) : (isDark ? 0.06 : 0.03);
  final tertiaryAlpha = isFusion ? (isDark ? 0.09 : 0.05) : (isDark ? 0.05 : 0.025);
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.alphaBlend(
          scheme.primary.withValues(alpha: primaryAlpha),
          scheme.surface,
        ),
        scheme.surface,
        Color.alphaBlend(
          scheme.tertiary.withValues(alpha: tertiaryAlpha),
          scheme.surface,
        ),
      ],
    ),
  );
}

/// Defines a bar action button rendered in [AdaptivePageScaffold].
class AdaptiveBarAction {
  const AdaptiveBarAction({
    required this.icon,
    this.cupertinoIcon,
    this.tooltip,
    this.onPressed,
  });

  final IconData icon;
  final IconData? cupertinoIcon;
  final String? tooltip;
  final VoidCallback? onPressed;
}

/// Renders an [AdaptiveBarAction] adapted for Material 3, Liquid Glass, or Fusion.
class AdaptiveBarIconButton extends StatelessWidget {
  const AdaptiveBarIconButton({
    super.key,
    required this.action,
  });

  final AdaptiveBarAction action;

  @override
  Widget build(BuildContext context) {
    final style = resolvedUiStyleOf(context);
    if (style == ResolvedUiStyle.liquidGlass) {
      final button = CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        minimumSize: const Size(32, 32),
        onPressed: action.onPressed,
        child: Icon(
          action.cupertinoIcon ?? action.icon,
          size: 22,
          color: adaptivePrimaryColor(context),
        ),
      );
      if (action.tooltip != null) {
        return Semantics(
          label: action.tooltip,
          button: true,
          enabled: action.onPressed != null,
          child: button,
        );
      }
      return button;
    }

    final iconBtn = IconButton(
      icon: Icon(action.icon),
      tooltip: action.tooltip,
      onPressed: action.onPressed,
    );
    if (style == ResolvedUiStyle.materialLiquidFusion) {
      return LiquidPressScale(
        pressedScale: 0.90,
        child: iconBtn,
      );
    }
    return iconBtn;
  }
}

/// Page scaffold adapting cleanly across Material 3, Liquid Glass (frosted
/// [GlassSurface] top bar over ambient canvas), and Material 3 × Liquid Glass
/// Fusion (frosted [GlassSurface] AppBar + bold semantic typography).
class AdaptivePageScaffold extends StatelessWidget {
  const AdaptivePageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.trailingActions = const [],
    this.leading,
    this.floatingActionButton,
    this.useSafeArea = true,
  });

  final String title;
  final Widget body;
  final List<AdaptiveBarAction> trailingActions;
  final Widget? leading;
  final Widget? floatingActionButton;
  final bool useSafeArea;

  @override
  Widget build(BuildContext context) {
    final style = resolvedUiStyleOf(context);
    final content = useSafeArea ? SafeArea(child: body) : body;

    if (style == ResolvedUiStyle.liquidGlass) {
      final mq = MediaQuery.of(context);
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final canPop = ModalRoute.of(context)?.canPop ?? false;
      final effectiveLeading = leading ??
          (canPop
              ? CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(32, 32),
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Icon(
                    CupertinoIcons.back,
                    size: 24,
                    color: scheme.primary,
                  ),
                )
              : null);

      final trailing = trailingActions.isEmpty
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final action in trailingActions)
                  AdaptiveBarIconButton(action: action),
              ],
            );

      final barHeight = 52.0;
      return CupertinoPageScaffold(
        backgroundColor: scheme.surface,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: _ambientSurfaceDecoration(context, isFusion: false),
                child: MediaQuery(
                  data: mq.copyWith(
                    padding: mq.padding.copyWith(
                      top: mq.padding.top + barHeight,
                    ),
                  ),
                  child: useSafeArea ? SafeArea(child: body) : body,
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: GlassSurface(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
                blurSigma: GlassSurface.defaultBlurSigma,
                enableBlur: true,
                padding: EdgeInsets.fromLTRB(
                  effectiveLeading != null ? 8 : 18,
                  mq.padding.top,
                  trailing != null ? 8 : 18,
                  0,
                ),
                child: SizedBox(
                  height: barHeight,
                  child: Row(
                    children: [
                      ?effectiveLeading,
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: (theme.textTheme.titleLarge ?? const TextStyle())
                              .copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: scheme.onSurface,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                      ?trailing,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (style == ResolvedUiStyle.materialLiquidFusion) {
      final theme = Theme.of(context);
      final isDark = theme.brightness == Brightness.dark;
      final actions = trailingActions.isEmpty
          ? null
          : [
              for (final action in trailingActions)
                AdaptiveBarIconButton(action: action),
            ];
      return DecoratedBox(
        decoration: _ambientSurfaceDecoration(context, isFusion: true),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: leading,
            title: Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            actions: actions,
            flexibleSpace: GlassSurface(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
              blurSigma: GlassSurface.defaultBlurSigma,
              enableBlur: true,
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.shadow.withValues(
                    alpha: isDark ? 0.22 : 0.06,
                  ),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
              child: const SizedBox.expand(),
            ),
          ),
          body: useSafeArea ? SafeArea(top: false, child: body) : body,
          floatingActionButton: floatingActionButton,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: leading,
        actions: trailingActions.isEmpty
            ? null
            : [
                for (final action in trailingActions)
                  AdaptiveBarIconButton(action: action),
              ],
      ),
      body: content,
      floatingActionButton: floatingActionButton,
    );
  }
}
