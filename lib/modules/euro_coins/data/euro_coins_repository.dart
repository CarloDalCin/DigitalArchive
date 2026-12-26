import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../../core/domain/collection_item.dart';
import '../../../core/domain/collection_module.dart';
import '../../../core/domain/filter_spec.dart';
import '../../../core/domain/module_stats.dart';
import '../../../core/domain/ownership_state.dart';
import '../domain/numismatic_models.dart';
import '../l10n/euro_coins_l10n.dart';
import 'euro_coins_catalog_loader.dart';
import 'euro_coins_database.dart';
import 'euro_coins_seed.dart';

/// Persistence, FTS5 search, filtering, stats, catalog sync, backup restore,
/// and reactive stream layer for the Euro Coins collection module.
class EuroCoinsRepository {
  EuroCoinsRepository({
    this.moduleId = 'euro_coins',
    this._catalogOverride,
    this._catalogJsonOverride,
    this._catalogAssetPath = EuroCoinsCatalogLoader.defaultAssetPath,
    this._localization,
    this._includeDeprecated = false,
    this._collectionMode = EuroCollectionMode.byTypeCountry,
  });

  final String moduleId;
  final EuroCoinsCatalogData? _catalogOverride;
  final String? _catalogJsonOverride;
  final String _catalogAssetPath;
  final EuroCoinsLocalizationProvider? _localization;

  EuroCoinsDatabase? _db;
  String? _activeCatalogVersion;
  bool _includeDeprecated;
  EuroCollectionMode _collectionMode;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  static final RegExp _nonWordPattern = RegExp(
    r'[^\p{L}\p{N}]+',
    unicode: true,
  );

  /// Whether deprecated catalog entries without user data appear in queries/stats.
  bool get includeDeprecated => _includeDeprecated;

  /// Active collection mode controlling variant visibility in queries/stats.
  EuroCollectionMode get collectionMode => _collectionMode;

  /// Version of the most recently synced or stored catalog, if initialized.
  String? get activeCatalogVersion => _activeCatalogVersion;

  /// Updates whether deprecated items without user data are shown, notifying
  /// active streams immediately when the value changes.
  void setIncludeDeprecated(bool value) {
    if (_includeDeprecated == value) return;
    _includeDeprecated = value;
    _notifyChanged();
  }

  /// Updates the active [EuroCollectionMode] and notifies reactive streams.
  void setCollectionMode(EuroCollectionMode value) {
    if (_collectionMode == value) return;
    _collectionMode = value;
    _notifyChanged();
  }

  /// Initializes the repository with an isolated Drift [QueryExecutor].
  Future<void> initialize({required QueryExecutor executor}) async {
    if (_db != null) {
      await _db!.close();
    }
    _db = EuroCoinsDatabase(executor);
    // Ensure schema creation/migration and PRAGMA foreign_keys = ON run promptly.
    await _db!.customSelect('SELECT 1').get();
    _activeCatalogVersion = await getStoredCatalogVersion();
  }

  /// Exposed for diagnostics/tests needing direct Drift table access.
  EuroCoinsDatabase get database => _requireDb();

  EuroCoinsDatabase _requireDb() {
    final db = _db;
    if (db == null) {
      throw StateError('EuroCoinsRepository has not been initialized.');
    }
    return db;
  }

  /// Reads `catalog_meta['catalog_version']` if present.
  Future<String?> getStoredCatalogVersion() async {
    final db = _requireDb();
    final row = await (db.select(db.catalogMeta)
          ..where(
            (t) => t.key.equals(EuroCoinsCatalogLoader.metaCatalogVersionKey),
          ))
        .getSingleOrNull();
    return row?.value;
  }

  /// Idempotently loads and syncs the versioned JSON catalog into SQLite.
  Future<void> seedIfEmpty({
    EuroCoinsLocalizationProvider? localization,
    EuroCoinsCatalogData? catalogOverride,
    String? catalogJsonOverride,
    String? catalogAssetPath,
  }) async {
    final db = _requireDb();
    final catalog = await EuroCoinsSeed.seedIfEmpty(
      db,
      localization: localization ?? _localization,
      catalogOverride: catalogOverride ?? _catalogOverride,
      catalogJsonOverride: catalogJsonOverride ?? _catalogJsonOverride,
      assetPath: catalogAssetPath ?? _catalogAssetPath,
    );
    _activeCatalogVersion = catalog.catalogVersion;
    _notifyChanged();
  }

