import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:digital_archive/app/providers.dart';
import 'package:digital_archive/core/adaptive_ui/adaptive_ui.dart';
import 'package:digital_archive/core/database/core_database.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('RenderStyle persistence', () {
    test('persists native <-> fusion in CoreDatabase across reloads', () async {
      final db = CoreDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final container1 = ProviderContainer(
        overrides: [
          coreDatabaseProvider.overrideWithValue(db),
          initialUiStylePreferenceProvider.overrideWithValue(RenderStyle.native),
        ],
      );
      addTearDown(container1.dispose);

      expect(container1.read(uiStylePreferenceProvider), RenderStyle.native);

      await container1
          .read(uiStylePreferenceProvider.notifier)
          .setPreference(RenderStyle.fusion);
      expect(container1.read(uiStylePreferenceProvider), RenderStyle.fusion);
      expect(await db.getPreference(kUiStylePreferenceKey), 'fusion');

      // Reload from DB simulating app restart.
      final reloaded = RenderStyle.fromStorageValue(
        await db.getPreference(kUiStylePreferenceKey),
      );
      expect(reloaded, RenderStyle.fusion);

      await container1
          .read(uiStylePreferenceProvider.notifier)
          .setPreference(RenderStyle.native);
      expect(await db.getPreference(kUiStylePreferenceKey), 'native');
    });
  });

  group('NativeIosBridge fallback & MethodChannel contract', () {
    const channel = MethodChannel(NativeIosBridge.channelName);

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      NativeIosBridge.setTestInstance(null);
    });

    test('falls back to unavailable when platform is non-iOS or MissingPluginException', () async {
      final androidBridge = NativeIosBridge(
        channel: channel,
        isIosOverride: () => false,
      );
      addTearDown(androidBridge.disposeForTest);
      expect(await androidBridge.probeSupport(), isFalse);
      expect(androidBridge.isAvailable, isFalse);

      // Simulate iOS where plugin channel is absent / unimplemented.
      final iosMissingBridge = NativeIosBridge(
        channel: channel,
        isIosOverride: () => true,
      );
      addTearDown(iosMissingBridge.disposeForTest);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            channel,
            (_) async => throw MissingPluginException('not registered'),
          );

      expect(await iosMissingBridge.probeSupport(), isFalse);
      expect(iosMissingBridge.isAvailable, isFalse);
    });

    testWidgets('NativeIosTabBar renders GlassSurface fallback when bridge unavailable', (
      tester,
    ) async {
      final bridge = NativeIosBridge(
        channel: channel,
        isIosOverride: () => true,
      );
      addTearDown(bridge.disposeForTest);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            channel,
            (_) async => throw MissingPluginException('missing'),
          );

      await tester.pumpWidget(
        MaterialApp(
          home: AdaptiveUiStyleScope(
            style: ResolvedUiStyle.liquidGlass,
            renderStyle: RenderStyle.native,
            child: Scaffold(
              body: NativeIosTabBar(
                bridge: bridge,
                selectedIndex: 0,
                onSelected: (_) {},
                tabs: const [
                  NativeIosTabSpec(
                    label: 'Library',
                    sfSymbol: 'rectangle.stack',
                  ),
                  NativeIosTabSpec(
                    label: 'Settings',
                    sfSymbol: 'gearshape',
                  ),
                ],
                fallback: const GlassSurface(
                  child: Text('Flutter Glass Fallback'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Flutter Glass Fallback'), findsOneWidget);
      expect(find.byType(GlassSurface), findsOneWidget);
      expect(find.byType(UiKitView), findsNothing);
    });

    testWidgets('NativeIosTabBar sends creationParams, updateTabBar, and dispatches onTabSelected', (
      tester,
    ) async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            if (call.method == 'isSupported') {
              return {
                'supported': true,
                'iosVersion': '26.0',
                'liquidGlassNative': true,
              };
            }
            if (call.method == 'updateTabBar') {
              return true;
            }
            return null;
          });

      final bridge = NativeIosBridge(
        channel: channel,
        isIosOverride: () => true,
      );
      addTearDown(bridge.disposeForTest);

      var selected = 0;
      Brightness brightness = Brightness.light;
      Map<String, Object?>? capturedCreationParams;
      late StateSetter outerSetState;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            outerSetState = setState;
            return MaterialApp(
              theme: ThemeData(brightness: brightness, useMaterial3: true),
              home: AdaptiveUiStyleScope(
                style: ResolvedUiStyle.liquidGlass,
                renderStyle: RenderStyle.native,
                child: Scaffold(
                  body: NativeIosTabBar(
                    bridge: bridge,
                    selectedIndex: selected,
                    onSelected: (index) => setState(() => selected = index),
                    tabs: const [
                      NativeIosTabSpec(
                        label: 'Library',
                        sfSymbol: 'rectangle.stack',
                        selectedSfSymbol: 'rectangle.stack.fill',
                      ),
                      NativeIosTabSpec(
                        label: 'Settings',
                        sfSymbol: 'gearshape',
                        selectedSfSymbol: 'gearshape.fill',
                      ),
                    ],
                    fallback: const Text('Fallback'),
                    platformViewBuilder: (ctx, params, onCreated) {
                      if (capturedCreationParams == null) {
                        capturedCreationParams = params;
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => onCreated(42),
                        );
                      }
                      return const Text('Mock SwiftUI TabBar');
                    },
                  ),
                ),
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(bridge.isAvailable, isTrue);
      expect(bridge.supportsNativeLiquidGlass, isTrue);
      expect(find.text('Mock SwiftUI TabBar'), findsOneWidget);
      expect(find.text('Fallback'), findsNothing);
      expect(capturedCreationParams, {
        'selectedIndex': 0,
        'brightness': 'light',
        'tabs': [
          {
            'label': 'Library',
            'sfSymbol': 'rectangle.stack',
            'selectedSfSymbol': 'rectangle.stack.fill',
          },
          {
            'label': 'Settings',
            'sfSymbol': 'gearshape',
            'selectedSfSymbol': 'gearshape.fill',
          },
        ],
      });

      // Verify initial updateTabBar call + dark brightness update.
      outerSetState(() {
        selected = 1;
        brightness = Brightness.dark;
      });
      await tester.pumpAndSettle();

      final updateCalls = calls.where((c) => c.method == 'updateTabBar').toList();
      expect(updateCalls, isNotEmpty);
      final latestArgs = Map<Object?, Object?>.from(
        updateCalls.last.arguments as Map,
      );
      expect(latestArgs['viewId'], 42);
      expect(latestArgs['selectedIndex'], 1);
      expect(latestArgs['brightness'], 'dark');
      expect((latestArgs['tabs'] as List).length, 2);

      // Simulate native SwiftUI tapping tab 0 -> invokes Dart callback.
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            NativeIosBridge.channelName,
            const StandardMethodCodec().encodeMethodCall(
              const MethodCall('onTabSelected', {'viewId': 42, 'index': 0}),
            ),
            (_) {},
          );
      await tester.pumpAndSettle();
      expect(selected, 0);
    });

    testWidgets('showAdaptiveActionSheet calls native showSheet and falls back on MissingPluginException', (
      tester,
    ) async {
      final sheetCalls = <MethodCall>[];
      var throwMissing = false;
      String? nextResult = 'eur';

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            sheetCalls.add(call);
            if (call.method == 'isSupported') {
              return {'supported': true, 'liquidGlassNative': false};
            }
            if (call.method == 'showSheet') {
              if (throwMissing) {
                throw MissingPluginException('unimplemented');
              }
              return nextResult;
            }
            return null;
          });

      final bridge = NativeIosBridge(
        channel: channel,
        isIosOverride: () => true,
      );
      addTearDown(bridge.disposeForTest);

      String? picked;
      await tester.pumpWidget(
        CupertinoApp(
          builder: (context, child) => AdaptiveUiStyleScope(
            style: ResolvedUiStyle.liquidGlass,
            renderStyle: RenderStyle.native,
            child: Theme(
              data: ThemeData(
                useMaterial3: true,
                brightness: Brightness.dark,
                platform: TargetPlatform.iOS,
              ),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
          home: Builder(
            builder: (context) => CupertinoButton(
              child: const Text('Open Sheet'),
              onPressed: () async {
                picked = await showAdaptiveActionSheet<String>(
                  context: context,
                  title: 'Currency',
                  bridge: bridge,
                  actions: const [
                    AdaptiveSheetAction(
                      id: 'eur',
                      value: 'EUR',
                      title: 'EUR €',
                      isSelected: true,
                    ),
                    AdaptiveSheetAction(
                      id: 'usd',
                      value: 'USD',
                      title: 'USD \$',
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );

      // Native handled selection.
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();
      expect(picked, 'EUR');
      final showCall = sheetCalls.firstWhere((c) => c.method == 'showSheet');
      final args = Map<Object?, Object?>.from(showCall.arguments as Map);
      expect(args['title'], 'Currency');
      expect(args['brightness'], 'dark');
      expect(args['detents'], ['medium', 'large']);
      expect((args['actions'] as List).length, 2);

      // Native dismissed (returns null) -> MUST NOT open Flutter fallback sheet.
      nextResult = null;
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();
      expect(picked, isNull);
      expect(find.byType(GlassSurface), findsNothing);

      // MissingPluginException -> falls back automatically to GlassSurface sheet.
      throwMissing = true;
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();
      expect(find.byType(GlassSurface), findsOneWidget);
      expect(find.text('USD \$'), findsOneWidget);
      await tester.tap(find.text('USD \$'));
      await tester.pumpAndSettle();
      expect(picked, 'USD');
    });
  });
}
