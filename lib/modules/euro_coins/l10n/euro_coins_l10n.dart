import 'dart:ui';

import '../../../core/localization/module_localization.dart';

/// Federated localization provider for the Euro Coins collection module.
///
/// Supplies complete English (`en`) and Italian (`it`) translations and serves
/// as the single source of truth used to populate `item_translations` on seed.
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

    // Currency
    'euro.currency.eur': 'Euro',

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

    // Circulation — Italy (IT)
    'euro.coin.circ_it_1.title': 'Italy 1 cent — Castel del Monte',
    'euro.coin.circ_it_1.desc':
        '13th-century octagonal citadel in Andria, Apulia, built by Emperor Frederick II.',
    'euro.coin.circ_it_2.title': 'Italy 2 cent — Mole Antonelliana',
    'euro.coin.circ_it_2.desc':
        'Iconic landmark tower in Turin designed by Alessandro Antonelli.',
    'euro.coin.circ_it_5.title': 'Italy 5 cent — Colosseum',
    'euro.coin.circ_it_5.desc':
        'The Flavian Amphitheatre in Rome, begun by Emperor Vespasian in AD 72.',
    'euro.coin.circ_it_10.title': 'Italy 10 cent — Birth of Venus',
    'euro.coin.circ_it_10.desc':
        'Detail of Sandro Botticelli’s Renaissance masterpiece kept at the Uffizi.',
    'euro.coin.circ_it_20.title':
        'Italy 20 cent — Unique Forms of Continuity in Space',
    'euro.coin.circ_it_20.desc':
        'Futurist sculpture created by Umberto Boccioni in 1913.',
    'euro.coin.circ_it_50.title': 'Italy 50 cent — Marcus Aurelius',
    'euro.coin.circ_it_50.desc':
        'Equestrian statue of Emperor Marcus Aurelius on Michelangelo’s Piazza del Campidoglio.',
    'euro.coin.circ_it_100.title': 'Italy 1 € — Vitruvian Man',
    'euro.coin.circ_it_100.desc':
        'Leonardo da Vinci’s renowned study of human proportions.',
    'euro.coin.circ_it_200.title': 'Italy 2 € — Dante Alighieri',
    'euro.coin.circ_it_200.desc':
        'Portrait of poet Dante Alighieri after Raphael’s fresco in the Vatican.',

    // Circulation — Germany (DE)
    'euro.coin.circ_de_1.title': 'Germany 1 cent — Oak Twig',
    'euro.coin.circ_de_1.desc':
        'Traditional German oak twig motif recalling the former pfennig coins.',
    'euro.coin.circ_de_2.title': 'Germany 2 cent — Oak Twig',
    'euro.coin.circ_de_2.desc':
        'Traditional German oak twig motif recalling the former pfennig coins.',
    'euro.coin.circ_de_5.title': 'Germany 5 cent — Oak Twig',
    'euro.coin.circ_de_5.desc':
        'Traditional German oak twig motif recalling the former pfennig coins.',
    'euro.coin.circ_de_10.title': 'Germany 10 cent — Brandenburg Gate',
    'euro.coin.circ_de_10.desc':
        'Berlin’s Brandenburg Gate symbolizing German division and reunification.',
    'euro.coin.circ_de_20.title': 'Germany 20 cent — Brandenburg Gate',
    'euro.coin.circ_de_20.desc':
        'Berlin’s Brandenburg Gate symbolizing German division and reunification.',
    'euro.coin.circ_de_50.title': 'Germany 50 cent — Brandenburg Gate',
    'euro.coin.circ_de_50.desc':
        'Berlin’s Brandenburg Gate symbolizing German division and reunification.',
    'euro.coin.circ_de_100.title': 'Germany 1 € — Federal Eagle',
    'euro.coin.circ_de_100.desc':
        'The Bundesadler, traditional symbol of German sovereignty.',
    'euro.coin.circ_de_200_a.title': 'Germany 2 € (A) — Federal Eagle',
    'euro.coin.circ_de_200_a.desc':
        'Federal Eagle national side struck at the Berlin Mint (mintmark A).',
    'euro.coin.circ_de_200_d.title': 'Germany 2 € (D) — Federal Eagle',
    'euro.coin.circ_de_200_d.desc':
        'Federal Eagle national side struck at the Munich Mint (mintmark D).',
    'euro.coin.circ_de_200_f.title': 'Germany 2 € (F) — Federal Eagle',
    'euro.coin.circ_de_200_f.desc':
        'Federal Eagle national side struck at the Stuttgart Mint (mintmark F).',
    'euro.coin.circ_de_200_g.title': 'Germany 2 € (G) — Federal Eagle',
    'euro.coin.circ_de_200_g.desc':
        'Federal Eagle national side struck at the Karlsruhe Mint (mintmark G).',
    'euro.coin.circ_de_200_j.title': 'Germany 2 € (J) — Federal Eagle',
    'euro.coin.circ_de_200_j.desc':
        'Federal Eagle national side struck at the Hamburg Mint (mintmark J).',

    // Circulation — France (FR)
    'euro.coin.circ_fr_1.title': 'France 1 cent — Marianne',
    'euro.coin.circ_fr_1.desc':
        'Young Marianne symbolizing a solid and lasting Europe.',
    'euro.coin.circ_fr_2.title': 'France 2 cent — Marianne',
    'euro.coin.circ_fr_2.desc':
        'Young Marianne symbolizing a solid and lasting Europe.',
    'euro.coin.circ_fr_5.title': 'France 5 cent — Marianne',
    'euro.coin.circ_fr_5.desc':
        'Young Marianne symbolizing a solid and lasting Europe.',
    'euro.coin.circ_fr_10.title': 'France 10 cent — The Sower',
    'euro.coin.circ_fr_10.desc':
        'Modern interpretation of Oscar Roty’s classic French sower motif.',
    'euro.coin.circ_fr_20.title': 'France 20 cent — The Sower',
    'euro.coin.circ_fr_20.desc':
        'Modern interpretation of Oscar Roty’s classic French sower motif.',
    'euro.coin.circ_fr_50.title': 'France 50 cent — The Sower',
    'euro.coin.circ_fr_50.desc':
        'Modern interpretation of Oscar Roty’s classic French sower motif.',
    'euro.coin.circ_fr_100.title': 'France 1 € — Tree of Life',
    'euro.coin.circ_fr_100.desc':
        'Stylized tree framed inside a hexagon with the motto Liberté, Égalité, Fraternité.',
    'euro.coin.circ_fr_200.title': 'France 2 € — Tree of Life',
    'euro.coin.circ_fr_200.desc':
        'Stylized tree framed inside a hexagon with the motto Liberté, Égalité, Fraternité.',

    // Circulation — Spain (ES)
    'euro.coin.circ_es_1.title': 'Spain 1 cent — Santiago Cathedral',
    'euro.coin.circ_es_1.desc':
        'Obradoiro facade of the Cathedral of Santiago de Compostela.',
    'euro.coin.circ_es_2.title': 'Spain 2 cent — Santiago Cathedral',
    'euro.coin.circ_es_2.desc':
        'Obradoiro facade of the Cathedral of Santiago de Compostela.',
    'euro.coin.circ_es_5.title': 'Spain 5 cent — Santiago Cathedral',
    'euro.coin.circ_es_5.desc':
        'Obradoiro facade of the Cathedral of Santiago de Compostela.',
    'euro.coin.circ_es_10.title': 'Spain 10 cent — Miguel de Cervantes',
    'euro.coin.circ_es_10.desc':
        'Portrait of Miguel de Cervantes, father of Spanish literature.',
    'euro.coin.circ_es_20.title': 'Spain 20 cent — Miguel de Cervantes',
    'euro.coin.circ_es_20.desc':
        'Portrait of Miguel de Cervantes, father of Spanish literature.',
    'euro.coin.circ_es_50.title': 'Spain 50 cent — Miguel de Cervantes',
    'euro.coin.circ_es_50.desc':
        'Portrait of Miguel de Cervantes, father of Spanish literature.',
    'euro.coin.circ_es_100.title': 'Spain 1 € — King Juan Carlos I',
    'euro.coin.circ_es_100.desc':
        'First series effigy of King Juan Carlos I of Spain.',
    'euro.coin.circ_es_200.title': 'Spain 2 € — King Juan Carlos I',
    'euro.coin.circ_es_200.desc':
        'First series effigy of King Juan Carlos I of Spain.',

    // Circulation — Austria (AT)
    'euro.coin.circ_at_1.title': 'Austria 1 cent — Alpine Gentian',
    'euro.coin.circ_at_1.desc':
        'Alpine gentian flower representing Austrian environmental awareness.',
    'euro.coin.circ_at_2.title': 'Austria 2 cent — Edelweiss',
    'euro.coin.circ_at_2.desc':
        'Edelweiss flower symbolizing the Austrian Alps.',
    'euro.coin.circ_at_5.title': 'Austria 5 cent — Alpine Primrose',
    'euro.coin.circ_at_5.desc':
        'Alpine primrose representing duty toward environmental protection.',
    'euro.coin.circ_at_10.title': 'Austria 10 cent — St. Stephen’s Cathedral',
    'euro.coin.circ_at_10.desc':
        'Gothic St. Stephen’s Cathedral (Stephansdom) in Vienna.',
    'euro.coin.circ_at_20.title': 'Austria 20 cent — Belvedere Palace',
    'euro.coin.circ_at_20.desc':
        'Baroque Belvedere Palace, site of the 1955 Austrian State Treaty.',
    'euro.coin.circ_at_50.title': 'Austria 50 cent — Secession Building',
    'euro.coin.circ_at_50.desc':
        'Vienna Secession exhibition hall symbolizing Art Nouveau.',
    'euro.coin.circ_at_100.title': 'Austria 1 € — Wolfgang Amadeus Mozart',
    'euro.coin.circ_at_100.desc':
        'Portrait of composer Wolfgang Amadeus Mozart honoring Austria’s musical heritage.',
    'euro.coin.circ_at_200.title': 'Austria 2 € — Bertha von Suttner',
    'euro.coin.circ_at_200.desc':
        'Portrait of Nobel Peace Prize laureate Bertha von Suttner.',

    // Circulation — Netherlands (NL)
    'euro.coin.circ_nl_1.title': 'Netherlands 1 cent — Queen Beatrix',
    'euro.coin.circ_nl_1.desc':
        'First series portrait of Queen Beatrix of the Netherlands.',
    'euro.coin.circ_nl_2.title': 'Netherlands 2 cent — Queen Beatrix',
    'euro.coin.circ_nl_2.desc':
        'First series portrait of Queen Beatrix of the Netherlands.',
    'euro.coin.circ_nl_5.title': 'Netherlands 5 cent — Queen Beatrix',
    'euro.coin.circ_nl_5.desc':
        'First series portrait of Queen Beatrix of the Netherlands.',
    'euro.coin.circ_nl_10.title': 'Netherlands 10 cent — Queen Beatrix',
    'euro.coin.circ_nl_10.desc':
        'First series portrait of Queen Beatrix of the Netherlands.',
    'euro.coin.circ_nl_20.title': 'Netherlands 20 cent — Queen Beatrix',
    'euro.coin.circ_nl_20.desc':
        'First series portrait of Queen Beatrix of the Netherlands.',
    'euro.coin.circ_nl_50.title': 'Netherlands 50 cent — Queen Beatrix',
    'euro.coin.circ_nl_50.desc':
        'First series portrait of Queen Beatrix of the Netherlands.',
    'euro.coin.circ_nl_100.title': 'Netherlands 1 € — Queen Beatrix',
    'euro.coin.circ_nl_100.desc':
        'First series portrait of Queen Beatrix of the Netherlands.',
    'euro.coin.circ_nl_200.title': 'Netherlands 2 € — Queen Beatrix',
    'euro.coin.circ_nl_200.desc':
        'First series portrait of Queen Beatrix of the Netherlands.',

    // Circulation — Belgium (BE)
    'euro.coin.circ_be_1.title': 'Belgium 1 cent — King Albert II',
    'euro.coin.circ_be_1.desc':
        'First series effigy and royal monogram of King Albert II.',
    'euro.coin.circ_be_2.title': 'Belgium 2 cent — King Albert II',
    'euro.coin.circ_be_2.desc':
        'First series effigy and royal monogram of King Albert II.',
    'euro.coin.circ_be_5.title': 'Belgium 5 cent — King Albert II',
    'euro.coin.circ_be_5.desc':
        'First series effigy and royal monogram of King Albert II.',
    'euro.coin.circ_be_10.title': 'Belgium 10 cent — King Albert II',
    'euro.coin.circ_be_10.desc':
        'First series effigy and royal monogram of King Albert II.',
    'euro.coin.circ_be_20.title': 'Belgium 20 cent — King Albert II',
    'euro.coin.circ_be_20.desc':
        'First series effigy and royal monogram of King Albert II.',
    'euro.coin.circ_be_50.title': 'Belgium 50 cent — King Albert II',
    'euro.coin.circ_be_50.desc':
        'First series effigy and royal monogram of King Albert II.',
    'euro.coin.circ_be_100.title': 'Belgium 1 € — King Albert II',
    'euro.coin.circ_be_100.desc':
        'First series effigy and royal monogram of King Albert II.',
    'euro.coin.circ_be_200.title': 'Belgium 2 € — King Albert II',
    'euro.coin.circ_be_200.desc':
        'First series effigy and royal monogram of King Albert II.',

    // Circulation — Portugal (PT)
    'euro.coin.circ_pt_1.title': 'Portugal 1 cent — Royal Seal of 1134',
    'euro.coin.circ_pt_1.desc':
        'First royal seal of King Afonso Henriques dated 1134.',
    'euro.coin.circ_pt_2.title': 'Portugal 2 cent — Royal Seal of 1134',
    'euro.coin.circ_pt_2.desc':
        'First royal seal of King Afonso Henriques dated 1134.',
    'euro.coin.circ_pt_5.title': 'Portugal 5 cent — Royal Seal of 1134',
    'euro.coin.circ_pt_5.desc':
        'First royal seal of King Afonso Henriques dated 1134.',
    'euro.coin.circ_pt_10.title': 'Portugal 10 cent — Royal Seal of 1142',
    'euro.coin.circ_pt_10.desc':
        'Royal seal of 1142 encircled by Portugal’s castles and shields.',
    'euro.coin.circ_pt_20.title': 'Portugal 20 cent — Royal Seal of 1142',
    'euro.coin.circ_pt_20.desc':
        'Royal seal of 1142 encircled by Portugal’s castles and shields.',
    'euro.coin.circ_pt_50.title': 'Portugal 50 cent — Royal Seal of 1142',
    'euro.coin.circ_pt_50.desc':
        'Royal seal of 1142 encircled by Portugal’s castles and shields.',
    'euro.coin.circ_pt_100.title': 'Portugal 1 € — Royal Seal of 1144',
    'euro.coin.circ_pt_100.desc':
        'Royal seal of 1144 framed by seven castles and five shields.',
    'euro.coin.circ_pt_200.title': 'Portugal 2 € — Royal Seal of 1144',
    'euro.coin.circ_pt_200.desc':
        'Royal seal of 1144 framed by seven castles and five shields.',

    // Circulation — Ireland (IE)
    'euro.coin.circ_ie_1.title': 'Ireland 1 cent — Celtic Harp',
    'euro.coin.circ_ie_1.desc':
        'Traditional Irish Celtic harp accompanied by the name Éire.',
    'euro.coin.circ_ie_2.title': 'Ireland 2 cent — Celtic Harp',
    'euro.coin.circ_ie_2.desc':
        'Traditional Irish Celtic harp accompanied by the name Éire.',
    'euro.coin.circ_ie_5.title': 'Ireland 5 cent — Celtic Harp',
    'euro.coin.circ_ie_5.desc':
        'Traditional Irish Celtic harp accompanied by the name Éire.',
    'euro.coin.circ_ie_10.title': 'Ireland 10 cent — Celtic Harp',
    'euro.coin.circ_ie_10.desc':
        'Traditional Irish Celtic harp accompanied by the name Éire.',
    'euro.coin.circ_ie_20.title': 'Ireland 20 cent — Celtic Harp',
    'euro.coin.circ_ie_20.desc':
        'Traditional Irish Celtic harp accompanied by the name Éire.',
    'euro.coin.circ_ie_50.title': 'Ireland 50 cent — Celtic Harp',
    'euro.coin.circ_ie_50.desc':
        'Traditional Irish Celtic harp accompanied by the name Éire.',
    'euro.coin.circ_ie_100.title': 'Ireland 1 € — Celtic Harp',
    'euro.coin.circ_ie_100.desc':
        'Traditional Irish Celtic harp accompanied by the name Éire.',
    'euro.coin.circ_ie_200.title': 'Ireland 2 € — Celtic Harp',
    'euro.coin.circ_ie_200.desc':
        'Traditional Irish Celtic harp accompanied by the name Éire.',

    // Circulation — Greece (GR)
    'euro.coin.circ_gr_1.title': 'Greece 1 cent — Athenian Trireme',
    'euro.coin.circ_gr_1.desc':
        'Ancient Athenian trireme warship from the 5th century BC.',
    'euro.coin.circ_gr_2.title': 'Greece 2 cent — Corvette',
    'euro.coin.circ_gr_2.desc':
        'Corvette sailing ship from the 1821 Greek War of Independence.',
    'euro.coin.circ_gr_5.title': 'Greece 5 cent — Modern Tanker',
    'euro.coin.circ_gr_5.desc':
        'Modern sea-going tanker reflecting Greece’s maritime heritage.',
    'euro.coin.circ_gr_10.title': 'Greece 10 cent — Rigas Fereos',
    'euro.coin.circ_gr_10.desc':
        'Portrait of poet and visionary Rigas Fereos (Velestinlis).',
    'euro.coin.circ_gr_20.title': 'Greece 20 cent — Ioannis Capodistrias',
    'euro.coin.circ_gr_20.desc':
        'Portrait of statesman Ioannis Capodistrias, first Governor of Greece.',
    'euro.coin.circ_gr_50.title': 'Greece 50 cent — Eleftherios Venizelos',
    'euro.coin.circ_gr_50.desc':
        'Portrait of Greek statesman Eleftherios Venizelos.',
    'euro.coin.circ_gr_100.title': 'Greece 1 € — Athenian Owl',
    'euro.coin.circ_gr_100.desc':
        'Owl motif adapted from the ancient Athenian 4-drachma coin.',
    'euro.coin.circ_gr_200.title': 'Greece 2 € — Abduction of Europa',
    'euro.coin.circ_gr_200.desc':
        'Europa carried by Zeus in the form of a bull, after a Spartan mosaic.',

    // Circulation — Finland (FI)
    'euro.coin.circ_fi_1.title': 'Finland 1 cent — Heraldic Lion',
    'euro.coin.circ_fi_1.desc':
        'Finland’s heraldic lion designed by sculptor Heikki Häiväoja.',
    'euro.coin.circ_fi_2.title': 'Finland 2 cent — Heraldic Lion',
    'euro.coin.circ_fi_2.desc':
        'Finland’s heraldic lion designed by sculptor Heikki Häiväoja.',
    'euro.coin.circ_fi_5.title': 'Finland 5 cent — Heraldic Lion',
    'euro.coin.circ_fi_5.desc':
        'Finland’s heraldic lion designed by sculptor Heikki Häiväoja.',
    'euro.coin.circ_fi_10.title': 'Finland 10 cent — Heraldic Lion',
    'euro.coin.circ_fi_10.desc':
        'Finland’s heraldic lion designed by sculptor Heikki Häiväoja.',
    'euro.coin.circ_fi_20.title': 'Finland 20 cent — Heraldic Lion',
    'euro.coin.circ_fi_20.desc':
        'Finland’s heraldic lion designed by sculptor Heikki Häiväoja.',
    'euro.coin.circ_fi_50.title': 'Finland 50 cent — Heraldic Lion',
    'euro.coin.circ_fi_50.desc':
        'Finland’s heraldic lion designed by sculptor Heikki Häiväoja.',
    'euro.coin.circ_fi_100.title': 'Finland 1 € — Two Flying Swans',
    'euro.coin.circ_fi_100.desc':
        'Whooper swans flying over a Finnish lake landscape.',
    'euro.coin.circ_fi_200.title': 'Finland 2 € — Cloudberry',
    'euro.coin.circ_fi_200.desc':
        'Cloudberry berries and blossoms symbolizing northern Finland.',

    // Circulation — Croatia (HR)
    'euro.coin.circ_hr_1.title': 'Croatia 1 cent — Glagolitic Ligature',
    'euro.coin.circ_hr_1.desc':
        'Glagolitic script letters HR on a subtle checkerboard background.',
    'euro.coin.circ_hr_2.title': 'Croatia 2 cent — Glagolitic Ligature',
    'euro.coin.circ_hr_2.desc':
        'Glagolitic script letters HR on a subtle checkerboard background.',
    'euro.coin.circ_hr_5.title': 'Croatia 5 cent — Glagolitic Ligature',
    'euro.coin.circ_hr_5.desc':
        'Glagolitic script letters HR on a subtle checkerboard background.',
    'euro.coin.circ_hr_10.title': 'Croatia 10 cent — Nikola Tesla',
    'euro.coin.circ_hr_10.desc':
        'Portrait of inventor Nikola Tesla surrounded by electromagnetic lines.',
    'euro.coin.circ_hr_20.title': 'Croatia 20 cent — Nikola Tesla',
    'euro.coin.circ_hr_20.desc':
        'Portrait of inventor Nikola Tesla surrounded by electromagnetic lines.',
    'euro.coin.circ_hr_50.title': 'Croatia 50 cent — Nikola Tesla',
    'euro.coin.circ_hr_50.desc':
        'Portrait of inventor Nikola Tesla surrounded by electromagnetic lines.',
    'euro.coin.circ_hr_100.title': 'Croatia 1 € — Pine Marten',
    'euro.coin.circ_hr_100.desc':
        'Pine marten (kuna) honoring Croatia’s former national currency.',
    'euro.coin.circ_hr_200.title': 'Croatia 2 € — Map of Croatia',
    'euro.coin.circ_hr_200.desc':
        'Geographical outline of Croatia with Gundulić’s verse on liberty on the edge.',

    // Commemorative 2€ coins (20 total)
    'euro.coin.comm_it_2004_wfp.title':
        'Italy 2004 — World Food Programme',
    'euro.coin.comm_it_2004_wfp.theme': '50th Anniversary of WFP',
    'euro.coin.comm_it_2004_wfp.desc':
        'Commemorates the fifth decade of the UN World Food Programme with ears of corn, maize, and rice.',

    'euro.coin.comm_it_2006_torino.title':
        'Italy 2006 — Turin Winter Olympics',
    'euro.coin.comm_it_2006_torino.theme': 'XX Olympic Winter Games Torino 2006',
    'euro.coin.comm_it_2006_torino.desc':
        'Features a downhill skier and the Mole Antonelliana celebrating the 2006 Winter Games.',

    'euro.coin.comm_it_2007_tor.title':
        'Italy 2007 — Treaty of Rome (50th Anniversary)',
    'euro.coin.comm_it_2007_tor.theme': '50 Years of the Treaty of Rome',
    'euro.coin.comm_it_2007_tor.desc':
        'First common Eurozone issue depicting the Treaty signed in 1957 over the Campidoglio paving.',

    'euro.coin.comm_it_2012_ten_years.title':
        'Italy 2012 — 10 Years of the Euro',
    'euro.coin.comm_it_2012_ten_years.theme': '10th Anniversary of Euro Cash',
    'euro.coin.comm_it_2012_ten_years.desc':
        'Common issue showing the Euro at the centre of citizens, trade, industry, and energy.',

    'euro.coin.comm_it_2012_pascoli.title':
        'Italy 2012 — Giovanni Pascoli',
    'euro.coin.comm_it_2012_pascoli.theme': 'Centenary of Giovanni Pascoli’s Death',
    'euro.coin.comm_it_2012_pascoli.desc':
        'Portrait of Italian poet Giovanni Pascoli marking 100 years since his passing.',

    'euro.coin.comm_it_2014_carabinieri.title':
        'Italy 2014 — Carabinieri 200th Anniversary',
    'euro.coin.comm_it_2014_carabinieri.theme': 'Bicentenary of the Arma dei Carabinieri',
    'euro.coin.comm_it_2014_carabinieri.desc':
        'Reinterprets Antonio Berti’s sculpture Pattuglia di Carabinieri nella tormenta.',

    'euro.coin.comm_it_2015_flag.title':
        'Italy 2015 — 30 Years of the EU Flag',
    'euro.coin.comm_it_2015_flag.theme': '30th Anniversary of the European Flag',
    'euro.coin.comm_it_2015_flag.desc':
        'Common issue showing twelve stylized figures united around the European flag.',

    'euro.coin.comm_it_2021_roma.title':
        'Italy 2021 — Rome Capital 150th Anniversary',
    'euro.coin.comm_it_2021_roma.theme': '150 Years of Roma Capitale',
    'euro.coin.comm_it_2021_roma.desc':
        'Depicts the goddess Dea Roma after Angelo Zanelli’s sculpture at the Altare della Patria.',

    'euro.coin.comm_it_2022_falcone.title':
        'Italy 2022 — Falcone and Borsellino',
    'euro.coin.comm_it_2022_falcone.theme':
        '30th Anniversary of Giovanni Falcone & Paolo Borsellino',
    'euro.coin.comm_it_2022_falcone.desc':
        'Double portrait honoring magistrates Giovanni Falcone and Paolo Borsellino.',

    'euro.coin.comm_it_2022_erasmus.title':
        'Italy 2022 — Erasmus Programme (35th Anniversary)',
    'euro.coin.comm_it_2022_erasmus.theme': '35 Years of Erasmus',
    'euro.coin.comm_it_2022_erasmus.desc':
        'Common issue combining Erasmus of Rotterdam with an intellectual network over Europe.',

    'euro.coin.comm_gr_2004_athens.title':
        'Greece 2004 — Athens Olympics',
    'euro.coin.comm_gr_2004_athens.theme': '2004 Athens Olympic Games',
    'euro.coin.comm_gr_2004_athens.desc':
        'First ever 2€ commemorative coin, depicting Myron’s Discobolus and the Olympic rings.',

    'euro.coin.comm_es_2005_quixote.title':
        'Spain 2005 — Don Quixote',
    'euro.coin.comm_es_2005_quixote.theme': '400th Anniversary of Don Quixote',
    'euro.coin.comm_es_2005_quixote.desc':
        'Shows Don Quixote holding a lance with windmills in the background.',

    'euro.coin.comm_de_2006_holstentor.title':
        'Germany 2006 — Holstentor Lübeck (A)',
    'euro.coin.comm_de_2006_holstentor.theme': 'Federal States: Schleswig-Holstein',
    'euro.coin.comm_de_2006_holstentor.desc':
        'First coin of Germany’s Bundesländer series depicting Lübeck’s Holstentor gate.',

    'euro.coin.comm_de_2007_tor.title':
        'Germany 2007 — Treaty of Rome (50th Anniversary)',
    'euro.coin.comm_de_2007_tor.theme': '50 Years of the Treaty of Rome',
    'euro.coin.comm_de_2007_tor.desc':
        'German edition of the 2007 common issue struck at Berlin Mint (A).',

    'euro.coin.comm_fr_2007_tor.title':
        'France 2007 — Treaty of Rome (50th Anniversary)',
    'euro.coin.comm_fr_2007_tor.theme': '50 Years of the Treaty of Rome',
    'euro.coin.comm_fr_2007_tor.desc':
        'French edition of the 2007 common issue marking the Treaty of Rome.',

    'euro.coin.comm_fr_2008_presidency.title':
        'France 2008 — EU Council Presidency',
    'euro.coin.comm_fr_2008_presidency.theme': 'French Presidency of the EU Council',
    'euro.coin.comm_fr_2008_presidency.desc':
        'Commemorates France’s presidency of the Council of the European Union in 2008.',

    'euro.coin.comm_fr_2024_paris.title':
        'France 2024 — Paris Olympic Games',
    'euro.coin.comm_fr_2024_paris.theme': 'Paris 2024 Summer Olympics',
    'euro.coin.comm_fr_2024_paris.desc':
        'Features the Eiffel Tower depicted as a sprinter beside an athletic track.',

    'euro.coin.comm_va_2004_foundation.title':
        'Vatican City 2004 — 75th Anniversary of State Foundation',
    'euro.coin.comm_va_2004_foundation.theme': '75 Years of Vatican City State',
    'euro.coin.comm_va_2004_foundation.desc':
        'Schematic plan of the Vatican City walls and St. Peter’s Basilica.',

    'euro.coin.comm_sm_2004_borghesi.title':
        'San Marino 2004 — Bartolomeo Borghesi',
    'euro.coin.comm_sm_2004_borghesi.theme': 'Numismatist Bartolomeo Borghesi',
    'euro.coin.comm_sm_2004_borghesi.desc':
        'Bust of historian and epigraphist Bartolomeo Borghesi, San Marino’s first 2€ commemorative.',

    'euro.coin.comm_mc_2007_grace_kelly.title':
        'Monaco 2007 — Grace Kelly',
    'euro.coin.comm_mc_2007_grace_kelly.theme': '25th Anniversary of Princess Grace’s Death',
    'euro.coin.comm_mc_2007_grace_kelly.desc':
        'Highly sought-after low-mintage profile portrait of Princess Grace of Monaco.',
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

    // Currency
    'euro.currency.eur': 'Euro',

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

    // Circulation — Italy (IT)
    'euro.coin.circ_it_1.title': 'Italia 1 cent — Castel del Monte',
    'euro.coin.circ_it_1.desc':
        'Fortezza ottagonale del XIII secolo ad Andria, in Puglia, voluta da Federico II.',
    'euro.coin.circ_it_2.title': 'Italia 2 cent — Mole Antonelliana',
    'euro.coin.circ_it_2.desc':
        'Torre simbolo di Torino progettata dall’architetto Alessandro Antonelli.',
    'euro.coin.circ_it_5.title': 'Italia 5 cent — Colosseo',
    'euro.coin.circ_it_5.desc':
        'L’Anfiteatro Flavio di Roma, iniziato dall’imperatore Vespasiano nel 72 d.C.',
    'euro.coin.circ_it_10.title': 'Italia 10 cent — Nascita di Venere',
    'euro.coin.circ_it_10.desc':
        'Particolare del capolavoro rinascimentale di Sandro Botticelli agli Uffizi.',
    'euro.coin.circ_it_20.title':
        'Italia 20 cent — Forme uniche della continuità nello spazio',
    'euro.coin.circ_it_20.desc':
        'Scultura futurista realizzata da Umberto Boccioni nel 1913.',
    'euro.coin.circ_it_50.title': 'Italia 50 cent — Marco Aurelio',
    'euro.coin.circ_it_50.desc':
        'Statua equestre di Marco Aurelio sulla pavimentazione michelangiolesca del Campidoglio.',
    'euro.coin.circ_it_100.title': 'Italia 1 € — Uomo vitruviano',
    'euro.coin.circ_it_100.desc':
        'Celebre studio di Leonardo da Vinci sulle proporzioni del corpo umano.',
    'euro.coin.circ_it_200.title': 'Italia 2 € — Dante Alighieri',
    'euro.coin.circ_it_200.desc':
        'Ritratto del Sommo Poeta tratto dall’affresco di Raffaello in Vaticano.',

    // Circulation — Germany (DE)
    'euro.coin.circ_de_1.title': 'Germania 1 cent — Ramoscello di quercia',
    'euro.coin.circ_de_1.desc':
        'Tradizionale ramoscello di quercia tedesco ispirato alle precedenti monete in pfennig.',
    'euro.coin.circ_de_2.title': 'Germania 2 cent — Ramoscello di quercia',
    'euro.coin.circ_de_2.desc':
        'Tradizionale ramoscello di quercia tedesco ispirato alle precedenti monete in pfennig.',
    'euro.coin.circ_de_5.title': 'Germania 5 cent — Ramoscello di quercia',
    'euro.coin.circ_de_5.desc':
        'Tradizionale ramoscello di quercia tedesco ispirato alle precedenti monete in pfennig.',
    'euro.coin.circ_de_10.title': 'Germania 10 cent — Porta di Brandeburgo',
    'euro.coin.circ_de_10.desc':
        'La Porta di Brandeburgo a Berlino, simbolo della divisione e riunificazione tedesca.',
    'euro.coin.circ_de_20.title': 'Germania 20 cent — Porta di Brandeburgo',
    'euro.coin.circ_de_20.desc':
        'La Porta di Brandeburgo a Berlino, simbolo della divisione e riunificazione tedesca.',
    'euro.coin.circ_de_50.title': 'Germania 50 cent — Porta di Brandeburgo',
    'euro.coin.circ_de_50.desc':
        'La Porta di Brandeburgo a Berlino, simbolo della divisione e riunificazione tedesca.',
    'euro.coin.circ_de_100.title': 'Germania 1 € — Aquila federale',
    'euro.coin.circ_de_100.desc':
        'Il Bundesadler, tradizionale emblema della sovranità tedesca.',
    'euro.coin.circ_de_200_a.title': 'Germania 2 € (A) — Aquila federale',
    'euro.coin.circ_de_200_a.desc':
        'Faccia nazionale con Aquila federale coniata dalla Zecca di Berlino (segno A).',
    'euro.coin.circ_de_200_d.title': 'Germania 2 € (D) — Aquila federale',
    'euro.coin.circ_de_200_d.desc':
        'Faccia nazionale con Aquila federale coniata dalla Zecca di Monaco di Baviera (segno D).',
    'euro.coin.circ_de_200_f.title': 'Germania 2 € (F) — Aquila federale',
    'euro.coin.circ_de_200_f.desc':
        'Faccia nazionale con Aquila federale coniata dalla Zecca di Stoccarda (segno F).',
    'euro.coin.circ_de_200_g.title': 'Germania 2 € (G) — Aquila federale',
    'euro.coin.circ_de_200_g.desc':
        'Faccia nazionale con Aquila federale coniata dalla Zecca di Karlsruhe (segno G).',
    'euro.coin.circ_de_200_j.title': 'Germania 2 € (J) — Aquila federale',
    'euro.coin.circ_de_200_j.desc':
        'Faccia nazionale con Aquila federale coniata dalla Zecca di Amburgo (segno J).',

    // Circulation — France (FR)
    'euro.coin.circ_fr_1.title': 'Francia 1 cent — Marianne',
    'euro.coin.circ_fr_1.desc':
        'Giovane Marianne simbolo di un’Europa solida e duratura.',
    'euro.coin.circ_fr_2.title': 'Francia 2 cent — Marianne',
    'euro.coin.circ_fr_2.desc':
        'Giovane Marianne simbolo di un’Europa solida e duratura.',
    'euro.coin.circ_fr_5.title': 'Francia 5 cent — Marianne',
    'euro.coin.circ_fr_5.desc':
        'Giovane Marianne simbolo di un’Europa solida e duratura.',
    'euro.coin.circ_fr_10.title': 'Francia 10 cent — La Seminatrice',
    'euro.coin.circ_fr_10.desc':
        'Reinterpretazione moderna della celebre Seminatrice di Oscar Roty.',
    'euro.coin.circ_fr_20.title': 'Francia 20 cent — La Seminatrice',
    'euro.coin.circ_fr_20.desc':
        'Reinterpretazione moderna della celebre Seminatrice di Oscar Roty.',
    'euro.coin.circ_fr_50.title': 'Francia 50 cent — La Seminatrice',
    'euro.coin.circ_fr_50.desc':
        'Reinterpretazione moderna della celebre Seminatrice di Oscar Roty.',
    'euro.coin.circ_fr_100.title': 'Francia 1 € — Albero della Vita',
    'euro.coin.circ_fr_100.desc':
        'Albero stilizzato racchiuso in un esagono con il motto Liberté, Égalité, Fraternité.',
    'euro.coin.circ_fr_200.title': 'Francia 2 € — Albero della Vita',
    'euro.coin.circ_fr_200.desc':
        'Albero stilizzato racchiuso in un esagono con il motto Liberté, Égalité, Fraternité.',

    // Circulation — Spain (ES)
    'euro.coin.circ_es_1.title': 'Spagna 1 cent — Cattedrale di Santiago',
    'euro.coin.circ_es_1.desc':
        'Facciata dell’Obradoiro della Cattedrale di Santiago di Compostela.',
    'euro.coin.circ_es_2.title': 'Spagna 2 cent — Cattedrale di Santiago',
    'euro.coin.circ_es_2.desc':
        'Facciata dell’Obradoiro della Cattedrale di Santiago di Compostela.',
    'euro.coin.circ_es_5.title': 'Spagna 5 cent — Cattedrale di Santiago',
    'euro.coin.circ_es_5.desc':
        'Facciata dell’Obradoiro della Cattedrale di Santiago di Compostela.',
    'euro.coin.circ_es_10.title': 'Spagna 10 cent — Miguel de Cervantes',
    'euro.coin.circ_es_10.desc':
        'Ritratto di Miguel de Cervantes, padre della letteratura spagnola.',
    'euro.coin.circ_es_20.title': 'Spagna 20 cent — Miguel de Cervantes',
    'euro.coin.circ_es_20.desc':
        'Ritratto di Miguel de Cervantes, padre della letteratura spagnola.',
    'euro.coin.circ_es_50.title': 'Spagna 50 cent — Miguel de Cervantes',
    'euro.coin.circ_es_50.desc':
        'Ritratto di Miguel de Cervantes, padre della letteratura spagnola.',
    'euro.coin.circ_es_100.title': 'Spagna 1 € — Re Juan Carlos I',
    'euro.coin.circ_es_100.desc':
        'Prima serie con l’effigie di re Juan Carlos I di Spagna.',
    'euro.coin.circ_es_200.title': 'Spagna 2 € — Re Juan Carlos I',
    'euro.coin.circ_es_200.desc':
        'Prima serie con l’effigie di re Juan Carlos I di Spagna.',

    // Circulation — Austria (AT)
    'euro.coin.circ_at_1.title': 'Austria 1 cent — Genziana alpina',
    'euro.coin.circ_at_1.desc':
        'Fiore di genziana alpina simbolo dell’impegno ambientale austriaco.',
    'euro.coin.circ_at_2.title': 'Austria 2 cent — Stella alpina',
    'euro.coin.circ_at_2.desc':
        'Stella alpina (Edelweiss) simbolo delle Alpi austriache.',
    'euro.coin.circ_at_5.title': 'Austria 5 cent — Primula alpina',
    'euro.coin.circ_at_5.desc':
        'Primula alpina dedicata al dovere della tutela ambientale.',
    'euro.coin.circ_at_10.title': 'Austria 10 cent — Duomo di Santo Stefano',
    'euro.coin.circ_at_10.desc':
        'La cattedrale gotica di Santo Stefano (Stephansdom) a Vienna.',
    'euro.coin.circ_at_20.title': 'Austria 20 cent — Palazzo del Belvedere',
    'euro.coin.circ_at_20.desc':
        'Palazzo barocco del Belvedere, luogo della firma del Trattato di Stato del 1955.',
    'euro.coin.circ_at_50.title': 'Austria 50 cent — Palazzo della Secessione',
    'euro.coin.circ_at_50.desc':
        'Padiglione della Secessione viennese, simbolo dell’Art Nouveau.',
    'euro.coin.circ_at_100.title': 'Austria 1 € — Wolfgang Amadeus Mozart',
    'euro.coin.circ_at_100.desc':
        'Ritratto del compositore Wolfgang Amadeus Mozart in omaggio alla musica austriaca.',
    'euro.coin.circ_at_200.title': 'Austria 2 € — Bertha von Suttner',
    'euro.coin.circ_at_200.desc':
        'Ritratto di Bertha von Suttner, premio Nobel per la pace.',

    // Circulation — Netherlands (NL)
    'euro.coin.circ_nl_1.title': 'Paesi Bassi 1 cent — Regina Beatrice',
    'euro.coin.circ_nl_1.desc':
        'Prima serie con il ritratto della regina Beatrice dei Paesi Bassi.',
    'euro.coin.circ_nl_2.title': 'Paesi Bassi 2 cent — Regina Beatrice',
    'euro.coin.circ_nl_2.desc':
        'Prima serie con il ritratto della regina Beatrice dei Paesi Bassi.',
    'euro.coin.circ_nl_5.title': 'Paesi Bassi 5 cent — Regina Beatrice',
    'euro.coin.circ_nl_5.desc':
        'Prima serie con il ritratto della regina Beatrice dei Paesi Bassi.',
    'euro.coin.circ_nl_10.title': 'Paesi Bassi 10 cent — Regina Beatrice',
    'euro.coin.circ_nl_10.desc':
        'Prima serie con il ritratto della regina Beatrice dei Paesi Bassi.',
    'euro.coin.circ_nl_20.title': 'Paesi Bassi 20 cent — Regina Beatrice',
    'euro.coin.circ_nl_20.desc':
        'Prima serie con il ritratto della regina Beatrice dei Paesi Bassi.',
    'euro.coin.circ_nl_50.title': 'Paesi Bassi 50 cent — Regina Beatrice',
    'euro.coin.circ_nl_50.desc':
        'Prima serie con il ritratto della regina Beatrice dei Paesi Bassi.',
    'euro.coin.circ_nl_100.title': 'Paesi Bassi 1 € — Regina Beatrice',
    'euro.coin.circ_nl_100.desc':
        'Prima serie con il ritratto della regina Beatrice dei Paesi Bassi.',
    'euro.coin.circ_nl_200.title': 'Paesi Bassi 2 € — Regina Beatrice',
    'euro.coin.circ_nl_200.desc':
        'Prima serie con il ritratto della regina Beatrice dei Paesi Bassi.',

    // Circulation — Belgium (BE)
    'euro.coin.circ_be_1.title': 'Belgio 1 cent — Re Alberto II',
    'euro.coin.circ_be_1.desc':
        'Prima serie con effigie e monogramma reale di re Alberto II.',
    'euro.coin.circ_be_2.title': 'Belgio 2 cent — Re Alberto II',
    'euro.coin.circ_be_2.desc':
        'Prima serie con effigie e monogramma reale di re Alberto II.',
    'euro.coin.circ_be_5.title': 'Belgio 5 cent — Re Alberto II',
    'euro.coin.circ_be_5.desc':
        'Prima serie con effigie e monogramma reale di re Alberto II.',
    'euro.coin.circ_be_10.title': 'Belgio 10 cent — Re Alberto II',
    'euro.coin.circ_be_10.desc':
        'Prima serie con effigie e monogramma reale di re Alberto II.',
    'euro.coin.circ_be_20.title': 'Belgio 20 cent — Re Alberto II',
    'euro.coin.circ_be_20.desc':
        'Prima serie con effigie e monogramma reale di re Alberto II.',
    'euro.coin.circ_be_50.title': 'Belgio 50 cent — Re Alberto II',
    'euro.coin.circ_be_50.desc':
        'Prima serie con effigie e monogramma reale di re Alberto II.',
    'euro.coin.circ_be_100.title': 'Belgio 1 € — Re Alberto II',
    'euro.coin.circ_be_100.desc':
        'Prima serie con effigie e monogramma reale di re Alberto II.',
    'euro.coin.circ_be_200.title': 'Belgio 2 € — Re Alberto II',
    'euro.coin.circ_be_200.desc':
        'Prima serie con effigie e monogramma reale di re Alberto II.',

    // Circulation — Portugal (PT)
    'euro.coin.circ_pt_1.title': 'Portogallo 1 cent — Sigillo reale del 1134',
    'euro.coin.circ_pt_1.desc':
        'Primo sigillo reale di Alfonso Henriques datato 1134.',
    'euro.coin.circ_pt_2.title': 'Portogallo 2 cent — Sigillo reale del 1134',
    'euro.coin.circ_pt_2.desc':
        'Primo sigillo reale di Alfonso Henriques datato 1134.',
    'euro.coin.circ_pt_5.title': 'Portogallo 5 cent — Sigillo reale del 1134',
    'euro.coin.circ_pt_5.desc':
        'Primo sigillo reale di Alfonso Henriques datato 1134.',
    'euro.coin.circ_pt_10.title': 'Portogallo 10 cent — Sigillo reale del 1142',
    'euro.coin.circ_pt_10.desc':
        'Sigillo reale del 1142 circondato da castelli e scudi portoghesi.',
    'euro.coin.circ_pt_20.title': 'Portogallo 20 cent — Sigillo reale del 1142',
    'euro.coin.circ_pt_20.desc':
        'Sigillo reale del 1142 circondato da castelli e scudi portoghesi.',
    'euro.coin.circ_pt_50.title': 'Portogallo 50 cent — Sigillo reale del 1142',
    'euro.coin.circ_pt_50.desc':
        'Sigillo reale del 1142 circondato da castelli e scudi portoghesi.',
    'euro.coin.circ_pt_100.title': 'Portogallo 1 € — Sigillo reale del 1144',
    'euro.coin.circ_pt_100.desc':
        'Sigillo reale del 1144 incorniciato da sette castelli e cinque scudi.',
    'euro.coin.circ_pt_200.title': 'Portogallo 2 € — Sigillo reale del 1144',
    'euro.coin.circ_pt_200.desc':
        'Sigillo reale del 1144 incorniciato da sette castelli e cinque scudi.',

    // Circulation — Ireland (IE)
    'euro.coin.circ_ie_1.title': 'Irlanda 1 cent — Arpa celtica',
    'euro.coin.circ_ie_1.desc':
        'Tradizionale arpa celtica irlandese accompagnata dalla dicitura Éire.',
    'euro.coin.circ_ie_2.title': 'Irlanda 2 cent — Arpa celtica',
    'euro.coin.circ_ie_2.desc':
        'Tradizionale arpa celtica irlandese accompagnata dalla dicitura Éire.',
    'euro.coin.circ_ie_5.title': 'Irlanda 5 cent — Arpa celtica',
    'euro.coin.circ_ie_5.desc':
        'Tradizionale arpa celtica irlandese accompagnata dalla dicitura Éire.',
    'euro.coin.circ_ie_10.title': 'Irlanda 10 cent — Arpa celtica',
    'euro.coin.circ_ie_10.desc':
        'Tradizionale arpa celtica irlandese accompagnata dalla dicitura Éire.',
    'euro.coin.circ_ie_20.title': 'Irlanda 20 cent — Arpa celtica',
    'euro.coin.circ_ie_20.desc':
        'Tradizionale arpa celtica irlandese accompagnata dalla dicitura Éire.',
    'euro.coin.circ_ie_50.title': 'Irlanda 50 cent — Arpa celtica',
    'euro.coin.circ_ie_50.desc':
        'Tradizionale arpa celtica irlandese accompagnata dalla dicitura Éire.',
    'euro.coin.circ_ie_100.title': 'Irlanda 1 € — Arpa celtica',
    'euro.coin.circ_ie_100.desc':
        'Tradizionale arpa celtica irlandese accompagnata dalla dicitura Éire.',
    'euro.coin.circ_ie_200.title': 'Irlanda 2 € — Arpa celtica',
    'euro.coin.circ_ie_200.desc':
        'Tradizionale arpa celtica irlandese accompagnata dalla dicitura Éire.',

    // Circulation — Greece (GR)
    'euro.coin.circ_gr_1.title': 'Grecia 1 cent — Trireme ateniese',
    'euro.coin.circ_gr_1.desc':
        'Antica nave da guerra trireme ateniese del V secolo a.C.',
    'euro.coin.circ_gr_2.title': 'Grecia 2 cent — Corvetta',
    'euro.coin.circ_gr_2.desc':
        'Veliero corvetta della guerra d’indipendenza greca del 1821.',
    'euro.coin.circ_gr_5.title': 'Grecia 5 cent — Petroliera moderna',
    'euro.coin.circ_gr_5.desc':
        'Petroliera oceanica moderna simbolo della tradizione marittima greca.',
    'euro.coin.circ_gr_10.title': 'Grecia 10 cent — Rigas Fereos',
    'euro.coin.circ_gr_10.desc':
        'Ritratto del poeta e patriota Rigas Fereos (Velestinlis).',
    'euro.coin.circ_gr_20.title': 'Grecia 20 cent — Ioannis Capodistrias',
    'euro.coin.circ_gr_20.desc':
        'Ritratto dello statista Ioannis Capodistrias, primo Governatore della Grecia.',
    'euro.coin.circ_gr_50.title': 'Grecia 50 cent — Eleftherios Venizelos',
    'euro.coin.circ_gr_50.desc':
        'Ritratto dello statista greco Eleftherios Venizelos.',
    'euro.coin.circ_gr_100.title': 'Grecia 1 € — Civetta ateniese',
    'euro.coin.circ_gr_100.desc':
        'Civetta tratta dall’antica tetradramma ateniese.',
    'euro.coin.circ_gr_200.title': 'Grecia 2 € — Ratto di Europa',
    'euro.coin.circ_gr_200.desc':
        'Europa rapita da Zeus trasformato in toro, da un mosaico spartano.',

    // Circulation — Finland (FI)
    'euro.coin.circ_fi_1.title': 'Finlandia 1 cent — Leone araldico',
    'euro.coin.circ_fi_1.desc':
        'Leone araldico finlandese disegnato dallo scultore Heikki Häiväoja.',
    'euro.coin.circ_fi_2.title': 'Finlandia 2 cent — Leone araldico',
    'euro.coin.circ_fi_2.desc':
        'Leone araldico finlandese disegnato dallo scultore Heikki Häiväoja.',
    'euro.coin.circ_fi_5.title': 'Finlandia 5 cent — Leone araldico',
    'euro.coin.circ_fi_5.desc':
        'Leone araldico finlandese disegnato dallo scultore Heikki Häiväoja.',
    'euro.coin.circ_fi_10.title': 'Finlandia 10 cent — Leone araldico',
    'euro.coin.circ_fi_10.desc':
        'Leone araldico finlandese disegnato dallo scultore Heikki Häiväoja.',
    'euro.coin.circ_fi_20.title': 'Finlandia 20 cent — Leone araldico',
    'euro.coin.circ_fi_20.desc':
        'Leone araldico finlandese disegnato dallo scultore Heikki Häiväoja.',
    'euro.coin.circ_fi_50.title': 'Finlandia 50 cent — Leone araldico',
    'euro.coin.circ_fi_50.desc':
        'Leone araldico finlandese disegnato dallo scultore Heikki Häiväoja.',
    'euro.coin.circ_fi_100.title': 'Finlandia 1 € — Due cigni in volo',
    'euro.coin.circ_fi_100.desc':
        'Cigni selvatici in volo sopra un paesaggio lacustre finlandese.',
    'euro.coin.circ_fi_200.title': 'Finlandia 2 € — Lampone artico (Camemoro)',
    'euro.coin.circ_fi_200.desc':
        'Bacche e fiori di camemoro simbolo della Lapponia finlandese.',

    // Circulation — Croatia (HR)
    'euro.coin.circ_hr_1.title': 'Croazia 1 cent — Legatura glagolitica',
    'euro.coin.circ_hr_1.desc':
        'Lettere glagolitiche HR su sfondo a scacchiera stilizzata.',
    'euro.coin.circ_hr_2.title': 'Croazia 2 cent — Legatura glagolitica',
    'euro.coin.circ_hr_2.desc':
        'Lettere glagolitiche HR su sfondo a scacchiera stilizzata.',
    'euro.coin.circ_hr_5.title': 'Croazia 5 cent — Legatura glagolitica',
    'euro.coin.circ_hr_5.desc':
        'Lettere glagolitiche HR su sfondo a scacchiera stilizzata.',
    'euro.coin.circ_hr_10.title': 'Croazia 10 cent — Nikola Tesla',
    'euro.coin.circ_hr_10.desc':
        'Ritratto dell’inventore Nikola Tesla circondato da linee elettromagnetiche.',
    'euro.coin.circ_hr_20.title': 'Croazia 20 cent — Nikola Tesla',
    'euro.coin.circ_hr_20.desc':
        'Ritratto dell’inventore Nikola Tesla circondato da linee elettromagnetiche.',
    'euro.coin.circ_hr_50.title': 'Croazia 50 cent — Nikola Tesla',
    'euro.coin.circ_hr_50.desc':
        'Ritratto dell’inventore Nikola Tesla circondato da linee elettromagnetiche.',
    'euro.coin.circ_hr_100.title': 'Croazia 1 € — Martora',
    'euro.coin.circ_hr_100.desc':
        'Martora (kuna) in omaggio alla precedente valuta nazionale croata.',
    'euro.coin.circ_hr_200.title': 'Croazia 2 € — Mappa della Croazia',
    'euro.coin.circ_hr_200.desc':
        'Profilo geografico della Croazia con il verso di Gundulić sulla libertà sul bordo.',

    // Commemorative 2€ coins (20 total)
    'euro.coin.comm_it_2004_wfp.title':
        'Italia 2004 — Programma Alimentare Mondiale',
    'euro.coin.comm_it_2004_wfp.theme': '50° Anniversario del WFP',
    'euro.coin.comm_it_2004_wfp.desc':
        'Celebra il quinto decennio del Programma Alimentare Mondiale dell’ONU con spighe di grano, mais e riso.',

    'euro.coin.comm_it_2006_torino.title':
        'Italia 2006 — Olimpiadi Invernali Torino',
    'euro.coin.comm_it_2006_torino.theme': 'XX Giochi Olimpici Invernali Torino 2006',
    'euro.coin.comm_it_2006_torino.desc':
        'Raffigura uno sciatore in discesa e la Mole Antonelliana per i Giochi Invernali del 2006.',

    'euro.coin.comm_it_2007_tor.title':
        'Italia 2007 — Trattati di Roma (50° Anniversario)',
    'euro.coin.comm_it_2007_tor.theme': '50 Anni dei Trattati di Roma',
    'euro.coin.comm_it_2007_tor.desc':
        'Prima emissione comune dell’Eurozona dedicata al Trattato firmato nel 1957 in Campidoglio.',

    'euro.coin.comm_it_2012_ten_years.title':
        'Italia 2012 — 10 Anni dell’Euro',
    'euro.coin.comm_it_2012_ten_years.theme': '10° Anniversario del contante Euro',
    'euro.coin.comm_it_2012_ten_years.desc':
        'Emissione comune che pone l’euro al centro di cittadini, commercio, industria ed energia.',

    'euro.coin.comm_it_2012_pascoli.title':
        'Italia 2012 — Giovanni Pascoli',
    'euro.coin.comm_it_2012_pascoli.theme': 'Centenario della morte di Giovanni Pascoli',
    'euro.coin.comm_it_2012_pascoli.desc':
        'Ritratto del poeta Giovanni Pascoli nel centenario della scomparsa.',

    'euro.coin.comm_it_2014_carabinieri.title':
        'Italia 2014 — Bicentenario dei Carabinieri',
    'euro.coin.comm_it_2014_carabinieri.theme': '200° Anniversario dell’Arma dei Carabinieri',
    'euro.coin.comm_it_2014_carabinieri.desc':
        'Reinterpreta la scultura Pattuglia di Carabinieri nella tormenta di Antonio Berti.',

    'euro.coin.comm_it_2015_flag.title':
        'Italia 2015 — 30 Anni della Bandiera Europea',
    'euro.coin.comm_it_2015_flag.theme': '30° Anniversario della Bandiera UE',
    'euro.coin.comm_it_2015_flag.desc':
        'Emissione comune con dodici figure stilizzate unite attorno alla bandiera europea.',

    'euro.coin.comm_it_2021_roma.title':
        'Italia 2021 — 150 Anni di Roma Capitale',
    'euro.coin.comm_it_2021_roma.theme': '150° Anniversario di Roma Capitale',
    'euro.coin.comm_it_2021_roma.desc':
        'Raffigura la Dea Roma tratta dalla scultura di Angelo Zanelli all’Altare della Patria.',

    'euro.coin.comm_it_2022_falcone.title':
        'Italia 2022 — Falcone e Borsellino',
    'euro.coin.comm_it_2022_falcone.theme':
        '30° Anniversario di Giovanni Falcone e Paolo Borsellino',
    'euro.coin.comm_it_2022_falcone.desc':
        'Doppio ritratto in memoria dei magistrati Giovanni Falcone e Paolo Borsellino.',

    'euro.coin.comm_it_2022_erasmus.title':
        'Italia 2022 — Programma Erasmus (35° Anniversario)',
    'euro.coin.comm_it_2022_erasmus.theme': '35 Anni di Erasmus',
    'euro.coin.comm_it_2022_erasmus.desc':
        'Emissione comune con Erasmo da Rotterdam e la rete intellettuale europea.',

    'euro.coin.comm_gr_2004_athens.title':
        'Grecia 2004 — Olimpiadi di Atene',
    'euro.coin.comm_gr_2004_athens.theme': 'Giochi Olimpici di Atene 2004',
    'euro.coin.comm_gr_2004_athens.desc':
        'Prima moneta commemorativa da 2€ della storia, con il Discobolo di Mirone e i cerchi olimpici.',

    'euro.coin.comm_es_2005_quixote.title':
        'Spagna 2005 — Don Chisciotte',
    'euro.coin.comm_es_2005_quixote.theme': 'IV Centenario del Don Chisciotte',
    'euro.coin.comm_es_2005_quixote.desc':
        'Raffigura Don Chisciotte con la lancia davanti ai mulini a vento.',

    'euro.coin.comm_de_2006_holstentor.title':
        'Germania 2006 — Holstentor Lubecca (A)',
    'euro.coin.comm_de_2006_holstentor.theme': 'Länder tedeschi: Schleswig-Holstein',
    'euro.coin.comm_de_2006_holstentor.desc':
        'Prima moneta della serie Bundesländer con la porta Holstentor di Lubecca.',

    'euro.coin.comm_de_2007_tor.title':
        'Germania 2007 — Trattati di Roma (50° Anniversario)',
    'euro.coin.comm_de_2007_tor.theme': '50 Anni dei Trattati di Roma',
    'euro.coin.comm_de_2007_tor.desc':
        'Edizione tedesca dell’emissione comune 2007 coniata dalla Zecca di Berlino (A).',

    'euro.coin.comm_fr_2007_tor.title':
        'Francia 2007 — Trattati di Roma (50° Anniversario)',
    'euro.coin.comm_fr_2007_tor.theme': '50 Anni dei Trattati di Roma',
    'euro.coin.comm_fr_2007_tor.desc':
        'Edizione francese dell’emissione comune 2007 dedicata ai Trattati di Roma.',

    'euro.coin.comm_fr_2008_presidency.title':
        'Francia 2008 — Presidenza del Consiglio UE',
    'euro.coin.comm_fr_2008_presidency.theme':
        'Presidenza francese del Consiglio dell’UE',
    'euro.coin.comm_fr_2008_presidency.desc':
        'Commemora la presidenza francese del Consiglio dell’Unione europea nel 2008.',

    'euro.coin.comm_fr_2024_paris.title':
        'Francia 2024 — Olimpiadi di Parigi 2024',
    'euro.coin.comm_fr_2024_paris.theme': 'Giochi Olimpici di Parigi 2024',
    'euro.coin.comm_fr_2024_paris.desc':
        'Raffigura la Torre Eiffel in corsa lungo una pista di atletica.',

    'euro.coin.comm_va_2004_foundation.title':
        'Città del Vaticano 2004 — 75° Anniversario della Fondazione',
    'euro.coin.comm_va_2004_foundation.theme':
        '75 Anni dello Stato della Città del Vaticano',
    'euro.coin.comm_va_2004_foundation.desc':
        'Pianta schematica delle mura della Città del Vaticano e di San Pietro.',

    'euro.coin.comm_sm_2004_borghesi.title':
        'San Marino 2004 — Bartolomeo Borghesi',
    'euro.coin.comm_sm_2004_borghesi.theme': 'Numismatico Bartolomeo Borghesi',
    'euro.coin.comm_sm_2004_borghesi.desc':
        'Busto dello storico ed epigrafista Bartolomeo Borghesi, prima commemorativa sammarinese.',

    'euro.coin.comm_mc_2007_grace_kelly.title':
        'Monaco 2007 — Grace Kelly',
    'euro.coin.comm_mc_2007_grace_kelly.theme':
        '25° Anniversario della scomparsa della Principessa Grace',
    'euro.coin.comm_mc_2007_grace_kelly.desc':
        'Ricercatissima emissione a bassa tiratura con il profilo della Principessa Grace di Monaco.',
  };
}
