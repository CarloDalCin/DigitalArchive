import 'dart:convert';

import 'package:drift/drift.dart';

part 'euro_coins_database.g.dart';

@DataClassName('CatalogMetaRow')
class CatalogMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('CurrencySystemRow')
class CurrencySystems extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();
  TextColumn get nameKey => text()();
  TextColumn get symbol => text()();
  IntColumn get minorUnitFactor => integer()();
  TextColumn get era => text().withDefault(const Constant('modern'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('IssuerRow')
class Issuers extends Table {
  TextColumn get id => text()();
  TextColumn get isoCode => text().nullable()();
  TextColumn get nameKey => text()();
  TextColumn get currencySystemId => text().references(CurrencySystems, #id)();
  TextColumn get authorityKey => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CatalogItemRow')
class CatalogItems extends Table {
  TextColumn get id => text()();
  TextColumn get currencySystemId => text().references(CurrencySystems, #id)();
  TextColumn get issuerId => text().references(Issuers, #id)();
  TextColumn get itemKind => text().withDefault(const Constant('coin'))();
  IntColumn get denominationMinor => integer()();
  TextColumn get denominationLabelKey => text()();
  IntColumn get issueYear => integer()();
  TextColumn get mintmark => text().nullable()();
  TextColumn get issueType => text()();
  TextColumn get titleKey => text()();
  TextColumn get descriptionKey => text().nullable()();
  TextColumn get themeKey => text().nullable()();
  IntColumn get mintage => integer().nullable()();
  TextColumn get extraAttributesJson =>
      text().withDefault(const Constant('{}'))();
  BoolColumn get isDeprecated =>
      boolean().withDefault(const Constant(false))();
  TextColumn get referenceImageObverseUrl => text().nullable()();
  TextColumn get referenceImageReverseUrl => text().nullable()();
  TextColumn get referenceImageObverseAsset => text().nullable()();
  TextColumn get referenceImageReverseAsset => text().nullable()();
  TextColumn get referenceImageAttribution => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ItemTranslationRow')
class ItemTranslations extends Table {
  TextColumn get entityKey => text()();
  TextColumn get locale => text()();

  // Named `translationText` in Dart to avoid shadowing `Table.text()`.
  TextColumn get translationText => text().named('text')();

  @override
  Set<Column> get primaryKey => {entityKey, locale};
}

@DataClassName('UserOwnershipRow')
class UserOwnerships extends Table {
  TextColumn get itemId =>
      text().references(CatalogItems, #id, onDelete: KeyAction.cascade)();
  TextColumn get status => text().withDefault(const Constant('missing'))();
  IntColumn get quantity => integer().withDefault(const Constant(0))();
  TextColumn get conditionGrade => text().nullable()();
  IntColumn get purchasePriceMinor => integer().nullable()();
  TextColumn get purchaseCurrency => text().nullable()();
  IntColumn get acquiredAt => integer().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get userPhotoObversePath => text().nullable()();
  TextColumn get userPhotoReversePath => text().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {itemId};
}

@DriftDatabase(
  tables: [
    CurrencySystems,
    Issuers,
    CatalogItems,
    ItemTranslations,
    UserOwnerships,
    CatalogMeta,
  ],
)
class EuroCoinsDatabase extends _$EuroCoinsDatabase {
  EuroCoinsDatabase(super.e);

  EuroCoinsDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement('PRAGMA foreign_keys = ON');
      await _createFtsTable();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(catalogMeta);
        await m.addColumn(catalogItems, catalogItems.isDeprecated);
        await m.addColumn(
          catalogItems,
          catalogItems.referenceImageObverseUrl,
        );
        await m.addColumn(
          catalogItems,
          catalogItems.referenceImageReverseUrl,
        );
        await m.addColumn(
          catalogItems,
          catalogItems.referenceImageObverseAsset,
        );
        await m.addColumn(
          catalogItems,
          catalogItems.referenceImageReverseAsset,
        );
        await m.addColumn(
          catalogItems,
          catalogItems.referenceImageAttribution,
        );
        await m.addColumn(
          userOwnerships,
          userOwnerships.userPhotoObversePath,
        );
        await m.addColumn(
          userOwnerships,
          userOwnerships.userPhotoReversePath,
        );
      }
    },
    beforeOpen: (details) async {
      // SQLite resets foreign_keys per connection, so enable it on every open.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _createFtsTable() async {
    await customStatement('''
CREATE VIRTUAL TABLE catalog_search_fts USING fts5(
  item_id UNINDEXED,
  locale UNINDEXED,
  search_text,
  tokenize='unicode61 remove_diacritics 2'
)
''');
  }

  /// Replaces FTS5 entries for a single [itemId] with [searchTextsByLocale].
  Future<void> reindexItemFts(
    String itemId,
    Map<String, String> searchTextsByLocale,
  ) async {
    await transaction(() async {
      await customStatement(
        'DELETE FROM catalog_search_fts WHERE item_id = ?',
        [itemId],
      );
      for (final entry in searchTextsByLocale.entries) {
        await customStatement(
          'INSERT INTO catalog_search_fts (item_id, locale, search_text) VALUES (?, ?, ?)',
          [itemId, entry.key, entry.value],
        );
      }
    });
  }

  /// Recomputes and writes FTS5 rows for a single [itemId] from current DB state.
  Future<void> reindexItemFromDb(String itemId) async {
    final item = await (select(
      catalogItems,
    )..where((t) => t.id.equals(itemId))).getSingleOrNull();
    if (item == null) {
      await customStatement(
        'DELETE FROM catalog_search_fts WHERE item_id = ?',
        [itemId],
      );
      return;
    }

    final issuer = await (select(
      issuers,
    )..where((t) => t.id.equals(item.issuerId))).getSingleOrNull();
    final currency = await (select(
      currencySystems,
    )..where((t) => t.id.equals(item.currencySystemId))).getSingleOrNull();
    final ownership = await (select(
      userOwnerships,
    )..where((t) => t.itemId.equals(itemId))).getSingleOrNull();
    final allTranslations = await select(itemTranslations).get();

    final translationsByLocale = _groupTranslationsByLocale(allTranslations);
    final textsByLocale = <String, String>{};
    for (final entry in translationsByLocale.entries) {
      textsByLocale[entry.key] = _buildSearchText(
        item: item,
        issuer: issuer,
        currency: currency,
        ownership: ownership,
        localeTranslations: entry.value,
        fallbackTranslations: translationsByLocale['en'] ?? const {},
      );
    }

    await reindexItemFts(itemId, textsByLocale);
  }

  /// Rebuilds the entire `catalog_search_fts` index from current DB tables.
  Future<void> rebuildAllFts() async {
    final allItems = await select(catalogItems).get();
    final allIssuers = {
      for (final row in await select(issuers).get()) row.id: row,
    };
    final allCurrencies = {
      for (final row in await select(currencySystems).get()) row.id: row,
    };
    final allOwnerships = {
      for (final row in await select(userOwnerships).get()) row.itemId: row,
    };
    final translationsByLocale = _groupTranslationsByLocale(
      await select(itemTranslations).get(),
    );
    final fallbackTranslations = translationsByLocale['en'] ?? const {};

    await transaction(() async {
      await customStatement('DELETE FROM catalog_search_fts');
      for (final item in allItems) {
        final issuer = allIssuers[item.issuerId];
        final currency = allCurrencies[item.currencySystemId];
        final ownership = allOwnerships[item.id];
        for (final entry in translationsByLocale.entries) {
          final searchText = _buildSearchText(
            item: item,
            issuer: issuer,
            currency: currency,
            ownership: ownership,
            localeTranslations: entry.value,
            fallbackTranslations: fallbackTranslations,
          );
          await customStatement(
            'INSERT INTO catalog_search_fts (item_id, locale, search_text) VALUES (?, ?, ?)',
            [item.id, entry.key, searchText],
          );
        }
      }
    });
  }

  Map<String, Map<String, String>> _groupTranslationsByLocale(
    List<ItemTranslationRow> rows,
  ) {
    final grouped = <String, Map<String, String>>{};
    for (final row in rows) {
      grouped.putIfAbsent(row.locale, () => <String, String>{})[row.entityKey] =
          row.translationText;
    }
    return grouped;
  }

  String _lookup(
    String? key,
    Map<String, String> localeTranslations,
    Map<String, String> fallbackTranslations,
  ) {
    if (key == null || key.isEmpty) return '';
    return localeTranslations[key] ?? fallbackTranslations[key] ?? '';
  }

  String _buildSearchText({
    required CatalogItemRow item,
    required IssuerRow? issuer,
    required CurrencySystemRow? currency,
    required UserOwnershipRow? ownership,
    required Map<String, String> localeTranslations,
    required Map<String, String> fallbackTranslations,
  }) {
    final buffer = StringBuffer();

    void add(String? value) {
      if (value == null) return;
      final trimmed = value.trim();
      if (trimmed.isEmpty) return;
      buffer
        ..write(trimmed)
        ..write(' ');
    }

    add(item.id);
    add(item.issuerId);
    add(issuer?.isoCode);
    add(_lookup(issuer?.nameKey, localeTranslations, fallbackTranslations));
    add(_lookup(issuer?.authorityKey, localeTranslations, fallbackTranslations));
    add(currency?.code);
    add(currency?.symbol);
    add(_lookup(currency?.nameKey, localeTranslations, fallbackTranslations));
    add(item.itemKind);
    add(item.denominationMinor.toString());
    add(
      _lookup(
        item.denominationLabelKey,
        localeTranslations,
        fallbackTranslations,
      ),
    );
    add(item.issueYear.toString());
    add(item.mintmark);
    if (item.mintmark != null && item.mintmark!.isNotEmpty) {
      add(
        _lookup(
          'euro.mintmark.${item.mintmark}',
          localeTranslations,
          fallbackTranslations,
        ),
      );
    }
    add(item.issueType);
    add(
      _lookup(
        'euro.issue_type.${item.issueType}',
        localeTranslations,
        fallbackTranslations,
      ),
    );
    add(_lookup(item.titleKey, localeTranslations, fallbackTranslations));
    add(_lookup(item.themeKey, localeTranslations, fallbackTranslations));
    add(_lookup(item.descriptionKey, localeTranslations, fallbackTranslations));

    final extraRaw = item.extraAttributesJson.trim();
    if (extraRaw.isNotEmpty && extraRaw != '{}') {
      try {
        final decoded = jsonDecode(extraRaw);
        _appendJsonValues(decoded, add);
      } catch (_) {
        // Ignore malformed extension payloads during indexing.
      }
    }

    add(ownership?.notes);

    return buffer.toString().trim();
  }

  void _appendJsonValues(Object? value, void Function(String?) add) {
    if (value is String) {
      add(value);
    } else if (value is num || value is bool) {
      add(value.toString());
    } else if (value is Map) {
      for (final entry in value.entries) {
        if (entry.key == 'extensionType') continue;
        _appendJsonValues(entry.value, add);
      }
    } else if (value is Iterable) {
      for (final element in value) {
        _appendJsonValues(element, add);
      }
    }
  }
}
