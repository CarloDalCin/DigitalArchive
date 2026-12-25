import 'package:drift/drift.dart';

import '../domain/numismatic_models.dart';
import '../l10n/euro_coins_l10n.dart';
import 'euro_coins_database.dart';

/// Static seed definitions and idempotent database seeder for Euro coins.
class EuroCoinsSeed {
  EuroCoinsSeed._();

  static const String eurCurrencyId = 'eur';

  static const CurrencySystem eurCurrency = CurrencySystem(
    id: eurCurrencyId,
    code: 'EUR',
    nameKey: 'euro.currency.eur',
    symbol: '€',
    minorUnitFactor: 100,
    era: 'modern',
  );

  /// All 24 Euro issuers (20 Eurozone countries + 4 microstates).
  static const List<Issuer> issuers = [
    Issuer(
      id: 'at',
      isoCode: 'AT',
      nameKey: 'euro.issuer.at',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'be',
      isoCode: 'BE',
      nameKey: 'euro.issuer.be',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'cy',
      isoCode: 'CY',
      nameKey: 'euro.issuer.cy',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'de',
      isoCode: 'DE',
      nameKey: 'euro.issuer.de',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'ee',
      isoCode: 'EE',
      nameKey: 'euro.issuer.ee',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'es',
      isoCode: 'ES',
      nameKey: 'euro.issuer.es',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'fi',
      isoCode: 'FI',
      nameKey: 'euro.issuer.fi',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'fr',
      isoCode: 'FR',
      nameKey: 'euro.issuer.fr',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'gr',
      isoCode: 'GR',
      nameKey: 'euro.issuer.gr',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'hr',
      isoCode: 'HR',
      nameKey: 'euro.issuer.hr',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'ie',
      isoCode: 'IE',
      nameKey: 'euro.issuer.ie',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'it',
      isoCode: 'IT',
      nameKey: 'euro.issuer.it',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'lt',
      isoCode: 'LT',
      nameKey: 'euro.issuer.lt',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'lu',
      isoCode: 'LU',
      nameKey: 'euro.issuer.lu',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'lv',
      isoCode: 'LV',
      nameKey: 'euro.issuer.lv',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'mt',
      isoCode: 'MT',
      nameKey: 'euro.issuer.mt',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'nl',
      isoCode: 'NL',
      nameKey: 'euro.issuer.nl',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'pt',
      isoCode: 'PT',
      nameKey: 'euro.issuer.pt',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'si',
      isoCode: 'SI',
      nameKey: 'euro.issuer.si',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'sk',
      isoCode: 'SK',
      nameKey: 'euro.issuer.sk',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'ad',
      isoCode: 'AD',
      nameKey: 'euro.issuer.ad',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'mc',
      isoCode: 'MC',
      nameKey: 'euro.issuer.mc',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'sm',
      isoCode: 'SM',
      nameKey: 'euro.issuer.sm',
      currencySystemId: eurCurrencyId,
    ),
    Issuer(
      id: 'va',
      isoCode: 'VA',
      nameKey: 'euro.issuer.va',
      currencySystemId: eurCurrencyId,
    ),
  ];

  static const List<int> standardDenominations = [
    1,
    2,
    5,
    10,
    20,
    50,
    100,
    200,
  ];

  static const List<String> germanMintmarks = ['A', 'D', 'F', 'G', 'J'];

  static const List<String> activeMintmarks = ['A', 'D', 'F', 'G', 'J', 'R'];

  static const List<String> _circulationIssuers = [
    'it',
    'de',
    'fr',
    'es',
    'at',
    'nl',
    'be',
    'pt',
    'ie',
    'gr',
    'fi',
    'hr',
  ];

  /// Representative first-issue mintage figures for circulation series.
  static const Map<int, int> _approxCirculationMintage = {
    1: 120000000,
    2: 95000000,
    5: 80000000,
    10: 65000000,
    20: 50000000,
    50: 35000000,
    100: 45000000,
    200: 25000000,
  };