  /// Synchronizes an already parsed [EuroCoinsCatalogData] bundle into SQLite
  /// and registers its translations into [localization].
  Future<void> syncCatalogData(
    EuroCoinsCatalogData catalog,
    EuroCoinsLocalizationProvider localization,
  ) async {
    final db = _requireDb();
    await EuroCoinsCatalogLoader.syncCatalog(
      db: db,
      catalog: catalog,
      localization: localization,
    );
    _activeCatalogVersion = catalog.catalogVersion;
    _notifyChanged();
  }

  /// Closes the underlying SQLite database and change broadcast stream.
  Future<void> dispose() async {
    final db = _db;
    _db = null;
    if (db != null) {
      await db.close();
    }
    if (!_changes.isClosed) {
      await _changes.close();
    }
  }

  /// Converts arbitrary user search text into a safe SQLite FTS5 prefix query.
  ///
  /// Strips FTS syntax characters (`"`, `-`, `*`, `(`, `)`, etc.) and formats
  /// every alphanumeric Unicode token as `"token"*` joined by spaces.
  @visibleForTesting
  static String sanitizeFtsQuery(String raw) {
    final cleaned = raw.replaceAll(_nonWordPattern, ' ').trim();
    if (cleaned.isEmpty) return '';
    final tokens = cleaned
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .map((token) => '"${token.replaceAll('"', '""')}"*')
        .toList(growable: false);
    return tokens.join(' ');
  }

  static String? _normalizeLocale(String? rawLocale) {
    if (rawLocale == null) return null;
    final trimmed = rawLocale.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.split(RegExp(r'[-_]')).first.toLowerCase();
  }

  /// Executes FTS5 search, combined AND/OR filtering, sorting, and pagination.
  ///
  /// When [includeAllVariants] is `true` (used by assisted coin scanning),
  /// mintmark and secondary series variants are searchable regardless of the
  /// active [collectionMode].
  Future<List<CollectionItem>> queryItems(
    FilterQuery query, {
    bool includeAllVariants = false,
  }) async {
    final db = _requireDb();
    final variables = <Variable<Object>>[];
    final locale = _normalizeLocale(query.locale);

    final joins = StringBuffer(
      'INNER JOIN issuers i ON i.id = ci.issuer_id '
      'LEFT JOIN user_ownerships uo ON uo.item_id = ci.id ',
    );

    final sortKey = query.sortBy;
    final sortLocale = locale ?? 'en';
    if (sortKey == 'issuer') {
      joins.write(
        'LEFT JOIN item_translations it_loc '
        'ON it_loc.entity_key = i.name_key AND it_loc.locale = ? '
        'LEFT JOIN item_translations it_en '
        "ON it_en.entity_key = i.name_key AND it_en.locale = 'en' ",
      );
      variables.add(Variable.withString(sortLocale));
    } else if (sortKey == 'title') {
      joins.write(
        'LEFT JOIN item_translations it_loc '
        'ON it_loc.entity_key = ci.title_key AND it_loc.locale = ? '
        'LEFT JOIN item_translations it_en '
        "ON it_en.entity_key = ci.title_key AND it_en.locale = 'en' ",
      );
      variables.add(Variable.withString(sortLocale));
    }

    final whereParts = <String>[];

    if (!_includeDeprecated) {
      whereParts.add(_visibleItemClause);
    }

    if (!includeAllVariants) {
      final modeClause = _collectionModeClause();
      if (modeClause != null) {
        whereParts.add(modeClause);
      }
    }

    final ftsQuery = sanitizeFtsQuery(query.searchText);
    if (ftsQuery.isNotEmpty) {
      if (locale != null) {
        whereParts.add(
          'ci.id IN ('
          'SELECT item_id FROM catalog_search_fts '
          'WHERE locale = ? AND catalog_search_fts MATCH ?'
          ')',
        );
        variables.add(Variable.withString(locale));
        variables.add(Variable.withString(ftsQuery));
      } else {
        whereParts.add(
          'ci.id IN ('
          'SELECT DISTINCT item_id FROM catalog_search_fts '
          'WHERE catalog_search_fts MATCH ?'
          ')',
        );
        variables.add(Variable.withString(ftsQuery));
      }
    }

    if (query.ownershipStatuses.isNotEmpty) {
      final placeholders = List.filled(
        query.ownershipStatuses.length,
        '?',
      ).join(', ');
      whereParts.add("COALESCE(uo.status, 'missing') IN ($placeholders)");
      for (final status in query.ownershipStatuses) {
        variables.add(Variable.withString(status.storageKey));
      }
    }

    final combinedClauses = <String>[];
    for (final criterion in query.criteria) {
      final clause = _buildCriterionClause(criterion, variables);
      if (clause != null) combinedClauses.add(clause);
    }
    for (final group in query.groups) {
      final groupParts = <String>[];
      for (final criterion in group.criteria) {
        final clause = _buildCriterionClause(criterion, variables);
        if (clause != null) groupParts.add(clause);
      }
      if (groupParts.isNotEmpty) {
        final joined = groupParts.join(' ${group.combinator.sqlKeyword} ');
        combinedClauses.add('($joined)');
      }
    }
    if (combinedClauses.isNotEmpty) {
      final joined = combinedClauses.join(' ${query.combinator.sqlKeyword} ');
      whereParts.add('($joined)');
    }

    final sql = StringBuffer()
      ..write(_baseSelectColumns)
      ..write(' FROM catalog_items ci ')
      ..write(joins);

    if (whereParts.isNotEmpty) {
      sql
        ..write(' WHERE ')
        ..write(whereParts.join(' AND '));
    }

    sql
      ..write(' ORDER BY ')
      ..write(_buildOrderBy(sortKey, query.ascending));

    if (query.limit != null) {
      sql.write(' LIMIT ? OFFSET ?');
      variables.add(Variable.withInt(query.limit!.clamp(0, 1 << 30)));
      variables.add(Variable.withInt(query.offset < 0 ? 0 : query.offset));
    } else if (query.offset > 0) {
      sql.write(' LIMIT -1 OFFSET ?');
      variables.add(Variable.withInt(query.offset));
    }

    final rows = await db
        .customSelect(sql.toString(), variables: variables)
        .get();
    return rows.map(_rowToCollectionItem).toList(growable: false);
  }

  /// Reactive stream emitting the current query results immediately and after
  /// every write (`seedIfEmpty`, `syncCatalogData`, `upsertOwnership`,
  /// `importData`, `resetUserData`, `setIncludeDeprecated`).
  Stream<List<CollectionItem>> watchItems(FilterQuery query) {
    return _watchQuery(() => queryItems(query));
  }

  /// Fetches a single catalog item and its current ownership metadata,
  /// including deprecated entries so detail screens and migrations can inspect them.
  Future<CollectionItem?> getItemById(String itemId) async {
    final db = _requireDb();
    final rows = await db
        .customSelect(
          '$_baseSelectColumns '
          'FROM catalog_items ci '
          'INNER JOIN issuers i ON i.id = ci.issuer_id '
          'LEFT JOIN user_ownerships uo ON uo.item_id = ci.id '
          'WHERE ci.id = ? '
          'LIMIT 1',
          variables: [Variable.withString(itemId)],
        )
        .get();
    if (rows.isEmpty) return null;
    return _rowToCollectionItem(rows.first);
  }

  /// Inserts or updates ownership metadata (including local user photo paths)
  /// and refreshes FTS5 so personal notes become immediately searchable.
  Future<void> upsertOwnership(String itemId, ItemOwnership ownership) async {
    final db = _requireDb();
    await db
        .into(db.userOwnerships)
        .insertOnConflictUpdate(
          UserOwnershipsCompanion.insert(
            itemId: itemId,
            status: Value(ownership.status.storageKey),
            quantity: Value(ownership.quantity),
            conditionGrade: Value(ownership.conditionGrade?.storageKey),
            purchasePriceMinor: Value(ownership.purchasePriceMinor),
            purchaseCurrency: Value(ownership.purchaseCurrency),
            acquiredAt: Value(
              ownership.acquiredAt?.toUtc().millisecondsSinceEpoch,
            ),
            notes: Value(ownership.notes),
            userPhotoObversePath: Value(ownership.userPhotoObversePath),
            userPhotoReversePath: Value(ownership.userPhotoReversePath),
            updatedAt: ownership.updatedAt.toUtc().millisecondsSinceEpoch,
          ),
        );
    await db.reindexItemFromDb(itemId);
    _notifyChanged();
  }

  /// Computes total and per-issuer completion statistics from SQLite.
  Future<ModuleStats> getStats() async {
    final db = _requireDb();
    final statWhereParts = <String>[
      if (!_includeDeprecated) _visibleItemClause,
      ?_collectionModeClause(),
    ];
    final whereClause = statWhereParts.isEmpty
        ? ''
        : 'WHERE ${statWhereParts.join(' AND ')} ';
    final rows = await db
        .customSelect(
          'SELECT '
          '  ci.issuer_id AS issuer_id, '
          '  i.name_key AS name_key, '
          '  COUNT(*) AS total_count, '
          "  SUM(CASE WHEN COALESCE(uo.status, 'missing') = 'owned' THEN 1 ELSE 0 END) AS owned_count, "
          "  SUM(CASE WHEN COALESCE(uo.status, 'missing') = 'duplicate' THEN 1 ELSE 0 END) AS duplicate_count, "
          "  SUM(CASE WHEN COALESCE(uo.status, 'missing') = 'missing' THEN 1 ELSE 0 END) AS missing_count, "
          '  SUM(COALESCE(uo.quantity, 0)) AS total_quantity '
          'FROM catalog_items ci '
          'INNER JOIN issuers i ON i.id = ci.issuer_id '
          'LEFT JOIN user_ownerships uo ON uo.item_id = ci.id '
          '$whereClause'
          'GROUP BY ci.issuer_id, i.name_key '
          'ORDER BY ci.issuer_id ASC',
        )
        .get();

    var totalItems = 0;
    var ownedItems = 0;
    var duplicateItems = 0;
    var missingItems = 0;
    var totalQuantity = 0;
    final byCategory = <CategoryStat>[];

    for (final row in rows) {
      final total = row.read<int>('total_count');
      final owned = row.read<int>('owned_count');
      final duplicate = row.read<int>('duplicate_count');
      final missing = row.read<int>('missing_count');
      final quantity = row.read<int>('total_quantity');

      totalItems += total;
      ownedItems += owned;
      duplicateItems += duplicate;
      missingItems += missing;
      totalQuantity += quantity;

      byCategory.add(
        CategoryStat(
          categoryValue: row.read<String>('issuer_id'),
          categoryLabelKey: row.read<String>('name_key'),
          totalCount: total,
          ownedCount: owned,
          duplicateCount: duplicate,
          missingCount: missing,
        ),
      );
    }

    return ModuleStats(
      moduleId: moduleId,
      totalItems: totalItems,
      ownedItems: ownedItems,
      duplicateItems: duplicateItems,
      missingItems: missingItems,
      totalQuantity: totalQuantity,
      byCategory: List.unmodifiable(byCategory),
    );
  }

  /// Reactive stream emitting updated [ModuleStats] immediately and on writes.
  Stream<ModuleStats> watchStats() {
    return _watchQuery(getStats);
  }

  /// Exports user ownership data (including photo paths) and summary stats as
  /// a portable JSON map compatible with both v1 and v2 backup readers.
  Future<Map<String, dynamic>> exportData() async {
    final db = _requireDb();
    final rows = await (db.select(
      db.userOwnerships,
    )..orderBy([(t) => OrderingTerm.asc(t.itemId)])).get();
    final stats = await getStats();
    final catalogVersion = _activeCatalogVersion ?? await getStoredCatalogVersion();

    return {
      'module': moduleId,
      'moduleId': moduleId,
      'schemaVersion': db.schemaVersion,
      'catalogVersion': catalogVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'ownerships': [
        for (final row in rows)
          {
            'itemId': row.itemId,
            ..._ownershipRowToDomain(row).toJson(),
          },
      ],
      'stats': {
        'totalItems': stats.totalItems,
        'ownedItems': stats.ownedItems,
        'duplicateItems': stats.duplicateItems,
        'missingItems': stats.missingItems,
        'totalQuantity': stats.totalQuantity,
        'completionRatio': stats.completionRatio,
      },
    };
  }

  /// Restores user ownership metadata from a JSON backup payload without
  /// failing on unknown item IDs.
  Future<ImportResult> importData(
    Map<String, dynamic> payload, {
    bool merge = true,
  }) async {
    final db = _requireDb();
    final payloadModule =
        (payload['module'] as String?) ?? (payload['moduleId'] as String?);
    if (payloadModule != null && payloadModule != moduleId) {
      return ImportResult(
        importedCount: 0,
        updatedCount: 0,
        skippedCount: 0,
        warnings: [
          'Payload belongs to module "$payloadModule", expected "$moduleId".',
        ],
      );
    }

    final rawList = payload['ownerships'] ?? payload['items'];
    if (rawList is! List) {
      return const ImportResult(
        importedCount: 0,
        updatedCount: 0,
        skippedCount: 0,
        warnings: ['Backup payload does not contain an ownerships/items list.'],
      );
    }

    final catalogRows = await db.customSelect('SELECT id FROM catalog_items').get();
    final knownItemIds = catalogRows.map((r) => r.read<String>('id')).toSet();

    final existingRows = await db.select(db.userOwnerships).get();
    final existingOwnershipIds = existingRows.map((r) => r.itemId).toSet();
    final previouslyNotedIds = existingRows
        .where((r) => r.notes != null && r.notes!.trim().isNotEmpty)
        .map((r) => r.itemId)
        .toSet();

    var importedCount = 0;
    var updatedCount = 0;
    var skippedCount = 0;
    final warnings = <String>[];
    final idsToReindex = <String>{};

    await db.transaction(() async {
      final activeIds = merge ? Set<String>.from(existingOwnershipIds) : <String>{};
      if (!merge) {
        await db.delete(db.userOwnerships).go();
        idsToReindex.addAll(previouslyNotedIds);
      }

      for (var i = 0; i < rawList.length; i++) {
        final rawEntry = rawList[i];
        if (rawEntry is! Map) {
          skippedCount++;
          warnings.add('Entry #$i skipped: expected a JSON object.');
          continue;
        }
        final entry = rawEntry.map((k, v) => MapEntry(k.toString(), v));
        final itemId =
            (entry['itemId'] as String?) ?? (entry['id'] as String?);
        if (itemId == null || itemId.trim().isEmpty) {
          skippedCount++;
          warnings.add('Entry #$i skipped: missing itemId.');
          continue;
        }
        if (!knownItemIds.contains(itemId)) {
          skippedCount++;
          warnings.add('Skipped unknown item ID "$itemId".');
          continue;
        }

        final rawOwnership = entry['ownership'];
        final ownershipMap = rawOwnership is Map
            ? rawOwnership.map((k, v) => MapEntry(k.toString(), v))
            : entry;
        final ownership = ItemOwnership.fromJson(ownershipMap);

        await db
            .into(db.userOwnerships)
            .insertOnConflictUpdate(
              UserOwnershipsCompanion.insert(
                itemId: itemId,
                status: Value(ownership.status.storageKey),
                quantity: Value(ownership.quantity),
                conditionGrade: Value(ownership.conditionGrade?.storageKey),
                purchasePriceMinor: Value(ownership.purchasePriceMinor),
                purchaseCurrency: Value(ownership.purchaseCurrency),
                acquiredAt: Value(
                  ownership.acquiredAt?.toUtc().millisecondsSinceEpoch,
                ),
                notes: Value(ownership.notes),
                userPhotoObversePath: Value(ownership.userPhotoObversePath),
                userPhotoReversePath: Value(ownership.userPhotoReversePath),
                updatedAt: ownership.updatedAt.toUtc().millisecondsSinceEpoch,
              ),
            );

        if (activeIds.contains(itemId)) {
          updatedCount++;
        } else {
          importedCount++;
          activeIds.add(itemId);
        }
        idsToReindex.add(itemId);
      }
    });

    for (final itemId in idsToReindex) {
      await db.reindexItemFromDb(itemId);
    }
    _notifyChanged();

    return ImportResult(
      importedCount: importedCount,
      updatedCount: updatedCount,
      skippedCount: skippedCount,
      warnings: List.unmodifiable(warnings),
    );
  }

  /// Clears all user ownership records, removes indexed personal notes from FTS5,
  /// and notifies reactive listeners while preserving the seeded catalog.
  Future<void> resetUserData() async {
    final db = _requireDb();
    final itemsWithNotes = await db
        .customSelect(
          'SELECT item_id FROM user_ownerships '
          "WHERE notes IS NOT NULL AND TRIM(notes) != ''",
        )
        .get();
    final idsToReindex = itemsWithNotes
        .map((row) => row.read<String>('item_id'))
        .toList(growable: false);

    await db.delete(db.userOwnerships).go();
    for (final itemId in idsToReindex) {
      await db.reindexItemFromDb(itemId);
    }
    _notifyChanged();
  }

  Stream<T> _watchQuery<T>(Future<T> Function() loader) {
    return Stream.multi((controller) {
      var cancelled = false;
      var chain = Future<void>.value();
      StreamSubscription<void>? subscription;

      void scheduleEmit() {
        chain = chain.then((_) async {
          if (cancelled || controller.isClosed) return;
          try {
            final snapshot = await loader();
            if (!cancelled && !controller.isClosed) {
              controller.add(snapshot);
            }
          } catch (error, stackTrace) {
            if (!cancelled && !controller.isClosed) {
              controller.addError(error, stackTrace);
            }
          }
        });
      }

      // Subscribe before the initial emission so concurrent writes are never lost.
      subscription = _changes.stream.listen((_) => scheduleEmit());
      scheduleEmit();

      controller.onCancel = () async {
        cancelled = true;
        await subscription?.cancel();
      };
    });
  }

  void _notifyChanged() {
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }

  String? _buildCriterionClause(
    FilterCriterion criterion,
    List<Variable<Object>> variables,
  ) {
    if (criterion.isEmpty) return null;
    final parts = <String>[];

    switch (criterion.fieldId) {
      case 'ownership':
        if (criterion.values.isNotEmpty) {
          final placeholders = _placeholders(criterion.values.length);
          parts.add("COALESCE(uo.status, 'missing') IN ($placeholders)");
          for (final value in criterion.values) {
            variables.add(Variable.withString(value));
          }
        }
      case 'issuer':
        if (criterion.values.isNotEmpty) {
          final values = criterion.values
              .map((v) => _stripPrefix(v, 'euro.issuer.'))
              .toList(growable: false);
          parts.add('ci.issuer_id IN (${_placeholders(values.length)})');
          for (final value in values) {
            variables.add(Variable.withString(value));
          }
        }
      case 'denomination':
        if (criterion.values.isNotEmpty) {
          final intValues = <int>[];
          for (final raw in criterion.values) {
            final stripped = _stripPrefix(raw, 'euro.denom.');
            final parsed = int.tryParse(stripped);
            if (parsed != null) intValues.add(parsed);
          }
          if (intValues.isEmpty) {
            parts.add('1 = 0');
          } else {
            parts.add(
              'ci.denomination_minor IN (${_placeholders(intValues.length)})',
            );
            for (final value in intValues) {
              variables.add(Variable.withInt(value));
            }
          }
        }
      case 'issueType':
        if (criterion.values.isNotEmpty) {
          final values = criterion.values
              .map((v) => _stripPrefix(v, 'euro.issue_type.'))
              .toList(growable: false);
          parts.add('ci.issue_type IN (${_placeholders(values.length)})');
          for (final value in values) {
            variables.add(Variable.withString(value));
          }
        }
      case 'currency':
        if (criterion.values.isNotEmpty) {
          final values = criterion.values
              .map((v) => _stripPrefix(v, 'euro.currency.'))
              .toList(growable: false);
          parts.add(
            'ci.currency_system_id IN (${_placeholders(values.length)})',
          );
          for (final value in values) {
            variables.add(Variable.withString(value));
          }
        }
      case 'itemKind':
        if (criterion.values.isNotEmpty) {
          parts.add(
            'ci.item_kind IN (${_placeholders(criterion.values.length)})',
          );
          for (final value in criterion.values) {
            variables.add(Variable.withString(value));
          }
        }
      case 'mintmark':
        if (criterion.values.isNotEmpty) {
          parts.add(
            'ci.mintmark IN (${_placeholders(criterion.values.length)})',
          );
          for (final value in criterion.values) {
            variables.add(Variable.withString(value));
          }
        }
      case 'year':
        _appendIntRangeAndValues(
          column: 'ci.issue_year',
          criterion: criterion,
          parts: parts,
          variables: variables,
        );
      case 'mintage':
        _appendIntRangeAndValues(
          column: 'ci.mintage',
          criterion: criterion,
          parts: parts,
          variables: variables,
        );
      default:
        // Unknown filter fields fail closed instead of interpolating SQL.
        parts.add('1 = 0');
    }

    if (parts.isEmpty) return null;
    if (parts.length == 1) return parts.first;
    return '(${parts.join(' AND ')})';
  }

  void _appendIntRangeAndValues({
    required String column,
    required FilterCriterion criterion,
    required List<String> parts,
    required List<Variable<Object>> variables,
  }) {
    if (criterion.minInt != null) {
      parts.add('$column >= ?');
      variables.add(Variable.withInt(criterion.minInt!));
    }
    if (criterion.maxInt != null) {
      parts.add('$column <= ?');
      variables.add(Variable.withInt(criterion.maxInt!));
    }
    if (criterion.values.isNotEmpty) {
      final parsed = criterion.values
          .map(int.tryParse)
          .whereType<int>()
          .toList(growable: false);
      if (parsed.isEmpty) {
        parts.add('1 = 0');
      } else {
        parts.add('$column IN (${_placeholders(parsed.length)})');
        for (final value in parsed) {
          variables.add(Variable.withInt(value));
        }
      }
    }
  }

  String _buildOrderBy(String? sortBy, bool ascending) {
    final dir = ascending ? 'ASC' : 'DESC';
    return switch (sortBy) {
      'issuer' =>
        'LOWER(COALESCE(it_loc."text", it_en."text", i.name_key)) $dir, '
            'ci.denomination_minor ASC, ci.issue_year ASC, ci.id ASC',
      'denomination' =>
        'ci.denomination_minor $dir, ci.issuer_id ASC, '
            'ci.issue_year ASC, ci.id ASC',
      'year' =>
        'ci.issue_year $dir, ci.issuer_id ASC, '
            'ci.denomination_minor ASC, ci.id ASC',
      'title' =>
        'LOWER(COALESCE(it_loc."text", it_en."text", ci.title_key)) $dir, '
            'ci.id ASC',
      'ownership' =>
        "CASE COALESCE(uo.status, 'missing') "
            "WHEN 'missing' THEN 0 "
            "WHEN 'owned' THEN 1 "
            "WHEN 'duplicate' THEN 2 "
            'ELSE 0 END $dir, '
            'ci.issuer_id ASC, ci.denomination_minor ASC, '
            'ci.issue_year ASC, ci.id ASC',
      _ =>
        'ci.issuer_id ASC, ci.issue_type ASC, ci.denomination_minor ASC, '
            'ci.issue_year ASC, ci.id ASC',
    };
  }

  CollectionItem _rowToCollectionItem(QueryRow row) {
    final id = row.read<String>('id');
    final currencySystemId = row.read<String>('currency_system_id');
    final issuerId = row.read<String>('issuer_id');
    final issuerNameKey = row.read<String>('issuer_name_key');
    final denominationLabelKey = row.read<String>('denomination_label_key');
    final issueYear = row.read<int>('issue_year');
    final mintmark = row.readNullable<String>('mintmark');
    final issueType = row.read<String>('issue_type');
    final titleKey = row.read<String>('title_key');
    final descriptionKey = row.readNullable<String>('description_key');
    final themeKey = row.readNullable<String>('theme_key');
    final mintage = row.readNullable<int>('mintage');
    final extraRaw = row.read<String>('extra_attributes_json');
    final rawDeprecated = row.data['is_deprecated'];
    final isDeprecated = rawDeprecated == true || rawDeprecated == 1;

    final referenceMedia = ItemReferenceMedia(
      obverseUrl: row.readNullable<String>('ref_obverse_url'),
      reverseUrl: row.readNullable<String>('ref_reverse_url'),
      obverseAsset: row.readNullable<String>('ref_obverse_asset'),
      reverseAsset: row.readNullable<String>('ref_reverse_asset'),
      attribution: row.readNullable<String>('ref_attribution'),
    );

    final ownershipItemId = row.readNullable<String>('uo_item_id');
    final ownership = ownershipItemId == null
        ? ItemOwnership.empty()
        : ItemOwnership(
            status: OwnershipStatus.fromStorageKey(
              row.readNullable<String>('uo_status'),
            ),
            quantity: row.readNullable<int>('uo_quantity') ?? 0,
            conditionGrade: ConditionGrade.fromStorageKey(
              row.readNullable<String>('uo_condition_grade'),
            ),
            purchasePriceMinor: row.readNullable<int>('uo_purchase_price_minor'),
            purchaseCurrency: row.readNullable<String>('uo_purchase_currency'),
            acquiredAt: switch (row.readNullable<int>('uo_acquired_at')) {
              final millis? => DateTime.fromMillisecondsSinceEpoch(
                millis,
                isUtc: true,
              ),
              null => null,
            },
            notes: row.readNullable<String>('uo_notes'),
            userPhotoObversePath: row.readNullable<String>(
              'uo_photo_obverse_path',
            ),
            userPhotoReversePath: row.readNullable<String>(
              'uo_photo_reverse_path',
            ),
            updatedAt: DateTime.fromMillisecondsSinceEpoch(
              row.readNullable<int>('uo_updated_at') ?? 0,
              isUtc: true,
            ),
          );

    final extraAttributes = _decodeExtraAttributes(extraRaw);

    return CollectionItem(
      id: id,
      moduleId: moduleId,
      titleKey: titleKey,
      subtitleKey: themeKey ?? issuerNameKey,
      descriptionKey: descriptionKey,
      categoryKey: issuerNameKey,
      categoryValue: issuerId,
      fields: {
        'issuer': issuerNameKey,
        'denomination': denominationLabelKey,
        'year': issueYear,
        'issueType': 'euro.issue_type.$issueType',
        'mintmark': mintmark,
        'theme': themeKey,
        'mintage': mintage,
        'description': descriptionKey,
        'currency': 'euro.currency.$currencySystemId',
      },
      localizableFieldKeys: const {
        'issuer',
        'denomination',
        'issueType',
        'theme',
        'description',
        'currency',
      },
      ownership: ownership,
      referenceMedia: referenceMedia,
      isDeprecated: isDeprecated,
      extraAttributes: extraAttributes,
    );
  }

  ItemOwnership _ownershipRowToDomain(UserOwnershipRow row) {
    return ItemOwnership(
      status: OwnershipStatus.fromStorageKey(row.status),
      quantity: row.quantity,
      conditionGrade: ConditionGrade.fromStorageKey(row.conditionGrade),
      purchasePriceMinor: row.purchasePriceMinor,
      purchaseCurrency: row.purchaseCurrency,
      acquiredAt: row.acquiredAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.acquiredAt!, isUtc: true),
      notes: row.notes,
      userPhotoObversePath: row.userPhotoObversePath,
      userPhotoReversePath: row.userPhotoReversePath,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ),
    );
  }

  Map<String, Object?> _decodeExtraAttributes(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == '{}') {
      return const {};
    }
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map) {
        return decoded.map((key, value) => MapEntry(key.toString(), value));
      }
    } catch (_) {
      // Return empty map if stored JSON is malformed.
    }
    return const {};
  }

  static String _placeholders(int count) => List.filled(count, '?').join(', ');

  static String _stripPrefix(String value, String prefix) {
    return value.startsWith(prefix) ? value.substring(prefix.length) : value;
  }

  String? _collectionModeClause() {
    return switch (_collectionMode) {
      EuroCollectionMode.byTypeCountry =>
        '('
            "(COALESCE(json_extract(ci.extra_attributes_json, '\$.isMintVariant'), 0) = 0 "
            "AND COALESCE(json_extract(ci.extra_attributes_json, '\$.isSecondarySeries'), 0) = 0) "
            'OR $_hasUserDataClause'
            ')',
      EuroCollectionMode.byYearSeries =>
        '('
            "COALESCE(json_extract(ci.extra_attributes_json, '\$.isMintVariant'), 0) = 0 "
            'OR $_hasUserDataClause'
            ')',
      EuroCollectionMode.withGermanMints => null,
    };
  }

  static const String _hasUserDataClause =
      '('
      "  COALESCE(uo.status, 'missing') != 'missing' "
      '  OR COALESCE(uo.quantity, 0) > 0 '
      '  OR uo.condition_grade IS NOT NULL '
      '  OR uo.purchase_price_minor IS NOT NULL '
      '  OR uo.acquired_at IS NOT NULL '
      "  OR (uo.notes IS NOT NULL AND TRIM(uo.notes) != '') "
      "  OR (uo.user_photo_obverse_path IS NOT NULL AND uo.user_photo_obverse_path != '') "
      "  OR (uo.user_photo_reverse_path IS NOT NULL AND uo.user_photo_reverse_path != '')"
      ')';

  static const String _visibleItemClause =
      '(ci.is_deprecated = 0 OR $_hasUserDataClause)';

  static const String _baseSelectColumns =
      'SELECT '
      '  ci.id AS id, '
      '  ci.currency_system_id AS currency_system_id, '
      '  ci.issuer_id AS issuer_id, '
      '  i.name_key AS issuer_name_key, '
      '  ci.denomination_label_key AS denomination_label_key, '
      '  ci.issue_year AS issue_year, '
      '  ci.mintmark AS mintmark, '
      '  ci.issue_type AS issue_type, '
      '  ci.title_key AS title_key, '
      '  ci.description_key AS description_key, '
      '  ci.theme_key AS theme_key, '
      '  ci.mintage AS mintage, '
      '  ci.extra_attributes_json AS extra_attributes_json, '
      '  ci.is_deprecated AS is_deprecated, '
      '  ci.reference_image_obverse_url AS ref_obverse_url, '
      '  ci.reference_image_reverse_url AS ref_reverse_url, '
      '  ci.reference_image_obverse_asset AS ref_obverse_asset, '
      '  ci.reference_image_reverse_asset AS ref_reverse_asset, '
      '  ci.reference_image_attribution AS ref_attribution, '
      '  uo.item_id AS uo_item_id, '
      '  uo.status AS uo_status, '
      '  uo.quantity AS uo_quantity, '
      '  uo.condition_grade AS uo_condition_grade, '
      '  uo.purchase_price_minor AS uo_purchase_price_minor, '
      '  uo.purchase_currency AS uo_purchase_currency, '
      '  uo.acquired_at AS uo_acquired_at, '
      '  uo.notes AS uo_notes, '
      '  uo.user_photo_obverse_path AS uo_photo_obverse_path, '
      '  uo.user_photo_reverse_path AS uo_photo_reverse_path, '
      '  uo.updated_at AS uo_updated_at';
}
