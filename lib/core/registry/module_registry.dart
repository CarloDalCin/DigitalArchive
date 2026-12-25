import 'dart:async';

import 'package:drift/drift.dart';

import '../database/core_database.dart';
import '../database/module_db_factory.dart';
import '../domain/collection_module.dart';
import '../domain/module_settings.dart';
import '../storage/photo_storage_service.dart';

typedef CollectionModuleFactory = CollectionModule Function();

const String kHasBootstrappedKey = 'has_bootstrapped';
const String kGlobalBackupFormat = 'digital_archive_backup';
const int kGlobalBackupVersion = 2;

/// Exception thrown by [ModuleRegistry] for invalid lifecycle operations.
class ModuleRegistryException implements Exception {
  const ModuleRegistryException(this.message);
  final String message;

  @override
  String toString() => 'ModuleRegistryException: $message';
}

/// Central plugin registry coordinating module factories, isolated SQLite DBs,
/// module-specific settings, installation, activation, backup, and cleanup.
class ModuleRegistry {
  ModuleRegistry({
    required this.coreDatabase,
    required this.dbFactory,
    this.photoStorageService,
  });

  final CoreDatabase coreDatabase;
  final ModuleDbFactory dbFactory;
  final PhotoStorageService? photoStorageService;

  final Map<String, CollectionModuleFactory> _factories = {};
  final Map<String, CollectionModule> _initializedModules = {};
  final Map<String, InstalledModule> _records = {};

  final StreamController<List<InstalledModule>> _changeController =
      StreamController<List<InstalledModule>>.broadcast();

  Stream<List<InstalledModule>> get changes => _changeController.stream;

  /// Registers a module factory available for installation.
  void registerFactory(String id, CollectionModuleFactory factory) {
    if (_factories.containsKey(id)) {
      throw ModuleRegistryException(
        'Module factory "$id" is already registered.',
      );
    }
    _factories[id] = factory;
  }

  bool hasFactory(String id) => _factories.containsKey(id);

  Set<String> get registeredFactoryIds => Set.unmodifiable(_factories.keys);

  /// Loads installed modules from [CoreDatabase], initializes their isolated DBs,
  /// hydrates saved settings, and installs [defaultModuleIds] on first launch.
  Future<void> bootstrap({List<String> defaultModuleIds = const []}) async {
    final alreadyBootstrapped =
        await coreDatabase.getPreference(kHasBootstrappedKey) == 'true';

    final existingRows = await coreDatabase.getInstalledModules();
    for (final row in existingRows) {
      _records[row.moduleId] = row;
      await _initializeIfFactoryPresent(row.moduleId);
    }

    if (!alreadyBootstrapped) {
      for (final id in defaultModuleIds) {
        if (!_records.containsKey(id) && _factories.containsKey(id)) {
          await installModule(id);
        }
      }
      await coreDatabase.setPreference(kHasBootstrappedKey, 'true');
    }

    _emitChanges();
  }

  /// Installs a module: opens its isolated SQLite DB, syncs catalog data,
  /// hydrates saved settings, and records it in [CoreDatabase].
  Future<CollectionModule> installModule(String id) async {
    if (_records.containsKey(id)) {
      final active = await _initializeIfFactoryPresent(id);
      if (active != null) return active;
    }

    final factory = _factories[id];
    if (factory == null) {
      throw ModuleRegistryException('No factory registered for module "$id".');
    }

    final module = factory();
    final executor = await dbFactory.openExecutor(module.metadata.dbFileName);
    await module.initialize(executor: executor);
    await module.seedIfEmpty();
    await _hydrateModuleSettings(module);

    final record = InstalledModule(
      moduleId: module.metadata.id,
      version: module.metadata.version,
      isEnabled: true,
      dbFileName: module.metadata.dbFileName,
      installedAt: DateTime.now().toUtc().millisecondsSinceEpoch,
      sortOrder: _records.length,
    );

    await coreDatabase.upsertInstalledModule(
      InstalledModulesCompanion.insert(
        moduleId: record.moduleId,
        version: record.version,
        isEnabled: Value(record.isEnabled),
        dbFileName: record.dbFileName,
        installedAt: record.installedAt,
        sortOrder: Value(record.sortOrder),
      ),
    );

    _initializedModules[id] = module;
    _records[id] = record;
    _emitChanges();
    return module;
  }

  /// Uninstalls a module, closes its instance, deletes its isolated DB file and
  /// local user photos, and removes its metadata row from [CoreDatabase].
  Future<void> uninstallModule(String id) async {
    final record = _records.remove(id);
    final active = _initializedModules.remove(id);

    final dbFileName = record?.dbFileName ?? active?.metadata.dbFileName;
    if (active != null) {
      await active.dispose();
    }
    if (dbFileName != null) {
      await dbFactory.deleteDatabaseFile(dbFileName);
    }
    await photoStorageService?.deleteModulePhotos(id);

    await coreDatabase.deleteInstalledModule(id);
    _emitChanges();
  }

  /// Enables or disables an installed module without deleting its database.
  Future<void> setModuleEnabled(String id, bool enabled) async {
    final record = _records[id];
    if (record == null) {
      throw ModuleRegistryException('Module "$id" is not installed.');
    }

    await coreDatabase.setModuleEnabled(id, enabled);
    _records[id] = InstalledModule(
      moduleId: record.moduleId,
      version: record.version,
      isEnabled: enabled,
      dbFileName: record.dbFileName,
      installedAt: record.installedAt,
      sortOrder: record.sortOrder,
    );

    if (enabled) {
      await _initializeIfFactoryPresent(id);
    }
    _emitChanges();
  }

