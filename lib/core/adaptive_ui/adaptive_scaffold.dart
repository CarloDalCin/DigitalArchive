import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'adaptive_platform.dart';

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

/// Top-level tab scaffold rendering a Material 3 [NavigationBar] with
/// [IndexedStack] on Android and a [CupertinoTabScaffold] with a synchronized
/// [CupertinoTabController] on iOS/macOS.
class AdaptiveTabScaffold extends StatefulWidget {
  const AdaptiveTabScaffold({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onIndexChanged,
  })  : assert(items.length >= 2, 'AdaptiveTabScaffold requires at least 2 tabs.'),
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
    if (isCupertino(context)) {
      return CupertinoTabScaffold(
        controller: _tabController,
        tabBar: CupertinoTabBar(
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
        tabBuilder: (tabContext, index) => widget.items[index].builder(tabContext),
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

/// Renders an [AdaptiveBarAction] as an [IconButton] on Android or a compact
/// pure [CupertinoButton] on iOS/macOS.
class AdaptiveBarIconButton extends StatelessWidget {
  const AdaptiveBarIconButton({
    super.key,
    required this.action,
  });

  final AdaptiveBarAction action;

  @override
  Widget build(BuildContext context) {
    if (isCupertino(context)) {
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

    return IconButton(
      icon: Icon(action.icon),
      tooltip: action.tooltip,
      onPressed: action.onPressed,
    );
  }
}

/// Page scaffold rendering [Scaffold] + [AppBar] on Android and
/// [CupertinoPageScaffold] + [CupertinoNavigationBar] on iOS/macOS.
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
    final content = useSafeArea ? SafeArea(child: body) : body;

    if (isCupertino(context)) {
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