  static const List<_SeedCoinSpec> _commemoratives = [
    _SeedCoinSpec(
      id: 'comm_it_2004_wfp',
      issuerId: 'it',
      issueYear: 2004,
      mintmark: 'R',
      mintage: 16000000,
    ),
    _SeedCoinSpec(
      id: 'comm_it_2006_torino',
      issuerId: 'it',
      issueYear: 2006,
      mintmark: 'R',
      mintage: 40000000,
    ),
    _SeedCoinSpec(
      id: 'comm_it_2007_tor',
      issuerId: 'it',
      issueYear: 2007,
      mintmark: 'R',
      mintage: 5000000,
    ),
    _SeedCoinSpec(
      id: 'comm_it_2012_ten_years',
      issuerId: 'it',
      issueYear: 2012,
      mintmark: 'R',
      mintage: 15000000,
    ),
    _SeedCoinSpec(
      id: 'comm_it_2012_pascoli',
      issuerId: 'it',
      issueYear: 2012,
      mintmark: 'R',
      mintage: 15000000,
    ),
    _SeedCoinSpec(
      id: 'comm_it_2014_carabinieri',
      issuerId: 'it',
      issueYear: 2014,
      mintmark: 'R',
      mintage: 6500000,
    ),
    _SeedCoinSpec(
      id: 'comm_it_2015_flag',
      issuerId: 'it',
      issueYear: 2015,
      mintmark: 'R',
      mintage: 1000000,
    ),
    _SeedCoinSpec(
      id: 'comm_it_2021_roma',
      issuerId: 'it',
      issueYear: 2021,
      mintmark: 'R',
      mintage: 3000000,
    ),
    _SeedCoinSpec(
      id: 'comm_it_2022_falcone',
      issuerId: 'it',
      issueYear: 2022,
      mintmark: 'R',
      mintage: 3000000,
    ),
    _SeedCoinSpec(
      id: 'comm_it_2022_erasmus',
      issuerId: 'it',
      issueYear: 2022,
      mintmark: 'R',
      mintage: 3000000,
    ),
    _SeedCoinSpec(
      id: 'comm_gr_2004_athens',
      issuerId: 'gr',
      issueYear: 2004,
      mintage: 35000000,
    ),
    _SeedCoinSpec(
      id: 'comm_es_2005_quixote',
      issuerId: 'es',
      issueYear: 2005,
      mintage: 8000000,
    ),
    _SeedCoinSpec(
      id: 'comm_de_2006_holstentor',
      issuerId: 'de',
      issueYear: 2006,
      mintmark: 'A',
      mintage: 6000000,
    ),
    _SeedCoinSpec(
      id: 'comm_de_2007_tor',
      issuerId: 'de',
      issueYear: 2007,
      mintmark: 'A',
      mintage: 6000000,
    ),
    _SeedCoinSpec(
      id: 'comm_fr_2007_tor',
      issuerId: 'fr',
      issueYear: 2007,
      mintage: 9400000,
    ),
    _SeedCoinSpec(
      id: 'comm_fr_2008_presidency',
      issuerId: 'fr',
      issueYear: 2008,
      mintage: 20000000,
    ),
    _SeedCoinSpec(
      id: 'comm_fr_2024_paris',
      issuerId: 'fr',
      issueYear: 2024,
      mintage: 24000000,
    ),
    _SeedCoinSpec(
      id: 'comm_va_2004_foundation',
      issuerId: 'va',
      issueYear: 2004,
      mintage: 85000,
    ),
    _SeedCoinSpec(
      id: 'comm_sm_2004_borghesi',
      issuerId: 'sm',
      issueYear: 2004,
      mintage: 110000,
    ),
    _SeedCoinSpec(
      id: 'comm_mc_2007_grace_kelly',
      issuerId: 'mc',
      issueYear: 2007,
      mintage: 20001,
    ),
  ];

