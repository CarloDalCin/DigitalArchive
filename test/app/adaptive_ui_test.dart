import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:digital_archive/app/app.dart';
import 'package:digital_archive/app/bootstrap.dart';
import 'package:digital_archive/app/providers.dart';
import 'package:digital_archive/core/adaptive_ui/adaptive_ui.dart';
import 'package:digital_archive/core/database/core_database.dart';
import 'package:digital_archive/core/database/module_db_factory.dart';
import 'package:digital_archive/core/diagnostics/permission_diagnostics_service.dart';
import 'package:digital_archive/core/domain/module_scanner.dart';
import 'package:digital_archive/core/storage/backup_file_service.dart';
import 'package:digital_archive/core/storage/photo_storage_service.dart';
import 'package:digital_archive/core/storage/preview_image_cache_service.dart';
import 'package:digital_archive/core/store/plugin_store_repository.dart';
import 'package:digital_archive/features/item_detail/item_detail_screen.dart';
import 'package:digital_archive/features/scanner/scan_confirmation_sheet.dart';
import 'package:digital_archive/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeDiagnosticsService implements PermissionDiagnosticsService {
  const _FakeDiagnosticsService();

  @override
  Future<PermissionDiagnosticsSnapshot> checkPermissions() async {
    return const PermissionDiagnosticsSnapshot(
      camera: DiagnosticPermissionState.granted,
      photos: DiagnosticPermissionState.limited,
    );
  }

  @override
  Future<DiagnosticPermissionState> requestCameraPermission() async =>
      DiagnosticPermissionState.granted;

  @override
  Future<bool> openSystemSettings() async => true;
}

