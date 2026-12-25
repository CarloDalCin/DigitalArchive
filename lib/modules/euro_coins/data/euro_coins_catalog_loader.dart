import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../core/domain/collection_item.dart';
import '../domain/numismatic_models.dart';
import '../l10n/euro_coins_l10n.dart';
import 'euro_coins_database.dart';

/// Parsed catalog item entry loaded from a versioned Euro coins JSON catalog.
@immutable
class EuroCoinsCatalogItem {
  const EuroCoinsCatalogItem({
    required this.id,
    required this.currencySystemId,
    required this.issuerId,
    this.itemKind = 'coin',
    required this.denominationMinor,
    required this.denominationLabelKey,
    required this.issueYear,
    this.mintmark,
    required this.issueType,
    required this.titleKey,
    this.descriptionKey,
    this.themeKey,
    this.mintage,
    this.extraAttributes = const {},
    this.referenceImage = const ItemReferenceMedia(),
  });

  factory EuroCoinsCatalogItem.fromJson(Map<String, dynamic> json) {
    final rawExtra = json['extraAttributes'];
    final extraAttributes = rawExtra is Map
        ? rawExtra.map((k, v) => MapEntry(k.toString(), v))
        : const <String, Object?>{};

    final rawRef = json['referenceImage'];
    final referenceImage = rawRef is Map<String, dynamic>
        ? ItemReferenceMedia.fromJson(rawRef)
        : (rawRef is Map
              ? ItemReferenceMedia.fromJson(
                  rawRef.map((k, v) => MapEntry(k.toString(), v)),
                )
              : const ItemReferenceMedia());

    return EuroCoinsCatalogItem(
      id: json['id'] as String,
      currencySystemId: json['currencySystemId'] as String,
      issuerId: json['issuerId'] as String,
      itemKind: (json['itemKind'] as String?) ?? CoinItemKind.coin.storageKey,
      denominationMinor: (json['denominationMinor'] as num).toInt(),
      denominationLabelKey: json['denominationLabelKey'] as String,
      issueYear: (json['issueYear'] as num).toInt(),
      mintmark: json['mintmark'] as String?,
      issueType: json['issueType'] as String,
      titleKey: json['titleKey'] as String,
      descriptionKey: json['descriptionKey'] as String?,
      themeKey: json['themeKey'] as String?,
      mintage: (json['mintage'] as num?)?.toInt(),
      extraAttributes: extraAttributes,
      referenceImage: referenceImage,
    );
  }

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
  final Map<String, Object?> extraAttributes;
  final ItemReferenceMedia referenceImage;

  Map<String, dynamic> toJson() => {
    'id': id,
    'currencySystemId': currencySystemId,
    'issuerId': issuerId,
    'itemKind': itemKind,
    'denominationMinor': denominationMinor,
    'denominationLabelKey': denominationLabelKey,
    'issueYear': issueYear,
    'mintmark': mintmark,
    'issueType': issueType,
    'titleKey': titleKey,
    'descriptionKey': descriptionKey,
    'themeKey': themeKey,
    'mintage': mintage,
    'extraAttributes': Map<String, dynamic>.from(extraAttributes),
    'referenceImage': referenceImage.toJson(),
  };

  CatalogItemsCompanion toCompanion() {
    return CatalogItemsCompanion.insert(
      id: id,
      currencySystemId: currencySystemId,
      issuerId: issuerId,
      itemKind: Value(itemKind),
      denominationMinor: denominationMinor,
      denominationLabelKey: denominationLabelKey,
      issueYear: issueYear,
      mintmark: Value(mintmark),
      issueType: issueType,
      titleKey: titleKey,
      descriptionKey: Value(descriptionKey),
      themeKey: Value(themeKey),
      mintage: Value(mintage),
      extraAttributesJson: Value(
        extraAttributes.isEmpty ? '{}' : jsonEncode(extraAttributes),
      ),
      isDeprecated: const Value(false),
      referenceImageObverseUrl: Value(referenceImage.obverseUrl),
      referenceImageReverseUrl: Value(referenceImage.reverseUrl),
      referenceImageObverseAsset: Value(referenceImage.obverseAsset),
      referenceImageReverseAsset: Value(referenceImage.reverseAsset),
      referenceImageAttribution: Value(referenceImage.attribution),
    );
  }
}

/// Complete versioned Euro coins catalog parsed from JSON.
@immutable
class EuroCoinsCatalogData {
  const EuroCoinsCatalogData({
    required this.catalogVersion,
    required this.moduleId,
    required this.updatedAt,
    required this.currencySystems,
    required this.issuers,
    required this.items,
    required this.translations,
  });

