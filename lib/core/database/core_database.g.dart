// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'core_database.dart';

// ignore_for_file: type=lint
class $AppPreferencesTable extends AppPreferences
    with TableInfo<$AppPreferencesTable, AppPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppPreference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPreference(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppPreferencesTable createAlias(String alias) {
    return $AppPreferencesTable(attachedDatabase, alias);
  }
}

class AppPreference extends DataClass implements Insertable<AppPreference> {
  final String key;
  final String value;
  const AppPreference({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppPreferencesCompanion toCompanion(bool nullToAbsent) {
    return AppPreferencesCompanion(key: Value(key), value: Value(value));
  }

  factory AppPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPreference(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppPreference copyWith({String? key, String? value}) =>
      AppPreference(key: key ?? this.key, value: value ?? this.value);
  AppPreference copyWithCompanion(AppPreferencesCompanion data) {
    return AppPreference(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPreference(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPreference &&
          other.key == this.key &&
          other.value == this.value);
}

class AppPreferencesCompanion extends UpdateCompanion<AppPreference> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppPreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppPreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppPreference> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppPreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppPreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InstalledModulesTable extends InstalledModules
    with TableInfo<$InstalledModulesTable, InstalledModule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstalledModulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _moduleIdMeta = const VerificationMeta(
    'moduleId',
  );
  @override
  late final GeneratedColumn<String> moduleId = GeneratedColumn<String>(
    'module_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _dbFileNameMeta = const VerificationMeta(
    'dbFileName',
  );
  @override
  late final GeneratedColumn<String> dbFileName = GeneratedColumn<String>(
    'db_file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  @override
  late final GeneratedColumn<int> installedAt = GeneratedColumn<int>(
    'installed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    moduleId,
    version,
    isEnabled,
    dbFileName,
    installedAt,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installed_modules';
  @override
  VerificationContext validateIntegrity(
    Insertable<InstalledModule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('module_id')) {
      context.handle(
        _moduleIdMeta,
        moduleId.isAcceptableOrUnknown(data['module_id']!, _moduleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('db_file_name')) {
      context.handle(
        _dbFileNameMeta,
        dbFileName.isAcceptableOrUnknown(
          data['db_file_name']!,
          _dbFileNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dbFileNameMeta);
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_installedAtMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {moduleId};
  @override
  InstalledModule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstalledModule(
      moduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module_id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      dbFileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}db_file_name'],
      )!,
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}installed_at'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $InstalledModulesTable createAlias(String alias) {
    return $InstalledModulesTable(attachedDatabase, alias);
  }
}

class InstalledModule extends DataClass implements Insertable<InstalledModule> {
  final String moduleId;
  final String version;
  final bool isEnabled;
  final String dbFileName;
  final int installedAt;
  final int sortOrder;
  const InstalledModule({
    required this.moduleId,
    required this.version,
    required this.isEnabled,
    required this.dbFileName,
    required this.installedAt,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['module_id'] = Variable<String>(moduleId);
    map['version'] = Variable<String>(version);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['db_file_name'] = Variable<String>(dbFileName);
    map['installed_at'] = Variable<int>(installedAt);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  InstalledModulesCompanion toCompanion(bool nullToAbsent) {
    return InstalledModulesCompanion(
      moduleId: Value(moduleId),
      version: Value(version),
      isEnabled: Value(isEnabled),
      dbFileName: Value(dbFileName),
      installedAt: Value(installedAt),
      sortOrder: Value(sortOrder),
    );
  }

  factory InstalledModule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstalledModule(
      moduleId: serializer.fromJson<String>(json['moduleId']),
      version: serializer.fromJson<String>(json['version']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      dbFileName: serializer.fromJson<String>(json['dbFileName']),
      installedAt: serializer.fromJson<int>(json['installedAt']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'moduleId': serializer.toJson<String>(moduleId),
      'version': serializer.toJson<String>(version),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'dbFileName': serializer.toJson<String>(dbFileName),
      'installedAt': serializer.toJson<int>(installedAt),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  InstalledModule copyWith({
    String? moduleId,
    String? version,
    bool? isEnabled,
    String? dbFileName,
    int? installedAt,
    int? sortOrder,
  }) => InstalledModule(
    moduleId: moduleId ?? this.moduleId,
    version: version ?? this.version,
    isEnabled: isEnabled ?? this.isEnabled,
    dbFileName: dbFileName ?? this.dbFileName,
    installedAt: installedAt ?? this.installedAt,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  InstalledModule copyWithCompanion(InstalledModulesCompanion data) {
    return InstalledModule(
      moduleId: data.moduleId.present ? data.moduleId.value : this.moduleId,
      version: data.version.present ? data.version.value : this.version,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      dbFileName: data.dbFileName.present
          ? data.dbFileName.value
          : this.dbFileName,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstalledModule(')
          ..write('moduleId: $moduleId, ')
          ..write('version: $version, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('dbFileName: $dbFileName, ')
          ..write('installedAt: $installedAt, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    moduleId,
    version,
    isEnabled,
    dbFileName,
    installedAt,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstalledModule &&
          other.moduleId == this.moduleId &&
          other.version == this.version &&
          other.isEnabled == this.isEnabled &&
          other.dbFileName == this.dbFileName &&
          other.installedAt == this.installedAt &&
          other.sortOrder == this.sortOrder);
}

class InstalledModulesCompanion extends UpdateCompanion<InstalledModule> {
  final Value<String> moduleId;
  final Value<String> version;
  final Value<bool> isEnabled;
  final Value<String> dbFileName;
  final Value<int> installedAt;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const InstalledModulesCompanion({
    this.moduleId = const Value.absent(),
    this.version = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.dbFileName = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InstalledModulesCompanion.insert({
    required String moduleId,
    required String version,
    this.isEnabled = const Value.absent(),
    required String dbFileName,
    required int installedAt,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : moduleId = Value(moduleId),
       version = Value(version),
       dbFileName = Value(dbFileName),
       installedAt = Value(installedAt);
  static Insertable<InstalledModule> custom({
    Expression<String>? moduleId,
    Expression<String>? version,
    Expression<bool>? isEnabled,
    Expression<String>? dbFileName,
    Expression<int>? installedAt,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (moduleId != null) 'module_id': moduleId,
      if (version != null) 'version': version,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (dbFileName != null) 'db_file_name': dbFileName,
      if (installedAt != null) 'installed_at': installedAt,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InstalledModulesCompanion copyWith({
    Value<String>? moduleId,
    Value<String>? version,
    Value<bool>? isEnabled,
    Value<String>? dbFileName,
    Value<int>? installedAt,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return InstalledModulesCompanion(
      moduleId: moduleId ?? this.moduleId,
      version: version ?? this.version,
      isEnabled: isEnabled ?? this.isEnabled,
      dbFileName: dbFileName ?? this.dbFileName,
      installedAt: installedAt ?? this.installedAt,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (moduleId.present) {
      map['module_id'] = Variable<String>(moduleId.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (dbFileName.present) {
      map['db_file_name'] = Variable<String>(dbFileName.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<int>(installedAt.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstalledModulesCompanion(')
          ..write('moduleId: $moduleId, ')
          ..write('version: $version, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('dbFileName: $dbFileName, ')
          ..write('installedAt: $installedAt, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$CoreDatabase extends GeneratedDatabase {
  _$CoreDatabase(QueryExecutor e) : super(e);
  $CoreDatabaseManager get managers => $CoreDatabaseManager(this);
  late final $AppPreferencesTable appPreferences = $AppPreferencesTable(this);
  late final $InstalledModulesTable installedModules = $InstalledModulesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appPreferences,
    installedModules,
  ];
}

typedef $$AppPreferencesTableCreateCompanionBuilder =
    AppPreferencesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppPreferencesTableUpdateCompanionBuilder =
    AppPreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppPreferencesTableFilterComposer
    extends Composer<_$CoreDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppPreferencesTableOrderingComposer
    extends Composer<_$CoreDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppPreferencesTableAnnotationComposer
    extends Composer<_$CoreDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppPreferencesTableTableManager
    extends
        RootTableManager<
          _$CoreDatabase,
          $AppPreferencesTable,
          AppPreference,
          $$AppPreferencesTableFilterComposer,
          $$AppPreferencesTableOrderingComposer,
          $$AppPreferencesTableAnnotationComposer,
          $$AppPreferencesTableCreateCompanionBuilder,
          $$AppPreferencesTableUpdateCompanionBuilder,
          (
            AppPreference,
            BaseReferences<_$CoreDatabase, $AppPreferencesTable, AppPreference>,
          ),
          AppPreference,
          PrefetchHooks Function()
        > {
  $$AppPreferencesTableTableManager(
    _$CoreDatabase db,
    $AppPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppPreferencesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppPreferencesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppPreferencesTable, AppPreference>(table),
                  BaseReferences<
                    _$CoreDatabase,
                    $AppPreferencesTable,
                    AppPreference
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$CoreDatabase,
      $AppPreferencesTable,
      AppPreference,
      $$AppPreferencesTableFilterComposer,
      $$AppPreferencesTableOrderingComposer,
      $$AppPreferencesTableAnnotationComposer,
      $$AppPreferencesTableCreateCompanionBuilder,
      $$AppPreferencesTableUpdateCompanionBuilder,
      (
        AppPreference,
        BaseReferences<_$CoreDatabase, $AppPreferencesTable, AppPreference>,
      ),
      AppPreference,
      PrefetchHooks Function()
    >;
typedef $$InstalledModulesTableCreateCompanionBuilder =
    InstalledModulesCompanion Function({
      required String moduleId,
      required String version,
      Value<bool> isEnabled,
      required String dbFileName,
      required int installedAt,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$InstalledModulesTableUpdateCompanionBuilder =
    InstalledModulesCompanion Function({
      Value<String> moduleId,
      Value<String> version,
      Value<bool> isEnabled,
      Value<String> dbFileName,
      Value<int> installedAt,
      Value<int> sortOrder,
      Value<int> rowid,
    });

class $$InstalledModulesTableFilterComposer
    extends Composer<_$CoreDatabase, $InstalledModulesTable> {
  $$InstalledModulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get moduleId => $composableBuilder(
    column: $table.moduleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dbFileName => $composableBuilder(
    column: $table.dbFileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InstalledModulesTableOrderingComposer
    extends Composer<_$CoreDatabase, $InstalledModulesTable> {
  $$InstalledModulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get moduleId => $composableBuilder(
    column: $table.moduleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dbFileName => $composableBuilder(
    column: $table.dbFileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InstalledModulesTableAnnotationComposer
    extends Composer<_$CoreDatabase, $InstalledModulesTable> {
  $$InstalledModulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get moduleId =>
      $composableBuilder(column: $table.moduleId, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<String> get dbFileName => $composableBuilder(
    column: $table.dbFileName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$InstalledModulesTableTableManager
    extends
        RootTableManager<
          _$CoreDatabase,
          $InstalledModulesTable,
          InstalledModule,
          $$InstalledModulesTableFilterComposer,
          $$InstalledModulesTableOrderingComposer,
          $$InstalledModulesTableAnnotationComposer,
          $$InstalledModulesTableCreateCompanionBuilder,
          $$InstalledModulesTableUpdateCompanionBuilder,
          (
            InstalledModule,
            BaseReferences<
              _$CoreDatabase,
              $InstalledModulesTable,
              InstalledModule
            >,
          ),
          InstalledModule,
          PrefetchHooks Function()
        > {
  $$InstalledModulesTableTableManager(
    _$CoreDatabase db,
    $InstalledModulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstalledModulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstalledModulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InstalledModulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> moduleId = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<String> dbFileName = const Value.absent(),
                Value<int> installedAt = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledModulesCompanion(
                moduleId: moduleId,
                version: version,
                isEnabled: isEnabled,
                dbFileName: dbFileName,
                installedAt: installedAt,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String moduleId,
                required String version,
                Value<bool> isEnabled = const Value.absent(),
                required String dbFileName,
                required int installedAt,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledModulesCompanion.insert(
                moduleId: moduleId,
                version: version,
                isEnabled: isEnabled,
                dbFileName: dbFileName,
                installedAt: installedAt,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InstalledModulesTable, InstalledModule>(table),
                  BaseReferences<
                    _$CoreDatabase,
                    $InstalledModulesTable,
                    InstalledModule
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InstalledModulesTableProcessedTableManager =
    ProcessedTableManager<
      _$CoreDatabase,
      $InstalledModulesTable,
      InstalledModule,
      $$InstalledModulesTableFilterComposer,
      $$InstalledModulesTableOrderingComposer,
      $$InstalledModulesTableAnnotationComposer,
      $$InstalledModulesTableCreateCompanionBuilder,
      $$InstalledModulesTableUpdateCompanionBuilder,
      (
        InstalledModule,
        BaseReferences<_$CoreDatabase, $InstalledModulesTable, InstalledModule>,
      ),
      InstalledModule,
      PrefetchHooks Function()
    >;

class $CoreDatabaseManager {
  final _$CoreDatabase _db;
  $CoreDatabaseManager(this._db);
  $$AppPreferencesTableTableManager get appPreferences =>
      $$AppPreferencesTableTableManager(_db, _db.appPreferences);
  $$InstalledModulesTableTableManager get installedModules =>
      $$InstalledModulesTableTableManager(_db, _db.installedModules);
}