  /// Persists a module-specific setting in [CoreDatabase] and applies it live.
  Future<void> updateModuleSetting(
    String moduleId,
    String key,
    Object value,
  ) async {
    final module = _initializedModules[moduleId];
    if (module == null) {
      throw ModuleRegistryException('Module "$moduleId" is not initialized.');
    }
    await coreDatabase.setPreference(
      _settingStorageKey(moduleId, key),
      value.toString(),
    );
    await module.applySetting(key, value);
    _emitChanges();
  }

  /// Exports a portable global backup containing all installed modules.
  Future<Map<String, dynamic>> exportAllData() async {
    final modulesPayload = <String, dynamic>{};
    for (final module in getInstalledModules()) {
      modulesPayload[module.metadata.id] = await module.exportData();
    }

    return {
      'format': kGlobalBackupFormat,
      'backupVersion': kGlobalBackupVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'modules': modulesPayload,
    };
  }

  /// Imports either a global multi-module backup or a single-module backup.
  Future<Map<String, ImportResult>> importAllData(
    Map<String, dynamic> payload, {
    bool merge = true,
  }) async {
    final results = <String, ImportResult>{};

    if (payload['format'] == kGlobalBackupFormat && payload['modules'] is Map) {
      final modulesMap = payload['modules'] as Map;
      for (final entry in modulesMap.entries) {
        final moduleId = entry.key.toString();
        final modulePayload = entry.value;
        final module = _initializedModules[moduleId];
        if (module == null) {
          results[moduleId] = ImportResult(
            importedCount: 0,
            updatedCount: 0,
            skippedCount: 0,
            warnings: ['Module "$moduleId" is not installed; skipped.'],
          );
          continue;
        }
        if (modulePayload is Map) {
          results[moduleId] = await module.importData(
            modulePayload.map((k, v) => MapEntry(k.toString(), v)),
            merge: merge,
          );
        }
      }
      _emitChanges();
      return results;
    }

    // Fallback: single-module backup file.
    final singleModuleId = payload['module'] as String?;
    if (singleModuleId != null) {
      final module = _initializedModules[singleModuleId];
      if (module == null) {
        results[singleModuleId] = ImportResult(
          importedCount: 0,
          updatedCount: 0,
          skippedCount: 0,
          warnings: ['Module "$singleModuleId" is not installed; skipped.'],
        );
        return results;
      }
      results[singleModuleId] = await module.importData(payload, merge: merge);
      _emitChanges();
      return results;
    }

    throw const FormatException('Unrecognized Digital Archive backup format.');
  }

  CollectionModule? getModule(String id) => _initializedModules[id];

  InstalledModule? getRecord(String id) => _records[id];

  bool isInstalled(String id) => _records.containsKey(id);

  bool isEnabled(String id) => _records[id]?.isEnabled ?? false;

  List<InstalledModule> getInstalledRecords() {
    final list = _records.values.toList();
    list.sort((a, b) {
      final order = a.sortOrder.compareTo(b.sortOrder);
      return order != 0 ? order : a.installedAt.compareTo(b.installedAt);
    });
    return List.unmodifiable(list);
  }

  List<CollectionModule> getInstalledModules() {
    return getInstalledRecords()
        .map((r) => _initializedModules[r.moduleId])
        .whereType<CollectionModule>()
        .toList(growable: false);
  }

  List<CollectionModule> getEnabledModules() {
    return getInstalledRecords()
        .where((r) => r.isEnabled)
        .map((r) => _initializedModules[r.moduleId])
        .whereType<CollectionModule>()
        .toList(growable: false);
  }

  Future<CollectionModule?> _initializeIfFactoryPresent(String id) async {
    if (_initializedModules.containsKey(id)) {
      return _initializedModules[id];
    }
    final factory = _factories[id];
    if (factory == null) return null;

    final module = factory();
    final record = _records[id];
    final dbFileName = record?.dbFileName ?? module.metadata.dbFileName;
    final executor = await dbFactory.openExecutor(dbFileName);
    await module.initialize(executor: executor);
    await module.seedIfEmpty();
    await _hydrateModuleSettings(module);
    _initializedModules[id] = module;
    return module;
  }

  Future<void> _hydrateModuleSettings(CollectionModule module) async {
    for (final def in module.settingsSchema) {
      final raw = await coreDatabase.getPreference(
        _settingStorageKey(module.metadata.id, def.key),
      );
      if (raw == null) continue;
      final parsed = switch (def.type) {
        ModuleSettingType.boolean => raw.toLowerCase() == 'true',
        ModuleSettingType.singleChoice => raw,
      };
      await module.applySetting(def.key, parsed);
    }
  }

  static String _settingStorageKey(String moduleId, String key) {
    return 'module_setting:$moduleId:$key';
  }

  void _emitChanges() {
    if (!_changeController.isClosed) {
      _changeController.add(getInstalledRecords());
    }
  }

  Future<void> disposeAll() async {
    for (final module in _initializedModules.values) {
      await module.dispose();
    }
    _initializedModules.clear();
    await _changeController.close();
  }
}