  final String catalogVersion;
  final String moduleId;
  final String updatedAt;
  final List<CurrencySystem> currencySystems;
  final List<Issuer> issuers;
  final List<EuroCoinsCatalogItem> items;
  final Map<String, Map<String, String>> translations;

  factory EuroCoinsCatalogData.fromJson(Map<String, dynamic> json) {
    final rawCurrencies = json['currencySystems'] as List<dynamic>? ?? const [];
    final rawIssuers = json['issuers'] as List<dynamic>? ?? const [];
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final rawTranslations =
        json['translations'] as Map<String, dynamic>? ?? const {};

    final parsedTranslations = <String, Map<String, String>>{};
    rawTranslations.forEach((locale, entries) {
      if (entries is Map) {
        parsedTranslations[locale] = Map.unmodifiable(
          entries.map((k, v) => MapEntry(k.toString(), v.toString())),
        );
      }
    });

    return EuroCoinsCatalogData(
      catalogVersion: json['catalogVersion'] as String,
      moduleId: (json['moduleId'] as String?) ?? 'euro_coins',
      updatedAt: (json['updatedAt'] as String?) ?? '',
      currencySystems: List.unmodifiable([
        for (final entry in rawCurrencies)
          CurrencySystem.fromJson(_asStringKeyedMap(entry)),
      ]),
      issuers: List.unmodifiable([
        for (final entry in rawIssuers)
          Issuer.fromJson(_asStringKeyedMap(entry)),
      ]),
      items: List.unmodifiable([
        for (final entry in rawItems)
          EuroCoinsCatalogItem.fromJson(_asStringKeyedMap(entry)),
      ]),
      translations: Map.unmodifiable(parsedTranslations),
    );
  }

  Map<String, dynamic> toJson() => {
    'catalogVersion': catalogVersion,
    'moduleId': moduleId,
    'updatedAt': updatedAt,
    'currencySystems': [for (final c in currencySystems) c.toJson()],
    'issuers': [for (final i in issuers) i.toJson()],
    'items': [for (final item in items) item.toJson()],
    'translations': {
      for (final entry in translations.entries)
        entry.key: Map<String, String>.from(entry.value),
    },
  };

  static Map<String, dynamic> _asStringKeyedMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    throw FormatException('Expected JSON object, got ${value.runtimeType}.');
  }
}

/// Loads versioned Euro coins catalogs from assets/strings and syncs them into
/// SQLite safely without ever deleting user ownership data.
class EuroCoinsCatalogLoader {
  EuroCoinsCatalogLoader._();

  static const String defaultAssetPath =
      'assets/catalogs/euro_coins_catalog.json';
  static const String metaCatalogVersionKey = 'catalog_version';
  static const String metaUpdatedAtKey = 'updated_at';

  /// Loads catalog JSON from Flutter's [rootBundle], falling back to a direct
  /// filesystem read when running inside headless unit tests.
  static Future<EuroCoinsCatalogData> loadFromAsset({
    String assetPath = defaultAssetPath,
  }) async {
    String rawJson;
    try {
      rawJson = await rootBundle.loadString(assetPath);
    } catch (_) {
      final file = File(assetPath);
      rawJson = await file.readAsString();
    }
    return loadFromJsonString(rawJson);
  }