  /// Builds all 120 catalog item companions (100 circulation + 20 commemoratives).
  static List<CatalogItemsCompanion> buildCatalogItems() {
    final items = <CatalogItemsCompanion>[];

    for (final issuerId in _circulationIssuers) {
      final issueYear = issuerId == 'hr' ? 2023 : 2002;
      final defaultMintmark = issuerId == 'it' ? 'R' : null;

      for (final denom in standardDenominations) {
        if (issuerId == 'de' && denom == 200) {
          for (final mintmark in germanMintmarks) {
            final id = 'circ_de_200_${mintmark.toLowerCase()}';
            items.add(
              CatalogItemsCompanion.insert(
                id: id,
                currencySystemId: eurCurrencyId,
                issuerId: issuerId,
                itemKind: Value(CoinItemKind.coin.storageKey),
                denominationMinor: denom,
                denominationLabelKey: 'euro.denom.$denom',
                issueYear: issueYear,
                mintmark: Value(mintmark),
                issueType: EuroIssueType.circulation.storageKey,
                titleKey: 'euro.coin.$id.title',
                descriptionKey: Value('euro.coin.$id.desc'),
                mintage: const Value(5000000),
              ),
            );
          }
          continue;
        }

        final id = 'circ_${issuerId}_$denom';
        items.add(
          CatalogItemsCompanion.insert(
            id: id,
            currencySystemId: eurCurrencyId,
            issuerId: issuerId,
            itemKind: Value(CoinItemKind.coin.storageKey),
            denominationMinor: denom,
            denominationLabelKey: 'euro.denom.$denom',
            issueYear: issueYear,
            mintmark: Value(defaultMintmark),
            issueType: EuroIssueType.circulation.storageKey,
            titleKey: 'euro.coin.$id.title',
            descriptionKey: Value('euro.coin.$id.desc'),
            mintage: Value(_approxCirculationMintage[denom]),
          ),
        );
      }
    }

    for (final comm in _commemoratives) {
      items.add(
        CatalogItemsCompanion.insert(
          id: comm.id,
          currencySystemId: eurCurrencyId,
          issuerId: comm.issuerId,
          itemKind: Value(CoinItemKind.coin.storageKey),
          denominationMinor: 200,
          denominationLabelKey: 'euro.denom.200',
          issueYear: comm.issueYear,
          mintmark: Value(comm.mintmark),
          issueType: EuroIssueType.commemorative2Eur.storageKey,
          titleKey: 'euro.coin.${comm.id}.title',
          descriptionKey: Value('euro.coin.${comm.id}.desc'),
          themeKey: Value('euro.coin.${comm.id}.theme'),
          mintage: Value(comm.mintage),
        ),
      );
    }

    return items;
  }

  /// Idempotently seeds currency systems, issuers, translations, catalog items,
  /// and builds the FTS5 index when empty or newly seeded.
  static Future<void> seedIfEmpty(EuroCoinsDatabase db) async {
    final beforeItemCount = await _countRows(db, 'catalog_items');
    final beforeFtsCount = await _countRows(db, 'catalog_search_fts');

    await db.transaction(() async {
      await db
          .into(db.currencySystems)
          .insert(
            CurrencySystemsCompanion.insert(
              id: eurCurrency.id,
              code: eurCurrency.code,
              nameKey: eurCurrency.nameKey,
              symbol: eurCurrency.symbol,
              minorUnitFactor: eurCurrency.minorUnitFactor,
              era: Value(eurCurrency.era),
            ),
            mode: InsertMode.insertOrIgnore,
          );

      await db.batch((batch) {
        batch.insertAll(
          db.issuers,
          [
            for (final issuer in issuers)
              IssuersCompanion.insert(
                id: issuer.id,
                isoCode: Value(issuer.isoCode),
                nameKey: issuer.nameKey,
                currencySystemId: issuer.currencySystemId,
                authorityKey: Value(issuer.authorityKey),
              ),
          ],
          mode: InsertMode.insertOrIgnore,
        );

        final translationRows = <ItemTranslationsCompanion>[];
        EuroCoinsLocalizationProvider.translationsByLocale.forEach((
          locale,
          entries,
        ) {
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
        batch.insertAll(
          db.itemTranslations,
          translationRows,
          mode: InsertMode.insertOrIgnore,
        );

        batch.insertAll(
          db.catalogItems,
          buildCatalogItems(),
          mode: InsertMode.insertOrIgnore,
        );
      });
    });

    final afterItemCount = await _countRows(db, 'catalog_items');
    if (afterItemCount > beforeItemCount || beforeFtsCount == 0) {
      await db.rebuildAllFts();
    }
  }

  static Future<int> _countRows(EuroCoinsDatabase db, String table) async {
    final row = await db
        .customSelect('SELECT COUNT(*) AS cnt FROM $table')
        .getSingle();
    return row.read<int>('cnt');
  }
}

class _SeedCoinSpec {
  const _SeedCoinSpec({
    required this.id,
    required this.issuerId,
    required this.issueYear,
    this.mintmark,
    this.mintage,
  });

  final String id;
  final String issuerId;
  final int issueYear;
  final String? mintmark;
  final int? mintage;
}
