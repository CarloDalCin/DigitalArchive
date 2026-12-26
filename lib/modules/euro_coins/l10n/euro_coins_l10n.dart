import 'dart:ui';

import '../../../core/localization/module_localization.dart';

/// Federated localization provider for the Euro Coins collection module.
///
/// Supplies complete English (`en`) and Italian (`it`) UI, schema, filter, sort,
/// scanner, setting, currency, and issuer translations. Item-specific catalog
/// translations (titles, descriptions, themes) live in
/// `assets/catalogs/euro_coins_catalog.json` and are registered at runtime when
/// the catalog is synced via `EuroCoinsCatalogLoader.syncCatalog`.
class EuroCoinsLocalizationProvider extends MapModuleLocalizationProvider {
  EuroCoinsLocalizationProvider()
    : super(
        baseLocale: const Locale('en'),
        initialTranslations: {
          const Locale('en'): enTranslations,
          const Locale('it'): itTranslations,
        },
      );

  static const Map<String, Map<String, String>> translationsByLocale = {
    'en': enTranslations,
    'it': itTranslations,
  };

  static const Map<String, String> enTranslations = {
    // Module metadata
    'euro.module.title': 'Euro Coins',
    'euro.module.description':
        'Eurozone and microstate circulation series and 2€ commemorative coins.',

    // Field labels
    'euro.field.issuer': 'Issuer',
    'euro.field.denomination': 'Denomination',
    'euro.field.year': 'Issue Year',
    'euro.field.issue_type': 'Issue Type',
    'euro.field.mintmark': 'Mintmark',
    'euro.field.theme': 'Theme',
    'euro.field.mintage': 'Mintage',
    'euro.field.description': 'Description',
    'euro.field.currency': 'Currency',

    // Field groups
    'euro.group.identification': 'Identification',
    'euro.group.details': 'Details',

    // Filter labels
    'euro.filter.issuer': 'Issuer',
    'euro.filter.denomination': 'Denomination',
    'euro.filter.issue_type': 'Issue Type',
    'euro.filter.year': 'Issue Year',
    'euro.filter.mintmark': 'Mintmark',
    'euro.filter.ownership': 'Ownership',

    // Sort options
    'euro.sort.issuer': 'Issuer',
    'euro.sort.denomination': 'Denomination',
    'euro.sort.year': 'Issue Year',
    'euro.sort.title': 'Title',
    'euro.sort.ownership': 'Ownership',

    // Issue types
    'euro.issue_type.circulation': 'Circulation',
    'euro.issue_type.commemorative_2eur': '2€ Commemorative',

    // Currencies
    'euro.currency.eur': 'Euro',
    'euro.currency.usd': 'US Dollar',
    'euro.currency.gbp': 'British Pound',
    'euro.currency.chf': 'Swiss Franc',

    // Denominations
    'euro.denom.1': '1 cent',
    'euro.denom.2': '2 cent',
    'euro.denom.5': '5 cent',
    'euro.denom.10': '10 cent',
    'euro.denom.20': '20 cent',
    'euro.denom.50': '50 cent',
    'euro.denom.100': '1 €',
    'euro.denom.200': '2 €',

    // All 24 Euro issuers (20 Eurozone + 4 microstates)
    'euro.issuer.at': 'Austria',
    'euro.issuer.be': 'Belgium',
    'euro.issuer.cy': 'Cyprus',
    'euro.issuer.de': 'Germany',
    'euro.issuer.ee': 'Estonia',
    'euro.issuer.es': 'Spain',
    'euro.issuer.fi': 'Finland',
    'euro.issuer.fr': 'France',
    'euro.issuer.gr': 'Greece',
    'euro.issuer.hr': 'Croatia',
    'euro.issuer.ie': 'Ireland',
    'euro.issuer.it': 'Italy',
    'euro.issuer.lt': 'Lithuania',
    'euro.issuer.lu': 'Luxembourg',
    'euro.issuer.lv': 'Latvia',
    'euro.issuer.mt': 'Malta',
    'euro.issuer.nl': 'Netherlands',
    'euro.issuer.pt': 'Portugal',
    'euro.issuer.si': 'Slovenia',
    'euro.issuer.sk': 'Slovakia',
    'euro.issuer.ad': 'Andorra',
    'euro.issuer.mc': 'Monaco',
    'euro.issuer.sm': 'San Marino',
    'euro.issuer.va': 'Vatican City',

    // Mintmarks
    'euro.mintmark.A': 'A (Berlin)',
    'euro.mintmark.D': 'D (Munich)',
    'euro.mintmark.F': 'F (Stuttgart)',
    'euro.mintmark.G': 'G (Karlsruhe)',
    'euro.mintmark.J': 'J (Hamburg)',
    'euro.mintmark.R': 'R (Rome)',
    'euro.mintmark.P': 'P (Netherlands)',
    'euro.mintmark.U': 'U (France)',

    // Scanner
    'euro.scanner.ml_inactive_notice':
        'Automatic ML recognition is not yet active. Your photo is saved — select issuer, denomination, year or mintmark below to match your coin.',

    // Settings
    'euro.setting.require_reverse_photo': 'Require reverse photo',
    'euro.setting.require_reverse_photo_desc':
        'Ask for both obverse and reverse photos during assisted coin scanning.',
    'euro.setting.show_deprecated_items': 'Show deprecated catalog items',
    'euro.setting.show_deprecated_items_desc':
        'Display retired catalog entries even when you have not recorded ownership, notes, or photos.',
    'euro.setting.default_currency': 'Default purchase currency',
    'euro.setting.default_currency_desc':
        'Preferred currency code used when recording coin acquisition prices.',
    'euro.setting.collection_mode': 'Collection mode',
    'euro.setting.collection_mode_desc':
        'Choose whether completion counts base types per country, year/series changes, or German mintmarks (A, D, F, G, J).',
    'euro.collection_mode.by_type_country': 'Type / Country',
    'euro.collection_mode.by_year_series': 'Year / Series',
    'euro.collection_mode.with_german_mints': 'With German mints (A–J)',
  };

