import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Immutable specification describing a single item in the native iOS Tab Bar.
@immutable
class NativeIosTabSpec {
  const NativeIosTabSpec({
    required this.label,
    required this.sfSymbol,
    this.selectedSfSymbol,
  });

  final String label;
  final String sfSymbol;
  final String? selectedSfSymbol;

  Map<String, Object?> toMap() => {
    'label': label,
    'sfSymbol': sfSymbol,
    if (selectedSfSymbol != null) 'selectedSfSymbol': selectedSfSymbol,
  };

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is NativeIosTabSpec &&
            other.label == label &&
            other.sfSymbol == sfSymbol &&
            other.selectedSfSymbol == selectedSfSymbol);
  }

  @override
  int get hashCode => Object.hash(label, sfSymbol, selectedSfSymbol);
}

/// Action descriptor sent to the native iOS SwiftUI/UIKit sheet presenter.
@immutable
class NativeIosSheetAction {
  const NativeIosSheetAction({
    required this.id,
    required this.title,
    this.subtitle,
    this.sfSymbol,
    this.isSelected = false,
    this.isDestructive = false,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String? sfSymbol;
  final bool isSelected;
  final bool isDestructive;

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    if (subtitle != null) 'subtitle': subtitle,
    if (sfSymbol != null) 'sfSymbol': sfSymbol,
    'isSelected': isSelected,
    'isDestructive': isDestructive,
  };
}

/// Optional MethodChannel bridge to native SwiftUI/UIKit Platform Views on iOS
/// (`digital_archive/native_ios`).
///
/// Falls back safely to Flutter's `GlassSurface` renderer whenever running on
/// non-iOS platforms, inside widget tests, or when the native plugin channel is
/// unavailable or throws [MissingPluginException].
class NativeIosBridge {
  NativeIosBridge({
    MethodChannel? channel,
    this._isIosOverride,
    bool? forceAvailable,
  }) : _channel = channel ?? const MethodChannel(channelName),
       _forcedAvailable = forceAvailable {
    availabilityNotifier = ValueNotifier<bool>(forceAvailable ?? false);
    if (forceAvailable == true) {
      _hasProbed = true;
      _liquidGlassNative = false;
    }
    _channel.setMethodCallHandler(_handleIncomingCall);
  }

  static const String channelName = 'digital_archive/native_ios';
  static const String tabBarViewType = 'digital_archive/native_tab_bar';

  static NativeIosBridge _instance = NativeIosBridge();

  static NativeIosBridge get instance => _instance;

  @visibleForTesting
  static void setTestInstance(NativeIosBridge? bridge) {
    _instance = bridge ?? NativeIosBridge();
  }

  final MethodChannel _channel;
  final bool Function()? _isIosOverride;
  final bool? _forcedAvailable;

  late final ValueNotifier<bool> availabilityNotifier;
  final Map<int, ValueChanged<int>> _tabSelectionHandlers = {};

  bool _hasProbed = false;
  bool _liquidGlassNative = false;
  Future<bool>? _inFlightProbe;

  bool get _isIos {
    final override = _isIosOverride;
    if (override != null) return override();
    if (kIsWeb) return false;
    return Platform.isIOS;
  }

  /// True only on iOS after the native MethodChannel confirms support.
  bool get isAvailable => availabilityNotifier.value;

  /// True when the iOS host reports native iOS 26+ Liquid Glass support.
  bool get supportsNativeLiquidGlass => _liquidGlassNative;

  /// Probes the native iOS channel once and caches whether it is available.
  Future<bool> probeSupport() {
    if (_forcedAvailable != null) {
      return Future<bool>.value(_forcedAvailable);
    }
    if (!_isIos) {
      _hasProbed = true;
      _liquidGlassNative = false;
      availabilityNotifier.value = false;
      return Future<bool>.value(false);
    }
    if (_hasProbed) {
      return Future<bool>.value(availabilityNotifier.value);
    }
    final existing = _inFlightProbe;
    if (existing != null) return existing;

    final future = _executeProbe();
    _inFlightProbe = future;
    return future;
  }

