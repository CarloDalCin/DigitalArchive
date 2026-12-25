import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:digital_archive/app/app.dart';
import 'package:digital_archive/app/bootstrap.dart';
import 'package:digital_archive/app/providers.dart';
import 'package:digital_archive/core/database/core_database.dart';
import 'package:digital_archive/core/database/module_db_factory.dart';
import 'package:digital_archive/core/store/plugin_store_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final catalogJson = File('assets/plugin_store/catalog.json').readAsStringSync();

  Future<({AppBootstrap boot, CoreDatabase coreDb})> createInMemoryBoot() async {
    final coreDb = CoreDatabase.forTesting(NativeDatabase.memory());
    final boot = await bootstrapApp(
      coreDatabaseOverride: coreDb,
      dbFactoryOverride: InMemoryModuleDbFactory(),
      seedDefaultModules: true,
    );
    return (boot: boot, coreDb: coreDb);
  }

  Widget buildApp(AppBootstrap boot, TargetPlatform platform) {
    return ProviderScope(
      overrides: [
        coreDatabaseProvider.overrideWithValue(boot.coreDatabase),
        moduleDbFactoryProvider.overrideWithValue(boot.dbFactory),
        moduleRegistryProvider.overrideWithValue(boot.moduleRegistry),
        initialLocalePreferenceProvider.overrideWithValue(
          boot.initialLocalePreference,
        ),
        pluginStoreRepositoryProvider.overrideWithValue(
          PluginStoreRepository(rawJsonOverride: catalogJson),
        ),
      ],
      child: DigitalArchiveApp(platformOverride: platform),
    );
  }

  testWidgets('renders Material 3 shell on Android and switches tabs', (
    tester,
  ) async {
    final setup = await createInMemoryBoot();
    addTearDown(() async {
      await setup.boot.moduleRegistry.disposeAll();
      await setup.coreDb.close();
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
    expect(find.text('Language'), findsOneWidget);

    // Switch app language to Italian and verify live UI translation.
    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();
    expect(find.text('Impostazioni'), findsWidgets);
    expect(find.text('Store Plugin'), findsOneWidget);
  });

  testWidgets('renders pure Cupertino shell on iOS without Material errors', (
    tester,
  ) async {
    final setup = await createInMemoryBoot();
    addTearDown(() async {
      await setup.boot.moduleRegistry.disposeAll();
      await setup.coreDb.close();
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
    expect(find.text('Language'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
