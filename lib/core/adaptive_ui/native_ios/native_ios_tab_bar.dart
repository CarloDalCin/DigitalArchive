import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'native_ios_bridge.dart';

/// Builder hook allowing widget tests to inspect `creationParams` and simulate
/// platform view creation without requiring a live iOS host.
typedef NativeTabBarPlatformViewBuilder = Widget Function(
  BuildContext context,
  Map<String, Object?> creationParams,
  ValueChanged<int> onPlatformViewCreated,
);

/// Renders a SwiftUI PlatformView Tab Bar on iOS when [NativeIosBridge] reports
/// availability; otherwise renders [fallback] transparently.
class NativeIosTabBar extends StatefulWidget {
  const NativeIosTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    required this.fallback,
    this.bridge,
    this.height = 76.0,
    @visibleForTesting this.platformViewBuilder,
  });

  final List<NativeIosTabSpec> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget fallback;
  final NativeIosBridge? bridge;
  final double height;
  final NativeTabBarPlatformViewBuilder? platformViewBuilder;

  @override
  State<NativeIosTabBar> createState() => _NativeIosTabBarState();
}

class _NativeIosTabBarState extends State<NativeIosTabBar> {
  late NativeIosBridge _bridge;
  int? _viewId;
  Brightness? _lastBrightness;

  @override
  void initState() {
    super.initState();
    _bridge = widget.bridge ?? NativeIosBridge.instance;
    _bridge.availabilityNotifier.addListener(_handleAvailabilityChanged);
    _bridge.probeSupport();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = Theme.of(context).brightness;
    if (_lastBrightness != null && _lastBrightness != brightness) {
      _pushUpdate(brightness);
    }
    _lastBrightness = brightness;
  }

  @override
  void didUpdateWidget(covariant NativeIosTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bridge != widget.bridge) {
      _bridge.availabilityNotifier.removeListener(_handleAvailabilityChanged);
      final oldViewId = _viewId;
      if (oldViewId != null) {
        _bridge.unregisterTabSelectionHandler(oldViewId);
        _viewId = null;
      }
      _bridge = widget.bridge ?? NativeIosBridge.instance;
      _bridge.availabilityNotifier.addListener(_handleAvailabilityChanged);
      _bridge.probeSupport();
    }

    if (oldWidget.selectedIndex != widget.selectedIndex ||
        !listEquals(oldWidget.tabs, widget.tabs)) {
      _pushUpdate(Theme.of(context).brightness);
    }
  }

  @override
  void dispose() {
    _bridge.availabilityNotifier.removeListener(_handleAvailabilityChanged);
    final viewId = _viewId;
    if (viewId != null) {
      _bridge.unregisterTabSelectionHandler(viewId);
      _viewId = null;
    }
    super.dispose();
  }

  void _handleAvailabilityChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleViewCreated(int viewId) {
    final previous = _viewId;
    if (previous != null && previous != viewId) {
      _bridge.unregisterTabSelectionHandler(previous);
    }
    _viewId = viewId;
    _bridge.registerTabSelectionHandler(viewId, (index) {
      if (mounted && index >= 0 && index < widget.tabs.length) {
        widget.onSelected(index);
      }
    });
    if (mounted) {
      _pushUpdate(Theme.of(context).brightness);
    }
  }

  void _pushUpdate(Brightness brightness) {
    final viewId = _viewId;
    if (viewId == null || !_bridge.isAvailable) return;
    _bridge.updateTabBar(
      viewId: viewId,
      selectedIndex: widget.selectedIndex,
      brightness: brightness,
      tabs: widget.tabs,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_bridge.isAvailable) {
      return widget.fallback;
    }

    final brightness = Theme.of(context).brightness;
    final creationParams = <String, Object?>{
      'selectedIndex': widget.selectedIndex,
      'brightness': brightness == Brightness.dark ? 'dark' : 'light',
      'tabs': [for (final tab in widget.tabs) tab.toMap()],
    };

    final builder = widget.platformViewBuilder;
    if (builder != null) {
      return SizedBox(
        height: widget.height,
        child: builder(context, creationParams, _handleViewCreated),
      );
    }

    return SizedBox(
      height: widget.height,
      child: UiKitView(
        viewType: NativeIosBridge.tabBarViewType,
        layoutDirection: Directionality.of(context),
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _handleViewCreated,
      ),
    );
  }
}
