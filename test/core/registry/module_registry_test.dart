import 'dart:async';
import 'dart:ui';

import 'package:digital_archive/core/database/core_database.dart';
import 'package:digital_archive/core/database/module_db_factory.dart';
import 'package:digital_archive/core/domain/collection_item.dart';
import 'package:digital_archive/core/domain/collection_module.dart';
import 'package:digital_archive/core/domain/field_schema.dart';
import 'package:digital_archive/core/domain/filter_spec.dart';
import 'package:digital_archive/core/domain/module_scanner.dart';
import 'package:digital_archive/core/domain/module_settings.dart';
import 'package:digital_archive/core/domain/module_stats.dart';
import 'package:digital_archive/core/domain/ownership_state.dart';
import 'package:digital_archive/core/localization/module_localization.dart';
import 'package:digital_archive/core/registry/module_registry.dart';
import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeModule implements CollectionModule {
  _FakeModule(this.id);

  final String id;
  bool initialized = false;
  bool seeded = false;
  bool disposed = false;

  @override
  ModuleMetadata get metadata => ModuleMetadata(
    id: id,
    version: '1.0.0',
    author: 'Test',
    titleKey: '$id.title',
    descriptionKey: '$id.desc',
    iconName: 'extension',
    categoryFieldId: 'cat',
    dbFileName: 'module_$id.sqlite',
  );

  @override
  ModuleLocalizationProvider get localization => MapModuleLocalizationProvider(
    baseLocale: const Locale('en'),
    initialTranslations: {
      const Locale('en'): {'$id.title': id, '$id.desc': 'desc'},
    },
  );

  @override
  List<FieldDefinition> get fieldSchema => const [];

  @override
  List<FilterDefinition> get supportedFilters => const [];

  @override
  List<SortOption> get sortOptions => const [];

  @override
  ModuleScannerCapability? get scannerCapability => null;

  @override
  List<ModuleSettingDefinition> get settingsSchema => const [
    ModuleSettingDefinition(
      key: 'sample_flag',
      labelKey: 'sample.flag',
      type: ModuleSettingType.boolean,
      defaultValue: false,
    ),
  ];

  final Map<String, Object?> _settings = {'sample_flag': false};

  @override
  Map<String, Object?> get currentSettings => Map.unmodifiable(_settings);

  @override
  Future<void> applySetting(String key, Object value) async {
    _settings[key] = value;
  }

  @override
  Future<ImportResult> importData(
    Map<String, dynamic> payload, {
    bool merge = true,
  }) async {
    final items = payload['items'];
    final count = items is List ? items.length : 0;
    return ImportResult(importedCount: count, updatedCount: 0, skippedCount: 0);
  }

  @override
  Future<void> initialize({required QueryExecutor executor}) async {
    initialized = true;
    await executor.close();
  }

  @override
  Future<void> seedIfEmpty() async {
    seeded = true;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }

  @override
  Future<Map<String, dynamic>> exportData() async => {'module': id};

  @override
  CollectionItem fromJson(Map<String, dynamic> json) =>
      throw UnimplementedError();

  @override
  Future<CollectionItem?> getItemById(String itemId) async => null;

  @override
  Future<ModuleStats> getStats() async => ModuleStats.empty(id);

  @override
  Future<List<CollectionItem>> queryItems(FilterQuery query) async => const [];

  @override
  Future<void> resetUserData() async {}

  @override
  Map<String, dynamic> toJson(CollectionItem item) => throw UnimplementedError();

  @override
  Future<void> upsertOwnership(String itemId, ItemOwnership ownership) async {}

  @override
  Stream<List<CollectionItem>> watchItems(FilterQuery query) =>
      Stream.value(const []);

  @override
  Stream<ModuleStats> watchStats() => Stream.value(ModuleStats.empty(id));
}

void main() {
  late CoreDatabase coreDb;
  late InMemoryModuleDbFactory dbFactory;
  late ModuleRegistry registry;

  setUp(() {
    coreDb = CoreDatabase.forTesting(NativeDatabase.memory());
    dbFactory = InMemoryModuleDbFactory();
    registry = ModuleRegistry(coreDatabase: coreDb, dbFactory: dbFactory);
  });

  tearDown(() async {
    await registry.disposeAll();
    await coreDb.close();
  });

  group('ModuleRegistry', () {
    test('rejects duplicate factory registration', () {
      registry.registerFactory('euro_coins', () => _FakeModule('euro_coins'));

      expect(
        () => registry.registerFactory(
          'euro_coins',
          () => _FakeModule('euro_coins'),
        ),
        throwsA(isA<ModuleRegistryException>()),
      );
    });

    test('bootstraps default modules once and preserves uninstall', () async {
      registry.registerFactory('euro_coins', () => _FakeModule('euro_coins'));
      await registry.bootstrap(defaultModuleIds: const ['euro_coins']);

      expect(registry.isInstalled('euro_coins'), isTrue);
      expect(registry.isEnabled('euro_coins'), isTrue);
      expect(dbFactory.createdFiles, contains('module_euro_coins.sqlite'));

      await registry.uninstallModule('euro_coins');
      expect(registry.isInstalled('euro_coins'), isFalse);
      expect(dbFactory.deletedFiles, contains('module_euro_coins.sqlite'));

      // Re-bootstrapping with same DB must NOT reinstall an explicitly removed module.
      final secondRegistry = ModuleRegistry(
        coreDatabase: coreDb,
        dbFactory: dbFactory,
      );
      secondRegistry.registerFactory(
        'euro_coins',
        () => _FakeModule('euro_coins'),
      );
      await secondRegistry.bootstrap(defaultModuleIds: const ['euro_coins']);

      expect(secondRegistry.isInstalled('euro_coins'), isFalse);
      await secondRegistry.disposeAll();
    });

    test('installs, toggles enabled state, and uninstalls cleanly', () async {
      _FakeModule? created;
      registry.registerFactory('stamps', () {
        created = _FakeModule('stamps');
        return created!;
      });

      await registry.installModule('stamps');
      expect(created?.initialized, isTrue);
      expect(created?.seeded, isTrue);
      expect(registry.getEnabledModules(), hasLength(1));

      await registry.setModuleEnabled('stamps', false);
      expect(registry.isInstalled('stamps'), isTrue);
      expect(registry.isEnabled('stamps'), isFalse);
      expect(registry.getEnabledModules(), isEmpty);

      await registry.uninstallModule('stamps');
      expect(created?.disposed, isTrue);
      expect(registry.isInstalled('stamps'), isFalse);
      expect(dbFactory.deletedFiles, contains('module_stamps.sqlite'));
    });

    test('reloads installed modules from CoreDatabase on bootstrap', () async {
      registry.registerFactory('euro_coins', () => _FakeModule('euro_coins'));
      await registry.installModule('euro_coins');
      await registry.setModuleEnabled('euro_coins', false);

      final reloaded = ModuleRegistry(
        coreDatabase: coreDb,
        dbFactory: dbFactory,
      );
      reloaded.registerFactory('euro_coins', () => _FakeModule('euro_coins'));
      await reloaded.bootstrap();

      expect(reloaded.isInstalled('euro_coins'), isTrue);
      expect(reloaded.isEnabled('euro_coins'), isFalse);
      expect(reloaded.getModule('euro_coins'), isNotNull);
      await reloaded.disposeAll();
    });
  });
}
