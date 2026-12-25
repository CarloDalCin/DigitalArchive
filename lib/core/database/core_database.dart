import 'package:drift/drift.dart';

part 'core_database.g.dart';

/// Stores global application preferences (e.g. `locale_override`, `has_bootstrapped`).
class AppPreferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Tracks installed collection plugins and points each to its isolated SQLite file.
class InstalledModules extends Table {
  TextColumn get moduleId => text()();
  TextColumn get version => text()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  TextColumn get dbFileName => text()();
  IntColumn get installedAt => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {moduleId};
}

@DriftDatabase(tables: [AppPreferences, InstalledModules])
class CoreDatabase extends _$CoreDatabase {
  CoreDatabase(super.e);

  CoreDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  Future<String?> getPreference(String key) async {
    final row = await (select(
      appPreferences,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Stream<String?> watchPreference(String key) {
    return (select(appPreferences)..where((t) => t.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.value);
  }

  Future<void> setPreference(String key, String value) {
    return into(appPreferences).insertOnConflictUpdate(
      AppPreferencesCompanion.insert(key: key, value: value),
    );
  }

  Future<List<InstalledModule>> getInstalledModules() {
    return (select(installedModules)..orderBy([
          (t) => OrderingTerm.asc(t.sortOrder),
          (t) => OrderingTerm.asc(t.installedAt),
        ]))
        .get();
  }

  Stream<List<InstalledModule>> watchInstalledModules() {
    return (select(installedModules)..orderBy([
          (t) => OrderingTerm.asc(t.sortOrder),
          (t) => OrderingTerm.asc(t.installedAt),
        ]))
        .watch();
  }

  Future<InstalledModule?> getInstalledModule(String moduleId) {
    return (select(
      installedModules,
    )..where((t) => t.moduleId.equals(moduleId))).getSingleOrNull();
  }

  Future<void> upsertInstalledModule(InstalledModulesCompanion entry) {
    return into(installedModules).insertOnConflictUpdate(entry);
  }

  Future<void> setModuleEnabled(String moduleId, bool enabled) async {
    await (update(installedModules)..where((t) => t.moduleId.equals(moduleId)))
        .write(InstalledModulesCompanion(isEnabled: Value(enabled)));
  }

  Future<void> deleteInstalledModule(String moduleId) async {
    await (delete(
      installedModules,
    )..where((t) => t.moduleId.equals(moduleId))).go();
  }
}
