import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:digital_archive/app/app.dart';
import 'package:digital_archive/app/bootstrap.dart';
import 'package:digital_archive/app/providers.dart';
import 'package:digital_archive/core/database/core_database.dart';
import 'package:digital_archive/core/database/module_db_factory.dart';
import 'package:digital_archive/core/diagnostics/permission_diagnostics_service.dart';
import 'package:digital_archive/core/domain/module_scanner.dart';
import 'package:digital_archive/core/storage/backup_file_service.dart';
import 'package:digital_archive/core/storage/photo_storage_service.dart';
import 'package:digital_archive/core/store/plugin_store_repository.dart';
import 'package:digital_archive/features/scanner/scan_confirmation_sheet.dart';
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

  testWidgets('renders Material 3 shell with theme, locale, backup and diagnostics', (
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
    expect(find.text('Appearance & Language'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);

    // Switch theme to Dark and verify MaterialApp updates.
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);

    // Switch app language to Italian and verify live UI translation.
    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();
    expect(find.text('Impostazioni'), findsWidgets);
    expect(find.text('Store Plugin'), findsOneWidget);

    // Verify Data & Backup and Diagnostics sections exist.
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Permesso fotocamera'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Info e Diagnostica'), findsOneWidget);
    expect(find.text('Concesso'), findsOneWidget);
  });

  testWidgets('renders pure Cupertino shell on iOS with explicit dark brightness', (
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

    expect(find.byType(CupertinoTabBar), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Euro Coins'), findsOneWidget);

    await tester.tap(find.text('Plugin Store'));
    await tester.pumpAndSettle();
    expect(find.text('Ancient Coins'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('World Banknotes'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance & Language'), findsOneWidget);

    // Switch to Dark theme on Cupertino and verify explicit brightness.
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final cupertinoApp =
        tester.widget<CupertinoApp>(find.byType(CupertinoApp));
    expect(cupertinoApp.theme?.brightness, Brightness.dark);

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
}
