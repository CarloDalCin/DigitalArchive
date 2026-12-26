import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ui_style_controller.dart';
import 'adaptive_platform.dart';
import 'liquid_glass_surface.dart';

/// Describes a top-level tab inside an [AdaptiveTabScaffold].
class AdaptiveTabItem {
  const AdaptiveTabItem({
    required this.label,
    required this.materialIcon,
    this.materialSelectedIcon,
    required this.cupertinoIcon,
    this.cupertinoSelectedIcon,
    required this.builder,
  });

  final String label;
  final IconData materialIcon;
  final IconData? materialSelectedIcon;
  final IconData cupertinoIcon;
  final IconData? cupertinoSelectedIcon;
  final WidgetBuilder builder;
}

/// Top-level tab scaffold rendering a Material 3 [NavigationBar], a translucent
/// Liquid Glass [CupertinoTabScaffold], or the Material 3 × Liquid Glass Fusion
/// floating frosted pill dock with sliding liquid selection indicator.
class AdaptiveTabScaffold extends StatefulWidget {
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
  State<AdaptiveTabScaffold> createState() => _AdaptiveTabScaffoldState();
}

class _AdaptiveTabScaffoldState extends State<AdaptiveTabScaffold> {
  late CupertinoTabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = CupertinoTabController(initialIndex: widget.currentIndex);
  }

  @override
  void didUpdateWidget(covariant AdaptiveTabScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    final safeIndex = widget.currentIndex.clamp(0, widget.items.length - 1);
    if (_tabController.index != safeIndex) {
      _tabController.index = safeIndex;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = resolvedUiStyleOf(context);

    if (style == ResolvedUiStyle.liquidGlass) {
      final barBg = CupertinoTheme.of(context).barBackgroundColor.withValues(
        alpha: 0.76,
      );
      return CupertinoTabScaffold(
        controller: _tabController,
        tabBar: CupertinoTabBar(
          backgroundColor: barBg,
          currentIndex: widget.currentIndex,
          onTap: widget.onIndexChanged,
          items: [
            for (final item in widget.items)
              BottomNavigationBarItem(
                icon: Icon(item.cupertinoIcon),
                activeIcon: item.cupertinoSelectedIcon != null
                    ? Icon(item.cupertinoSelectedIcon)
                    : null,
                label: item.label,
              ),
          ],
        ),
        tabBuilder: (tabContext, index) => AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          child: KeyedSubtree(
            key: ValueKey('cupertino_tab_$index'),
            child: widget.items[index].builder(tabContext),
          ),
        ),
      );
    }

    if (style == ResolvedUiStyle.materialLiquidFusion) {
      final mq = MediaQuery.of(context);
      final dockClearance = 82.0;

      return Scaffold(
        extendBody: true,
        backgroundColor: Colors.transparent,
        body: DecoratedBox(
          decoration: _fusionAmbientDecoration(context),
          child: MediaQuery(
            data: mq.copyWith(
              padding: mq.padding.copyWith(
                bottom: mq.padding.bottom + dockClearance,
              ),
            ),
            child: IndexedStack(
              index: widget.currentIndex,
              children: [
                for (var i = 0; i < widget.items.length; i++)
                  AnimatedOpacity(
                    opacity: widget.currentIndex == i ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    child: AnimatedScale(
                      scale: widget.currentIndex == i ? 1.0 : 0.985,
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      child: widget.items[i].builder(context),
                    ),
                  ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: _FusionFloatingNavDock(
            items: widget.items,
            currentIndex: widget.currentIndex,
            onIndexChanged: widget.onIndexChanged,
          ),
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: widget.currentIndex,
        children: [
          for (final item in widget.items) item.builder(context),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.currentIndex,
        onDestinationSelected: widget.onIndexChanged,
        destinations: [
          for (final item in widget.items)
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

class _FusionFloatingNavDock extends StatelessWidget {
  const _FusionFloatingNavDock({
    required this.items,
    required this.currentIndex,
    required this.onIndexChanged,
  });

  final List<AdaptiveTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onIndexChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final count = items.length;
    final alignX = count <= 1 ? 0.0 : -1.0 + (2.0 * currentIndex) / (count - 1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: LiquidGlassSurface(
        borderRadius: BorderRadius.circular(28),
        blurSigma: 16,
        enableBlur: true,
        padding: const EdgeInsets.all(6),
        tintColor: isDark ? scheme.surfaceContainerHigh : scheme.surface,
        opacity: isDark ? 0.76 : 0.86,
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: isDark ? 0.22 : 0.14),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
        child: SizedBox(
          height: 58,
          child: Stack(
            children: [
              // Fluid sliding liquid indicator pill
              AnimatedAlign(
                duration: const Duration(milliseconds: 360),
                curve: Curves.easeOutCubic,
                alignment: Alignment(alignX, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / count,
                  heightFactor: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(
                        alpha: isDark ? 0.92 : 0.95,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Colors.white.withValues(
                          alpha: isDark ? 0.18 : 0.65,
                        ),
                        width: 0.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: scheme.primary.withValues(
                            alpha: isDark ? 0.32 : 0.18,
                          ),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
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
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 220),
                              style: (theme.textTheme.labelSmall ??
                                      const TextStyle())
                                  .copyWith(
                                fontSize: 11.5,
                                fontWeight: currentIndex == i
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: currentIndex == i
                                    ? scheme.onPrimaryContainer
                                    : scheme.onSurfaceVariant,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    currentIndex == i
                                        ? (items[i].materialSelectedIcon ??
                                              items[i].materialIcon)
                                        : items[i].materialIcon,
                                    size: 22,
                                    color: currentIndex == i
                                        ? scheme.onPrimaryContainer
                                        : scheme.onSurfaceVariant,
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
}

BoxDecoration _fusionAmbientDecoration(BuildContext context) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final isDark = theme.brightness == Brightness.dark;
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.alphaBlend(
          scheme.primary.withValues(alpha: isDark ? 0.11 : 0.06),
          scheme.surface,
        ),
        scheme.surface,
        Color.alphaBlend(
          scheme.tertiary.withValues(alpha: isDark ? 0.09 : 0.05),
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

/// Page scaffold adapting cleanly across Material 3, Liquid Glass (translucent
/// CupertinoNavigationBar), and Material 3 × Liquid Glass Fusion (ambient
/// gradient canvas + frosted AppBar + bold title).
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
      final trailing = trailingActions.isEmpty
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final action in trailingActions)
                  AdaptiveBarIconButton(action: action),
              ],
            );

      return CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(
          backgroundColor: CupertinoTheme.of(context).barBackgroundColor
              .withValues(alpha: 0.72),
          leading: leading,
          middle: Text(
            title,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: trailing,
        ),
        child: content,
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
        decoration: _fusionAmbientDecoration(context),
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
            flexibleSpace: LiquidGlassSurface(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(18),
              ),
              blurSigma: 14,
              enableBlur: true,
              opacity: isDark ? 0.68 : 0.80,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.05),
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
