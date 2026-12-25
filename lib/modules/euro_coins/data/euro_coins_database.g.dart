// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'euro_coins_database.dart';

// ignore_for_file: type=lint
class $CurrencySystemsTable extends CurrencySystems
    with TableInfo<$CurrencySystemsTable, CurrencySystemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CurrencySystemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameKeyMeta = const VerificationMeta(
    'nameKey',
  );
  @override
  late final GeneratedColumn<String> nameKey = GeneratedColumn<String>(
    'name_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
    'symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minorUnitFactorMeta = const VerificationMeta(
    'minorUnitFactor',
  );
  @override
  late final GeneratedColumn<int> minorUnitFactor = GeneratedColumn<int>(
    'minor_unit_factor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eraMeta = const VerificationMeta('era');
  @override
  late final GeneratedColumn<String> era = GeneratedColumn<String>(
    'era',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('modern'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    nameKey,
    symbol,
    minorUnitFactor,
    era,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'currency_systems';
  @override
  VerificationContext validateIntegrity(
    Insertable<CurrencySystemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name_key')) {
      context.handle(
        _nameKeyMeta,
        nameKey.isAcceptableOrUnknown(data['name_key']!, _nameKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_nameKeyMeta);
    }
    if (data.containsKey('symbol')) {
      context.handle(
        _symbolMeta,
        symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta),
      );
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('minor_unit_factor')) {
      context.handle(
        _minorUnitFactorMeta,
        minorUnitFactor.isAcceptableOrUnknown(
          data['minor_unit_factor']!,
          _minorUnitFactorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minorUnitFactorMeta);
    }
    if (data.containsKey('era')) {
      context.handle(
        _eraMeta,
        era.isAcceptableOrUnknown(data['era']!, _eraMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CurrencySystemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CurrencySystemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      nameKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_key'],
      )!,
      symbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symbol'],
      )!,
      minorUnitFactor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minor_unit_factor'],
      )!,
      era: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}era'],
      )!,
    );
  }

  @override
  $CurrencySystemsTable createAlias(String alias) {
    return $CurrencySystemsTable(attachedDatabase, alias);
  }
}

