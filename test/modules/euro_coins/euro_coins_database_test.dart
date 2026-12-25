import 'dart:convert';
import 'dart:ui';

import 'package:digital_archive/core/domain/filter_spec.dart';
import 'package:digital_archive/core/domain/module_stats.dart';
import 'package:digital_archive/core/domain/ownership_state.dart';
import 'package:digital_archive/modules/euro_coins/data/euro_coins_repository.dart';
import 'package:digital_archive/modules/euro_coins/data/euro_coins_seed.dart';
import 'package:digital_archive/modules/euro_coins/domain/numismatic_models.dart';
import 'package:digital_archive/modules/euro_coins/euro_coins_module.dart';
import 'package:digital_archive/modules/euro_coins/l10n/euro_coins_l10n.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EuroCoinsRepository repository;
  late EuroCoinsModule module;

  setUp(() async {
    repository = EuroCoinsRepository();
    module = EuroCoinsModule(repository: repository);
    await module.initialize(executor: NativeDatabase.memory());
    await module.seedIfEmpty();
  });

  tearDown(() async {
    await module.dispose();
  });

  group('seeding and localization', () {
    test('seedIfEmpty is idempotent and seeds exactly 220 items', () async {
      final db = repository.database;
      await module.seedIfEmpty();

      final items = await module.queryItems(const FilterQuery());
      expect(items, hasLength(220));

      final circulation = await module.queryItems(
        const FilterQuery(
          criteria: [
            FilterCriterion(
              fieldId: 'issueType',
              values: {'circulation'},
            ),
          ],
        ),
      );
      expect(circulation, hasLength(196));

      final commemoratives = await module.queryItems(
        const FilterQuery(
          criteria: [
            FilterCriterion(
              fieldId: 'issueType',
              values: {'commemorative_2eur'},
            ),
          ],
        ),
      );
      expect(commemoratives, hasLength(24));

      final issuerCount = await db
          .customSelect('SELECT COUNT(*) AS cnt FROM issuers')
          .getSingle();
      expect(issuerCount.read<int>('cnt'), 24);

      final ftsCount = await db
          .customSelect('SELECT COUNT(*) AS cnt FROM catalog_search_fts')
          .getSingle();
      // 220 items x 2 locales (en, it)
      expect(ftsCount.read<int>('cnt'), 440);

      expect(await repository.getStoredCatalogVersion(), '2.0.0');
      expect(module.metadata.version, '2.0.0');
      expect(module.metadata.catalogVersion, '2.0.0');
      expect(
        items.every(
          (item) =>
              item.referenceMedia.obverseUrl == null &&
              item.referenceMedia.reverseUrl == null &&
              item.referenceMedia.obverseAsset == null &&
              item.referenceMedia.reverseAsset == null &&
              (item.referenceMedia.attribution?.isNotEmpty ?? false),
        ),
        isTrue,
      );
    });

    test('coin translations are externalized and all keys exist in en and it',
        () async {
      expect(
        EuroCoinsLocalizationProvider.enTranslations.keys
            .where((k) => k.startsWith('euro.coin.')),
        isEmpty,
      );
      expect(
        EuroCoinsLocalizationProvider.itTranslations.keys
            .where((k) => k.startsWith('euro.coin.')),
        isEmpty,
      );
      expect(
        EuroCoinsLocalizationProvider.enTranslations.keys.toSet(),
        equals(EuroCoinsLocalizationProvider.itTranslations.keys.toSet()),
      );

      final l10n = module.localization;
      final items = await module.queryItems(const FilterQuery());
      final keys = <String>{
        module.metadata.titleKey,
        module.metadata.descriptionKey,
        for (final field in module.fieldSchema) ...[
          field.labelKey,
          if (field.groupKey != null) field.groupKey!,
        ],
        for (final filter in module.supportedFilters) ...[
          filter.labelKey,
          for (final option in filter.options) option.labelKey,
        ],
        for (final sort in module.sortOptions) sort.labelKey,
        for (final setting in module.settingsSchema) ...[
          setting.labelKey,
          if (setting.descriptionKey != null) setting.descriptionKey!,
          for (final option in setting.options) option.labelKey,
        ],
        if (module.scannerCapability.noticeKey != null)
          module.scannerCapability.noticeKey!,
        for (final spec in module.scannerCapability.assistedFields) ...[
          spec.labelKey,
          for (final option in spec.options) option.labelKey,
        ],
        EuroCoinsSeed.eurCurrency.nameKey,
        for (final issuerId in EuroCoinsSeed.issuersIds)
          'euro.issuer.$issuerId',
        for (final item in items) ...[
          item.titleKey,
          if (item.subtitleKey != null) item.subtitleKey!,
          if (item.descriptionKey != null) item.descriptionKey!,
          item.categoryKey,
          for (final localizableKey in item.localizableFieldKeys)
            if (item.fields[localizableKey] is String)
              item.fields[localizableKey] as String,
        ],
      };

      final missingEn = <String>[];
      final missingIt = <String>[];
      for (final key in keys) {
        final en = l10n.lookup(const Locale('en'), key);
        final it = l10n.lookup(const Locale('it'), key);
        if (en == null || en.isEmpty) missingEn.add(key);
        if (it == null || it.isEmpty) missingIt.add(key);
      }

      expect(missingEn, isEmpty, reason: 'Missing EN keys: $missingEn');
      expect(missingIt, isEmpty, reason: 'Missing IT keys: $missingIt');
    });

    test('settingsSchema applies live preferences', () async {
      expect(module.currentSettings, {
        'require_reverse_photo': false,
        'show_deprecated_items': false,
        'default_currency': 'EUR',
      });
      expect(module.scannerCapability.requiresReversePhoto, isFalse);
      expect(module.metadata.defaultCurrencyCode, 'EUR');

      await module.applySetting('require_reverse_photo', true);
      await module.applySetting('default_currency', 'CHF');

      expect(module.scannerCapability.requiresReversePhoto, isTrue);
      expect(module.metadata.defaultCurrencyCode, 'CHF');
      expect(module.currentSettings['require_reverse_photo'], isTrue);
      expect(module.currentSettings['default_currency'], 'CHF');
    });
  });

  group('FTS5 search', () {
    test('matches Italian terms Italia and Olimpiadi', () async {
      final italia = await module.queryItems(
        const FilterQuery(searchText: 'Italia', locale: 'it'),
      );
      expect(italia, hasLength(18));
      expect(italia.every((item) => item.categoryValue == 'it'), isTrue);

      final olimpiadi = await module.queryItems(
        const FilterQuery(searchText: 'Olimpiadi', locale: 'it'),
      );
      final ids = olimpiadi.map((e) => e.id).toSet();
      expect(
        ids,
        containsAll({
          'comm_it_2006_torino',
          'comm_gr_2004_athens',
          'comm_fr_2024_paris',
        }),
      );
    });

    test('matches English terms Germany and Athens', () async {
      final germany = await module.queryItems(
        const FilterQuery(searchText: 'Germany', locale: 'en'),
      );
      // 7 (1c..1€) + 5 (2€ mintmarks A/D/F/G/J) + 3 commemoratives = 15
      expect(germany, hasLength(15));
      expect(germany.every((item) => item.categoryValue == 'de'), isTrue);

      final athens = await module.queryItems(
        const FilterQuery(searchText: 'Athens', locale: 'en'),
      );
      expect(athens.map((e) => e.id), contains('comm_gr_2004_athens'));
    });

    test('is diacritic-insensitive (Citta matches Città)', () async {
      final results = await module.queryItems(
        const FilterQuery(searchText: 'Citta', locale: 'it'),
      );
      expect(results.map((e) => e.id), contains('comm_va_2004_foundation'));
    });

    test('safely escapes special FTS characters and operators', () async {
      expect(
        EuroCoinsRepository.sanitizeFtsQuery('2€ "test" - (foo)'),
        '"2"* "test"* "foo"*',
      );
      expect(EuroCoinsRepository.sanitizeFtsQuery('""" --- ()'), isEmpty);

      final special = await module.queryItems(
        const FilterQuery(searchText: '2€ "test" - (foo)'),
      );
      expect(special, isEmpty);

      final punctuationOnly = await module.queryItems(
        const FilterQuery(searchText: '""" --- ()'),
      );
      expect(punctuationOnly, hasLength(220));

      final keywords = await module.queryItems(
        const FilterQuery(searchText: 'AND OR NOT NEAR'),
      );
      expect(keywords, isEmpty);
    });

    test('indexes personal notes after upsertOwnership', () async {
      const targetId = 'comm_mc_2007_grace_kelly';
      final before = await module.queryItems(
        const FilterQuery(searchText: 'numismatica verona'),
      );
      expect(before, isEmpty);

      await module.upsertOwnership(
        targetId,
        ItemOwnership(
          status: OwnershipStatus.owned,
          quantity: 1,
          conditionGrade: ConditionGrade.proof,
          purchasePriceMinor: 250000,
          notes: 'Acquistata alla fiera numismatica di Verona',
          updatedAt: DateTime.utc(2026, 5, 1),
        ),
      );

      final afterIt = await module.queryItems(
        const FilterQuery(searchText: 'numismatica verona', locale: 'it'),
      );
      expect(afterIt.map((e) => e.id), equals([targetId]));

      final afterEn = await module.queryItems(
        const FilterQuery(searchText: 'verona', locale: 'en'),
      );
      expect(afterEn.map((e) => e.id), equals([targetId]));
    });
  });

  group('filtering, sorting, and pagination', () {
    test('supports localized issuer sorting for EN vs IT locales', () async {
      final enItems = await module.queryItems(
        const FilterQuery(
          criteria: [
            FilterCriterion(fieldId: 'denomination', values: {'100'}),
            FilterCriterion(fieldId: 'issueType', values: {'circulation'}),
          ],
          sortBy: 'issuer',
          ascending: true,
          locale: 'en',
        ),
      );
      final enOrder = enItems.map((e) => e.categoryValue).toList();
      // In English: "Vatican City" is last, "Spain" is right before it.
      expect(enOrder.last, 'va');
      expect(enOrder.indexOf('nl'), lessThan(enOrder.indexOf('pt')));

      final itItems = await module.queryItems(
        const FilterQuery(
          criteria: [
            FilterCriterion(fieldId: 'denomination', values: {'100'}),
            FilterCriterion(fieldId: 'issueType', values: {'circulation'}),
          ],
          sortBy: 'issuer',
          ascending: true,
          locale: 'it',
        ),
      );
      final itOrder = itItems.map((e) => e.categoryValue).toList();
      // In Italian: "Città del Vaticano" precedes "Croazia"; "Spagna" is last;
      // "Paesi Bassi" follows "Monaco".
      expect(itOrder.indexOf('va'), lessThan(itOrder.indexOf('hr')));
      expect(itOrder.indexOf('nl'), greaterThan(itOrder.indexOf('mc')));
      expect(itOrder.last, 'es');
      expect(itOrder, isNot(equals(enOrder)));
    });

    test('supports combined AND filters', () async {
      final results = await module.queryItems(
        const FilterQuery(
          combinator: FilterCombinator.and,
          criteria: [
            FilterCriterion(fieldId: 'issuer', values: {'it'}),
            FilterCriterion(
              fieldId: 'issueType',
              values: {'commemorative_2eur'},
            ),
          ],
        ),
      );
      expect(results, hasLength(10));
      expect(
        results.every(
          (item) =>
              item.categoryValue == 'it' &&
              item.fields['issueType'] == 'euro.issue_type.commemorative_2eur',
        ),
        isTrue,
      );
    });

    test('supports OR filters at query and group levels', () async {
      final topLevelOr = await module.queryItems(
        const FilterQuery(
          combinator: FilterCombinator.or,
          criteria: [
            FilterCriterion(fieldId: 'issuer', values: {'it'}),
            FilterCriterion(fieldId: 'issuer', values: {'fr'}),
          ],
        ),
      );
      // IT: 8 circ + 10 comm = 18; FR: 8 circ + 3 comm = 11 -> 29
      expect(topLevelOr, hasLength(29));
      expect(
        topLevelOr.every(
          (item) => item.categoryValue == 'it' || item.categoryValue == 'fr',
        ),
        isTrue,
      );

      final groupedOr = await module.queryItems(
        const FilterQuery(
          combinator: FilterCombinator.and,
          criteria: [
            FilterCriterion(
              fieldId: 'issueType',
              values: {'commemorative_2eur'},
            ),
          ],
          groups: [
            FilterGroup(
              combinator: FilterCombinator.or,
              criteria: [
                FilterCriterion(fieldId: 'issuer', values: {'va'}),
                FilterCriterion(fieldId: 'issuer', values: {'sm'}),
                FilterCriterion(fieldId: 'issuer', values: {'mc'}),
              ],
            ),
          ],
        ),
      );
      expect(groupedOr.map((e) => e.id).toSet(), {
        'comm_va_2004_foundation',
        'comm_sm_2004_borghesi',
        'comm_mc_2007_grace_kelly',
      });
    });

    test('supports mintmark, denomination, year range, and pagination',
        () async {
      final german2Eur = await module.queryItems(
        const FilterQuery(
          criteria: [
            FilterCriterion(fieldId: 'issuer', values: {'de'}),
            FilterCriterion(fieldId: 'denomination', values: {'200'}),
            FilterCriterion(fieldId: 'mintmark', values: {'A', 'D', 'F', 'G', 'J'}),
          ],
        ),
      );
      // 5 circulation 2€ + 3 commemoratives with mintmark A
      expect(german2Eur, hasLength(8));

      final recent = await module.queryItems(
        const FilterQuery(
          criteria: [FilterCriterion(fieldId: 'year', minInt: 2023, maxInt: 2024)],
          sortBy: 'year',
          ascending: false,
        ),
      );
      // 8 HR 2023 circulation + 1 FR 2024 commemorative
      expect(recent, hasLength(9));
      expect(recent.first.id, 'comm_fr_2024_paris');

      final paged = await module.queryItems(
        const FilterQuery(sortBy: 'year', ascending: false, limit: 3, offset: 1),
      );
      expect(paged, hasLength(3));
      expect(paged.every((e) => e.fields['year'] == 2023), isTrue);
    });
  });

  group('ownership CRUD, stats, and reactivity', () {
    test('updates ownership states and recalculates overall and issuer stats',
        () async {
      final initialStats = await module.getStats();
      expect(initialStats.totalItems, 220);
      expect(initialStats.ownedItems, 0);
      expect(initialStats.duplicateItems, 0);
      expect(initialStats.missingItems, 220);
      expect(initialStats.completionRatio, 0.0);

      final acquired = DateTime.utc(2026, 3, 15);
      await module.upsertOwnership(
        'circ_it_200',
        ItemOwnership(
          status: OwnershipStatus.owned,
          quantity: 1,
          conditionGrade: ConditionGrade.unc,
          purchasePriceMinor: 200,
          purchaseCurrency: 'EUR',
          acquiredAt: acquired,
          notes: 'Found in change',
          userPhotoObversePath: '/photos/it_200_obv.jpg',
          userPhotoReversePath: '/photos/it_200_rev.jpg',
          updatedAt: DateTime.utc(2026, 3, 15, 10),
        ),
      );

      final ownedItem = await module.getItemById('circ_it_200');
      expect(ownedItem, isNotNull);
      expect(ownedItem!.ownership.status, OwnershipStatus.owned);
      expect(ownedItem.ownership.quantity, 1);
      expect(ownedItem.ownership.conditionGrade, ConditionGrade.unc);
      expect(ownedItem.ownership.purchasePriceMinor, 200);
      expect(ownedItem.ownership.purchaseCurrency, 'EUR');
      expect(ownedItem.ownership.acquiredAt, acquired);
      expect(ownedItem.ownership.notes, 'Found in change');
      expect(ownedItem.ownership.userPhotoObversePath, '/photos/it_200_obv.jpg');
      expect(ownedItem.ownership.userPhotoReversePath, '/photos/it_200_rev.jpg');

      // Transition owned -> duplicate and add a second owned Italian coin.
      await module.upsertOwnership(
        'circ_it_200',
        ownedItem.ownership.copyWith(
          status: OwnershipStatus.duplicate,
          quantity: 3,
          updatedAt: DateTime.utc(2026, 3, 16),
        ),
      );
      await module.upsertOwnership(
        'comm_it_2004_wfp',
        ItemOwnership(
          status: OwnershipStatus.owned,
          quantity: 1,
          conditionGrade: ConditionGrade.xf,
          purchasePriceMinor: 450,
          updatedAt: DateTime.utc(2026, 3, 16),
        ),
      );

      final updatedStats = await module.getStats();
      expect(updatedStats.ownedItems, 1);
      expect(updatedStats.duplicateItems, 1);
      expect(updatedStats.missingItems, 218);
      expect(updatedStats.possessedItems, 2);
      expect(updatedStats.totalQuantity, 4);
      expect(updatedStats.completionRatio, closeTo(2 / 220, 1e-9));

      final italyStat = updatedStats.byCategory.firstWhere(
        (c) => c.categoryValue == 'it',
      );
      expect(italyStat.totalCount, 18);
      expect(italyStat.ownedCount, 1);
      expect(italyStat.duplicateCount, 1);
      expect(italyStat.missingCount, 16);
      expect(italyStat.completionRatio, closeTo(2 / 18, 1e-9));

      final onlyPossessed = await module.queryItems(
        const FilterQuery(
          ownershipStatuses: {OwnershipStatus.owned, OwnershipStatus.duplicate},
          sortBy: 'ownership',
          ascending: false,
        ),
      );
      expect(
        onlyPossessed.map((e) => e.id).toList(),
        ['circ_it_200', 'comm_it_2004_wfp'],
      );
    });

    test('watchStats and watchItems emit reactively on writes', () async {
      final statsEvents = <ModuleStats>[];
      final itemIdsEvents = <List<String>>[];

      final statsSub = module.watchStats().listen(statsEvents.add);
      final itemsSub = module
          .watchItems(
            const FilterQuery(
              ownershipStatuses: {OwnershipStatus.owned},
            ),
          )
          .listen((items) => itemIdsEvents.add(items.map((e) => e.id).toList()));

      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(statsEvents.first.ownedItems, 0);
      expect(itemIdsEvents.first, isEmpty);

      await module.upsertOwnership(
        'comm_gr_2004_athens',
        ItemOwnership(
          status: OwnershipStatus.owned,
          quantity: 1,
          updatedAt: DateTime.utc(2026, 4, 1),
        ),
      );

      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(statsEvents.last.ownedItems, 1);
      expect(itemIdsEvents.last, equals(['comm_gr_2004_athens']));

      await statsSub.cancel();
      await itemsSub.cancel();
    });
  });

  group('serialization and export/reset', () {
    test('CollectionItem roundtrips referenceMedia, isDeprecated, and photos',
        () async {
      await module.upsertOwnership(
        'comm_it_2022_falcone',
        ItemOwnership(
          status: OwnershipStatus.owned,
          quantity: 2,
          conditionGrade: ConditionGrade.unc,
          purchasePriceMinor: 350,
          purchaseCurrency: 'EUR',
          acquiredAt: DateTime.utc(2026, 1, 20),
          notes: 'Roll fresh',
          userPhotoObversePath: '/photos/falcone_obv.jpg',
          userPhotoReversePath: '/photos/falcone_rev.jpg',
          updatedAt: DateTime.utc(2026, 1, 20, 12),
        ),
      );

      final original = await module.getItemById('comm_it_2022_falcone');
      expect(original, isNotNull);

      final encoded = jsonEncode(module.toJson(original!));
      final decoded = module.fromJson(
        jsonDecode(encoded) as Map<String, dynamic>,
      );

      expect(decoded.id, original.id);
      expect(decoded.moduleId, original.moduleId);
      expect(decoded.titleKey, original.titleKey);
      expect(decoded.subtitleKey, original.subtitleKey);
      expect(decoded.descriptionKey, original.descriptionKey);
      expect(decoded.categoryKey, original.categoryKey);
      expect(decoded.categoryValue, original.categoryValue);
      expect(decoded.fields, equals(original.fields));
      expect(
        decoded.localizableFieldKeys,
        equals(original.localizableFieldKeys),
      );
      expect(decoded.ownership, equals(original.ownership));
      expect(decoded.referenceMedia, equals(original.referenceMedia));
      expect(decoded.isDeprecated, original.isDeprecated);
      expect(decoded.extraAttributes, equals(original.extraAttributes));
    });

    test('sealed NumismaticExtension subclasses roundtrip cleanly', () {
      const extensions = <NumismaticExtension>[
        AncientCoinExtension(
          historicalPeriod: 'Roman Imperial',
          mintCity: 'Rome',
          issuingAuthority: 'Augustus',
          metal: 'Silver',
          weightGrams: 3.85,
          diameterMm: 19.2,
        ),
        WorldCoinExtension(
          currencyCode: 'JPY',
          alloy: 'Cupronickel',
          edgeType: 'Reeded',
        ),
        BanknoteExtension(
          serialPrefix: 'S',
          serialNumber: '12345678901',
          signature: 'Lagarde',
          printerCode: 'E001',
          paperType: 'Cotton',
        ),
      ];

      for (final ext in extensions) {
        final rawJson = ext.toJsonString();
        final parsed = NumismaticExtension.tryFromJsonString(rawJson);
        expect(parsed, equals(ext));
      }

      expect(
        NumismaticExtension.fromJson({'extensionType': 'unknown'}),
        isNull,
      );
      expect(NumismaticExtension.tryFromJsonString('{}'), isNull);
    });

    test('exportData and resetUserData preserve catalog and clear notes/state',
        () async {
      await module.upsertOwnership(
        'comm_sm_2004_borghesi',
        ItemOwnership(
          status: OwnershipStatus.owned,
          quantity: 1,
          notes: 'RareSanMarinoNote',
          updatedAt: DateTime.utc(2026, 2, 10),
        ),
      );

      final exported = await module.exportData();
      expect(exported['module'], 'euro_coins');
      expect(exported['moduleId'], 'euro_coins');
      expect(exported['catalogVersion'], '2.0.0');
      expect((exported['ownerships'] as List), hasLength(1));
      expect((exported['stats'] as Map)['ownedItems'], 1);

      await module.resetUserData();

      final statsAfterReset = await module.getStats();
      expect(statsAfterReset.totalItems, 220);
      expect(statsAfterReset.ownedItems, 0);
      expect(statsAfterReset.missingItems, 220);

      final itemAfterReset = await module.getItemById('comm_sm_2004_borghesi');
      expect(itemAfterReset!.ownership.status, OwnershipStatus.missing);
      expect(itemAfterReset.ownership.notes, isNull);

      final noteSearch = await module.queryItems(
        const FilterQuery(searchText: 'RareSanMarinoNote'),
      );
      expect(noteSearch, isEmpty);
    });
  });
}
