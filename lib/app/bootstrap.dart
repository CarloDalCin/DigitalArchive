import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/core_database.dart';
import '../core/database/module_db_factory.dart';
import '../core/localization/locale_controller.dart';
import '../core/registry/module_registry.dart';
import '../modules/euro_coins/euro_coins_module.dart';
import 'providers.dart';

/// Holds initialized runtime services injected into [ProviderScope].
class AppBootstrap {
  const AppBootstrap({
    required this.coreDatabase,
    required this.dbFactory,
    required this.moduleRegistry,
    required this.initialLocalePreference,
  });

  final CoreDatabase coreDatabase;
  final ModuleDbFactory dbFactory;
  final ModuleRegistry moduleRegistry;
  final AppLocalePreference initialLocalePreference;

  List<dynamic> get overrides => [
    coreDatabaseProvider.overrideWithValue(coreDatabase),
    moduleDbFactoryProvider.overrideWithValue(dbFactory),
    moduleRegistryProvider.overrideWithValue(moduleRegistry),
    initialLocalePreferenceProvider.overrideWithValue(initialLocalePreference),
  ];
}

/// Initializes the central SQLite DB, registers built-in module factories, and
/// bootstraps `euro_coins` on first launch only (so user uninstalls persist).
Future<AppBootstrap> bootstrapApp({
  CoreDatabase? coreDatabaseOverride,
  ModuleDbFactory? dbFactoryOverride,
  bool seedDefaultModules = true,
}) async {
  final FileSystemModuleDbFactory? fsFactory = dbFactoryOverride == null
      ? FileSystemModuleDbFactory()
      : null;
  final dbFactory = dbFactoryOverride ?? fsFactory!;
  final coreDb = coreDatabaseOverride ??
      CoreDatabase(await fsFactory!.openCoreExecutor());

  final registry = ModuleRegistry(
    coreDatabase: coreDb,
    dbFactory: dbFactory,
  );

  // Register available module factories (the Plugin Store activates these).
  registry.registerFactory('euro_coins', EuroCoinsModule.new);

  await registry.bootstrap(
    defaultModuleIds: seedDefaultModules ? const ['euro_coins'] : const [],
  );

  final savedLocaleRaw = await coreDb.getPreference(kLocalePreferenceKey);
  final initialLocale = AppLocalePreference.fromStorageValue(savedLocaleRaw);

  return AppBootstrap(
    coreDatabase: coreDb,
    dbFactory: dbFactory,
    moduleRegistry: registry,
    initialLocalePreference: initialLocale,
  );
}