class CurrencySystemRow extends DataClass
    implements Insertable<CurrencySystemRow> {
  final String id;
  final String code;
  final String nameKey;
  final String symbol;
  final int minorUnitFactor;
  final String era;
  const CurrencySystemRow({
    required this.id,
    required this.code,
    required this.nameKey,
    required this.symbol,
    required this.minorUnitFactor,
    required this.era,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name_key'] = Variable<String>(nameKey);
    map['symbol'] = Variable<String>(symbol);
    map['minor_unit_factor'] = Variable<int>(minorUnitFactor);
    map['era'] = Variable<String>(era);
    return map;
  }

  CurrencySystemsCompanion toCompanion(bool nullToAbsent) {
    return CurrencySystemsCompanion(
      id: Value(id),
      code: Value(code),
      nameKey: Value(nameKey),
      symbol: Value(symbol),
      minorUnitFactor: Value(minorUnitFactor),
      era: Value(era),
    );
  }

  factory CurrencySystemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CurrencySystemRow(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      nameKey: serializer.fromJson<String>(json['nameKey']),
      symbol: serializer.fromJson<String>(json['symbol']),
      minorUnitFactor: serializer.fromJson<int>(json['minorUnitFactor']),
      era: serializer.fromJson<String>(json['era']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'nameKey': serializer.toJson<String>(nameKey),
      'symbol': serializer.toJson<String>(symbol),
      'minorUnitFactor': serializer.toJson<int>(minorUnitFactor),
      'era': serializer.toJson<String>(era),
    };
  }

  CurrencySystemRow copyWith({
    String? id,
    String? code,
    String? nameKey,
    String? symbol,
    int? minorUnitFactor,
    String? era,
  }) => CurrencySystemRow(
    id: id ?? this.id,
    code: code ?? this.code,
    nameKey: nameKey ?? this.nameKey,
    symbol: symbol ?? this.symbol,
    minorUnitFactor: minorUnitFactor ?? this.minorUnitFactor,
    era: era ?? this.era,
  );
  CurrencySystemRow copyWithCompanion(CurrencySystemsCompanion data) {
    return CurrencySystemRow(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      nameKey: data.nameKey.present ? data.nameKey.value : this.nameKey,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      minorUnitFactor: data.minorUnitFactor.present
          ? data.minorUnitFactor.value
          : this.minorUnitFactor,
      era: data.era.present ? data.era.value : this.era,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CurrencySystemRow(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('nameKey: $nameKey, ')
          ..write('symbol: $symbol, ')
          ..write('minorUnitFactor: $minorUnitFactor, ')
          ..write('era: $era')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, code, nameKey, symbol, minorUnitFactor, era);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CurrencySystemRow &&
          other.id == this.id &&
          other.code == this.code &&
          other.nameKey == this.nameKey &&
          other.symbol == this.symbol &&
          other.minorUnitFactor == this.minorUnitFactor &&
          other.era == this.era);
}

class CurrencySystemsCompanion extends UpdateCompanion<CurrencySystemRow> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> nameKey;
  final Value<String> symbol;
  final Value<int> minorUnitFactor;
  final Value<String> era;
  final Value<int> rowid;
  const CurrencySystemsCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.nameKey = const Value.absent(),
    this.symbol = const Value.absent(),
    this.minorUnitFactor = const Value.absent(),
    this.era = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CurrencySystemsCompanion.insert({
    required String id,
    required String code,
    required String nameKey,
    required String symbol,
    required int minorUnitFactor,
    this.era = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       nameKey = Value(nameKey),
       symbol = Value(symbol),
       minorUnitFactor = Value(minorUnitFactor);
  static Insertable<CurrencySystemRow> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? nameKey,
    Expression<String>? symbol,
    Expression<int>? minorUnitFactor,
    Expression<String>? era,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (nameKey != null) 'name_key': nameKey,
      if (symbol != null) 'symbol': symbol,
      if (minorUnitFactor != null) 'minor_unit_factor': minorUnitFactor,
      if (era != null) 'era': era,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CurrencySystemsCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? nameKey,
    Value<String>? symbol,
    Value<int>? minorUnitFactor,
    Value<String>? era,
    Value<int>? rowid,
  }) {
    return CurrencySystemsCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      nameKey: nameKey ?? this.nameKey,
      symbol: symbol ?? this.symbol,
      minorUnitFactor: minorUnitFactor ?? this.minorUnitFactor,
      era: era ?? this.era,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (nameKey.present) {
      map['name_key'] = Variable<String>(nameKey.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (minorUnitFactor.present) {
      map['minor_unit_factor'] = Variable<int>(minorUnitFactor.value);
    }
    if (era.present) {
      map['era'] = Variable<String>(era.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CurrencySystemsCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('nameKey: $nameKey, ')
          ..write('symbol: $symbol, ')
          ..write('minorUnitFactor: $minorUnitFactor, ')
          ..write('era: $era, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IssuersTable extends Issuers with TableInfo<$IssuersTable, IssuerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IssuersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isoCodeMeta = const VerificationMeta(
    'isoCode',
  );
  @override
  late final GeneratedColumn<String> isoCode = GeneratedColumn<String>(
    'iso_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameKeyMeta = const VerificationMeta(
    'nameKey',
  );
  @override
  late final GeneratedColumn<String> nameKey = GeneratedColumn<String>(
    'name_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencySystemIdMeta = const VerificationMeta(
    'currencySystemId',
  );
  @override
  late final GeneratedColumn<String> currencySystemId = GeneratedColumn<String>(
    'currency_system_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES currency_systems (id)',
    ),
  );
  static const VerificationMeta _authorityKeyMeta = const VerificationMeta(
    'authorityKey',
  );
  @override
  late final GeneratedColumn<String> authorityKey = GeneratedColumn<String>(
    'authority_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    isoCode,
    nameKey,
    currencySystemId,
    authorityKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'issuers';
  @override
  VerificationContext validateIntegrity(
    Insertable<IssuerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('iso_code')) {
      context.handle(
        _isoCodeMeta,
        isoCode.isAcceptableOrUnknown(data['iso_code']!, _isoCodeMeta),
      );
    }
    if (data.containsKey('name_key')) {
      context.handle(
        _nameKeyMeta,
        nameKey.isAcceptableOrUnknown(data['name_key']!, _nameKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_nameKeyMeta);
    }
    if (data.containsKey('currency_system_id')) {
      context.handle(
        _currencySystemIdMeta,
        currencySystemId.isAcceptableOrUnknown(
          data['currency_system_id']!,
          _currencySystemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencySystemIdMeta);
    }
    if (data.containsKey('authority_key')) {
      context.handle(
        _authorityKeyMeta,
        authorityKey.isAcceptableOrUnknown(
          data['authority_key']!,
          _authorityKeyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IssuerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IssuerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      isoCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iso_code'],
      ),
      nameKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_key'],
      )!,
      currencySystemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_system_id'],
      )!,
      authorityKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}authority_key'],
      ),
    );
  }

  @override
  $IssuersTable createAlias(String alias) {
    return $IssuersTable(attachedDatabase, alias);
  }
}

class IssuerRow extends DataClass implements Insertable<IssuerRow> {
  final String id;
  final String? isoCode;
  final String nameKey;
  final String currencySystemId;
  final String? authorityKey;
  const IssuerRow({
    required this.id,
    this.isoCode,
    required this.nameKey,
    required this.currencySystemId,
    this.authorityKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || isoCode != null) {
      map['iso_code'] = Variable<String>(isoCode);
    }
    map['name_key'] = Variable<String>(nameKey);
    map['currency_system_id'] = Variable<String>(currencySystemId);
    if (!nullToAbsent || authorityKey != null) {
      map['authority_key'] = Variable<String>(authorityKey);
    }
    return map;
  }

  IssuersCompanion toCompanion(bool nullToAbsent) {
    return IssuersCompanion(
      id: Value(id),
      isoCode: isoCode == null && nullToAbsent
          ? const Value.absent()
          : Value(isoCode),
      nameKey: Value(nameKey),
      currencySystemId: Value(currencySystemId),
      authorityKey: authorityKey == null && nullToAbsent
          ? const Value.absent()
          : Value(authorityKey),
    );
  }

  factory IssuerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IssuerRow(
      id: serializer.fromJson<String>(json['id']),
      isoCode: serializer.fromJson<String?>(json['isoCode']),
      nameKey: serializer.fromJson<String>(json['nameKey']),
      currencySystemId: serializer.fromJson<String>(json['currencySystemId']),
      authorityKey: serializer.fromJson<String?>(json['authorityKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'isoCode': serializer.toJson<String?>(isoCode),
      'nameKey': serializer.toJson<String>(nameKey),
      'currencySystemId': serializer.toJson<String>(currencySystemId),
      'authorityKey': serializer.toJson<String?>(authorityKey),
    };
  }

  IssuerRow copyWith({
    String? id,
    Value<String?> isoCode = const Value.absent(),
    String? nameKey,
    String? currencySystemId,
    Value<String?> authorityKey = const Value.absent(),
  }) => IssuerRow(
    id: id ?? this.id,
    isoCode: isoCode.present ? isoCode.value : this.isoCode,
    nameKey: nameKey ?? this.nameKey,
    currencySystemId: currencySystemId ?? this.currencySystemId,
    authorityKey: authorityKey.present ? authorityKey.value : this.authorityKey,
  );
  IssuerRow copyWithCompanion(IssuersCompanion data) {
    return IssuerRow(
      id: data.id.present ? data.id.value : this.id,
      isoCode: data.isoCode.present ? data.isoCode.value : this.isoCode,
      nameKey: data.nameKey.present ? data.nameKey.value : this.nameKey,
      currencySystemId: data.currencySystemId.present
          ? data.currencySystemId.value
          : this.currencySystemId,
      authorityKey: data.authorityKey.present
          ? data.authorityKey.value
          : this.authorityKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IssuerRow(')
          ..write('id: $id, ')
          ..write('isoCode: $isoCode, ')
          ..write('nameKey: $nameKey, ')
          ..write('currencySystemId: $currencySystemId, ')
          ..write('authorityKey: $authorityKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, isoCode, nameKey, currencySystemId, authorityKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IssuerRow &&
          other.id == this.id &&
          other.isoCode == this.isoCode &&
          other.nameKey == this.nameKey &&
          other.currencySystemId == this.currencySystemId &&
          other.authorityKey == this.authorityKey);
}

class IssuersCompanion extends UpdateCompanion<IssuerRow> {
  final Value<String> id;
  final Value<String?> isoCode;
  final Value<String> nameKey;
  final Value<String> currencySystemId;
  final Value<String?> authorityKey;
  final Value<int> rowid;
  const IssuersCompanion({
    this.id = const Value.absent(),
    this.isoCode = const Value.absent(),
    this.nameKey = const Value.absent(),
    this.currencySystemId = const Value.absent(),
    this.authorityKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IssuersCompanion.insert({
    required String id,
    this.isoCode = const Value.absent(),
    required String nameKey,
    required String currencySystemId,
    this.authorityKey = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nameKey = Value(nameKey),
       currencySystemId = Value(currencySystemId);
  static Insertable<IssuerRow> custom({
    Expression<String>? id,
    Expression<String>? isoCode,
    Expression<String>? nameKey,
    Expression<String>? currencySystemId,
    Expression<String>? authorityKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (isoCode != null) 'iso_code': isoCode,
      if (nameKey != null) 'name_key': nameKey,
      if (currencySystemId != null) 'currency_system_id': currencySystemId,
      if (authorityKey != null) 'authority_key': authorityKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IssuersCompanion copyWith({
    Value<String>? id,
    Value<String?>? isoCode,
    Value<String>? nameKey,
    Value<String>? currencySystemId,
    Value<String?>? authorityKey,
    Value<int>? rowid,
  }) {
    return IssuersCompanion(
      id: id ?? this.id,
      isoCode: isoCode ?? this.isoCode,
      nameKey: nameKey ?? this.nameKey,
      currencySystemId: currencySystemId ?? this.currencySystemId,
      authorityKey: authorityKey ?? this.authorityKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (isoCode.present) {
      map['iso_code'] = Variable<String>(isoCode.value);
    }
    if (nameKey.present) {
      map['name_key'] = Variable<String>(nameKey.value);
    }
    if (currencySystemId.present) {
      map['currency_system_id'] = Variable<String>(currencySystemId.value);
    }
    if (authorityKey.present) {
      map['authority_key'] = Variable<String>(authorityKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IssuersCompanion(')
          ..write('id: $id, ')
          ..write('isoCode: $isoCode, ')
          ..write('nameKey: $nameKey, ')
          ..write('currencySystemId: $currencySystemId, ')
          ..write('authorityKey: $authorityKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CatalogItemsTable extends CatalogItems
    with TableInfo<$CatalogItemsTable, CatalogItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatalogItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencySystemIdMeta = const VerificationMeta(
    'currencySystemId',
  );
  @override
  late final GeneratedColumn<String> currencySystemId = GeneratedColumn<String>(
    'currency_system_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES currency_systems (id)',
    ),
  );
  static const VerificationMeta _issuerIdMeta = const VerificationMeta(
    'issuerId',
  );
  @override
  late final GeneratedColumn<String> issuerId = GeneratedColumn<String>(
    'issuer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES issuers (id)',
    ),
  );
  static const VerificationMeta _itemKindMeta = const VerificationMeta(
    'itemKind',
  );
  @override
  late final GeneratedColumn<String> itemKind = GeneratedColumn<String>(
    'item_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('coin'),
  );
  static const VerificationMeta _denominationMinorMeta = const VerificationMeta(
    'denominationMinor',
  );
  @override
  late final GeneratedColumn<int> denominationMinor = GeneratedColumn<int>(
    'denomination_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _denominationLabelKeyMeta =
      const VerificationMeta('denominationLabelKey');
  @override
  late final GeneratedColumn<String> denominationLabelKey =
      GeneratedColumn<String>(
        'denomination_label_key',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _issueYearMeta = const VerificationMeta(
    'issueYear',
  );
  @override
  late final GeneratedColumn<int> issueYear = GeneratedColumn<int>(
    'issue_year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mintmarkMeta = const VerificationMeta(
    'mintmark',
  );
  @override
  late final GeneratedColumn<String> mintmark = GeneratedColumn<String>(
    'mintmark',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _issueTypeMeta = const VerificationMeta(
    'issueType',
  );
  @override
  late final GeneratedColumn<String> issueType = GeneratedColumn<String>(
    'issue_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleKeyMeta = const VerificationMeta(
    'titleKey',
  );
  @override
  late final GeneratedColumn<String> titleKey = GeneratedColumn<String>(
    'title_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionKeyMeta = const VerificationMeta(
    'descriptionKey',
  );
  @override
  late final GeneratedColumn<String> descriptionKey = GeneratedColumn<String>(
    'description_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themeKeyMeta = const VerificationMeta(
    'themeKey',
  );
  @override
  late final GeneratedColumn<String> themeKey = GeneratedColumn<String>(
    'theme_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mintageMeta = const VerificationMeta(
    'mintage',
  );
  @override
  late final GeneratedColumn<int> mintage = GeneratedColumn<int>(
    'mintage',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extraAttributesJsonMeta =
      const VerificationMeta('extraAttributesJson');
  @override
  late final GeneratedColumn<String> extraAttributesJson =
      GeneratedColumn<String>(
        'extra_attributes_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _isDeprecatedMeta = const VerificationMeta(
    'isDeprecated',
  );
  @override
  late final GeneratedColumn<bool> isDeprecated = GeneratedColumn<bool>(
    'is_deprecated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deprecated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _referenceImageObverseUrlMeta =
      const VerificationMeta('referenceImageObverseUrl');
  @override
  late final GeneratedColumn<String> referenceImageObverseUrl =
      GeneratedColumn<String>(
        'reference_image_obverse_url',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _referenceImageReverseUrlMeta =
      const VerificationMeta('referenceImageReverseUrl');
  @override
  late final GeneratedColumn<String> referenceImageReverseUrl =
      GeneratedColumn<String>(
        'reference_image_reverse_url',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _referenceImageObverseAssetMeta =
      const VerificationMeta('referenceImageObverseAsset');
  @override
  late final GeneratedColumn<String> referenceImageObverseAsset =
      GeneratedColumn<String>(
        'reference_image_obverse_asset',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _referenceImageReverseAssetMeta =
      const VerificationMeta('referenceImageReverseAsset');
  @override
  late final GeneratedColumn<String> referenceImageReverseAsset =
      GeneratedColumn<String>(
        'reference_image_reverse_asset',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _referenceImageAttributionMeta =
      const VerificationMeta('referenceImageAttribution');
  @override
  late final GeneratedColumn<String> referenceImageAttribution =
      GeneratedColumn<String>(
        'reference_image_attribution',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currencySystemId,
    issuerId,
    itemKind,
    denominationMinor,
    denominationLabelKey,
    issueYear,
    mintmark,
    issueType,
    titleKey,
    descriptionKey,
    themeKey,
    mintage,
    extraAttributesJson,
    isDeprecated,
    referenceImageObverseUrl,
    referenceImageReverseUrl,
    referenceImageObverseAsset,
    referenceImageReverseAsset,
    referenceImageAttribution,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catalog_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('currency_system_id')) {
      context.handle(
        _currencySystemIdMeta,
        currencySystemId.isAcceptableOrUnknown(
          data['currency_system_id']!,
          _currencySystemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencySystemIdMeta);
    }
    if (data.containsKey('issuer_id')) {
      context.handle(
        _issuerIdMeta,
        issuerId.isAcceptableOrUnknown(data['issuer_id']!, _issuerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_issuerIdMeta);
    }
    if (data.containsKey('item_kind')) {
      context.handle(
        _itemKindMeta,
        itemKind.isAcceptableOrUnknown(data['item_kind']!, _itemKindMeta),
      );
    }
    if (data.containsKey('denomination_minor')) {
      context.handle(
        _denominationMinorMeta,
        denominationMinor.isAcceptableOrUnknown(
          data['denomination_minor']!,
          _denominationMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_denominationMinorMeta);
    }
    if (data.containsKey('denomination_label_key')) {
      context.handle(
        _denominationLabelKeyMeta,
        denominationLabelKey.isAcceptableOrUnknown(
          data['denomination_label_key']!,
          _denominationLabelKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_denominationLabelKeyMeta);
    }
    if (data.containsKey('issue_year')) {
      context.handle(
        _issueYearMeta,
        issueYear.isAcceptableOrUnknown(data['issue_year']!, _issueYearMeta),
      );
    } else if (isInserting) {
      context.missing(_issueYearMeta);
    }
    if (data.containsKey('mintmark')) {
      context.handle(
        _mintmarkMeta,
        mintmark.isAcceptableOrUnknown(data['mintmark']!, _mintmarkMeta),
      );
    }
    if (data.containsKey('issue_type')) {
      context.handle(
        _issueTypeMeta,
        issueType.isAcceptableOrUnknown(data['issue_type']!, _issueTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_issueTypeMeta);
    }
    if (data.containsKey('title_key')) {
      context.handle(
        _titleKeyMeta,
        titleKey.isAcceptableOrUnknown(data['title_key']!, _titleKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_titleKeyMeta);
    }
    if (data.containsKey('description_key')) {
      context.handle(
        _descriptionKeyMeta,
        descriptionKey.isAcceptableOrUnknown(
          data['description_key']!,
          _descriptionKeyMeta,
        ),
      );
    }
    if (data.containsKey('theme_key')) {
      context.handle(
        _themeKeyMeta,
        themeKey.isAcceptableOrUnknown(data['theme_key']!, _themeKeyMeta),
      );
    }
    if (data.containsKey('mintage')) {
      context.handle(
        _mintageMeta,
        mintage.isAcceptableOrUnknown(data['mintage']!, _mintageMeta),
      );
    }
    if (data.containsKey('extra_attributes_json')) {
      context.handle(
        _extraAttributesJsonMeta,
        extraAttributesJson.isAcceptableOrUnknown(
          data['extra_attributes_json']!,
          _extraAttributesJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_deprecated')) {
      context.handle(
        _isDeprecatedMeta,
        isDeprecated.isAcceptableOrUnknown(
          data['is_deprecated']!,
          _isDeprecatedMeta,
        ),
      );
    }
    if (data.containsKey('reference_image_obverse_url')) {
      context.handle(
        _referenceImageObverseUrlMeta,
        referenceImageObverseUrl.isAcceptableOrUnknown(
          data['reference_image_obverse_url']!,
          _referenceImageObverseUrlMeta,
        ),
      );
    }
    if (data.containsKey('reference_image_reverse_url')) {
      context.handle(
        _referenceImageReverseUrlMeta,
        referenceImageReverseUrl.isAcceptableOrUnknown(
          data['reference_image_reverse_url']!,
          _referenceImageReverseUrlMeta,
        ),
      );
    }
    if (data.containsKey('reference_image_obverse_asset')) {
      context.handle(
        _referenceImageObverseAssetMeta,
        referenceImageObverseAsset.isAcceptableOrUnknown(
          data['reference_image_obverse_asset']!,
          _referenceImageObverseAssetMeta,
        ),
      );
    }
    if (data.containsKey('reference_image_reverse_asset')) {
      context.handle(
        _referenceImageReverseAssetMeta,
        referenceImageReverseAsset.isAcceptableOrUnknown(
          data['reference_image_reverse_asset']!,
          _referenceImageReverseAssetMeta,
        ),
      );
    }
    if (data.containsKey('reference_image_attribution')) {
      context.handle(
        _referenceImageAttributionMeta,
        referenceImageAttribution.isAcceptableOrUnknown(
          data['reference_image_attribution']!,
          _referenceImageAttributionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CatalogItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      currencySystemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_system_id'],
      )!,
      issuerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}issuer_id'],
      )!,
      itemKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_kind'],
      )!,
      denominationMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}denomination_minor'],
      )!,
      denominationLabelKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}denomination_label_key'],
      )!,
      issueYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}issue_year'],
      )!,
      mintmark: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mintmark'],
      ),
      issueType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}issue_type'],
      )!,
      titleKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_key'],
      )!,
      descriptionKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description_key'],
      ),
      themeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_key'],
      ),
      mintage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mintage'],
      ),
      extraAttributesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extra_attributes_json'],
      )!,
      isDeprecated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deprecated'],
      )!,
      referenceImageObverseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_image_obverse_url'],
      ),
      referenceImageReverseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_image_reverse_url'],
      ),
      referenceImageObverseAsset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_image_obverse_asset'],
      ),
      referenceImageReverseAsset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_image_reverse_asset'],
      ),
      referenceImageAttribution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_image_attribution'],
      ),
    );
  }

  @override
  $CatalogItemsTable createAlias(String alias) {
    return $CatalogItemsTable(attachedDatabase, alias);
  }
}

class CatalogItemRow extends DataClass implements Insertable<CatalogItemRow> {
  final String id;
  final String currencySystemId;
  final String issuerId;
  final String itemKind;
  final int denominationMinor;
  final String denominationLabelKey;
  final int issueYear;
  final String? mintmark;
  final String issueType;
  final String titleKey;
  final String? descriptionKey;
  final String? themeKey;
  final int? mintage;
  final String extraAttributesJson;
  final bool isDeprecated;
  final String? referenceImageObverseUrl;
  final String? referenceImageReverseUrl;
  final String? referenceImageObverseAsset;
  final String? referenceImageReverseAsset;
  final String? referenceImageAttribution;
  const CatalogItemRow({
    required this.id,
    required this.currencySystemId,
    required this.issuerId,
    required this.itemKind,
    required this.denominationMinor,
    required this.denominationLabelKey,
    required this.issueYear,
    this.mintmark,
    required this.issueType,
    required this.titleKey,
    this.descriptionKey,
    this.themeKey,
    this.mintage,
    required this.extraAttributesJson,
    required this.isDeprecated,
    this.referenceImageObverseUrl,
    this.referenceImageReverseUrl,
    this.referenceImageObverseAsset,
    this.referenceImageReverseAsset,
    this.referenceImageAttribution,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['currency_system_id'] = Variable<String>(currencySystemId);
    map['issuer_id'] = Variable<String>(issuerId);
    map['item_kind'] = Variable<String>(itemKind);
    map['denomination_minor'] = Variable<int>(denominationMinor);
    map['denomination_label_key'] = Variable<String>(denominationLabelKey);
    map['issue_year'] = Variable<int>(issueYear);
    if (!nullToAbsent || mintmark != null) {
      map['mintmark'] = Variable<String>(mintmark);
    }
    map['issue_type'] = Variable<String>(issueType);
    map['title_key'] = Variable<String>(titleKey);
    if (!nullToAbsent || descriptionKey != null) {
      map['description_key'] = Variable<String>(descriptionKey);
    }
    if (!nullToAbsent || themeKey != null) {
      map['theme_key'] = Variable<String>(themeKey);
    }
    if (!nullToAbsent || mintage != null) {
      map['mintage'] = Variable<int>(mintage);
    }
    map['extra_attributes_json'] = Variable<String>(extraAttributesJson);
    map['is_deprecated'] = Variable<bool>(isDeprecated);
    if (!nullToAbsent || referenceImageObverseUrl != null) {
      map['reference_image_obverse_url'] = Variable<String>(
        referenceImageObverseUrl,
      );
    }
    if (!nullToAbsent || referenceImageReverseUrl != null) {
      map['reference_image_reverse_url'] = Variable<String>(
        referenceImageReverseUrl,
      );
    }
    if (!nullToAbsent || referenceImageObverseAsset != null) {
      map['reference_image_obverse_asset'] = Variable<String>(
        referenceImageObverseAsset,
      );
    }
    if (!nullToAbsent || referenceImageReverseAsset != null) {
      map['reference_image_reverse_asset'] = Variable<String>(
        referenceImageReverseAsset,
      );
    }
    if (!nullToAbsent || referenceImageAttribution != null) {
      map['reference_image_attribution'] = Variable<String>(
        referenceImageAttribution,
      );
    }
    return map;
  }

  CatalogItemsCompanion toCompanion(bool nullToAbsent) {
    return CatalogItemsCompanion(
      id: Value(id),
      currencySystemId: Value(currencySystemId),
      issuerId: Value(issuerId),
      itemKind: Value(itemKind),
      denominationMinor: Value(denominationMinor),
      denominationLabelKey: Value(denominationLabelKey),
      issueYear: Value(issueYear),
      mintmark: mintmark == null && nullToAbsent
          ? const Value.absent()
          : Value(mintmark),
      issueType: Value(issueType),
      titleKey: Value(titleKey),
      descriptionKey: descriptionKey == null && nullToAbsent
          ? const Value.absent()
          : Value(descriptionKey),
      themeKey: themeKey == null && nullToAbsent
          ? const Value.absent()
          : Value(themeKey),
      mintage: mintage == null && nullToAbsent
          ? const Value.absent()
          : Value(mintage),
      extraAttributesJson: Value(extraAttributesJson),
      isDeprecated: Value(isDeprecated),
      referenceImageObverseUrl: referenceImageObverseUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceImageObverseUrl),
      referenceImageReverseUrl: referenceImageReverseUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceImageReverseUrl),
      referenceImageObverseAsset:
          referenceImageObverseAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceImageObverseAsset),
      referenceImageReverseAsset:
          referenceImageReverseAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceImageReverseAsset),
      referenceImageAttribution:
          referenceImageAttribution == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceImageAttribution),
    );
  }

  factory CatalogItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogItemRow(
      id: serializer.fromJson<String>(json['id']),
      currencySystemId: serializer.fromJson<String>(json['currencySystemId']),
      issuerId: serializer.fromJson<String>(json['issuerId']),
      itemKind: serializer.fromJson<String>(json['itemKind']),
      denominationMinor: serializer.fromJson<int>(json['denominationMinor']),
      denominationLabelKey: serializer.fromJson<String>(
        json['denominationLabelKey'],
      ),
      issueYear: serializer.fromJson<int>(json['issueYear']),
      mintmark: serializer.fromJson<String?>(json['mintmark']),
      issueType: serializer.fromJson<String>(json['issueType']),
      titleKey: serializer.fromJson<String>(json['titleKey']),
      descriptionKey: serializer.fromJson<String?>(json['descriptionKey']),
      themeKey: serializer.fromJson<String?>(json['themeKey']),
      mintage: serializer.fromJson<int?>(json['mintage']),
      extraAttributesJson: serializer.fromJson<String>(
        json['extraAttributesJson'],
      ),
      isDeprecated: serializer.fromJson<bool>(json['isDeprecated']),
      referenceImageObverseUrl: serializer.fromJson<String?>(
        json['referenceImageObverseUrl'],
      ),
      referenceImageReverseUrl: serializer.fromJson<String?>(
        json['referenceImageReverseUrl'],
      ),
      referenceImageObverseAsset: serializer.fromJson<String?>(
        json['referenceImageObverseAsset'],
      ),
      referenceImageReverseAsset: serializer.fromJson<String?>(
        json['referenceImageReverseAsset'],
      ),
      referenceImageAttribution: serializer.fromJson<String?>(
        json['referenceImageAttribution'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'currencySystemId': serializer.toJson<String>(currencySystemId),
      'issuerId': serializer.toJson<String>(issuerId),
      'itemKind': serializer.toJson<String>(itemKind),
      'denominationMinor': serializer.toJson<int>(denominationMinor),
      'denominationLabelKey': serializer.toJson<String>(denominationLabelKey),
      'issueYear': serializer.toJson<int>(issueYear),
      'mintmark': serializer.toJson<String?>(mintmark),
      'issueType': serializer.toJson<String>(issueType),
      'titleKey': serializer.toJson<String>(titleKey),
      'descriptionKey': serializer.toJson<String?>(descriptionKey),
      'themeKey': serializer.toJson<String?>(themeKey),
      'mintage': serializer.toJson<int?>(mintage),
      'extraAttributesJson': serializer.toJson<String>(extraAttributesJson),
      'isDeprecated': serializer.toJson<bool>(isDeprecated),
      'referenceImageObverseUrl': serializer.toJson<String?>(
        referenceImageObverseUrl,
      ),
      'referenceImageReverseUrl': serializer.toJson<String?>(
        referenceImageReverseUrl,
      ),
      'referenceImageObverseAsset': serializer.toJson<String?>(
        referenceImageObverseAsset,
      ),
      'referenceImageReverseAsset': serializer.toJson<String?>(
        referenceImageReverseAsset,
      ),
      'referenceImageAttribution': serializer.toJson<String?>(
        referenceImageAttribution,
      ),
    };
  }

  CatalogItemRow copyWith({
    String? id,
    String? currencySystemId,
    String? issuerId,
    String? itemKind,
    int? denominationMinor,
    String? denominationLabelKey,
    int? issueYear,
    Value<String?> mintmark = const Value.absent(),
    String? issueType,
    String? titleKey,
    Value<String?> descriptionKey = const Value.absent(),
    Value<String?> themeKey = const Value.absent(),
    Value<int?> mintage = const Value.absent(),
    String? extraAttributesJson,
    bool? isDeprecated,
    Value<String?> referenceImageObverseUrl = const Value.absent(),
    Value<String?> referenceImageReverseUrl = const Value.absent(),
    Value<String?> referenceImageObverseAsset = const Value.absent(),
    Value<String?> referenceImageReverseAsset = const Value.absent(),
    Value<String?> referenceImageAttribution = const Value.absent(),
  }) => CatalogItemRow(
    id: id ?? this.id,
    currencySystemId: currencySystemId ?? this.currencySystemId,
    issuerId: issuerId ?? this.issuerId,
    itemKind: itemKind ?? this.itemKind,
    denominationMinor: denominationMinor ?? this.denominationMinor,
    denominationLabelKey: denominationLabelKey ?? this.denominationLabelKey,
    issueYear: issueYear ?? this.issueYear,
    mintmark: mintmark.present ? mintmark.value : this.mintmark,
    issueType: issueType ?? this.issueType,
    titleKey: titleKey ?? this.titleKey,
    descriptionKey: descriptionKey.present
        ? descriptionKey.value
        : this.descriptionKey,
    themeKey: themeKey.present ? themeKey.value : this.themeKey,
    mintage: mintage.present ? mintage.value : this.mintage,
    extraAttributesJson: extraAttributesJson ?? this.extraAttributesJson,
    isDeprecated: isDeprecated ?? this.isDeprecated,
    referenceImageObverseUrl: referenceImageObverseUrl.present
        ? referenceImageObverseUrl.value
        : this.referenceImageObverseUrl,
    referenceImageReverseUrl: referenceImageReverseUrl.present
        ? referenceImageReverseUrl.value
        : this.referenceImageReverseUrl,
    referenceImageObverseAsset: referenceImageObverseAsset.present
        ? referenceImageObverseAsset.value
        : this.referenceImageObverseAsset,
    referenceImageReverseAsset: referenceImageReverseAsset.present
        ? referenceImageReverseAsset.value
        : this.referenceImageReverseAsset,
    referenceImageAttribution: referenceImageAttribution.present
        ? referenceImageAttribution.value
        : this.referenceImageAttribution,
  );
  CatalogItemRow copyWithCompanion(CatalogItemsCompanion data) {
    return CatalogItemRow(
      id: data.id.present ? data.id.value : this.id,
      currencySystemId: data.currencySystemId.present
          ? data.currencySystemId.value
          : this.currencySystemId,
      issuerId: data.issuerId.present ? data.issuerId.value : this.issuerId,
      itemKind: data.itemKind.present ? data.itemKind.value : this.itemKind,
      denominationMinor: data.denominationMinor.present
          ? data.denominationMinor.value
          : this.denominationMinor,
      denominationLabelKey: data.denominationLabelKey.present
          ? data.denominationLabelKey.value
          : this.denominationLabelKey,
      issueYear: data.issueYear.present ? data.issueYear.value : this.issueYear,
      mintmark: data.mintmark.present ? data.mintmark.value : this.mintmark,
      issueType: data.issueType.present ? data.issueType.value : this.issueType,
      titleKey: data.titleKey.present ? data.titleKey.value : this.titleKey,
      descriptionKey: data.descriptionKey.present
          ? data.descriptionKey.value
          : this.descriptionKey,
      themeKey: data.themeKey.present ? data.themeKey.value : this.themeKey,
      mintage: data.mintage.present ? data.mintage.value : this.mintage,
      extraAttributesJson: data.extraAttributesJson.present
          ? data.extraAttributesJson.value
          : this.extraAttributesJson,
      isDeprecated: data.isDeprecated.present
          ? data.isDeprecated.value
          : this.isDeprecated,
      referenceImageObverseUrl: data.referenceImageObverseUrl.present
          ? data.referenceImageObverseUrl.value
          : this.referenceImageObverseUrl,
      referenceImageReverseUrl: data.referenceImageReverseUrl.present
          ? data.referenceImageReverseUrl.value
          : this.referenceImageReverseUrl,
      referenceImageObverseAsset: data.referenceImageObverseAsset.present
          ? data.referenceImageObverseAsset.value
          : this.referenceImageObverseAsset,
      referenceImageReverseAsset: data.referenceImageReverseAsset.present
          ? data.referenceImageReverseAsset.value
          : this.referenceImageReverseAsset,
      referenceImageAttribution: data.referenceImageAttribution.present
          ? data.referenceImageAttribution.value
          : this.referenceImageAttribution,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogItemRow(')
          ..write('id: $id, ')
          ..write('currencySystemId: $currencySystemId, ')
          ..write('issuerId: $issuerId, ')
          ..write('itemKind: $itemKind, ')
          ..write('denominationMinor: $denominationMinor, ')
          ..write('denominationLabelKey: $denominationLabelKey, ')
          ..write('issueYear: $issueYear, ')
          ..write('mintmark: $mintmark, ')
          ..write('issueType: $issueType, ')
          ..write('titleKey: $titleKey, ')
          ..write('descriptionKey: $descriptionKey, ')
          ..write('themeKey: $themeKey, ')
          ..write('mintage: $mintage, ')
          ..write('extraAttributesJson: $extraAttributesJson, ')
          ..write('isDeprecated: $isDeprecated, ')
          ..write('referenceImageObverseUrl: $referenceImageObverseUrl, ')
          ..write('referenceImageReverseUrl: $referenceImageReverseUrl, ')
          ..write('referenceImageObverseAsset: $referenceImageObverseAsset, ')
          ..write('referenceImageReverseAsset: $referenceImageReverseAsset, ')
          ..write('referenceImageAttribution: $referenceImageAttribution')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    currencySystemId,
    issuerId,
    itemKind,
    denominationMinor,
    denominationLabelKey,
    issueYear,
    mintmark,
    issueType,
    titleKey,
    descriptionKey,
    themeKey,
    mintage,
    extraAttributesJson,
    isDeprecated,
    referenceImageObverseUrl,
    referenceImageReverseUrl,
    referenceImageObverseAsset,
    referenceImageReverseAsset,
    referenceImageAttribution,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogItemRow &&
          other.id == this.id &&
          other.currencySystemId == this.currencySystemId &&
          other.issuerId == this.issuerId &&
          other.itemKind == this.itemKind &&
          other.denominationMinor == this.denominationMinor &&
          other.denominationLabelKey == this.denominationLabelKey &&
          other.issueYear == this.issueYear &&
          other.mintmark == this.mintmark &&
          other.issueType == this.issueType &&
          other.titleKey == this.titleKey &&
          other.descriptionKey == this.descriptionKey &&
          other.themeKey == this.themeKey &&
          other.mintage == this.mintage &&
          other.extraAttributesJson == this.extraAttributesJson &&
          other.isDeprecated == this.isDeprecated &&
          other.referenceImageObverseUrl == this.referenceImageObverseUrl &&
          other.referenceImageReverseUrl == this.referenceImageReverseUrl &&
          other.referenceImageObverseAsset == this.referenceImageObverseAsset &&
          other.referenceImageReverseAsset == this.referenceImageReverseAsset &&
          other.referenceImageAttribution == this.referenceImageAttribution);
}

class CatalogItemsCompanion extends UpdateCompanion<CatalogItemRow> {
  final Value<String> id;
  final Value<String> currencySystemId;
  final Value<String> issuerId;
  final Value<String> itemKind;
  final Value<int> denominationMinor;
  final Value<String> denominationLabelKey;
  final Value<int> issueYear;
  final Value<String?> mintmark;
  final Value<String> issueType;
  final Value<String> titleKey;
  final Value<String?> descriptionKey;
  final Value<String?> themeKey;
  final Value<int?> mintage;
  final Value<String> extraAttributesJson;
  final Value<bool> isDeprecated;
  final Value<String?> referenceImageObverseUrl;
  final Value<String?> referenceImageReverseUrl;
  final Value<String?> referenceImageObverseAsset;
  final Value<String?> referenceImageReverseAsset;
  final Value<String?> referenceImageAttribution;
  final Value<int> rowid;
  const CatalogItemsCompanion({
    this.id = const Value.absent(),
    this.currencySystemId = const Value.absent(),
    this.issuerId = const Value.absent(),
    this.itemKind = const Value.absent(),
    this.denominationMinor = const Value.absent(),
    this.denominationLabelKey = const Value.absent(),
    this.issueYear = const Value.absent(),
    this.mintmark = const Value.absent(),
    this.issueType = const Value.absent(),
    this.titleKey = const Value.absent(),
    this.descriptionKey = const Value.absent(),
    this.themeKey = const Value.absent(),
    this.mintage = const Value.absent(),
    this.extraAttributesJson = const Value.absent(),
    this.isDeprecated = const Value.absent(),
    this.referenceImageObverseUrl = const Value.absent(),
    this.referenceImageReverseUrl = const Value.absent(),
    this.referenceImageObverseAsset = const Value.absent(),
    this.referenceImageReverseAsset = const Value.absent(),
    this.referenceImageAttribution = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CatalogItemsCompanion.insert({
    required String id,
    required String currencySystemId,
    required String issuerId,
    this.itemKind = const Value.absent(),
    required int denominationMinor,
    required String denominationLabelKey,
    required int issueYear,
    this.mintmark = const Value.absent(),
    required String issueType,
    required String titleKey,
    this.descriptionKey = const Value.absent(),
    this.themeKey = const Value.absent(),
    this.mintage = const Value.absent(),
    this.extraAttributesJson = const Value.absent(),
    this.isDeprecated = const Value.absent(),
    this.referenceImageObverseUrl = const Value.absent(),
    this.referenceImageReverseUrl = const Value.absent(),
    this.referenceImageObverseAsset = const Value.absent(),
    this.referenceImageReverseAsset = const Value.absent(),
    this.referenceImageAttribution = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       currencySystemId = Value(currencySystemId),
       issuerId = Value(issuerId),
       denominationMinor = Value(denominationMinor),
       denominationLabelKey = Value(denominationLabelKey),
       issueYear = Value(issueYear),
       issueType = Value(issueType),
       titleKey = Value(titleKey);
  static Insertable<CatalogItemRow> custom({
    Expression<String>? id,
    Expression<String>? currencySystemId,
    Expression<String>? issuerId,
    Expression<String>? itemKind,
    Expression<int>? denominationMinor,
    Expression<String>? denominationLabelKey,
    Expression<int>? issueYear,
    Expression<String>? mintmark,
    Expression<String>? issueType,
    Expression<String>? titleKey,
    Expression<String>? descriptionKey,
    Expression<String>? themeKey,
    Expression<int>? mintage,
    Expression<String>? extraAttributesJson,
    Expression<bool>? isDeprecated,
    Expression<String>? referenceImageObverseUrl,
    Expression<String>? referenceImageReverseUrl,
    Expression<String>? referenceImageObverseAsset,
    Expression<String>? referenceImageReverseAsset,
    Expression<String>? referenceImageAttribution,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currencySystemId != null) 'currency_system_id': currencySystemId,
      if (issuerId != null) 'issuer_id': issuerId,
      if (itemKind != null) 'item_kind': itemKind,
      if (denominationMinor != null) 'denomination_minor': denominationMinor,
      if (denominationLabelKey != null)
        'denomination_label_key': denominationLabelKey,
      if (issueYear != null) 'issue_year': issueYear,
      if (mintmark != null) 'mintmark': mintmark,
      if (issueType != null) 'issue_type': issueType,
      if (titleKey != null) 'title_key': titleKey,
      if (descriptionKey != null) 'description_key': descriptionKey,
      if (themeKey != null) 'theme_key': themeKey,
      if (mintage != null) 'mintage': mintage,
      if (extraAttributesJson != null)
        'extra_attributes_json': extraAttributesJson,
      if (isDeprecated != null) 'is_deprecated': isDeprecated,
      if (referenceImageObverseUrl != null)
        'reference_image_obverse_url': referenceImageObverseUrl,
      if (referenceImageReverseUrl != null)
        'reference_image_reverse_url': referenceImageReverseUrl,
      if (referenceImageObverseAsset != null)
        'reference_image_obverse_asset': referenceImageObverseAsset,
      if (referenceImageReverseAsset != null)
        'reference_image_reverse_asset': referenceImageReverseAsset,
      if (referenceImageAttribution != null)
        'reference_image_attribution': referenceImageAttribution,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CatalogItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? currencySystemId,
    Value<String>? issuerId,
    Value<String>? itemKind,
    Value<int>? denominationMinor,
    Value<String>? denominationLabelKey,
    Value<int>? issueYear,
    Value<String?>? mintmark,
    Value<String>? issueType,
    Value<String>? titleKey,
    Value<String?>? descriptionKey,
    Value<String?>? themeKey,
    Value<int?>? mintage,
    Value<String>? extraAttributesJson,
    Value<bool>? isDeprecated,
    Value<String?>? referenceImageObverseUrl,
    Value<String?>? referenceImageReverseUrl,
    Value<String?>? referenceImageObverseAsset,
    Value<String?>? referenceImageReverseAsset,
    Value<String?>? referenceImageAttribution,
    Value<int>? rowid,
  }) {
    return CatalogItemsCompanion(
      id: id ?? this.id,
      currencySystemId: currencySystemId ?? this.currencySystemId,
      issuerId: issuerId ?? this.issuerId,
      itemKind: itemKind ?? this.itemKind,
      denominationMinor: denominationMinor ?? this.denominationMinor,
      denominationLabelKey: denominationLabelKey ?? this.denominationLabelKey,
      issueYear: issueYear ?? this.issueYear,
      mintmark: mintmark ?? this.mintmark,
      issueType: issueType ?? this.issueType,
      titleKey: titleKey ?? this.titleKey,
      descriptionKey: descriptionKey ?? this.descriptionKey,
      themeKey: themeKey ?? this.themeKey,
      mintage: mintage ?? this.mintage,
      extraAttributesJson: extraAttributesJson ?? this.extraAttributesJson,
      isDeprecated: isDeprecated ?? this.isDeprecated,
      referenceImageObverseUrl:
          referenceImageObverseUrl ?? this.referenceImageObverseUrl,
      referenceImageReverseUrl:
          referenceImageReverseUrl ?? this.referenceImageReverseUrl,
      referenceImageObverseAsset:
          referenceImageObverseAsset ?? this.referenceImageObverseAsset,
      referenceImageReverseAsset:
          referenceImageReverseAsset ?? this.referenceImageReverseAsset,
      referenceImageAttribution:
          referenceImageAttribution ?? this.referenceImageAttribution,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (currencySystemId.present) {
      map['currency_system_id'] = Variable<String>(currencySystemId.value);
    }
    if (issuerId.present) {
      map['issuer_id'] = Variable<String>(issuerId.value);
    }
    if (itemKind.present) {
      map['item_kind'] = Variable<String>(itemKind.value);
    }
    if (denominationMinor.present) {
      map['denomination_minor'] = Variable<int>(denominationMinor.value);
    }
    if (denominationLabelKey.present) {
      map['denomination_label_key'] = Variable<String>(
        denominationLabelKey.value,
      );
    }
    if (issueYear.present) {
      map['issue_year'] = Variable<int>(issueYear.value);
    }
    if (mintmark.present) {
      map['mintmark'] = Variable<String>(mintmark.value);
    }
    if (issueType.present) {
      map['issue_type'] = Variable<String>(issueType.value);
    }
    if (titleKey.present) {
      map['title_key'] = Variable<String>(titleKey.value);
    }
    if (descriptionKey.present) {
      map['description_key'] = Variable<String>(descriptionKey.value);
    }
    if (themeKey.present) {
      map['theme_key'] = Variable<String>(themeKey.value);
    }
    if (mintage.present) {
      map['mintage'] = Variable<int>(mintage.value);
    }
    if (extraAttributesJson.present) {
      map['extra_attributes_json'] = Variable<String>(
        extraAttributesJson.value,
      );
    }
    if (isDeprecated.present) {
      map['is_deprecated'] = Variable<bool>(isDeprecated.value);
    }
    if (referenceImageObverseUrl.present) {
      map['reference_image_obverse_url'] = Variable<String>(
        referenceImageObverseUrl.value,
      );
    }
    if (referenceImageReverseUrl.present) {
      map['reference_image_reverse_url'] = Variable<String>(
        referenceImageReverseUrl.value,
      );
    }
    if (referenceImageObverseAsset.present) {
      map['reference_image_obverse_asset'] = Variable<String>(
        referenceImageObverseAsset.value,
      );
    }
    if (referenceImageReverseAsset.present) {
      map['reference_image_reverse_asset'] = Variable<String>(
        referenceImageReverseAsset.value,
      );
    }
    if (referenceImageAttribution.present) {
      map['reference_image_attribution'] = Variable<String>(
        referenceImageAttribution.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatalogItemsCompanion(')
          ..write('id: $id, ')
          ..write('currencySystemId: $currencySystemId, ')
          ..write('issuerId: $issuerId, ')
          ..write('itemKind: $itemKind, ')
          ..write('denominationMinor: $denominationMinor, ')
          ..write('denominationLabelKey: $denominationLabelKey, ')
          ..write('issueYear: $issueYear, ')
          ..write('mintmark: $mintmark, ')
          ..write('issueType: $issueType, ')
          ..write('titleKey: $titleKey, ')
          ..write('descriptionKey: $descriptionKey, ')
          ..write('themeKey: $themeKey, ')
          ..write('mintage: $mintage, ')
          ..write('extraAttributesJson: $extraAttributesJson, ')
          ..write('isDeprecated: $isDeprecated, ')
          ..write('referenceImageObverseUrl: $referenceImageObverseUrl, ')
          ..write('referenceImageReverseUrl: $referenceImageReverseUrl, ')
          ..write('referenceImageObverseAsset: $referenceImageObverseAsset, ')
          ..write('referenceImageReverseAsset: $referenceImageReverseAsset, ')
          ..write('referenceImageAttribution: $referenceImageAttribution, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemTranslationsTable extends ItemTranslations
    with TableInfo<$ItemTranslationsTable, ItemTranslationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityKeyMeta = const VerificationMeta(
    'entityKey',
  );
  @override
  late final GeneratedColumn<String> entityKey = GeneratedColumn<String>(
    'entity_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translationTextMeta = const VerificationMeta(
    'translationText',
  );
  @override
  late final GeneratedColumn<String> translationText = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [entityKey, locale, translationText];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemTranslationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity_key')) {
      context.handle(
        _entityKeyMeta,
        entityKey.isAcceptableOrUnknown(data['entity_key']!, _entityKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_entityKeyMeta);
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _translationTextMeta,
        translationText.isAcceptableOrUnknown(
          data['text']!,
          _translationTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationTextMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entityKey, locale};
  @override
  ItemTranslationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemTranslationRow(
      entityKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_key'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      translationText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
    );
  }

  @override
  $ItemTranslationsTable createAlias(String alias) {
    return $ItemTranslationsTable(attachedDatabase, alias);
  }
}

class ItemTranslationRow extends DataClass
    implements Insertable<ItemTranslationRow> {
  final String entityKey;
  final String locale;
  final String translationText;
  const ItemTranslationRow({
    required this.entityKey,
    required this.locale,
    required this.translationText,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity_key'] = Variable<String>(entityKey);
    map['locale'] = Variable<String>(locale);
    map['text'] = Variable<String>(translationText);
    return map;
  }

  ItemTranslationsCompanion toCompanion(bool nullToAbsent) {
    return ItemTranslationsCompanion(
      entityKey: Value(entityKey),
      locale: Value(locale),
      translationText: Value(translationText),
    );
  }

  factory ItemTranslationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemTranslationRow(
      entityKey: serializer.fromJson<String>(json['entityKey']),
      locale: serializer.fromJson<String>(json['locale']),
      translationText: serializer.fromJson<String>(json['translationText']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entityKey': serializer.toJson<String>(entityKey),
      'locale': serializer.toJson<String>(locale),
      'translationText': serializer.toJson<String>(translationText),
    };
  }

  ItemTranslationRow copyWith({
    String? entityKey,
    String? locale,
    String? translationText,
  }) => ItemTranslationRow(
    entityKey: entityKey ?? this.entityKey,
    locale: locale ?? this.locale,
    translationText: translationText ?? this.translationText,
  );
  ItemTranslationRow copyWithCompanion(ItemTranslationsCompanion data) {
    return ItemTranslationRow(
      entityKey: data.entityKey.present ? data.entityKey.value : this.entityKey,
      locale: data.locale.present ? data.locale.value : this.locale,
      translationText: data.translationText.present
          ? data.translationText.value
          : this.translationText,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemTranslationRow(')
          ..write('entityKey: $entityKey, ')
          ..write('locale: $locale, ')
          ..write('translationText: $translationText')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entityKey, locale, translationText);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemTranslationRow &&
          other.entityKey == this.entityKey &&
          other.locale == this.locale &&
          other.translationText == this.translationText);
}

class ItemTranslationsCompanion extends UpdateCompanion<ItemTranslationRow> {
  final Value<String> entityKey;
  final Value<String> locale;
  final Value<String> translationText;
  final Value<int> rowid;
  const ItemTranslationsCompanion({
    this.entityKey = const Value.absent(),
    this.locale = const Value.absent(),
    this.translationText = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemTranslationsCompanion.insert({
    required String entityKey,
    required String locale,
    required String translationText,
    this.rowid = const Value.absent(),
  }) : entityKey = Value(entityKey),
       locale = Value(locale),
       translationText = Value(translationText);
  static Insertable<ItemTranslationRow> custom({
    Expression<String>? entityKey,
    Expression<String>? locale,
    Expression<String>? translationText,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entityKey != null) 'entity_key': entityKey,
      if (locale != null) 'locale': locale,
      if (translationText != null) 'text': translationText,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemTranslationsCompanion copyWith({
    Value<String>? entityKey,
    Value<String>? locale,
    Value<String>? translationText,
    Value<int>? rowid,
  }) {
    return ItemTranslationsCompanion(
      entityKey: entityKey ?? this.entityKey,
      locale: locale ?? this.locale,
      translationText: translationText ?? this.translationText,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entityKey.present) {
      map['entity_key'] = Variable<String>(entityKey.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (translationText.present) {
      map['text'] = Variable<String>(translationText.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemTranslationsCompanion(')
          ..write('entityKey: $entityKey, ')
          ..write('locale: $locale, ')
          ..write('translationText: $translationText, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserOwnershipsTable extends UserOwnerships
    with TableInfo<$UserOwnershipsTable, UserOwnershipRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserOwnershipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES catalog_items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('missing'),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _conditionGradeMeta = const VerificationMeta(
    'conditionGrade',
  );
  @override
  late final GeneratedColumn<String> conditionGrade = GeneratedColumn<String>(
    'condition_grade',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchasePriceMinorMeta =
      const VerificationMeta('purchasePriceMinor');
  @override
  late final GeneratedColumn<int> purchasePriceMinor = GeneratedColumn<int>(
    'purchase_price_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchaseCurrencyMeta = const VerificationMeta(
    'purchaseCurrency',
  );
  @override
  late final GeneratedColumn<String> purchaseCurrency = GeneratedColumn<String>(
    'purchase_currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acquiredAtMeta = const VerificationMeta(
    'acquiredAt',
  );
  @override
  late final GeneratedColumn<int> acquiredAt = GeneratedColumn<int>(
    'acquired_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userPhotoObversePathMeta =
      const VerificationMeta('userPhotoObversePath');
  @override
  late final GeneratedColumn<String> userPhotoObversePath =
      GeneratedColumn<String>(
        'user_photo_obverse_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _userPhotoReversePathMeta =
      const VerificationMeta('userPhotoReversePath');
  @override
  late final GeneratedColumn<String> userPhotoReversePath =
      GeneratedColumn<String>(
        'user_photo_reverse_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemId,
    status,
    quantity,
    conditionGrade,
    purchasePriceMinor,
    purchaseCurrency,
    acquiredAt,
    notes,
    userPhotoObversePath,
    userPhotoReversePath,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_ownerships';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserOwnershipRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('condition_grade')) {
      context.handle(
        _conditionGradeMeta,
        conditionGrade.isAcceptableOrUnknown(
          data['condition_grade']!,
          _conditionGradeMeta,
        ),
      );
    }
    if (data.containsKey('purchase_price_minor')) {
      context.handle(
        _purchasePriceMinorMeta,
        purchasePriceMinor.isAcceptableOrUnknown(
          data['purchase_price_minor']!,
          _purchasePriceMinorMeta,
        ),
      );
    }
    if (data.containsKey('purchase_currency')) {
      context.handle(
        _purchaseCurrencyMeta,
        purchaseCurrency.isAcceptableOrUnknown(
          data['purchase_currency']!,
          _purchaseCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('acquired_at')) {
      context.handle(
        _acquiredAtMeta,
        acquiredAt.isAcceptableOrUnknown(data['acquired_at']!, _acquiredAtMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('user_photo_obverse_path')) {
      context.handle(
        _userPhotoObversePathMeta,
        userPhotoObversePath.isAcceptableOrUnknown(
          data['user_photo_obverse_path']!,
          _userPhotoObversePathMeta,
        ),
      );
    }
    if (data.containsKey('user_photo_reverse_path')) {
      context.handle(
        _userPhotoReversePathMeta,
        userPhotoReversePath.isAcceptableOrUnknown(
          data['user_photo_reverse_path']!,
          _userPhotoReversePathMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  UserOwnershipRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserOwnershipRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      conditionGrade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}condition_grade'],
      ),
      purchasePriceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_price_minor'],
      ),
      purchaseCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_currency'],
      ),
      acquiredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}acquired_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      userPhotoObversePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_photo_obverse_path'],
      ),
      userPhotoReversePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_photo_reverse_path'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserOwnershipsTable createAlias(String alias) {
    return $UserOwnershipsTable(attachedDatabase, alias);
  }
}

class UserOwnershipRow extends DataClass
    implements Insertable<UserOwnershipRow> {
  final String itemId;
  final String status;
  final int quantity;
  final String? conditionGrade;
  final int? purchasePriceMinor;
  final String? purchaseCurrency;
  final int? acquiredAt;
  final String? notes;
  final String? userPhotoObversePath;
  final String? userPhotoReversePath;
  final int updatedAt;
  const UserOwnershipRow({
    required this.itemId,
    required this.status,
    required this.quantity,
    this.conditionGrade,
    this.purchasePriceMinor,
    this.purchaseCurrency,
    this.acquiredAt,
    this.notes,
    this.userPhotoObversePath,
    this.userPhotoReversePath,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['status'] = Variable<String>(status);
    map['quantity'] = Variable<int>(quantity);
    if (!nullToAbsent || conditionGrade != null) {
      map['condition_grade'] = Variable<String>(conditionGrade);
    }
    if (!nullToAbsent || purchasePriceMinor != null) {
      map['purchase_price_minor'] = Variable<int>(purchasePriceMinor);
    }
    if (!nullToAbsent || purchaseCurrency != null) {
      map['purchase_currency'] = Variable<String>(purchaseCurrency);
    }
    if (!nullToAbsent || acquiredAt != null) {
      map['acquired_at'] = Variable<int>(acquiredAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || userPhotoObversePath != null) {
      map['user_photo_obverse_path'] = Variable<String>(userPhotoObversePath);
    }
    if (!nullToAbsent || userPhotoReversePath != null) {
      map['user_photo_reverse_path'] = Variable<String>(userPhotoReversePath);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  UserOwnershipsCompanion toCompanion(bool nullToAbsent) {
    return UserOwnershipsCompanion(
      itemId: Value(itemId),
      status: Value(status),
      quantity: Value(quantity),
      conditionGrade: conditionGrade == null && nullToAbsent
          ? const Value.absent()
          : Value(conditionGrade),
      purchasePriceMinor: purchasePriceMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasePriceMinor),
      purchaseCurrency: purchaseCurrency == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseCurrency),
      acquiredAt: acquiredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(acquiredAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      userPhotoObversePath: userPhotoObversePath == null && nullToAbsent
          ? const Value.absent()
          : Value(userPhotoObversePath),
      userPhotoReversePath: userPhotoReversePath == null && nullToAbsent
          ? const Value.absent()
          : Value(userPhotoReversePath),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserOwnershipRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserOwnershipRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      status: serializer.fromJson<String>(json['status']),
      quantity: serializer.fromJson<int>(json['quantity']),
      conditionGrade: serializer.fromJson<String?>(json['conditionGrade']),
      purchasePriceMinor: serializer.fromJson<int?>(json['purchasePriceMinor']),
      purchaseCurrency: serializer.fromJson<String?>(json['purchaseCurrency']),
      acquiredAt: serializer.fromJson<int?>(json['acquiredAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      userPhotoObversePath: serializer.fromJson<String?>(
        json['userPhotoObversePath'],
      ),
      userPhotoReversePath: serializer.fromJson<String?>(
        json['userPhotoReversePath'],
      ),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'status': serializer.toJson<String>(status),
      'quantity': serializer.toJson<int>(quantity),
      'conditionGrade': serializer.toJson<String?>(conditionGrade),
      'purchasePriceMinor': serializer.toJson<int?>(purchasePriceMinor),
      'purchaseCurrency': serializer.toJson<String?>(purchaseCurrency),
      'acquiredAt': serializer.toJson<int?>(acquiredAt),
      'notes': serializer.toJson<String?>(notes),
      'userPhotoObversePath': serializer.toJson<String?>(userPhotoObversePath),
      'userPhotoReversePath': serializer.toJson<String?>(userPhotoReversePath),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  UserOwnershipRow copyWith({
    String? itemId,
    String? status,
    int? quantity,
    Value<String?> conditionGrade = const Value.absent(),
    Value<int?> purchasePriceMinor = const Value.absent(),
    Value<String?> purchaseCurrency = const Value.absent(),
    Value<int?> acquiredAt = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> userPhotoObversePath = const Value.absent(),
    Value<String?> userPhotoReversePath = const Value.absent(),
    int? updatedAt,
  }) => UserOwnershipRow(
    itemId: itemId ?? this.itemId,
    status: status ?? this.status,
    quantity: quantity ?? this.quantity,
    conditionGrade: conditionGrade.present
        ? conditionGrade.value
        : this.conditionGrade,
    purchasePriceMinor: purchasePriceMinor.present
        ? purchasePriceMinor.value
        : this.purchasePriceMinor,
    purchaseCurrency: purchaseCurrency.present
        ? purchaseCurrency.value
        : this.purchaseCurrency,
    acquiredAt: acquiredAt.present ? acquiredAt.value : this.acquiredAt,
    notes: notes.present ? notes.value : this.notes,
    userPhotoObversePath: userPhotoObversePath.present
        ? userPhotoObversePath.value
        : this.userPhotoObversePath,
    userPhotoReversePath: userPhotoReversePath.present
        ? userPhotoReversePath.value
        : this.userPhotoReversePath,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserOwnershipRow copyWithCompanion(UserOwnershipsCompanion data) {
    return UserOwnershipRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      status: data.status.present ? data.status.value : this.status,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      conditionGrade: data.conditionGrade.present
          ? data.conditionGrade.value
          : this.conditionGrade,
      purchasePriceMinor: data.purchasePriceMinor.present
          ? data.purchasePriceMinor.value
          : this.purchasePriceMinor,
      purchaseCurrency: data.purchaseCurrency.present
          ? data.purchaseCurrency.value
          : this.purchaseCurrency,
      acquiredAt: data.acquiredAt.present
          ? data.acquiredAt.value
          : this.acquiredAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      userPhotoObversePath: data.userPhotoObversePath.present
          ? data.userPhotoObversePath.value
          : this.userPhotoObversePath,
      userPhotoReversePath: data.userPhotoReversePath.present
          ? data.userPhotoReversePath.value
          : this.userPhotoReversePath,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserOwnershipRow(')
          ..write('itemId: $itemId, ')
          ..write('status: $status, ')
          ..write('quantity: $quantity, ')
          ..write('conditionGrade: $conditionGrade, ')
          ..write('purchasePriceMinor: $purchasePriceMinor, ')
          ..write('purchaseCurrency: $purchaseCurrency, ')
          ..write('acquiredAt: $acquiredAt, ')
          ..write('notes: $notes, ')
          ..write('userPhotoObversePath: $userPhotoObversePath, ')
          ..write('userPhotoReversePath: $userPhotoReversePath, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    itemId,
    status,
    quantity,
    conditionGrade,
    purchasePriceMinor,
    purchaseCurrency,
    acquiredAt,
    notes,
    userPhotoObversePath,
    userPhotoReversePath,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserOwnershipRow &&
          other.itemId == this.itemId &&
          other.status == this.status &&
          other.quantity == this.quantity &&
          other.conditionGrade == this.conditionGrade &&
          other.purchasePriceMinor == this.purchasePriceMinor &&
          other.purchaseCurrency == this.purchaseCurrency &&
          other.acquiredAt == this.acquiredAt &&
          other.notes == this.notes &&
          other.userPhotoObversePath == this.userPhotoObversePath &&
          other.userPhotoReversePath == this.userPhotoReversePath &&
          other.updatedAt == this.updatedAt);
}

class UserOwnershipsCompanion extends UpdateCompanion<UserOwnershipRow> {
  final Value<String> itemId;
  final Value<String> status;
  final Value<int> quantity;
  final Value<String?> conditionGrade;
  final Value<int?> purchasePriceMinor;
  final Value<String?> purchaseCurrency;
  final Value<int?> acquiredAt;
  final Value<String?> notes;
  final Value<String?> userPhotoObversePath;
  final Value<String?> userPhotoReversePath;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const UserOwnershipsCompanion({
    this.itemId = const Value.absent(),
    this.status = const Value.absent(),
    this.quantity = const Value.absent(),
    this.conditionGrade = const Value.absent(),
    this.purchasePriceMinor = const Value.absent(),
    this.purchaseCurrency = const Value.absent(),
    this.acquiredAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.userPhotoObversePath = const Value.absent(),
    this.userPhotoReversePath = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserOwnershipsCompanion.insert({
    required String itemId,
    this.status = const Value.absent(),
    this.quantity = const Value.absent(),
    this.conditionGrade = const Value.absent(),
    this.purchasePriceMinor = const Value.absent(),
    this.purchaseCurrency = const Value.absent(),
    this.acquiredAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.userPhotoObversePath = const Value.absent(),
    this.userPhotoReversePath = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       updatedAt = Value(updatedAt);
  static Insertable<UserOwnershipRow> custom({
    Expression<String>? itemId,
    Expression<String>? status,
    Expression<int>? quantity,
    Expression<String>? conditionGrade,
    Expression<int>? purchasePriceMinor,
    Expression<String>? purchaseCurrency,
    Expression<int>? acquiredAt,
    Expression<String>? notes,
    Expression<String>? userPhotoObversePath,
    Expression<String>? userPhotoReversePath,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (status != null) 'status': status,
      if (quantity != null) 'quantity': quantity,
      if (conditionGrade != null) 'condition_grade': conditionGrade,
      if (purchasePriceMinor != null)
        'purchase_price_minor': purchasePriceMinor,
      if (purchaseCurrency != null) 'purchase_currency': purchaseCurrency,
      if (acquiredAt != null) 'acquired_at': acquiredAt,
      if (notes != null) 'notes': notes,
      if (userPhotoObversePath != null)
        'user_photo_obverse_path': userPhotoObversePath,
      if (userPhotoReversePath != null)
        'user_photo_reverse_path': userPhotoReversePath,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserOwnershipsCompanion copyWith({
    Value<String>? itemId,
    Value<String>? status,
    Value<int>? quantity,
    Value<String?>? conditionGrade,
    Value<int?>? purchasePriceMinor,
    Value<String?>? purchaseCurrency,
    Value<int?>? acquiredAt,
    Value<String?>? notes,
    Value<String?>? userPhotoObversePath,
    Value<String?>? userPhotoReversePath,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserOwnershipsCompanion(
      itemId: itemId ?? this.itemId,
      status: status ?? this.status,
      quantity: quantity ?? this.quantity,
      conditionGrade: conditionGrade ?? this.conditionGrade,
      purchasePriceMinor: purchasePriceMinor ?? this.purchasePriceMinor,
      purchaseCurrency: purchaseCurrency ?? this.purchaseCurrency,
      acquiredAt: acquiredAt ?? this.acquiredAt,
      notes: notes ?? this.notes,
      userPhotoObversePath: userPhotoObversePath ?? this.userPhotoObversePath,
      userPhotoReversePath: userPhotoReversePath ?? this.userPhotoReversePath,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (conditionGrade.present) {
      map['condition_grade'] = Variable<String>(conditionGrade.value);
    }
    if (purchasePriceMinor.present) {
      map['purchase_price_minor'] = Variable<int>(purchasePriceMinor.value);
    }
    if (purchaseCurrency.present) {
      map['purchase_currency'] = Variable<String>(purchaseCurrency.value);
    }
    if (acquiredAt.present) {
      map['acquired_at'] = Variable<int>(acquiredAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (userPhotoObversePath.present) {
      map['user_photo_obverse_path'] = Variable<String>(
        userPhotoObversePath.value,
      );
    }
    if (userPhotoReversePath.present) {
      map['user_photo_reverse_path'] = Variable<String>(
        userPhotoReversePath.value,
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserOwnershipsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('status: $status, ')
          ..write('quantity: $quantity, ')
          ..write('conditionGrade: $conditionGrade, ')
          ..write('purchasePriceMinor: $purchasePriceMinor, ')
          ..write('purchaseCurrency: $purchaseCurrency, ')
          ..write('acquiredAt: $acquiredAt, ')
          ..write('notes: $notes, ')
          ..write('userPhotoObversePath: $userPhotoObversePath, ')
          ..write('userPhotoReversePath: $userPhotoReversePath, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CatalogMetaTable extends CatalogMeta
    with TableInfo<$CatalogMetaTable, CatalogMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatalogMetaTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'catalog_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogMetaRow> instance, {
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
  CatalogMetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogMetaRow(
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
  $CatalogMetaTable createAlias(String alias) {
    return $CatalogMetaTable(attachedDatabase, alias);
  }
}

class CatalogMetaRow extends DataClass implements Insertable<CatalogMetaRow> {
  final String key;
  final String value;
  const CatalogMetaRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  CatalogMetaCompanion toCompanion(bool nullToAbsent) {
    return CatalogMetaCompanion(key: Value(key), value: Value(value));
  }

  factory CatalogMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogMetaRow(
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

  CatalogMetaRow copyWith({String? key, String? value}) =>
      CatalogMetaRow(key: key ?? this.key, value: value ?? this.value);
  CatalogMetaRow copyWithCompanion(CatalogMetaCompanion data) {
    return CatalogMetaRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogMetaRow(')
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
      (other is CatalogMetaRow &&
          other.key == this.key &&
          other.value == this.value);
}

class CatalogMetaCompanion extends UpdateCompanion<CatalogMetaRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const CatalogMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CatalogMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<CatalogMetaRow> custom({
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

  CatalogMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return CatalogMetaCompanion(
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
    return (StringBuffer('CatalogMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$EuroCoinsDatabase extends GeneratedDatabase {
  _$EuroCoinsDatabase(QueryExecutor e) : super(e);
  $EuroCoinsDatabaseManager get managers => $EuroCoinsDatabaseManager(this);
  late final $CurrencySystemsTable currencySystems = $CurrencySystemsTable(
    this,
  );
  late final $IssuersTable issuers = $IssuersTable(this);
  late final $CatalogItemsTable catalogItems = $CatalogItemsTable(this);
  late final $ItemTranslationsTable itemTranslations = $ItemTranslationsTable(
    this,
  );
  late final $UserOwnershipsTable userOwnerships = $UserOwnershipsTable(this);
  late final $CatalogMetaTable catalogMeta = $CatalogMetaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    currencySystems,
    issuers,
    catalogItems,
    itemTranslations,
    userOwnerships,
    catalogMeta,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'catalog_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('user_ownerships', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CurrencySystemsTableCreateCompanionBuilder =
    CurrencySystemsCompanion Function({
      required String id,
      required String code,
      required String nameKey,
      required String symbol,
      required int minorUnitFactor,
      Value<String> era,
      Value<int> rowid,
    });
typedef $$CurrencySystemsTableUpdateCompanionBuilder =
    CurrencySystemsCompanion Function({
      Value<String> id,
      Value<String> code,
      Value<String> nameKey,
      Value<String> symbol,
      Value<int> minorUnitFactor,
      Value<String> era,
      Value<int> rowid,
    });

final class $$CurrencySystemsTableReferences
    extends
        BaseReferences<
          _$EuroCoinsDatabase,
          $CurrencySystemsTable,
          CurrencySystemRow
        > {
  $$CurrencySystemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$IssuersTable, List<IssuerRow>> _issuersRefsTable(
    _$EuroCoinsDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.issuers,
    aliasName: 'currency_systems__id__issuers__currency_system_id',
  );

  $$IssuersTableProcessedTableManager get issuersRefs {
    final manager = $$IssuersTableTableManager($_db, $_db.issuers).filter(
      (f) => f.currencySystemId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_issuersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CatalogItemsTable, List<CatalogItemRow>>
  _catalogItemsRefsTable(_$EuroCoinsDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.catalogItems,
        aliasName: 'currency_systems__id__catalog_items__currency_system_id',
      );

  $$CatalogItemsTableProcessedTableManager get catalogItemsRefs {
    final manager = $$CatalogItemsTableTableManager($_db, $_db.catalogItems)
        .filter(
          (f) => f.currencySystemId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_catalogItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CurrencySystemsTableFilterComposer
    extends Composer<_$EuroCoinsDatabase, $CurrencySystemsTable> {
  $$CurrencySystemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameKey => $composableBuilder(
    column: $table.nameKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minorUnitFactor => $composableBuilder(
    column: $table.minorUnitFactor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get era => $composableBuilder(
    column: $table.era,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> issuersRefs(
    Expression<bool> Function($$IssuersTableFilterComposer f) f,
  ) {
    final $$IssuersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.issuers,
      getReferencedColumn: (t) => t.currencySystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IssuersTableFilterComposer(
            $db: $db,
            $table: $db.issuers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> catalogItemsRefs(
    Expression<bool> Function($$CatalogItemsTableFilterComposer f) f,
  ) {
    final $$CatalogItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.catalogItems,
      getReferencedColumn: (t) => t.currencySystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogItemsTableFilterComposer(
            $db: $db,
            $table: $db.catalogItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CurrencySystemsTableOrderingComposer
    extends Composer<_$EuroCoinsDatabase, $CurrencySystemsTable> {
  $$CurrencySystemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameKey => $composableBuilder(
    column: $table.nameKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minorUnitFactor => $composableBuilder(
    column: $table.minorUnitFactor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get era => $composableBuilder(
    column: $table.era,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CurrencySystemsTableAnnotationComposer
    extends Composer<_$EuroCoinsDatabase, $CurrencySystemsTable> {
  $$CurrencySystemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get nameKey =>
      $composableBuilder(column: $table.nameKey, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<int> get minorUnitFactor => $composableBuilder(
    column: $table.minorUnitFactor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get era =>
      $composableBuilder(column: $table.era, builder: (column) => column);

  Expression<T> issuersRefs<T extends Object>(
    Expression<T> Function($$IssuersTableAnnotationComposer a) f,
  ) {
    final $$IssuersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.issuers,
      getReferencedColumn: (t) => t.currencySystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IssuersTableAnnotationComposer(
            $db: $db,
            $table: $db.issuers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> catalogItemsRefs<T extends Object>(
    Expression<T> Function($$CatalogItemsTableAnnotationComposer a) f,
  ) {
    final $$CatalogItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.catalogItems,
      getReferencedColumn: (t) => t.currencySystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.catalogItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CurrencySystemsTableTableManager
    extends
        RootTableManager<
          _$EuroCoinsDatabase,
          $CurrencySystemsTable,
          CurrencySystemRow,
          $$CurrencySystemsTableFilterComposer,
          $$CurrencySystemsTableOrderingComposer,
          $$CurrencySystemsTableAnnotationComposer,
          $$CurrencySystemsTableCreateCompanionBuilder,
          $$CurrencySystemsTableUpdateCompanionBuilder,
          (CurrencySystemRow, $$CurrencySystemsTableReferences),
          CurrencySystemRow,
          PrefetchHooks Function({bool issuersRefs, bool catalogItemsRefs})
        > {
  $$CurrencySystemsTableTableManager(
    _$EuroCoinsDatabase db,
    $CurrencySystemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CurrencySystemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CurrencySystemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CurrencySystemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> nameKey = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                Value<int> minorUnitFactor = const Value.absent(),
                Value<String> era = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CurrencySystemsCompanion(
                id: id,
                code: code,
                nameKey: nameKey,
                symbol: symbol,
                minorUnitFactor: minorUnitFactor,
                era: era,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String nameKey,
                required String symbol,
                required int minorUnitFactor,
                Value<String> era = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CurrencySystemsCompanion.insert(
                id: id,
                code: code,
                nameKey: nameKey,
                symbol: symbol,
                minorUnitFactor: minorUnitFactor,
                era: era,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CurrencySystemsTable, CurrencySystemRow>(table),
                  $$CurrencySystemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({issuersRefs = false, catalogItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (issuersRefs) db.issuers,
                    if (catalogItemsRefs) db.catalogItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (issuersRefs)
                        await $_getPrefetchedDataByColumns<
                          CurrencySystemRow,
                          $CurrencySystemsTable,
                          IssuerRow,
                          $IssuersTable
                        >(
                          currentTable: table,
                          referencedTable: $$CurrencySystemsTableReferences
                              ._issuersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CurrencySystemsTableReferences(
                                db,
                                table,
                                p0,
                              ).issuersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'currency_system_id',
                          typedResults: items,
                        ),
                      if (catalogItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          CurrencySystemRow,
                          $CurrencySystemsTable,
                          CatalogItemRow,
                          $CatalogItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CurrencySystemsTableReferences
                              ._catalogItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CurrencySystemsTableReferences(
                                db,
                                table,
                                p0,
                              ).catalogItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'currency_system_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CurrencySystemsTableProcessedTableManager =
    ProcessedTableManager<
      _$EuroCoinsDatabase,
      $CurrencySystemsTable,
      CurrencySystemRow,
      $$CurrencySystemsTableFilterComposer,
      $$CurrencySystemsTableOrderingComposer,
      $$CurrencySystemsTableAnnotationComposer,
      $$CurrencySystemsTableCreateCompanionBuilder,
      $$CurrencySystemsTableUpdateCompanionBuilder,
      (CurrencySystemRow, $$CurrencySystemsTableReferences),
      CurrencySystemRow,
      PrefetchHooks Function({bool issuersRefs, bool catalogItemsRefs})
    >;
typedef $$IssuersTableCreateCompanionBuilder = IssuersCompanion Function({
  required String id,
  Value<String?> isoCode,
  required String nameKey,
  required String currencySystemId,
  Value<String?> authorityKey,
  Value<int> rowid,
});
typedef $$IssuersTableUpdateCompanionBuilder = IssuersCompanion Function({
  Value<String> id,
  Value<String?> isoCode,
  Value<String> nameKey,
  Value<String> currencySystemId,
  Value<String?> authorityKey,
  Value<int> rowid,
});

final class $$IssuersTableReferences
    extends BaseReferences<_$EuroCoinsDatabase, $IssuersTable, IssuerRow> {
  $$IssuersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CurrencySystemsTable _currencySystemIdTable(_$EuroCoinsDatabase db) =>
      db.currencySystems.createAlias(
        'issuers__currency_system_id__currency_systems__id',
      );

  $$CurrencySystemsTableProcessedTableManager get currencySystemId {
    final $_column = $_itemColumn<String>('currency_system_id')!;

    final manager = $$CurrencySystemsTableTableManager(
      $_db,
      $_db.currencySystems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_currencySystemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CatalogItemsTable, List<CatalogItemRow>>
  _catalogItemsRefsTable(_$EuroCoinsDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.catalogItems,
        aliasName: 'issuers__id__catalog_items__issuer_id',
      );

  $$CatalogItemsTableProcessedTableManager get catalogItemsRefs {
    final manager = $$CatalogItemsTableTableManager(
      $_db,
      $_db.catalogItems,
    ).filter((f) => f.issuerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_catalogItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$IssuersTableFilterComposer
    extends Composer<_$EuroCoinsDatabase, $IssuersTable> {
  $$IssuersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get isoCode => $composableBuilder(
    column: $table.isoCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameKey => $composableBuilder(
    column: $table.nameKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorityKey => $composableBuilder(
    column: $table.authorityKey,
    builder: (column) => ColumnFilters(column),
  );

  $$CurrencySystemsTableFilterComposer get currencySystemId {
    final $$CurrencySystemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencySystemId,
      referencedTable: $db.currencySystems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CurrencySystemsTableFilterComposer(
            $db: $db,
            $table: $db.currencySystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> catalogItemsRefs(
    Expression<bool> Function($$CatalogItemsTableFilterComposer f) f,
  ) {
    final $$CatalogItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.catalogItems,
      getReferencedColumn: (t) => t.issuerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogItemsTableFilterComposer(
            $db: $db,
            $table: $db.catalogItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IssuersTableOrderingComposer
    extends Composer<_$EuroCoinsDatabase, $IssuersTable> {
  $$IssuersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get isoCode => $composableBuilder(
    column: $table.isoCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameKey => $composableBuilder(
    column: $table.nameKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorityKey => $composableBuilder(
    column: $table.authorityKey,
    builder: (column) => ColumnOrderings(column),
  );

  $$CurrencySystemsTableOrderingComposer get currencySystemId {
    final $$CurrencySystemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencySystemId,
      referencedTable: $db.currencySystems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CurrencySystemsTableOrderingComposer(
            $db: $db,
            $table: $db.currencySystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IssuersTableAnnotationComposer
    extends Composer<_$EuroCoinsDatabase, $IssuersTable> {
  $$IssuersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get isoCode =>
      $composableBuilder(column: $table.isoCode, builder: (column) => column);

  GeneratedColumn<String> get nameKey =>
      $composableBuilder(column: $table.nameKey, builder: (column) => column);

  GeneratedColumn<String> get authorityKey => $composableBuilder(
    column: $table.authorityKey,
    builder: (column) => column,
  );

  $$CurrencySystemsTableAnnotationComposer get currencySystemId {
    final $$CurrencySystemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencySystemId,
      referencedTable: $db.currencySystems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CurrencySystemsTableAnnotationComposer(
            $db: $db,
            $table: $db.currencySystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> catalogItemsRefs<T extends Object>(
    Expression<T> Function($$CatalogItemsTableAnnotationComposer a) f,
  ) {
    final $$CatalogItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.catalogItems,
      getReferencedColumn: (t) => t.issuerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.catalogItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IssuersTableTableManager
    extends
        RootTableManager<
          _$EuroCoinsDatabase,
          $IssuersTable,
          IssuerRow,
          $$IssuersTableFilterComposer,
          $$IssuersTableOrderingComposer,
          $$IssuersTableAnnotationComposer,
          $$IssuersTableCreateCompanionBuilder,
          $$IssuersTableUpdateCompanionBuilder,
          (IssuerRow, $$IssuersTableReferences),
          IssuerRow,
          PrefetchHooks Function({bool currencySystemId, bool catalogItemsRefs})
        > {
  $$IssuersTableTableManager(_$EuroCoinsDatabase db, $IssuersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IssuersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IssuersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IssuersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> isoCode = const Value.absent(),
                Value<String> nameKey = const Value.absent(),
                Value<String> currencySystemId = const Value.absent(),
                Value<String?> authorityKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IssuersCompanion(
                id: id,
                isoCode: isoCode,
                nameKey: nameKey,
                currencySystemId: currencySystemId,
                authorityKey: authorityKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> isoCode = const Value.absent(),
                required String nameKey,
                required String currencySystemId,
                Value<String?> authorityKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IssuersCompanion.insert(
                id: id,
                isoCode: isoCode,
                nameKey: nameKey,
                currencySystemId: currencySystemId,
                authorityKey: authorityKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IssuersTable, IssuerRow>(table),
                  $$IssuersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({currencySystemId = false, catalogItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (catalogItemsRefs) db.catalogItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (currencySystemId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.currencySystemId,
                            referencedTable: $$IssuersTableReferences
                                ._currencySystemIdTable(db),
                            referencedColumn: $$IssuersTableReferences
                                ._currencySystemIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (catalogItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          IssuerRow,
                          $IssuersTable,
                          CatalogItemRow,
                          $CatalogItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$IssuersTableReferences
                              ._catalogItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IssuersTableReferences(
                                db,
                                table,
                                p0,
                              ).catalogItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'issuer_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$IssuersTableProcessedTableManager =
    ProcessedTableManager<
      _$EuroCoinsDatabase,
      $IssuersTable,
      IssuerRow,
      $$IssuersTableFilterComposer,
      $$IssuersTableOrderingComposer,
      $$IssuersTableAnnotationComposer,
      $$IssuersTableCreateCompanionBuilder,
      $$IssuersTableUpdateCompanionBuilder,
      (IssuerRow, $$IssuersTableReferences),
      IssuerRow,
      PrefetchHooks Function({bool currencySystemId, bool catalogItemsRefs})
    >;
typedef $$CatalogItemsTableCreateCompanionBuilder =
    CatalogItemsCompanion Function({
      required String id,
      required String currencySystemId,
      required String issuerId,
      Value<String> itemKind,
      required int denominationMinor,
      required String denominationLabelKey,
      required int issueYear,
      Value<String?> mintmark,
      required String issueType,
      required String titleKey,
      Value<String?> descriptionKey,
      Value<String?> themeKey,
      Value<int?> mintage,
      Value<String> extraAttributesJson,
      Value<bool> isDeprecated,
      Value<String?> referenceImageObverseUrl,
      Value<String?> referenceImageReverseUrl,
      Value<String?> referenceImageObverseAsset,
      Value<String?> referenceImageReverseAsset,
      Value<String?> referenceImageAttribution,
      Value<int> rowid,
    });
typedef $$CatalogItemsTableUpdateCompanionBuilder =
    CatalogItemsCompanion Function({
      Value<String> id,
      Value<String> currencySystemId,
      Value<String> issuerId,
      Value<String> itemKind,
      Value<int> denominationMinor,
      Value<String> denominationLabelKey,
      Value<int> issueYear,
      Value<String?> mintmark,
      Value<String> issueType,
      Value<String> titleKey,
      Value<String?> descriptionKey,
      Value<String?> themeKey,
      Value<int?> mintage,
      Value<String> extraAttributesJson,
      Value<bool> isDeprecated,
      Value<String?> referenceImageObverseUrl,
      Value<String?> referenceImageReverseUrl,
      Value<String?> referenceImageObverseAsset,
      Value<String?> referenceImageReverseAsset,
      Value<String?> referenceImageAttribution,
      Value<int> rowid,
    });

final class $$CatalogItemsTableReferences
    extends
        BaseReferences<
          _$EuroCoinsDatabase,
          $CatalogItemsTable,
          CatalogItemRow
        > {
  $$CatalogItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CurrencySystemsTable _currencySystemIdTable(_$EuroCoinsDatabase db) =>
      db.currencySystems.createAlias(
        'catalog_items__currency_system_id__currency_systems__id',
      );

  $$CurrencySystemsTableProcessedTableManager get currencySystemId {
    final $_column = $_itemColumn<String>('currency_system_id')!;

    final manager = $$CurrencySystemsTableTableManager(
      $_db,
      $_db.currencySystems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_currencySystemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $IssuersTable _issuerIdTable(_$EuroCoinsDatabase db) =>
      db.issuers.createAlias('catalog_items__issuer_id__issuers__id');

  $$IssuersTableProcessedTableManager get issuerId {
    final $_column = $_itemColumn<String>('issuer_id')!;

    final manager = $$IssuersTableTableManager(
      $_db,
      $_db.issuers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_issuerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$UserOwnershipsTable, List<UserOwnershipRow>>
  _userOwnershipsRefsTable(_$EuroCoinsDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.userOwnerships,
        aliasName: 'catalog_items__id__user_ownerships__item_id',
      );

  $$UserOwnershipsTableProcessedTableManager get userOwnershipsRefs {
    final manager = $$UserOwnershipsTableTableManager(
      $_db,
      $_db.userOwnerships,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_userOwnershipsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CatalogItemsTableFilterComposer
    extends Composer<_$EuroCoinsDatabase, $CatalogItemsTable> {
  $$CatalogItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemKind => $composableBuilder(
    column: $table.itemKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get denominationMinor => $composableBuilder(
    column: $table.denominationMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get denominationLabelKey => $composableBuilder(
    column: $table.denominationLabelKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get issueYear => $composableBuilder(
    column: $table.issueYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mintmark => $composableBuilder(
    column: $table.mintmark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get issueType => $composableBuilder(
    column: $table.issueType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleKey => $composableBuilder(
    column: $table.titleKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descriptionKey => $composableBuilder(
    column: $table.descriptionKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeKey => $composableBuilder(
    column: $table.themeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mintage => $composableBuilder(
    column: $table.mintage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extraAttributesJson => $composableBuilder(
    column: $table.extraAttributesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeprecated => $composableBuilder(
    column: $table.isDeprecated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceImageObverseUrl => $composableBuilder(
    column: $table.referenceImageObverseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceImageReverseUrl => $composableBuilder(
    column: $table.referenceImageReverseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceImageObverseAsset => $composableBuilder(
    column: $table.referenceImageObverseAsset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceImageReverseAsset => $composableBuilder(
    column: $table.referenceImageReverseAsset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceImageAttribution => $composableBuilder(
    column: $table.referenceImageAttribution,
    builder: (column) => ColumnFilters(column),
  );

  $$CurrencySystemsTableFilterComposer get currencySystemId {
    final $$CurrencySystemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencySystemId,
      referencedTable: $db.currencySystems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CurrencySystemsTableFilterComposer(
            $db: $db,
            $table: $db.currencySystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IssuersTableFilterComposer get issuerId {
    final $$IssuersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.issuerId,
      referencedTable: $db.issuers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IssuersTableFilterComposer(
            $db: $db,
            $table: $db.issuers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> userOwnershipsRefs(
    Expression<bool> Function($$UserOwnershipsTableFilterComposer f) f,
  ) {
    final $$UserOwnershipsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userOwnerships,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserOwnershipsTableFilterComposer(
            $db: $db,
            $table: $db.userOwnerships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CatalogItemsTableOrderingComposer
    extends Composer<_$EuroCoinsDatabase, $CatalogItemsTable> {
  $$CatalogItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemKind => $composableBuilder(
    column: $table.itemKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get denominationMinor => $composableBuilder(
    column: $table.denominationMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get denominationLabelKey => $composableBuilder(
    column: $table.denominationLabelKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get issueYear => $composableBuilder(
    column: $table.issueYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mintmark => $composableBuilder(
    column: $table.mintmark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get issueType => $composableBuilder(
    column: $table.issueType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleKey => $composableBuilder(
    column: $table.titleKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descriptionKey => $composableBuilder(
    column: $table.descriptionKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeKey => $composableBuilder(
    column: $table.themeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mintage => $composableBuilder(
    column: $table.mintage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extraAttributesJson => $composableBuilder(
    column: $table.extraAttributesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeprecated => $composableBuilder(
    column: $table.isDeprecated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceImageObverseUrl => $composableBuilder(
    column: $table.referenceImageObverseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceImageReverseUrl => $composableBuilder(
    column: $table.referenceImageReverseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceImageObverseAsset => $composableBuilder(
    column: $table.referenceImageObverseAsset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceImageReverseAsset => $composableBuilder(
    column: $table.referenceImageReverseAsset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceImageAttribution => $composableBuilder(
    column: $table.referenceImageAttribution,
    builder: (column) => ColumnOrderings(column),
  );

  $$CurrencySystemsTableOrderingComposer get currencySystemId {
    final $$CurrencySystemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencySystemId,
      referencedTable: $db.currencySystems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CurrencySystemsTableOrderingComposer(
            $db: $db,
            $table: $db.currencySystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IssuersTableOrderingComposer get issuerId {
    final $$IssuersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.issuerId,
      referencedTable: $db.issuers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IssuersTableOrderingComposer(
            $db: $db,
            $table: $db.issuers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CatalogItemsTableAnnotationComposer
    extends Composer<_$EuroCoinsDatabase, $CatalogItemsTable> {
  $$CatalogItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemKind =>
      $composableBuilder(column: $table.itemKind, builder: (column) => column);

  GeneratedColumn<int> get denominationMinor => $composableBuilder(
    column: $table.denominationMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get denominationLabelKey => $composableBuilder(
    column: $table.denominationLabelKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get issueYear =>
      $composableBuilder(column: $table.issueYear, builder: (column) => column);

  GeneratedColumn<String> get mintmark =>
      $composableBuilder(column: $table.mintmark, builder: (column) => column);

  GeneratedColumn<String> get issueType =>
      $composableBuilder(column: $table.issueType, builder: (column) => column);

  GeneratedColumn<String> get titleKey =>
      $composableBuilder(column: $table.titleKey, builder: (column) => column);

  GeneratedColumn<String> get descriptionKey => $composableBuilder(
    column: $table.descriptionKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeKey =>
      $composableBuilder(column: $table.themeKey, builder: (column) => column);

  GeneratedColumn<int> get mintage =>
      $composableBuilder(column: $table.mintage, builder: (column) => column);

  GeneratedColumn<String> get extraAttributesJson => $composableBuilder(
    column: $table.extraAttributesJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDeprecated => $composableBuilder(
    column: $table.isDeprecated,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceImageObverseUrl => $composableBuilder(
    column: $table.referenceImageObverseUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceImageReverseUrl => $composableBuilder(
    column: $table.referenceImageReverseUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceImageObverseAsset => $composableBuilder(
    column: $table.referenceImageObverseAsset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceImageReverseAsset => $composableBuilder(
    column: $table.referenceImageReverseAsset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceImageAttribution => $composableBuilder(
    column: $table.referenceImageAttribution,
    builder: (column) => column,
  );

  $$CurrencySystemsTableAnnotationComposer get currencySystemId {
    final $$CurrencySystemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencySystemId,
      referencedTable: $db.currencySystems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CurrencySystemsTableAnnotationComposer(
            $db: $db,
            $table: $db.currencySystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IssuersTableAnnotationComposer get issuerId {
    final $$IssuersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.issuerId,
      referencedTable: $db.issuers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IssuersTableAnnotationComposer(
            $db: $db,
            $table: $db.issuers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> userOwnershipsRefs<T extends Object>(
    Expression<T> Function($$UserOwnershipsTableAnnotationComposer a) f,
  ) {
    final $$UserOwnershipsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userOwnerships,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserOwnershipsTableAnnotationComposer(
            $db: $db,
            $table: $db.userOwnerships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CatalogItemsTableTableManager
    extends
        RootTableManager<
          _$EuroCoinsDatabase,
          $CatalogItemsTable,
          CatalogItemRow,
          $$CatalogItemsTableFilterComposer,
          $$CatalogItemsTableOrderingComposer,
          $$CatalogItemsTableAnnotationComposer,
          $$CatalogItemsTableCreateCompanionBuilder,
          $$CatalogItemsTableUpdateCompanionBuilder,
          (CatalogItemRow, $$CatalogItemsTableReferences),
          CatalogItemRow,
          PrefetchHooks Function({
            bool currencySystemId,
            bool issuerId,
            bool userOwnershipsRefs,
          })
        > {
  $$CatalogItemsTableTableManager(
    _$EuroCoinsDatabase db,
    $CatalogItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatalogItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatalogItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatalogItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> currencySystemId = const Value.absent(),
                Value<String> issuerId = const Value.absent(),
                Value<String> itemKind = const Value.absent(),
                Value<int> denominationMinor = const Value.absent(),
                Value<String> denominationLabelKey = const Value.absent(),
                Value<int> issueYear = const Value.absent(),
                Value<String?> mintmark = const Value.absent(),
                Value<String> issueType = const Value.absent(),
                Value<String> titleKey = const Value.absent(),
                Value<String?> descriptionKey = const Value.absent(),
                Value<String?> themeKey = const Value.absent(),
                Value<int?> mintage = const Value.absent(),
                Value<String> extraAttributesJson = const Value.absent(),
                Value<bool> isDeprecated = const Value.absent(),
                Value<String?> referenceImageObverseUrl = const Value.absent(),
                Value<String?> referenceImageReverseUrl = const Value.absent(),
                Value<String?> referenceImageObverseAsset =
                    const Value.absent(),
                Value<String?> referenceImageReverseAsset =
                    const Value.absent(),
                Value<String?> referenceImageAttribution = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogItemsCompanion(
                id: id,
                currencySystemId: currencySystemId,
                issuerId: issuerId,
                itemKind: itemKind,
                denominationMinor: denominationMinor,
                denominationLabelKey: denominationLabelKey,
                issueYear: issueYear,
                mintmark: mintmark,
                issueType: issueType,
                titleKey: titleKey,
                descriptionKey: descriptionKey,
                themeKey: themeKey,
                mintage: mintage,
                extraAttributesJson: extraAttributesJson,
                isDeprecated: isDeprecated,
                referenceImageObverseUrl: referenceImageObverseUrl,
                referenceImageReverseUrl: referenceImageReverseUrl,
                referenceImageObverseAsset: referenceImageObverseAsset,
                referenceImageReverseAsset: referenceImageReverseAsset,
                referenceImageAttribution: referenceImageAttribution,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String currencySystemId,
                required String issuerId,
                Value<String> itemKind = const Value.absent(),
                required int denominationMinor,
                required String denominationLabelKey,
                required int issueYear,
                Value<String?> mintmark = const Value.absent(),
                required String issueType,
                required String titleKey,
                Value<String?> descriptionKey = const Value.absent(),
                Value<String?> themeKey = const Value.absent(),
                Value<int?> mintage = const Value.absent(),
                Value<String> extraAttributesJson = const Value.absent(),
                Value<bool> isDeprecated = const Value.absent(),
                Value<String?> referenceImageObverseUrl = const Value.absent(),
                Value<String?> referenceImageReverseUrl = const Value.absent(),
                Value<String?> referenceImageObverseAsset =
                    const Value.absent(),
                Value<String?> referenceImageReverseAsset =
                    const Value.absent(),
                Value<String?> referenceImageAttribution = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogItemsCompanion.insert(
                id: id,
                currencySystemId: currencySystemId,
                issuerId: issuerId,
                itemKind: itemKind,
                denominationMinor: denominationMinor,
                denominationLabelKey: denominationLabelKey,
                issueYear: issueYear,
                mintmark: mintmark,
                issueType: issueType,
                titleKey: titleKey,
                descriptionKey: descriptionKey,
                themeKey: themeKey,
                mintage: mintage,
                extraAttributesJson: extraAttributesJson,
                isDeprecated: isDeprecated,
                referenceImageObverseUrl: referenceImageObverseUrl,
                referenceImageReverseUrl: referenceImageReverseUrl,
                referenceImageObverseAsset: referenceImageObverseAsset,
                referenceImageReverseAsset: referenceImageReverseAsset,
                referenceImageAttribution: referenceImageAttribution,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CatalogItemsTable, CatalogItemRow>(table),
                  $$CatalogItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                currencySystemId = false,
                issuerId = false,
                userOwnershipsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (userOwnershipsRefs) db.userOwnerships,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (currencySystemId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.currencySystemId,
                            referencedTable: $$CatalogItemsTableReferences
                                ._currencySystemIdTable(db),
                            referencedColumn: $$CatalogItemsTableReferences
                                ._currencySystemIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (issuerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.issuerId,
                            referencedTable: $$CatalogItemsTableReferences
                                ._issuerIdTable(db),
                            referencedColumn: $$CatalogItemsTableReferences
                                ._issuerIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (userOwnershipsRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogItemRow,
                          $CatalogItemsTable,
                          UserOwnershipRow,
                          $UserOwnershipsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CatalogItemsTableReferences
                              ._userOwnershipsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CatalogItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).userOwnershipsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'item_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CatalogItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$EuroCoinsDatabase,
      $CatalogItemsTable,
      CatalogItemRow,
      $$CatalogItemsTableFilterComposer,
      $$CatalogItemsTableOrderingComposer,
      $$CatalogItemsTableAnnotationComposer,
      $$CatalogItemsTableCreateCompanionBuilder,
      $$CatalogItemsTableUpdateCompanionBuilder,
      (CatalogItemRow, $$CatalogItemsTableReferences),
      CatalogItemRow,
      PrefetchHooks Function({
        bool currencySystemId,
        bool issuerId,
        bool userOwnershipsRefs,
      })
    >;
typedef $$ItemTranslationsTableCreateCompanionBuilder =
    ItemTranslationsCompanion Function({
      required String entityKey,
      required String locale,
      required String translationText,
      Value<int> rowid,
    });
typedef $$ItemTranslationsTableUpdateCompanionBuilder =
    ItemTranslationsCompanion Function({
      Value<String> entityKey,
      Value<String> locale,
      Value<String> translationText,
      Value<int> rowid,
    });

class $$ItemTranslationsTableFilterComposer
    extends Composer<_$EuroCoinsDatabase, $ItemTranslationsTable> {
  $$ItemTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entityKey => $composableBuilder(
    column: $table.entityKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translationText => $composableBuilder(
    column: $table.translationText,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemTranslationsTableOrderingComposer
    extends Composer<_$EuroCoinsDatabase, $ItemTranslationsTable> {
  $$ItemTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entityKey => $composableBuilder(
    column: $table.entityKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translationText => $composableBuilder(
    column: $table.translationText,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemTranslationsTableAnnotationComposer
    extends Composer<_$EuroCoinsDatabase, $ItemTranslationsTable> {
  $$ItemTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entityKey =>
      $composableBuilder(column: $table.entityKey, builder: (column) => column);

  GeneratedColumn<String> get locale =>
      $composableBuilder(column: $table.locale, builder: (column) => column);

  GeneratedColumn<String> get translationText => $composableBuilder(
    column: $table.translationText,
    builder: (column) => column,
  );
}

class $$ItemTranslationsTableTableManager
    extends
        RootTableManager<
          _$EuroCoinsDatabase,
          $ItemTranslationsTable,
          ItemTranslationRow,
          $$ItemTranslationsTableFilterComposer,
          $$ItemTranslationsTableOrderingComposer,
          $$ItemTranslationsTableAnnotationComposer,
          $$ItemTranslationsTableCreateCompanionBuilder,
          $$ItemTranslationsTableUpdateCompanionBuilder,
          (
            ItemTranslationRow,
            BaseReferences<
              _$EuroCoinsDatabase,
              $ItemTranslationsTable,
              ItemTranslationRow
            >,
          ),
          ItemTranslationRow,
          PrefetchHooks Function()
        > {
  $$ItemTranslationsTableTableManager(
    _$EuroCoinsDatabase db,
    $ItemTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemTranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemTranslationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemTranslationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entityKey = const Value.absent(),
                Value<String> locale = const Value.absent(),
                Value<String> translationText = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemTranslationsCompanion(
                entityKey: entityKey,
                locale: locale,
                translationText: translationText,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entityKey,
                required String locale,
                required String translationText,
                Value<int> rowid = const Value.absent(),
              }) => ItemTranslationsCompanion.insert(
                entityKey: entityKey,
                locale: locale,
                translationText: translationText,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemTranslationsTable, ItemTranslationRow>(
                    table,
                  ),
                  BaseReferences<
                    _$EuroCoinsDatabase,
                    $ItemTranslationsTable,
                    ItemTranslationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItemTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$EuroCoinsDatabase,
      $ItemTranslationsTable,
      ItemTranslationRow,
      $$ItemTranslationsTableFilterComposer,
      $$ItemTranslationsTableOrderingComposer,
      $$ItemTranslationsTableAnnotationComposer,
      $$ItemTranslationsTableCreateCompanionBuilder,
      $$ItemTranslationsTableUpdateCompanionBuilder,
      (
        ItemTranslationRow,
        BaseReferences<
          _$EuroCoinsDatabase,
          $ItemTranslationsTable,
          ItemTranslationRow
        >,
      ),
      ItemTranslationRow,
      PrefetchHooks Function()
    >;
typedef $$UserOwnershipsTableCreateCompanionBuilder =
    UserOwnershipsCompanion Function({
      required String itemId,
      Value<String> status,
      Value<int> quantity,
      Value<String?> conditionGrade,
      Value<int?> purchasePriceMinor,
      Value<String?> purchaseCurrency,
      Value<int?> acquiredAt,
      Value<String?> notes,
      Value<String?> userPhotoObversePath,
      Value<String?> userPhotoReversePath,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$UserOwnershipsTableUpdateCompanionBuilder =
    UserOwnershipsCompanion Function({
      Value<String> itemId,
      Value<String> status,
      Value<int> quantity,
      Value<String?> conditionGrade,
      Value<int?> purchasePriceMinor,
      Value<String?> purchaseCurrency,
      Value<int?> acquiredAt,
      Value<String?> notes,
      Value<String?> userPhotoObversePath,
      Value<String?> userPhotoReversePath,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$UserOwnershipsTableReferences
    extends
        BaseReferences<
          _$EuroCoinsDatabase,
          $UserOwnershipsTable,
          UserOwnershipRow
        > {
  $$UserOwnershipsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CatalogItemsTable _itemIdTable(_$EuroCoinsDatabase db) => db
      .catalogItems
      .createAlias('user_ownerships__item_id__catalog_items__id');

  $$CatalogItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<String>('item_id')!;

    final manager = $$CatalogItemsTableTableManager(
      $_db,
      $_db.catalogItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserOwnershipsTableFilterComposer
    extends Composer<_$EuroCoinsDatabase, $UserOwnershipsTable> {
  $$UserOwnershipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conditionGrade => $composableBuilder(
    column: $table.conditionGrade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purchasePriceMinor => $composableBuilder(
    column: $table.purchasePriceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purchaseCurrency => $composableBuilder(
    column: $table.purchaseCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userPhotoObversePath => $composableBuilder(
    column: $table.userPhotoObversePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userPhotoReversePath => $composableBuilder(
    column: $table.userPhotoReversePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CatalogItemsTableFilterComposer get itemId {
    final $$CatalogItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.catalogItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogItemsTableFilterComposer(
            $db: $db,
            $table: $db.catalogItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserOwnershipsTableOrderingComposer
    extends Composer<_$EuroCoinsDatabase, $UserOwnershipsTable> {
  $$UserOwnershipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conditionGrade => $composableBuilder(
    column: $table.conditionGrade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchasePriceMinor => $composableBuilder(
    column: $table.purchasePriceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purchaseCurrency => $composableBuilder(
    column: $table.purchaseCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userPhotoObversePath => $composableBuilder(
    column: $table.userPhotoObversePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userPhotoReversePath => $composableBuilder(
    column: $table.userPhotoReversePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CatalogItemsTableOrderingComposer get itemId {
    final $$CatalogItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.catalogItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogItemsTableOrderingComposer(
            $db: $db,
            $table: $db.catalogItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserOwnershipsTableAnnotationComposer
    extends Composer<_$EuroCoinsDatabase, $UserOwnershipsTable> {
  $$UserOwnershipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get conditionGrade => $composableBuilder(
    column: $table.conditionGrade,
    builder: (column) => column,
  );

  GeneratedColumn<int> get purchasePriceMinor => $composableBuilder(
    column: $table.purchasePriceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get purchaseCurrency => $composableBuilder(
    column: $table.purchaseCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<int> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get userPhotoObversePath => $composableBuilder(
    column: $table.userPhotoObversePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userPhotoReversePath => $composableBuilder(
    column: $table.userPhotoReversePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CatalogItemsTableAnnotationComposer get itemId {
    final $$CatalogItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.catalogItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.catalogItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserOwnershipsTableTableManager
    extends
        RootTableManager<
          _$EuroCoinsDatabase,
          $UserOwnershipsTable,
          UserOwnershipRow,
          $$UserOwnershipsTableFilterComposer,
          $$UserOwnershipsTableOrderingComposer,
          $$UserOwnershipsTableAnnotationComposer,
          $$UserOwnershipsTableCreateCompanionBuilder,
          $$UserOwnershipsTableUpdateCompanionBuilder,
          (UserOwnershipRow, $$UserOwnershipsTableReferences),
          UserOwnershipRow,
          PrefetchHooks Function({bool itemId})
        > {
  $$UserOwnershipsTableTableManager(
    _$EuroCoinsDatabase db,
    $UserOwnershipsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserOwnershipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserOwnershipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserOwnershipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<String?> conditionGrade = const Value.absent(),
                Value<int?> purchasePriceMinor = const Value.absent(),
                Value<String?> purchaseCurrency = const Value.absent(),
                Value<int?> acquiredAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> userPhotoObversePath = const Value.absent(),
                Value<String?> userPhotoReversePath = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserOwnershipsCompanion(
                itemId: itemId,
                status: status,
                quantity: quantity,
                conditionGrade: conditionGrade,
                purchasePriceMinor: purchasePriceMinor,
                purchaseCurrency: purchaseCurrency,
                acquiredAt: acquiredAt,
                notes: notes,
                userPhotoObversePath: userPhotoObversePath,
                userPhotoReversePath: userPhotoReversePath,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                Value<String> status = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<String?> conditionGrade = const Value.absent(),
                Value<int?> purchasePriceMinor = const Value.absent(),
                Value<String?> purchaseCurrency = const Value.absent(),
                Value<int?> acquiredAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> userPhotoObversePath = const Value.absent(),
                Value<String?> userPhotoReversePath = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserOwnershipsCompanion.insert(
                itemId: itemId,
                status: status,
                quantity: quantity,
                conditionGrade: conditionGrade,
                purchasePriceMinor: purchasePriceMinor,
                purchaseCurrency: purchaseCurrency,
                acquiredAt: acquiredAt,
                notes: notes,
                userPhotoObversePath: userPhotoObversePath,
                userPhotoReversePath: userPhotoReversePath,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserOwnershipsTable, UserOwnershipRow>(table),
                  $$UserOwnershipsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (itemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.itemId,
                        referencedTable: $$UserOwnershipsTableReferences
                            ._itemIdTable(db),
                        referencedColumn: $$UserOwnershipsTableReferences
                            ._itemIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UserOwnershipsTableProcessedTableManager =
    ProcessedTableManager<
      _$EuroCoinsDatabase,
      $UserOwnershipsTable,
      UserOwnershipRow,
      $$UserOwnershipsTableFilterComposer,
      $$UserOwnershipsTableOrderingComposer,
      $$UserOwnershipsTableAnnotationComposer,
      $$UserOwnershipsTableCreateCompanionBuilder,
      $$UserOwnershipsTableUpdateCompanionBuilder,
      (UserOwnershipRow, $$UserOwnershipsTableReferences),
      UserOwnershipRow,
      PrefetchHooks Function({bool itemId})
    >;
typedef $$CatalogMetaTableCreateCompanionBuilder =
    CatalogMetaCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$CatalogMetaTableUpdateCompanionBuilder =
    CatalogMetaCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$CatalogMetaTableFilterComposer
    extends Composer<_$EuroCoinsDatabase, $CatalogMetaTable> {
  $$CatalogMetaTableFilterComposer({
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

class $$CatalogMetaTableOrderingComposer
    extends Composer<_$EuroCoinsDatabase, $CatalogMetaTable> {
  $$CatalogMetaTableOrderingComposer({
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

class $$CatalogMetaTableAnnotationComposer
    extends Composer<_$EuroCoinsDatabase, $CatalogMetaTable> {
  $$CatalogMetaTableAnnotationComposer({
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

class $$CatalogMetaTableTableManager
    extends
        RootTableManager<
          _$EuroCoinsDatabase,
          $CatalogMetaTable,
          CatalogMetaRow,
          $$CatalogMetaTableFilterComposer,
          $$CatalogMetaTableOrderingComposer,
          $$CatalogMetaTableAnnotationComposer,
          $$CatalogMetaTableCreateCompanionBuilder,
          $$CatalogMetaTableUpdateCompanionBuilder,
          (
            CatalogMetaRow,
            BaseReferences<
              _$EuroCoinsDatabase,
              $CatalogMetaTable,
              CatalogMetaRow
            >,
          ),
          CatalogMetaRow,
          PrefetchHooks Function()
        > {
  $$CatalogMetaTableTableManager(
    _$EuroCoinsDatabase db,
    $CatalogMetaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatalogMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatalogMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatalogMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CatalogMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => CatalogMetaCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CatalogMetaTable, CatalogMetaRow>(table),
                  BaseReferences<
                    _$EuroCoinsDatabase,
                    $CatalogMetaTable,
                    CatalogMetaRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CatalogMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$EuroCoinsDatabase,
      $CatalogMetaTable,
      CatalogMetaRow,
      $$CatalogMetaTableFilterComposer,
      $$CatalogMetaTableOrderingComposer,
      $$CatalogMetaTableAnnotationComposer,
      $$CatalogMetaTableCreateCompanionBuilder,
      $$CatalogMetaTableUpdateCompanionBuilder,
      (
        CatalogMetaRow,
        BaseReferences<_$EuroCoinsDatabase, $CatalogMetaTable, CatalogMetaRow>,
      ),
      CatalogMetaRow,
      PrefetchHooks Function()
    >;

class $EuroCoinsDatabaseManager {
  final _$EuroCoinsDatabase _db;
  $EuroCoinsDatabaseManager(this._db);
  $$CurrencySystemsTableTableManager get currencySystems =>
      $$CurrencySystemsTableTableManager(_db, _db.currencySystems);
  $$IssuersTableTableManager get issuers =>
      $$IssuersTableTableManager(_db, _db.issuers);
  $$CatalogItemsTableTableManager get catalogItems =>
      $$CatalogItemsTableTableManager(_db, _db.catalogItems);
  $$ItemTranslationsTableTableManager get itemTranslations =>
      $$ItemTranslationsTableTableManager(_db, _db.itemTranslations);
  $$UserOwnershipsTableTableManager get userOwnerships =>
      $$UserOwnershipsTableTableManager(_db, _db.userOwnerships);
  $$CatalogMetaTableTableManager get catalogMeta =>
      $$CatalogMetaTableTableManager(_db, _db.catalogMeta);
}