void main() {
  final storeCatalogJson =
      File('assets/plugin_store/catalog.json').readAsStringSync();

  Future<({AppBootstrap boot, CoreDatabase coreDb, Directory tempDir})>
  createInMemoryBoot(WidgetTester tester) async {
    final tempDir = Directory.systemTemp.createTempSync('adaptive_test_');
    final coreDb = CoreDatabase.forTesting(NativeDatabase.memory());
    final boot = (await tester.runAsync(
      () => bootstrapApp(
        coreDatabaseOverride: coreDb,
        dbFactoryOverride: InMemoryModuleDbFactory(),
        photoStorageOverride: PhotoStorageService(baseDirectory: tempDir),
        previewImageCacheOverride: PreviewImageCacheService(
          baseDirectory: tempDir,
          httpFetcherOverride: (_, _) async => null,
        ),
        backupFileOverride: LocalBackupFileService(baseDirectory: tempDir),
        permissionDiagnosticsOverride: const _FakeDiagnosticsService(),
        seedDefaultModules: true,
      ),
    ))!;
    return (boot: boot, coreDb: coreDb, tempDir: tempDir);
  }

  Widget buildApp(AppBootstrap boot, TargetPlatform platform) {
    return ProviderScope(
      overrides: [
        ...boot.overrides,
        pluginStoreRepositoryProvider.overrideWithValue(
          PluginStoreRepository(rawJsonOverride: storeCatalogJson),
        ),
      ],
      child: DigitalArchiveApp(platformOverride: platform),
    );
  }

  testWidgets('renders Material 3 shell with collector settings, diagnostics sheet, and UI style switching', (
    tester,
  ) async {
    final setup = await createInMemoryBoot(tester);
    addTearDown(() async {
      await setup.boot.moduleRegistry.disposeAll();
      await setup.coreDb.close();
      if (await setup.tempDir.exists()) {
        await setup.tempDir.delete(recursive: true);
      }
    });

    await tester.pumpWidget(buildApp(setup.boot, TargetPlatform.android));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(CupertinoTabBar), findsNothing);
    expect(find.text('Euro Coins'), findsOneWidget);

    await tester.tap(find.text('Plugin Store'));
    await tester.pumpAndSettle();
    expect(find.text('Ancient Coins'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance & Preferences'), findsOneWidget);
    expect(find.text('Interface style'), findsOneWidget);
    expect(find.text('Collection & Images'), findsOneWidget);
    // Plugin-specific settings must NOT leak into core SettingsScreen.
    expect(find.text('Collection mode'), findsNothing);

    // Open Euro Coins -> ModuleSettingsScreen displays Collection mode dynamically.
    await tester.scrollUntilVisible(
      find.text('Euro Coins'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Euro Coins'));
    await tester.pumpAndSettle();
    expect(find.text('Collection mode'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Dark'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Switch theme to Dark and verify MaterialApp updates.
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);

    // Switch UI style to Material 3 × Liquid Glass Fusion.
    await tester.tap(find.text('Interface style'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Material 3 × Liquid Glass'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(GlassSurface), findsWidgets);
    expect(
      AdaptiveUiStyleScope.of(
        tester.element(find.text('Appearance & Preferences')),
      ),
      ResolvedUiStyle.materialLiquidFusion,
    );

    // Switch UI style to Liquid Glass on Android -> renders CupertinoApp + GlassSurface pill dock.
    await tester.tap(find.text('Interface style'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Liquid Glass'));
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoApp), findsOneWidget);
    expect(find.byType(CupertinoTabBar), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(GlassSurface), findsWidgets);

    // Switch back to Material 3 to verify Italian locale + Diagnostics modal.
    await tester.tap(
      find.descendant(
        of: find.byType(GlassSurface),
        matching: find.text('Settings'),
      ).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Interface style'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Material 3'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();
    expect(find.text('Impostazioni'), findsWidgets);
    expect(find.text('Store Plugin'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Diagnostica'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Diagnostica'));
    await tester.pumpAndSettle();
    expect(find.text('Permesso fotocamera'), findsOneWidget);
    expect(find.text('Concesso'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders modernized Liquid Glass shell on iOS and can switch to Material 3', (
    tester,
  ) async {
    final setup = await createInMemoryBoot(tester);
    addTearDown(() async {
      await setup.boot.moduleRegistry.disposeAll();
      await setup.coreDb.close();
      if (await setup.tempDir.exists()) {
        await setup.tempDir.delete(recursive: true);
      }
    });

    await tester.pumpWidget(buildApp(setup.boot, TargetPlatform.iOS));
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoApp), findsOneWidget);
    expect(find.byType(CupertinoTabBar), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(GlassSurface), findsWidgets);
    expect(find.text('Euro Coins'), findsOneWidget);

    await tester.tap(find.text('Plugin Store'));
    await tester.pumpAndSettle();
    expect(find.text('Ancient Coins'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('World Banknotes'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance & Preferences'), findsOneWidget);
    expect(find.text('Collection mode'), findsNothing);

    // Switch to Dark theme on Cupertino and verify explicit brightness.
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final cupertinoApp =
        tester.widget<CupertinoApp>(find.byType(CupertinoApp));
    expect(cupertinoApp.theme?.brightness, Brightness.dark);

    // Switch UI style explicitly to Material 3 on iOS.
    await tester.tap(find.text('Interface style'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Material 3'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ItemDetailScreen derives Duplicate badge from quantity and collapses More details', (
    tester,
  ) async {
    final setup = await createInMemoryBoot(tester);
    addTearDown(() async {
      await setup.boot.moduleRegistry.disposeAll();
      await setup.coreDb.close();
      if (await setup.tempDir.exists()) {
        await setup.tempDir.delete(recursive: true);
      }
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...setup.boot.overrides,
          pluginStoreRepositoryProvider.overrideWithValue(
            PluginStoreRepository(rawJsonOverride: storeCatalogJson),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ItemDetailScreen(
            moduleId: 'euro_coins',
            itemId: 'circ_it_200',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // No manual Duplicate segmented toggle; More details collapsed initially.
    expect(find.text('Duplicate'), findsNothing);
    expect(find.text('In collection'), findsOneWidget);
    expect(find.text('More details'), findsOneWidget);
    expect(find.text('Personal notes'), findsNothing);

    // Increment quantity twice -> Duplicate (x2) badge appears automatically.
    final plusButton = find.byIcon(Icons.add_circle_outline);
    await tester.tap(plusButton);
    await tester.pumpAndSettle();
    expect(find.text('Duplicate (x2)'), findsNothing);
    expect(find.text('Condition grade'), findsOneWidget);

    await tester.tap(plusButton);
    await tester.pumpAndSettle();
    expect(find.text('Duplicate (x2)'), findsOneWidget);

    // Expand More details to reveal optional fields.
    await tester.tap(find.text('More details'));
    await tester.pumpAndSettle();
    expect(find.text('Personal notes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ScanConfirmationSheet renders ML-inactive notice on iOS without Material errors', (
    tester,
  ) async {
    final setup = await createInMemoryBoot(tester);
    final samplePhoto = File('${setup.tempDir.path}/coin_front.jpg');
    samplePhoto.writeAsBytesSync(const [0, 1, 2, 3]);
    addTearDown(() async {
      await setup.boot.moduleRegistry.disposeAll();
      await setup.coreDb.close();
      if (await setup.tempDir.exists()) {
        await setup.tempDir.delete(recursive: true);
      }
    });

    final module = setup.boot.moduleRegistry.getModule('euro_coins')!;
    final capability = module.scannerCapability!;
    final scanResult = await capability.scanner.scan(
      ScanCaptureInput(
        obversePhotoPath: samplePhoto.path,
        activeLocale: const Locale('en'),
      ),
    );

    await tester.pumpWidget(buildApp(setup.boot, TargetPlatform.iOS));
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Euro Coins'));
    showScanConfirmationSheet(
      context: context,
      module: module,
      capability: capability,
      result: scanResult,
      localizer: ProviderScope.containerOf(context)
          .read(federatedLocalizerProvider),
      activeLocale: const Locale('en'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Assisted mode · ML inactive'), findsOneWidget);
    expect(find.text('Add to catalog'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('GlassSurface drops BackdropFilter under disableAnimations and highContrast', (
    tester,
  ) async {
    Future<void> pumpGlass({
      required bool disableAnimations,
      required bool highContrast,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              disableAnimations: disableAnimations,
              highContrast: highContrast,
            ),
            child: const Scaffold(
              body: GlassSurface(child: Text('Glass Pill')),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    await pumpGlass(disableAnimations: false, highContrast: false);
    expect(find.byType(BackdropFilter), findsOneWidget);

    await pumpGlass(disableAnimations: true, highContrast: false);
    expect(find.byType(BackdropFilter), findsNothing);

    await pumpGlass(disableAnimations: false, highContrast: true);
    expect(find.byType(BackdropFilter), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