  Future<bool> _executeProbe() async {
    try {
      final raw = await _channel.invokeMethod<dynamic>('isSupported');
      var supported = false;
      var liquidGlass = false;
      if (raw is Map) {
        supported = raw['supported'] == true;
        liquidGlass = raw['liquidGlassNative'] == true;
      } else if (raw is bool) {
        supported = raw;
      }
      _liquidGlassNative = liquidGlass;
      _hasProbed = true;
      availabilityNotifier.value = supported;
      return supported;
    } on MissingPluginException {
      _liquidGlassNative = false;
      _hasProbed = true;
      availabilityNotifier.value = false;
      return false;
    } on PlatformException {
      _liquidGlassNative = false;
      _hasProbed = true;
      availabilityNotifier.value = false;
      return false;
    } finally {
      _inFlightProbe = null;
    }
  }

  void registerTabSelectionHandler(int viewId, ValueChanged<int> onSelected) {
    _tabSelectionHandlers[viewId] = onSelected;
  }

  void unregisterTabSelectionHandler(int viewId) {
    _tabSelectionHandlers.remove(viewId);
  }

  Future<dynamic> _handleIncomingCall(MethodCall call) async {
    if (call.method == 'onTabSelected') {
      final args = call.arguments;
      if (args is Map) {
        final rawViewId = args['viewId'];
        final rawIndex = args['index'];
        if (rawViewId is int && rawIndex is int) {
          _tabSelectionHandlers[rawViewId]?.call(rawIndex);
        }
      }
    }
    return null;
  }

  /// Sends updated tab bar state to an existing native `UiKitView` instance.
  Future<bool> updateTabBar({
    required int viewId,
    required int selectedIndex,
    required Brightness brightness,
    required List<NativeIosTabSpec> tabs,
  }) async {
    if (!isAvailable) return false;
    try {
      final result = await _channel.invokeMethod<bool>('updateTabBar', {
        'viewId': viewId,
        'selectedIndex': selectedIndex,
        'brightness': brightness == Brightness.dark ? 'dark' : 'light',
        'tabs': [for (final tab in tabs) tab.toMap()],
      });
      return result ?? false;
    } on MissingPluginException {
      availabilityNotifier.value = false;
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Attempts to present a native SwiftUI/UIKit sheet, returning `handled: false`
  /// when the bridge is unavailable so callers fall back seamlessly to Flutter.
  Future<({bool handled, String? selectedId})> tryShowNativeIosSheet({
    String? title,
    String? message,
    List<String> detents = const ['medium', 'large'],
    required Brightness brightness,
    String? cancelLabel,
    required List<NativeIosSheetAction> actions,
  }) async {
    if (!isAvailable) {
      return (handled: false, selectedId: null);
    }
    try {
      final result = await _channel.invokeMethod<String?>('showSheet', {
        'title': ?title,
        'message': ?message,
        'detents': detents,
        'brightness': brightness == Brightness.dark ? 'dark' : 'light',
        'cancelLabel': ?cancelLabel,
        'actions': [for (final action in actions) action.toMap()],
      });
      return (handled: true, selectedId: result);
    } on MissingPluginException {
      availabilityNotifier.value = false;
      return (handled: false, selectedId: null);
    } on PlatformException {
      return (handled: false, selectedId: null);
    }
  }

  /// Convenience wrapper returning only the selected action ID, or `null`.
  Future<String?> showNativeIosSheet({
    String? title,
    String? message,
    List<String> detents = const ['medium', 'large'],
    required Brightness brightness,
    String? cancelLabel,
    required List<NativeIosSheetAction> actions,
  }) async {
    final res = await tryShowNativeIosSheet(
      title: title,
      message: message,
      detents: detents,
      brightness: brightness,
      cancelLabel: cancelLabel,
      actions: actions,
    );
    return res.selectedId;
  }

  @visibleForTesting
  void disposeForTest() {
    _tabSelectionHandlers.clear();
    _channel.setMethodCallHandler(null);
    availabilityNotifier.dispose();
  }
}