  /// Parses a catalog JSON string into a [EuroCoinsCatalogData] instance.
  static EuroCoinsCatalogData loadFromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) {
      throw const FormatException('Euro coins catalog root must be an object.');
    }
    return EuroCoinsCatalogData.fromJson(
      decoded.map((k, v) => MapEntry(k.toString(), v)),
    );
  }

  /// Synchronizes [catalog] into [db] and registers its translations into
  /// [localization].
  ///
  /// Uses in-place `ON CONFLICT DO UPDATE` upserts (`insertAllOnConflictUpdate`)
  /// rather than `INSERT OR REPLACE` so SQLite never fires `ON DELETE CASCADE`
  /// on `user_ownerships`. Items absent from [catalog] are soft-deprecated via
  /// `UPDATE catalog_items SET is_deprecated = 1 WHERE id = ?`.
  static Future<void> syncCatalog({
    required EuroCoinsDatabase db,
    required EuroCoinsCatalogData catalog,
    required EuroCoinsLocalizationProvider localization,
  }) async {
    catalog.translations.forEach((localeCode, entries) {
      localization.registerTranslations(_parseLocale(localeCode), entries);
    });

    final storedVersionRow = await (db.select(
      db.catalogMeta,
    )..where((t) => t.key.equals(metaCatalogVersionKey))).getSingleOrNull();
    final storedVersion = storedVersionRow?.value;

    final beforeItemCount = await _countRows(db, 'catalog_items');
    final beforeFtsCount = await _countRows(db, 'catalog_search_fts');
    final existingIdsRows = await db
        .customSelect('SELECT id FROM catalog_items')
        .get();
    final existingIds = existingIdsRows
        .map((row) => row.read<String>('id'))
        .toSet();
    final incomingIds = catalog.items.map((item) => item.id).toSet();

    // Merge base UI/schema translations (denominations, issue types, mintmarks)
    // underneath catalog-supplied translations so FTS5 indexes them while
    // catalog versions remain authoritative for coin/issuer/currency labels.
    final mergedTranslations = <String, Map<String, String>>{};
    EuroCoinsLocalizationProvider.translationsByLocale.forEach((
      locale,
      entries,
    ) {
      mergedTranslations[locale] = Map<String, String>.from(entries);
    });
    catalog.translations.forEach((locale, entries) {
      mergedTranslations
          .putIfAbsent(locale, () => <String, String>{})
          .addAll(entries);
    });

    await db.transaction(() async {
      await db.batch((batch) {
        if (catalog.currencySystems.isNotEmpty) {
          batch.insertAllOnConflictUpdate(
            db.currencySystems,
            [
              for (final currency in catalog.currencySystems)
                CurrencySystemsCompanion.insert(
                  id: currency.id,
                  code: currency.code,
                  nameKey: currency.nameKey,
                  symbol: currency.symbol,
                  minorUnitFactor: currency.minorUnitFactor,
                  era: Value(currency.era),
                ),
            ],
          );
        }

        if (catalog.issuers.isNotEmpty) {
          batch.insertAllOnConflictUpdate(
            db.issuers,
            [
              for (final issuer in catalog.issuers)
                IssuersCompanion.insert(
                  id: issuer.id,
                  isoCode: Value(issuer.isoCode),
                  nameKey: issuer.nameKey,
                  currencySystemId: issuer.currencySystemId,
                  authorityKey: Value(issuer.authorityKey),
                ),
            ],
          );
        }

        final translationRows = <ItemTranslationsCompanion>[];
        mergedTranslations.forEach((locale, entries) {
          entries.forEach((key, value) {
            translationRows.add(
              ItemTranslationsCompanion.insert(
                entityKey: key,
                locale: locale,
                translationText: value,
              ),
            );
          });
        });
        if (translationRows.isNotEmpty) {
          batch.insertAllOnConflictUpdate(
            db.itemTranslations,
            translationRows,
          );
        }

        if (catalog.items.isNotEmpty) {
          batch.insertAllOnConflictUpdate(
            db.catalogItems,
            [for (final item in catalog.items) item.toCompanion()],
          );
        }
      });

      // Safe soft-deprecation: NEVER delete from catalog_items or user_ownerships.
      for (final existingId in existingIds) {
        if (!incomingIds.contains(existingId)) {
          await db.customStatement(
            'UPDATE catalog_items SET is_deprecated = 1 WHERE id = ?',
            [existingId],
          );
        }
      }

      await db.batch((batch) {
        batch.insertAllOnConflictUpdate(
          db.catalogMeta,
          [
            CatalogMetaCompanion.insert(
              key: metaCatalogVersionKey,
              value: catalog.catalogVersion,
            ),
            CatalogMetaCompanion.insert(
              key: metaUpdatedAtKey,
              value: catalog.updatedAt,
            ),
          ],
        );
      });
    });

    final afterItemCount = await _countRows(db, 'catalog_items');
    if (storedVersion != catalog.catalogVersion ||
        afterItemCount != beforeItemCount ||
        beforeFtsCount == 0) {
      await db.rebuildAllFts();
    }
  }

  static Locale _parseLocale(String tag) {
    final parts = tag.split(RegExp(r'[-_]'));
    if (parts.length >= 2 && parts[1].isNotEmpty) {
      return Locale(parts[0].toLowerCase(), parts[1].toUpperCase());
    }
    return Locale(parts[0].toLowerCase());
  }

  static Future<int> _countRows(EuroCoinsDatabase db, String table) async {
    final row = await db
        .customSelect('SELECT COUNT(*) AS cnt FROM $table')
        .getSingle();
    return row.read<int>('cnt');
  }
}
