import 'dart:io';

import 'package:digital_archive/core/domain/filter_spec.dart';
import 'package:digital_archive/core/domain/ownership_state.dart';
import 'package:digital_archive/modules/euro_coins/data/euro_coins_catalog_loader.dart';
import 'package:digital_archive/modules/euro_coins/data/euro_coins_repository.dart';
import 'package:digital_archive/modules/euro_coins/euro_coins_module.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('euro_coins_mig_test_');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('upgrades raw v1 SQLite schema to v2 preserving user ownership', () async {
    final dbPath = p.join(tempDir.path, 'legacy_v1.sqlite');
    final raw = sqlite.sqlite3.open(dbPath);
    raw.execute('''
CREATE TABLE currency_systems (
  id TEXT NOT NULL PRIMARY KEY,
  code TEXT NOT NULL,
  name_key TEXT NOT NULL,
  symbol TEXT NOT NULL,
  minor_unit_factor INTEGER NOT NULL,
  era TEXT NOT NULL DEFAULT 'modern'
);
CREATE TABLE issuers (
  id TEXT NOT NULL PRIMARY KEY,
  iso_code TEXT,
  name_key TEXT NOT NULL,
  currency_system_id TEXT NOT NULL REFERENCES currency_systems(id),
  authority_key TEXT
);
CREATE TABLE catalog_items (
  id TEXT NOT NULL PRIMARY KEY,
  currency_system_id TEXT NOT NULL REFERENCES currency_systems(id),
  issuer_id TEXT NOT NULL REFERENCES issuers(id),
  item_kind TEXT NOT NULL DEFAULT 'coin',
  denomination_minor INTEGER NOT NULL,
  denomination_label_key TEXT NOT NULL,
  issue_year INTEGER NOT NULL,
  mintmark TEXT,
  issue_type TEXT NOT NULL,
  title_key TEXT NOT NULL,
  description_key TEXT,
  theme_key TEXT,
  mintage INTEGER,
  extra_attributes_json TEXT NOT NULL DEFAULT '{}'
);
CREATE TABLE item_translations (
  entity_key TEXT NOT NULL,
  locale TEXT NOT NULL,
  text TEXT NOT NULL,
  PRIMARY KEY (entity_key, locale)
);
CREATE TABLE user_ownerships (
  item_id TEXT NOT NULL PRIMARY KEY REFERENCES catalog_items(id) ON DELETE CASCADE,
  status TEXT NOT NULL DEFAULT 'missing',
  quantity INTEGER NOT NULL DEFAULT 0,
  condition_grade TEXT,
  purchase_price_minor INTEGER,
  purchase_currency TEXT,
  acquired_at INTEGER,
  notes TEXT,
  updated_at INTEGER NOT NULL
);
CREATE VIRTUAL TABLE catalog_search_fts USING fts5(
  item_id UNINDEXED,
  locale UNINDEXED,
  search_text,
  tokenize='unicode61 remove_diacritics 2'
);
''');

    final updatedAtMillis = DateTime.utc(2025, 11, 2, 14).millisecondsSinceEpoch;
    raw.execute(
      "INSERT INTO currency_systems (id, code, name_key, symbol, minor_unit_factor, era) "
      "VALUES ('eur', 'EUR', 'euro.currency.eur', '€', 100, 'modern')",
    );
    raw.execute(
      "INSERT INTO issuers (id, iso_code, name_key, currency_system_id) "
      "VALUES ('it', 'IT', 'euro.issuer.it', 'eur')",
    );
    raw.execute(
      "INSERT INTO catalog_items ("
      "  id, currency_system_id, issuer_id, item_kind, denomination_minor, "
      "  denomination_label_key, issue_year, mintmark, issue_type, title_key, "
      "  description_key, mintage"
      ") VALUES ("
      "  'circ_it_200', 'eur', 'it', 'coin', 200, "
      "  'euro.denom.200', 2002, 'R', 'circulation', "
      "  'euro.coin.circ_it_200.title', 'euro.coin.circ_it_200.desc', 25000000"
      ")",
    );
    raw.execute(
      "INSERT INTO user_ownerships ("
      "  item_id, status, quantity, condition_grade, purchase_price_minor, "
      "  purchase_currency, notes, updated_at"
      ") VALUES ("
      "  'circ_it_200', 'owned', 2, 'unc', 400, 'EUR', "
      "  'Survived v1 to v2 migration', $updatedAtMillis"
      ")",
    );
    raw.execute('PRAGMA user_version = 1');
    raw.close();

    final repository = EuroCoinsRepository();
    final module = EuroCoinsModule(repository: repository);
    await module.initialize(executor: NativeDatabase(File(dbPath)));

    try {
      final db = repository.database;
      final versionRow = await db.customSelect('PRAGMA user_version').getSingle();
      expect(versionRow.read<int>('user_version'), 2);

      // Verify migrated ownership row survived intact before catalog sync.
      final migratedItem = await module.getItemById('circ_it_200');
      expect(migratedItem, isNotNull);
      expect(migratedItem!.isDeprecated, isFalse);
      expect(migratedItem.ownership.status, OwnershipStatus.owned);
      expect(migratedItem.ownership.quantity, 2);
      expect(migratedItem.ownership.conditionGrade, ConditionGrade.unc);
      expect(migratedItem.ownership.purchasePriceMinor, 400);
      expect(migratedItem.ownership.purchaseCurrency, 'EUR');
      expect(migratedItem.ownership.notes, 'Survived v1 to v2 migration');
      expect(migratedItem.ownership.userPhotoObversePath, isNull);
      expect(migratedItem.ownership.userPhotoReversePath, isNull);

      // Sync v2.0.0 catalog over upgraded DB and ensure ownership still survives.
      await module.seedIfEmpty();
      expect(await repository.getStoredCatalogVersion(), '2.0.0');

      final afterSync = await module.getItemById('circ_it_200');
      expect(afterSync!.ownership.status, OwnershipStatus.owned);
      expect(afterSync.ownership.quantity, 2);
      expect(afterSync.ownership.notes, 'Survived v1 to v2 migration');

      // New v2 user photo columns accept writes cleanly.
      await module.upsertOwnership(
        'circ_it_200',
        afterSync.ownership.copyWith(
          userPhotoObversePath: '/photos/v2_obv.jpg',
          userPhotoReversePath: '/photos/v2_rev.jpg',
          updatedAt: DateTime.utc(2026, 12, 25),
        ),
      );
      final withPhotos = await module.getItemById('circ_it_200');
      expect(withPhotos!.ownership.userPhotoObversePath, '/photos/v2_obv.jpg');
      expect(withPhotos.ownership.userPhotoReversePath, '/photos/v2_rev.jpg');

      final stats = await module.getStats();
      expect(stats.totalItems, 220);
      expect(stats.ownedItems, 1);
    } finally {
      await module.dispose();
    }
  });

  test('syncing v2.1.0 soft-deprecates dropped items without losing user data',
      () async {
    final repository = EuroCoinsRepository();
    final module = EuroCoinsModule(repository: repository);
    await module.initialize(executor: NativeDatabase.memory());

    try {
      await module.seedIfEmpty();
      expect(await repository.getStoredCatalogVersion(), '2.0.0');

      const ownedRetiredId = 'comm_mc_2007_grace_kelly';
      const unownedRetiredId = 'circ_ad_1';

      await module.upsertOwnership(
        ownedRetiredId,
        ItemOwnership(
          status: OwnershipStatus.owned,
          quantity: 1,
          conditionGrade: ConditionGrade.proof,
          purchasePriceMinor: 310000,
          purchaseCurrency: 'EUR',
          notes: 'Keep forever after retirement',
          userPhotoObversePath: '/photos/gk_obv.jpg',
          userPhotoReversePath: '/photos/gk_rev.jpg',
          updatedAt: DateTime.utc(2026, 6, 1),
        ),
      );

      final v20 = await EuroCoinsCatalogLoader.loadFromAsset();
      final v21 = EuroCoinsCatalogData(
        catalogVersion: '2.1.0',
        moduleId: v20.moduleId,
        updatedAt: '2027-01-15T00:00:00Z',
        currencySystems: v20.currencySystems,
        issuers: v20.issuers,
        items: v20.items
            .where((item) => item.id != ownedRetiredId && item.id != unownedRetiredId)
            .toList(growable: false),
        translations: v20.translations,
      );

      await module.syncCatalogData(v21);

      expect(await repository.getStoredCatalogVersion(), '2.1.0');
      expect(module.metadata.catalogVersion, '2.1.0');

      // Raw DB rows must never be deleted (no ON DELETE CASCADE).
      final retiredRows = await repository.database
          .customSelect(
            'SELECT id, is_deprecated FROM catalog_items '
            'WHERE id IN (?, ?) ORDER BY id ASC',
            variables: [
              Variable.withString(unownedRetiredId),
              Variable.withString(ownedRetiredId),
            ],
          )
          .get();
      expect(retiredRows, hasLength(2));
      expect(retiredRows[0].read<String>('id'), unownedRetiredId);
      expect(retiredRows[0].read<int>('is_deprecated'), 1);
      expect(retiredRows[1].read<String>('id'), ownedRetiredId);
      expect(retiredRows[1].read<int>('is_deprecated'), 1);

      // Owned retired item keeps 100% of ownership, notes, and photo paths.
      final retained = await module.getItemById(ownedRetiredId);
      expect(retained, isNotNull);
      expect(retained!.isDeprecated, isTrue);
      expect(retained.ownership.status, OwnershipStatus.owned);
      expect(retained.ownership.quantity, 1);
      expect(retained.ownership.conditionGrade, ConditionGrade.proof);
      expect(retained.ownership.purchasePriceMinor, 310000);
      expect(retained.ownership.purchaseCurrency, 'EUR');
      expect(retained.ownership.notes, 'Keep forever after retirement');
      expect(retained.ownership.userPhotoObversePath, '/photos/gk_obv.jpg');
      expect(retained.ownership.userPhotoReversePath, '/photos/gk_rev.jpg');

      // Default query hides deprecated items without user data, keeps owned ones.
      final defaultItems = await module.queryItems(const FilterQuery());
      expect(defaultItems, hasLength(219));
      final defaultIds = defaultItems.map((e) => e.id).toSet();
      expect(defaultIds, contains(ownedRetiredId));
      expect(defaultIds, isNot(contains(unownedRetiredId)));

      final defaultStats = await module.getStats();
      expect(defaultStats.totalItems, 219);
      expect(defaultStats.ownedItems, 1);

      // Retired item's personal note remains searchable via FTS5.
      final noteMatches = await module.queryItems(
        const FilterQuery(searchText: 'Keep forever'),
      );
      expect(noteMatches.map((e) => e.id).toList(), [ownedRetiredId]);

      // Enabling show_deprecated_items reveals unowned retired items too.
      await module.applySetting('show_deprecated_items', true);
      final allItems = await module.queryItems(const FilterQuery());
      expect(allItems, hasLength(220));
      expect(allItems.map((e) => e.id), contains(unownedRetiredId));
      expect((await module.getStats()).totalItems, 220);
    } finally {
      await module.dispose();
    }
  });
}
