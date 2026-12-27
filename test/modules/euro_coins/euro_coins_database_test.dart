import 'dart:convert';
import 'dart:ui';

import 'package:digital_archive/core/domain/filter_spec.dart';
import 'package:digital_archive/core/domain/module_stats.dart';
import 'package:digital_archive/core/domain/ownership_state.dart';
import 'package:digital_archive/core/localization/module_localization.dart';
import 'package:digital_archive/modules/euro_coins/data/euro_coins_repository.dart';
import 'package:digital_archive/modules/euro_coins/data/euro_coins_seed.dart';
import 'package:digital_archive/modules/euro_coins/domain/numismatic_models.dart';
import 'package:digital_archive/modules/euro_coins/euro_coins_module.dart';
import 'package:digital_archive/modules/euro_coins/l10n/euro_coins_l10n.dart';
import 'package:digital_archive/modules/euro_coins/settings/euro_coins_settings.dart';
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
    test('seedIfEmpty is idempotent and seeds v3.1.0 catalog with Wikimedia previews', () async {
      final db = repository.database;
      await module.seedIfEmpty();

      // Default mode is byTypeCountry: 192 primary + 139 curated commemoratives = 331
      final items = await module.queryItems(const FilterQuery());
      expect(items, hasLength(331));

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
      expect(circulation, hasLength(192));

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
      expect(commemoratives, hasLength(139));

      final issuerCount = await db
          .customSelect('SELECT COUNT(*) AS cnt FROM issuers')
          .getSingle();
      expect(issuerCount.read<int>('cnt'), 24);

      final ftsCount = await db
          .customSelect('SELECT COUNT(*) AS cnt FROM catalog_search_fts')
          .getSingle();
      // 423 total DB items x 2 locales (en, it)
      expect(ftsCount.read<int>('cnt'), 846);

      expect(await repository.getStoredCatalogVersion(), '3.1.0');
      expect(module.metadata.version, '2.1.0');
      expect(module.metadata.catalogVersion, '3.1.0');

      final withPreviewUrl = items
          .where(
            (item) =>
                item.referenceMedia.obverseUrl != null &&
                item.referenceMedia.obverseUrl!.startsWith('https://'),
          )
          .toList();
      expect(withPreviewUrl.length, greaterThanOrEqualTo(130));
      expect(
        items.every(
          (item) =>
              item.referenceMedia.obverseAsset == null &&
              item.referenceMedia.reverseAsset == null &&
              (item.referenceMedia.attribution?.isNotEmpty ?? false),
        ),
        isTrue,
      );
    });

    test('coin translations are externalized and resolve cleanly via FederatedLocalizer',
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
      final localizer = const FederatedLocalizer();
      await module.applySetting('collection_mode', 'with_german_mints');
      final items = await module.queryItems(const FilterQuery());
      expect(items, hasLength(423));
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
      final missingItResolved = <String>[];
      for (final key in keys) {
        final en = l10n.lookup(const Locale('en'), key);
        final itResolved = localizer.translate(l10n, const Locale('it'), key);
        if (en == null || en.isEmpty) missingEn.add(key);
        if (itResolved.isEmpty || itResolved == key) {
          missingItResolved.add(key);
        }
      }

      expect(missingEn, isEmpty, reason: 'Missing EN keys: $missingEn');
      expect(
        missingItResolved,
        isEmpty,
        reason: 'Missing IT->EN resolved keys: $missingItResolved',
      );
    });

    test('EuroCoinsSettings isolates defaults, validation, and unknown keys', () {
      final settings = EuroCoinsSettings();
      expect(settings.currentValues, {
        EuroCoinsSettings.keyRequireReversePhoto: false,
        EuroCoinsSettings.keyShowDeprecatedItems: false,
        EuroCoinsSettings.keyDefaultCurrency: 'EUR',
        EuroCoinsSettings.keyCollectionMode: 'by_type_country',
      });
      expect(settings.apply('unknown_key', true), isFalse);
      expect(settings.apply(EuroCoinsSettings.keyDefaultCurrency, 'ZZZ'), isTrue);
      expect(settings.defaultCurrency, 'EUR');
      expect(settings.apply(EuroCoinsSettings.keyDefaultCurrency, 'gbp'), isTrue);
      expect(settings.defaultCurrency, 'GBP');
      expect(settings.apply(EuroCoinsSettings.keyCollectionMode, 'with_german_mints'), isTrue);
      expect(settings.collectionMode, EuroCollectionMode.withGermanMints);
    });

    test('settingsSchema applies live preferences and collection modes preserve owned variants', () async {
      expect(module.currentSettings, {
        'require_reverse_photo': false,
        'show_deprecated_items': false,
        'default_currency': 'EUR',
        'collection_mode': 'by_type_country',
      });
      expect(module.scannerCapability.requiresReversePhoto, isFalse);
      expect(module.metadata.defaultCurrencyCode, 'EUR');

      await module.applySetting('require_reverse_photo', true);
      await module.applySetting('default_currency', 'CHF');
      expect(module.scannerCapability.requiresReversePhoto, isTrue);
      expect(module.metadata.defaultCurrencyCode, 'CHF');
      expect(module.currentSettings['require_reverse_photo'], isTrue);
      expect(module.currentSettings['default_currency'], 'CHF');

      expect(await module.queryItems(const FilterQuery()), hasLength(331));
      await module.applySetting('collection_mode', 'by_year_series');
      expect(await module.queryItems(const FilterQuery()), hasLength(391));
      await module.applySetting('collection_mode', 'with_german_mints');
      expect(await module.queryItems(const FilterQuery()), hasLength(423));

      // Mark a German mint variant as owned, then switch back to by_type_country.
      await module.upsertOwnership(
        'circ_de_200_d',
        ItemOwnership(
          status: OwnershipStatus.owned,
          quantity: 1,
          updatedAt: DateTime.utc(2026, 12, 26),
        ),
      );
      await module.applySetting('collection_mode', 'by_type_country');
      final backToType = await module.queryItems(const FilterQuery());
      expect(backToType, hasLength(332));
      expect(backToType.map((e) => e.id), contains('circ_de_200_d'));
      final stats = await module.getStats();
      expect(stats.totalItems, 332);
      expect(stats.ownedItems, 1);
    });
  });

  group('FTS5 search', () {
    test('matches Italian terms Italia and Olimpiadi', () async {
      final italia = await module.queryItems(
        const FilterQuery(searchText: 'Italia', locale: 'it'),
      );
      expect(italia, hasLength(36));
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
      expect(germany, hasLength(25));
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
      expect(punctuationOnly, hasLength(331));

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
      expect(results, hasLength(28));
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
      expect(topLevelOr, hasLength(57));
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
      expect(
        groupedOr.map((e) => e.id).toSet(),
        containsAll({
          'comm_va_2004_foundation',
          'comm_sm_2004_borghesi',
          'comm_mc_2007_grace_kelly',
        }),
      );
    });

    test('supports mintmark, denomination, year range, and pagination',
        () async {
      await module.applySetting('collection_mode', 'with_german_mints');
      final german2Eur = await module.queryItems(
        const FilterQuery(
          criteria: [
            FilterCriterion(fieldId: 'issuer', values: {'de'}),
            FilterCriterion(fieldId: 'denomination', values: {'200'}),
            FilterCriterion(fieldId: 'mintmark', values: {'A', 'D', 'F', 'G', 'J'}),
          ],
        ),
      );
      // 5 circulation 2€ + 17 curated German 2€ commemoratives with mintmark A
      expect(german2Eur, hasLength(22));

      await module.applySetting('collection_mode', 'by_type_country');
      final recent = await module.queryItems(
        const FilterQuery(
          criteria: [FilterCriterion(fieldId: 'year', minInt: 2023, maxInt: 2024)],
          sortBy: 'year',
          ascending: false,
        ),
      );
      expect(recent, hasLength(19));
      expect(recent.every((e) => (e.fields['year'] as int) >= 2023), isTrue);

      final paged = await module.queryItems(
        const FilterQuery(sortBy: 'year', ascending: false, limit: 3, offset: 1),
      );
      expect(paged, hasLength(3));
    });
  });

  group('ownership CRUD, stats, and reactivity', () {
    test('updates ownership states and recalculates overall and issuer stats',
        () async {
      final initialStats = await module.getStats();
      expect(initialStats.totalItems, 331);
      expect(initialStats.ownedItems, 0);
      expect(initialStats.duplicateItems, 0);
      expect(initialStats.missingItems, 331);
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
      expect(updatedStats.missingItems, 329);
      expect(updatedStats.possessedItems, 2);
      expect(updatedStats.totalQuantity, 4);
      expect(updatedStats.completionRatio, closeTo(2 / 331, 1e-9));

      final italyStat = updatedStats.byCategory.firstWhere(
        (c) => c.categoryValue == 'it',
      );
      expect(italyStat.totalCount, 36);
      expect(italyStat.ownedCount, 1);
      expect(italyStat.duplicateCount, 1);
      expect(italyStat.missingCount, 34);
      expect(italyStat.completionRatio, closeTo(2 / 36, 1e-9));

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
      expect(exported['catalogVersion'], '3.1.0');
      expect((exported['ownerships'] as List), hasLength(1));
      expect((exported['stats'] as Map)['ownedItems'], 1);

      await module.resetUserData();

      final statsAfterReset = await module.getStats();
      expect(statsAfterReset.totalItems, 331);
      expect(statsAfterReset.ownedItems, 0);
      expect(statsAfterReset.missingItems, 331);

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
