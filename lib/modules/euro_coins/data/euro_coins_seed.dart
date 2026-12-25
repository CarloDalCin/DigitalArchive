import '../domain/numismatic_models.dart';
import '../l10n/euro_coins_l10n.dart';
import 'euro_coins_catalog_loader.dart';
import 'euro_coins_database.dart';

/// Shared constants and catalog seeding facade for Euro coins.
///
/// The full versioned coin catalog now lives in
/// `assets/catalogs/euro_coins_catalog.json` and is synced by
/// [EuroCoinsCatalogLoader].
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

  /// All 24 Euro issuer IDs (20 Eurozone countries + 4 microstates).
  static const List<String> issuersIds = [
    'at',
    'be',
    'cy',
    'de',
    'ee',
    'es',
    'fi',
    'fr',
    'gr',
    'hr',
    'ie',
    'it',
    'lt',
    'lu',
    'lv',
    'mt',
    'nl',
    'pt',
    'si',
    'sk',
    'ad',
    'mc',
    'sm',
    'va',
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

  /// Loads and idempotently syncs the versioned JSON catalog into [db].
  static Future<EuroCoinsCatalogData> seedIfEmpty(
    EuroCoinsDatabase db, {
    EuroCoinsLocalizationProvider? localization,
    EuroCoinsCatalogData? catalogOverride,
    String? catalogJsonOverride,
    String assetPath = EuroCoinsCatalogLoader.defaultAssetPath,
  }) async {
    final l10n = localization ?? EuroCoinsLocalizationProvider();
    final catalog =
        catalogOverride ??
        (catalogJsonOverride != null
            ? EuroCoinsCatalogLoader.loadFromJsonString(catalogJsonOverride)
            : await EuroCoinsCatalogLoader.loadFromAsset(assetPath: assetPath));
    await EuroCoinsCatalogLoader.syncCatalog(
      db: db,
      catalog: catalog,
      localization: l10n,
    );
    return catalog;
  }
}
