import 'dart:io';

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
import 'package:digital_archive/core/preferences/app_preferences.dart';
import 'package:digital_archive/core/registry/module_registry.dart';
import 'package:digital_archive/core/storage/backup_file_service.dart';
import 'package:digital_archive/core/storage/photo_storage_service.dart';
import 'package:digital_archive/core/theme/theme_controller.dart';
import 'package:digital_archive/core/theme/ui_style_controller.dart';
import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _SettingsStubModule implements CollectionModule {
  _SettingsStubModule(this.id);
  final String id;
  final Map<String, Object?> _settings = {'require_reverse': false};

  @override
  ModuleMetadata get metadata => ModuleMetadata(
    id: id,
    version: '2.0.0',
    author: 'Test',
    titleKey: 't',
    descriptionKey: 'd',
    iconName: 'extension',
    categoryFieldId: 'c',
    dbFileName: 'module_$id.sqlite',
  );

  @override
  ModuleLocalizationProvider get localization => MapModuleLocalizationProvider(
    baseLocale: const Locale('en'),
    initialTranslations: {const Locale('en'): const {'t': 'Stub', 'd': 'Desc'}},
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
      key: 'require_reverse',
      labelKey: 'req',
      type: ModuleSettingType.boolean,
      defaultValue: false,
    ),
  ];
  @override
  Map<String, Object?> get currentSettings => Map.unmodifiable(_settings);
  @override
  Future<void> applySetting(String key, Object value) async =>
      _settings[key] = value;

  @override
  Future<void> initialize({required QueryExecutor executor}) async =>
      executor.close();
  @override
  Future<void> seedIfEmpty() async {}
  @override
  Future<void> dispose() async {}
  @override
  Future<Map<String, dynamic>> exportData() async => {
    'module': id,
    'items': [
      {'id': 'a'},
    ],
  };
  @override
  Future<ImportResult> importData(
    Map<String, dynamic> payload, {
    bool merge = true,
  }) async {
    final list = payload['items'];
    return ImportResult(
      importedCount: list is List ? list.length : 0,
      updatedCount: 0,
      skippedCount: 0,
    );
  }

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
  group('AppThemePreference', () {
    test('maps consistently to Material ThemeMode and Cupertino Brightness', () {
      expect(AppThemePreference.system.materialThemeMode, ThemeMode.system);
      expect(AppThemePreference.system.cupertinoBrightness, isNull);

      expect(AppThemePreference.light.materialThemeMode, ThemeMode.light);
      expect(AppThemePreference.light.cupertinoBrightness, Brightness.light);

      expect(AppThemePreference.dark.materialThemeMode, ThemeMode.dark);
      expect(AppThemePreference.dark.cupertinoBrightness, Brightness.dark);

      expect(
        AppThemePreference.fromStorageValue('dark'),
        AppThemePreference.dark,
      );
      expect(
        AppThemePreference.fromStorageValue('unknown'),
        AppThemePreference.system,
      );
    });
  });

  group('Collector preferences & AppUiStylePreference', () {
    test('parses DefaultCurrencyPreference, PreviewDownloadPolicy, DefaultConditionPreference', () {
      expect(
        DefaultCurrencyPreference.fromStorageValue('usd'),
        DefaultCurrencyPreference.usd,
      );
      expect(
        DefaultCurrencyPreference.fromStorageValue('invalid'),
        DefaultCurrencyPreference.eur,
      );
      expect(DefaultCurrencyPreference.chf.displayLabel, 'CHF');
      expect(DefaultCurrencyPreference.eur.displayLabel, 'EUR €');

      expect(
        PreviewDownloadPolicy.fromStorageValue('always'),
        PreviewDownloadPolicy.always,
      );
      expect(
        PreviewDownloadPolicy.fromStorageValue('disabled'),
        PreviewDownloadPolicy.disabled,
      );
      expect(
        PreviewDownloadPolicy.fromStorageValue(null),
        PreviewDownloadPolicy.wifiOnly,
      );

      expect(
        DefaultConditionPreference.fromStorageValue('unc'),
        DefaultConditionPreference.unc,
      );
      expect(
        DefaultConditionPreference.fromStorageValue('none').grade,
        isNull,
      );
      expect(
        DefaultConditionPreference.fromStorageValue('unknown'),
        DefaultConditionPreference.circulated,
      );
    });

    test('resolves AppUiStylePreference properly for Android and iOS', () {
      expect(
        AppUiStylePreference.fromStorageValue(null),
        AppUiStylePreference.nativeDevice,
      );
      expect(
        AppUiStylePreference.fromStorageValue('material_liquid_fusion'),
        AppUiStylePreference.materialLiquidFusion,
      );

      expect(
        AppUiStylePreference.nativeDevice.resolveForPlatform(
          TargetPlatform.android,
        ),
        ResolvedUiStyle.material3,
      );
      expect(
        AppUiStylePreference.nativeDevice.resolveForPlatform(
          TargetPlatform.iOS,
        ),
        ResolvedUiStyle.liquidGlass,
      );
      expect(
        AppUiStylePreference.liquidGlass.resolveForPlatform(
          TargetPlatform.android,
        ),
        ResolvedUiStyle.liquidGlass,
      );
      expect(
        AppUiStylePreference.material3.resolveForPlatform(TargetPlatform.iOS),
        ResolvedUiStyle.material3,
      );
      expect(
        AppUiStylePreference.materialLiquidFusion.resolveForPlatform(
          TargetPlatform.android,
        ),
        ResolvedUiStyle.materialLiquidFusion,
      );
      expect(
        AppUiStylePreference.materialLiquidFusion.resolveForPlatform(
          TargetPlatform.iOS,
        ),
        ResolvedUiStyle.materialLiquidFusion,
      );
    });
  });

  group('PhotoStorageService & BackupFileService', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('digital_archive_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('saves photos, calculates bytes, cleans orphans, and deletes module dir', () async {
      final source = File('${tempDir.path}/sample.jpg');
      await source.writeAsBytes(List.filled(128, 7));

      final service = PhotoStorageService(baseDirectory: tempDir);
      final p1 = await service.saveUserPhoto(
        moduleId: 'euro_coins',
        itemId: 'circ_it_200',
        side: 'obverse',
        sourcePath: source.path,
      );
      final p2 = await service.saveUserPhoto(
        moduleId: 'euro_coins',
        itemId: 'orphan_item',
        side: 'reverse',
        sourcePath: source.path,
      );

      expect(await service.calculateTotalPhotoBytes(), 256);
      final removed = await service.cleanupOrphanedPhotos({p1});
      expect(removed, 1);
      expect(File(p1).existsSync(), isTrue);
      expect(File(p2).existsSync(), isFalse);

      await service.deleteModulePhotos('euro_coins');
      expect(await service.calculateTotalPhotoBytes(), 0);
    });

    test('saves, lists, reads, and deletes real JSON backup files', () async {
      final service = LocalBackupFileService(baseDirectory: tempDir);
      final meta = await service.saveBackupJson(
        baseName: 'euro_coins_backup',
        payload: {
          'format': kGlobalBackupFormat,
          'modules': {
            'euro_coins': {'items': [{'id': 'circ_it_200'}]},
          },
        },
      );

      final listed = await service.listLocalBackups();
      expect(listed, hasLength(1));
      expect(listed.first.fileName, meta.fileName);

      final read = await service.readBackupJson(meta.filePath);
      expect(read['format'], kGlobalBackupFormat);

      await service.deleteBackupFile(meta.filePath);
      expect(await service.listLocalBackups(), isEmpty);
    });
  });

  group('ModuleRegistry v2 settings & global backup', () {
    test('persists module settings across reloads and supports global export/import', () async {
      final tempDir = await Directory.systemTemp.createTemp('reg_v2_');
      addTearDown(() async {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final coreDb = CoreDatabase.forTesting(NativeDatabase.memory());
      final photos = PhotoStorageService(baseDirectory: tempDir);
      final registry = ModuleRegistry(
        coreDatabase: coreDb,
        dbFactory: InMemoryModuleDbFactory(),
        photoStorageService: photos,
      );
      registry.registerFactory('stub', () => _SettingsStubModule('stub'));
      await registry.installModule('stub');
      await registry.updateModuleSetting('stub', 'require_reverse', true);

      final exported = await registry.exportAllData();
      expect(exported['format'], kGlobalBackupFormat);

      final imported = await registry.importAllData(exported);
      expect(imported['stub']?.importedCount, 1);

      final reloaded = ModuleRegistry(
        coreDatabase: coreDb,
        dbFactory: InMemoryModuleDbFactory(),
        photoStorageService: photos,
      );
      reloaded.registerFactory('stub', () => _SettingsStubModule('stub'));
      await reloaded.bootstrap();
      expect(
        reloaded.getModule('stub')?.currentSettings['require_reverse'],
        isTrue,
      );

      await reloaded.disposeAll();
      await registry.disposeAll();
      await coreDb.close();
    });
  });
}