  static const Map<String, String> itTranslations = {
    // Module metadata
    'euro.module.title': 'Monete Euro',
    'euro.module.description':
        'Serie di circolazione e monete commemorative da 2€ dell’Eurozona e dei microstati.',

    // Field labels
    'euro.field.issuer': 'Emittente',
    'euro.field.denomination': 'Taglio',
    'euro.field.year': 'Anno di emissione',
    'euro.field.issue_type': 'Tipo di emissione',
    'euro.field.mintmark': 'Segno di zecca',
    'euro.field.theme': 'Tema',
    'euro.field.mintage': 'Tiratura',
    'euro.field.description': 'Descrizione',
    'euro.field.currency': 'Valuta',

    // Field groups
    'euro.group.identification': 'Identificazione',
    'euro.group.details': 'Dettagli',

    // Filter labels
    'euro.filter.issuer': 'Emittente',
    'euro.filter.denomination': 'Taglio',
    'euro.filter.issue_type': 'Tipo di emissione',
    'euro.filter.year': 'Anno di emissione',
    'euro.filter.mintmark': 'Segno di zecca',
    'euro.filter.ownership': 'Possesso',

    // Sort options
    'euro.sort.issuer': 'Emittente',
    'euro.sort.denomination': 'Taglio',
    'euro.sort.year': 'Anno',
    'euro.sort.title': 'Titolo',
    'euro.sort.ownership': 'Possesso',

    // Issue types
    'euro.issue_type.circulation': 'Circolazione',
    'euro.issue_type.commemorative_2eur': 'Commemorativa 2€',

    // Currencies
    'euro.currency.eur': 'Euro',
    'euro.currency.usd': 'Dollaro statunitense',
    'euro.currency.gbp': 'Sterlina britannica',
    'euro.currency.chf': 'Franco svizzero',

    // Denominations
    'euro.denom.1': '1 cent',
    'euro.denom.2': '2 cent',
    'euro.denom.5': '5 cent',
    'euro.denom.10': '10 cent',
    'euro.denom.20': '20 cent',
    'euro.denom.50': '50 cent',
    'euro.denom.100': '1 €',
    'euro.denom.200': '2 €',

    // All 24 Euro issuers (20 Eurozone + 4 microstates)
    'euro.issuer.at': 'Austria',
    'euro.issuer.be': 'Belgio',
    'euro.issuer.cy': 'Cipro',
    'euro.issuer.de': 'Germania',
    'euro.issuer.ee': 'Estonia',
    'euro.issuer.es': 'Spagna',
    'euro.issuer.fi': 'Finlandia',
    'euro.issuer.fr': 'Francia',
    'euro.issuer.gr': 'Grecia',
    'euro.issuer.hr': 'Croazia',
    'euro.issuer.ie': 'Irlanda',
    'euro.issuer.it': 'Italia',
    'euro.issuer.lt': 'Lituania',
    'euro.issuer.lu': 'Lussemburgo',
    'euro.issuer.lv': 'Lettonia',
    'euro.issuer.mt': 'Malta',
    'euro.issuer.nl': 'Paesi Bassi',
    'euro.issuer.pt': 'Portogallo',
    'euro.issuer.si': 'Slovenia',
    'euro.issuer.sk': 'Slovacchia',
    'euro.issuer.ad': 'Andorra',
    'euro.issuer.mc': 'Monaco',
    'euro.issuer.sm': 'San Marino',
    'euro.issuer.va': 'Città del Vaticano',

    // Mintmarks
    'euro.mintmark.A': 'A (Berlino)',
    'euro.mintmark.D': 'D (Monaco di Baviera)',
    'euro.mintmark.F': 'F (Stoccarda)',
    'euro.mintmark.G': 'G (Karlsruhe)',
    'euro.mintmark.J': 'J (Amburgo)',
    'euro.mintmark.R': 'R (Roma)',
    'euro.mintmark.P': 'P (Paesi Bassi)',
    'euro.mintmark.U': 'U (Francia)',

    // Scanner
    'euro.scanner.ml_inactive_notice':
        'Il riconoscimento automatico ML non è ancora attivo. La foto è stata salvata: seleziona emittente, taglio, anno o segno di zecca qui sotto per abbinare la moneta.',

    // Settings
    'euro.setting.require_reverse_photo': 'Richiedi foto del rovescio',
    'euro.setting.require_reverse_photo_desc':
        'Richiede sia la foto del dritto sia quella del rovescio durante la scansione assistita.',
    'euro.setting.show_deprecated_items': 'Mostra voci di catalogo obsolete',
    'euro.setting.show_deprecated_items_desc':
        'Visualizza anche le voci ritirate dal catalogo prive di possesso, note o foto salvate.',
    'euro.setting.default_currency': 'Valuta predefinita d’acquisto',
    'euro.setting.default_currency_desc':
        'Codice valuta predefinito per registrare il prezzo di acquisizione delle monete.',
    'euro.setting.collection_mode': 'Modalità collezione',
    'euro.setting.collection_mode_desc':
        'Scegli se calcolare il completamento per tipo/paese, includendo cambi di serie/anno o anche le zecche tedesche (A, D, F, G, J).',
    'euro.collection_mode.by_type_country': 'Tipo / Paese',
    'euro.collection_mode.by_year_series': 'Anno / Serie',
    'euro.collection_mode.with_german_mints': 'Con zecche tedesche (A–J)',
  };
}
