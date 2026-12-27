#!/usr/bin/env python3
"""Generate versioned assets/catalogs/euro_coins_catalog.json (v3.1.0).

Features & quality gates (per .agent/skills/catalog-data-quality.md):
- Preserves all 220 v2.0.0 catalog IDs so existing user ownerships stay valid.
- Generates primary circulation coins (24 issuers x 8 denominations = 192),
  German mint variants (D, F, G, J across all 8 denominations = 32), and
  key secondary series / map & monarch changes (marked isSecondarySeries).
- Uses curated, historically verified EN+IT commemorative 2 euro entries
  (2004-2025) plus optional Wikidata SPARQL enrichment deduplicated
  semantically.
- NEVER synthesizes catalog items from raw Wikimedia Commons filenames.
  Commons categories are used strictly to attach ~320px reference preview
  thumbnails and clean Artist + License attribution strings.
- Enforces strict IT/EN language coherence: never copies English sentences
  verbatim into `translations.it`; when Wikidata lacks an authentic Italian
  label/description, the key is intentionally omitted from `it` so the app's
  FederatedLocalizer falls back cleanly (`it -> en -> raw key`).
- Runs mandatory `validate_catalog(payload, discarded_log)` before writing JSON,
  aborting on any invariant failure and printing a structured generation report.
"""

from __future__ import annotations

import argparse
import html
import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

USER_AGENT = (
    "DigitalArchiveCatalogGenerator/3.1 "
    "(https://github.com/CarloDalCin/DigitalArchive; Python stdlib)"
)

CATALOG_VERSION = "3.1.0"
MODULE_ID = "euro_coins"
STANDARD_DENOMS = [1, 2, 5, 10, 20, 50, 100, 200]
CURRENT_YEAR = datetime.now(timezone.utc).year

ID_PATTERN = re.compile(r"^[a-z0-9_]+$")

ISSUERS: list[tuple[str, str, str, str, int]] = [
    ("at", "AT", "Austria", "Austria", 2002),
    ("be", "BE", "Belgium", "Belgio", 2002),
    ("cy", "CY", "Cyprus", "Cipro", 2008),
    ("de", "DE", "Germany", "Germania", 2002),
    ("ee", "EE", "Estonia", "Estonia", 2011),
    ("es", "ES", "Spain", "Spagna", 2002),
    ("fi", "FI", "Finland", "Finlandia", 2002),
    ("fr", "FR", "France", "Francia", 2002),
    ("gr", "GR", "Greece", "Grecia", 2002),
    ("hr", "HR", "Croatia", "Croazia", 2023),
    ("ie", "IE", "Ireland", "Irlanda", 2002),
    ("it", "IT", "Italy", "Italia", 2002),
    ("lt", "LT", "Lithuania", "Lituania", 2015),
    ("lu", "LU", "Luxembourg", "Lussemburgo", 2002),
    ("lv", "LV", "Latvia", "Lettonia", 2014),
    ("mt", "MT", "Malta", "Malta", 2008),
    ("nl", "NL", "Netherlands", "Paesi Bassi", 2002),
    ("pt", "PT", "Portugal", "Portogallo", 2002),
    ("si", "SI", "Slovenia", "Slovenia", 2007),
    ("sk", "SK", "Slovakia", "Slovacchia", 2009),
    ("ad", "AD", "Andorra", "Andorra", 2014),
    ("mc", "MC", "Monaco", "Monaco", 2002),
    ("sm", "SM", "San Marino", "San Marino", 2002),
    ("va", "VA", "Vatican City", "Città del Vaticano", 2002),
]

ISSUER_BY_ID = {row[0]: row for row in ISSUERS}
ISSUER_COMMONS_NAME = {row[0]: row[2] for row in ISSUERS}
ISSUER_COMMONS_NAME["nl"] = "the Netherlands"
ISSUER_COMMONS_NAME["va"] = "Vatican City"

DENOM_LABEL_EN = {
    1: "1 Cent",
    2: "2 Cent",
    5: "5 Cent",
    10: "10 Cent",
    20: "20 Cent",
    50: "50 Cent",
    100: "1 Euro",
    200: "2 Euro",
}
DENOM_LABEL_IT = {
    1: "1 centesimo",
    2: "2 centesimi",
    5: "5 centesimi",
    10: "10 centesimi",
    20: "20 centesimi",
    50: "50 centesimi",
    100: "1 euro",
    200: "2 euro",
}

DEFAULT_ATTRIBUTION = (
    "Open-license reference metadata; preview thumbnails sourced from "
    "Wikimedia Commons where available."
)

# Notable secondary circulation series (monarch / national design / 2nd map).
SECONDARY_SERIES_SPECS: list[dict[str, Any]] = [
    {
        "issuerId": "be",
        "year": 2008,
        "series": "2nd_series_albert_ii_updated",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "King Albert II (2nd portrait)",
        "itTitle": "Re Alberto II (2° ritratto)",
        "enDesc": "Updated Belgian portrait with monogram and 2nd common map.",
        "itDesc": "Ritratto aggiornato di re Alberto II con monogramma e seconda mappa comune.",
    },
    {
        "issuerId": "be",
        "year": 2014,
        "series": "3rd_series_philippe",
        "mapVersion": "2nd_map_2007",
        "denoms": STANDARD_DENOMS,
        "enTitle": "King Philippe",
        "itTitle": "Re Filippo",
        "enDesc": "Third Belgian Euro series depicting King Philippe and his royal monogram.",
        "itDesc": "Terza serie belga raffigurante re Filippo e il suo monogramma reale.",
    },
    {
        "issuerId": "es",
        "year": 2015,
        "series": "2nd_series_felipe_vi",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "King Felipe VI",
        "itTitle": "Re Felipe VI",
        "enDesc": "Second Spanish series on 1 and 2 euro coins portraying King Felipe VI.",
        "itDesc": "Seconda serie spagnola per 1 e 2 euro con il ritratto di re Felipe VI.",
    },
    {
        "issuerId": "nl",
        "year": 2014,
        "series": "2nd_series_willem_alexander",
        "mapVersion": "2nd_map_2007",
        "denoms": STANDARD_DENOMS,
        "enTitle": "King Willem-Alexander",
        "itTitle": "Re Guglielmo Alessandro",
        "enDesc": "Second Dutch Euro series portraying King Willem-Alexander.",
        "itDesc": "Seconda serie olandese raffigurante re Guglielmo Alessandro.",
    },
    {
        "issuerId": "mc",
        "year": 2006,
        "series": "2nd_series_albert_ii",
        "mapVersion": "2nd_map_2007",
        "denoms": STANDARD_DENOMS,
        "enTitle": "Prince Albert II",
        "itTitle": "Principe Alberto II",
        "enDesc": "Second Monegasque Euro series featuring Prince Albert II and the princely coat of arms.",
        "itDesc": "Seconda serie monegasca con il principe Alberto II e lo stemma del Principato.",
    },
    {
        "issuerId": "sm",
        "year": 2017,
        "series": "2nd_series_2017",
        "mapVersion": "2nd_map_2007",
        "denoms": STANDARD_DENOMS,
        "enTitle": "2nd series (2017 redesign)",
        "itTitle": "2ª serie (restyling 2017)",
        "enDesc": "Redesigned Sammarinese national sides issued from 2017.",
        "itDesc": "Nuove facce nazionali di San Marino emesse dal 2017.",
    },
    {
        "issuerId": "va",
        "year": 2006,
        "series": "2nd_series_benedict_xvi",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "Pope Benedict XVI",
        "itTitle": "Papa Benedetto XVI",
        "enDesc": "Second Vatican Euro series depicting Pope Benedict XVI.",
        "itDesc": "Seconda serie vaticana raffigurante papa Benedetto XVI.",
    },
    {
        "issuerId": "va",
        "year": 2014,
        "series": "3rd_series_francis",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "Pope Francis",
        "itTitle": "Papa Francesco",
        "enDesc": "Third Vatican Euro series depicting Pope Francis.",
        "itDesc": "Terza serie vaticana raffigurante papa Francesco.",
    },
    {
        "issuerId": "va",
        "year": 2017,
        "series": "4th_series_coat_of_arms",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "Papal Coat of Arms (Francis)",
        "itTitle": "Stemma Pontificio (Francesco)",
        "enDesc": "Fourth Vatican series featuring the coat of arms of Pope Francis.",
        "itDesc": "Quarta serie vaticana con lo stemma di papa Francesco.",
    },
    {
        "issuerId": "fr",
        "year": 2022,
        "series": "2nd_series_2022_tree",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "Tree of Life (2022 redesign)",
        "itTitle": "Albero della Vita (restyling 2022)",
        "enDesc": "Modernized French oak and olive tree motif introduced in 2022.",
        "itDesc": "Ridisegno francese dell'albero di quercia e ulivo introdotto nel 2022.",
    },
    {
        "issuerId": "it",
        "year": 2008,
        "series": "1st_series_2nd_map",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "2nd common map (2008)",
        "itTitle": "2ª mappa comune (2008)",
        "enDesc": "Italian circulation coins updated with the enlarged European map.",
        "itDesc": "Monete ordinarie italiane aggiornate con la mappa europea ampliata.",
    },
    {
        "issuerId": "de",
        "year": 2007,
        "series": "1st_series_2nd_map",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "2nd common map (2007)",
        "itTitle": "2ª mappa comune (2007)",
        "enDesc": "German circulation coins updated with the enlarged European map.",
        "itDesc": "Monete ordinarie tedesche aggiornate con la mappa europea ampliata.",
    },
    {
        "issuerId": "at",
        "year": 2008,
        "series": "1st_series_2nd_map",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "2nd common map (2008)",
        "itTitle": "2ª mappa comune (2008)",
        "enDesc": "Austrian circulation coins updated with the enlarged European map.",
        "itDesc": "Monete ordinarie austriache aggiornate con la mappa europea ampliata.",
    },
    {
        "issuerId": "fi",
        "year": 2007,
        "series": "1st_series_2nd_map",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "2nd common map (2007)",
        "itTitle": "2ª mappa comune (2007)",
        "enDesc": "Finnish circulation coins updated with the enlarged European map and FI mark.",
        "itDesc": "Monete ordinarie finlandesi aggiornate con la seconda mappa europea e sigla FI.",
    },
    {
        "issuerId": "ie",
        "year": 2007,
        "series": "1st_series_2nd_map",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "2nd common map (2007)",
        "itTitle": "2ª mappa comune (2007)",
        "enDesc": "Irish circulation coins updated with the enlarged European map.",
        "itDesc": "Monete ordinarie irlandesi aggiornate con la seconda mappa europea.",
    },
    {
        "issuerId": "gr",
        "year": 2007,
        "series": "1st_series_2nd_map",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "2nd common map (2007)",
        "itTitle": "2ª mappa comune (2007)",
        "enDesc": "Greek circulation coins updated with the enlarged European map.",
        "itDesc": "Monete ordinarie greche aggiornate con la seconda mappa europea.",
    },
    {
        "issuerId": "pt",
        "year": 2008,
        "series": "1st_series_2nd_map",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "2nd common map (2008)",
        "itTitle": "2ª mappa comune (2008)",
        "enDesc": "Portuguese circulation coins updated with the enlarged European map.",
        "itDesc": "Monete ordinarie portoghesi aggiornate con la seconda mappa europea.",
    },
    {
        "issuerId": "lu",
        "year": 2007,
        "series": "1st_series_2nd_map",
        "mapVersion": "2nd_map_2007",
        "denoms": [100, 200],
        "enTitle": "2nd common map (2007)",
        "itTitle": "2ª mappa comune (2007)",
        "enDesc": "Luxembourgish circulation coins updated with the enlarged European map.",
        "itDesc": "Monete ordinarie del Lussemburgo aggiornate con la seconda mappa europea.",
    },
]


def _c(
    item_id: str,
    cc: str,
    year: int,
    en_theme: str,
    it_theme: str,
    en_desc: str,
    it_desc: str,
    *,
    keywords: tuple[str, ...] = (),
    mint: str | None = None,
    source: str = "curated_v3_1",
) -> dict[str, Any]:
    return {
        "id": item_id,
        "issuerId": cc,
        "year": year,
        "enTheme": en_theme,
        "itTheme": it_theme,
        "enDesc": en_desc,
        "itDesc": it_desc,
        "keywords": keywords,
        "mintmark": mint if mint is not None else ("R" if cc == "it" else None),
        "source": source,
    }


# Clean, verified bilingual commemorative 2€ coins (preserving all 24 v2 IDs).
CURATED_COMMEMORATIVES: list[dict[str, Any]] = [
    # --- Preserved 24 v2.0.0 curated IDs ---
    _c("comm_at_2005_treaty", "at", 2005,
       "Austrian State Treaty", "Trattato di Stato austriaco",
       "50th anniversary of the Austrian State Treaty signed in 1955.",
       "50° anniversario della firma del Trattato di Stato austriaco del 1955.",
       keywords=("staatsvertrag", "treaty", "1955"), source="curated_v2"),
    _c("comm_be_2010_presidency", "be", 2010,
       "EU Council Presidency", "Presidenza del Consiglio UE",
       "Belgian Presidency of the Council of the European Union in 2010.",
       "Presidenza belga del Consiglio dell'Unione europea nel 2010.",
       keywords=("presidency", "presidence", "voorzitterschap"), source="curated_v2"),
    _c("comm_de_2006_holstentor", "de", 2006,
       "Holstentor Lübeck (A)", "Holstentor Lubecca (A)",
       "First coin of the German federal states series depicting the Holstentor gate.",
       "Prima moneta della serie dei Länder tedeschi raffigurante la porta Holstentor.",
       keywords=("holstentor", "schleswig", "holstein", "lubeck", "lübeck"),
       mint="A", source="curated_v2"),
    _c("comm_de_2007_tor", "de", 2007,
       "Treaty of Rome (50th Anniversary)", "Trattati di Roma (50° Anniversario)",
       "German issue of the joint 50th anniversary of the Treaty of Rome series.",
       "Emissione tedesca della serie comune per il 50° anniversario dei Trattati di Roma.",
       keywords=("rom", "rome", "römische", "verträge", "treaty"),
       mint="A", source="curated_v2"),
    _c("comm_de_2009_saarland", "de", 2009,
       "Ludwigskirche Saarland (A)", "Ludwigskirche Saarland (A)",
       "German federal states series honoring Saarland and the Ludwigskirche.",
       "Serie dei Länder tedeschi dedicata al Saarland e alla chiesa di San Luigi.",
       keywords=("saarland", "ludwigskirche"), mint="A", source="curated_v2"),
    _c("comm_es_2005_quixote", "es", 2005,
       "Don Quixote", "Don Chisciotte",
       "400th anniversary of the first edition of Don Quixote by Miguel de Cervantes.",
       "400° anniversario della prima edizione del Don Chisciotte di Cervantes.",
       keywords=("quixote", "quijote", "cervantes"), source="curated_v2"),
    _c("comm_fr_2007_tor", "fr", 2007,
       "Treaty of Rome (50th Anniversary)", "Trattati di Roma (50° Anniversario)",
       "French issue of the joint 50th anniversary of the Treaty of Rome series.",
       "Emissione francese della serie comune per il 50° anniversario dei Trattati di Roma.",
       keywords=("rome", "rom", "römische", "treaty", "traité"), source="curated_v2"),
    _c("comm_fr_2008_presidency", "fr", 2008,
       "EU Council Presidency", "Presidenza del Consiglio UE",
       "French Presidency of the Council of the European Union in 2008.",
       "Presidenza francese del Consiglio dell'Unione europea nel 2008.",
       keywords=("presidency", "présidence"), source="curated_v2"),
    _c("comm_fr_2024_paris", "fr", 2024,
       "Paris Olympic Games", "Olimpiadi di Parigi 2024",
       "2024 Summer Olympic Games hosted in Paris.",
       "Giochi olimpici estivi di Parigi 2024.",
       keywords=("paris", "olymp", "eiffel", "tour"), source="curated_v2"),
    _c("comm_gr_2004_athens", "gr", 2004,
       "Athens Olympics", "Olimpiadi di Atene",
       "First commemorative 2 euro coin ever issued, celebrating the Athens 2004 Olympics.",
       "Prima moneta commemorativa da 2 euro mai emessa, dedicata alle Olimpiadi di Atene 2004.",
       keywords=("athens", "athen", "olymp", "discobolus", "diskobol"), source="curated_v2"),
    _c("comm_it_2004_wfp", "it", 2004,
       "World Food Programme", "Programma Alimentare Mondiale",
       "Fifth decade of the World Food Programme headquartered in Rome.",
       "Quinto decennio del Programma Alimentare Mondiale con sede a Roma.",
       keywords=("world food", "wfp", "pam", "welternähr"), source="curated_v2"),
    _c("comm_it_2006_torino", "it", 2006,
       "Turin Winter Olympics", "Olimpiadi Invernali Torino",
       "20th Winter Olympic Games hosted in Turin in February 2006.",
       "XX Giochi olimpici invernali ospitati a Torino nel febbraio 2006.",
       keywords=("torino", "turin", "olymp", "winter"), source="curated_v2"),
    _c("comm_it_2007_tor", "it", 2007,
       "Treaty of Rome (50th Anniversary)", "Trattati di Roma (50° Anniversario)",
       "Italian issue of the joint 50th anniversary of the Treaty of Rome series.",
       "Emissione italiana della serie comune per il 50° anniversario dei Trattati di Roma.",
       keywords=("rome", "roma", "römische", "treaty", "trattat"), source="curated_v2"),
    _c("comm_it_2012_pascoli", "it", 2012,
       "Giovanni Pascoli", "Giovanni Pascoli",
       "100th anniversary of the death of Italian poet Giovanni Pascoli.",
       "Centenario della morte del poeta italiano Giovanni Pascoli.",
       keywords=("pascoli",), source="curated_v2"),
    _c("comm_it_2012_ten_years", "it", 2012,
       "10 Years of the Euro", "10 Anni dell'Euro",
       "Italian issue of the joint coin marking ten years of euro banknotes and coins.",
       "Emissione italiana della serie comune per i dieci anni dell'euro.",
       keywords=("10", "ten", "jahre", "anni", "euro"), source="curated_v2"),
    _c("comm_it_2014_carabinieri", "it", 2014,
       "Carabinieri 200th Anniversary", "Bicentenario dei Carabinieri",
       "200th anniversary of the foundation of the Arma dei Carabinieri.",
       "Bicentenario della fondazione dell'Arma dei Carabinieri.",
       keywords=("carabinieri",), source="curated_v2"),
    _c("comm_it_2015_flag", "it", 2015,
       "30 Years of the EU Flag", "30 Anni della Bandiera Europea",
       "Italian issue of the joint 30th anniversary of the European flag series.",
       "Emissione italiana per il 30° anniversario della bandiera europea.",
       keywords=("flag", "flagge", "bandiera", "drapeau"), source="curated_v2"),
    _c("comm_it_2021_roma", "it", 2021,
       "Rome Capital 150th Anniversary", "150 Anni di Roma Capitale",
       "150th anniversary of Rome becoming the capital of Italy.",
       "150° anniversario di Roma Capitale d'Italia.",
       keywords=("roma", "rome", "capitale", "capital", "dea"), source="curated_v2"),
    _c("comm_it_2022_erasmus", "it", 2022,
       "Erasmus Programme (35th Anniversary)", "Programma Erasmus (35° Anniversario)",
       "Italian issue marking 35 years of the Erasmus Programme.",
       "Emissione italiana per il 35° anniversario del programma Erasmus.",
       keywords=("erasmus",), source="curated_v2"),
    _c("comm_it_2022_falcone", "it", 2022,
       "Falcone and Borsellino", "Falcone e Borsellino",
       "30th anniversary of the deaths of magistrates Giovanni Falcone and Paolo Borsellino.",
       "30° anniversario della scomparsa dei giudici Giovanni Falcone e Paolo Borsellino.",
       keywords=("falcone", "borsellino"), source="curated_v2"),
    _c("comm_mc_2007_grace_kelly", "mc", 2007,
       "Grace Kelly", "Grace Kelly",
       "25th anniversary of the death of Princess Grace of Monaco.",
       "25° anniversario della scomparsa della principessa Grace di Monaco.",
       keywords=("grace", "kelly"), source="curated_v2"),
    _c("comm_nl_2013_abdication", "nl", 2013,
       "Double Portrait Abdication", "Annuncio di abdicazione",
       "Announcement of Queen Beatrix's abdication in favor of King Willem-Alexander.",
       "Annuncio dell'abdicazione della regina Beatrice in favore di Guglielmo Alessandro.",
       keywords=("abdication", "troonswissel", "beatrix", "willem"), source="curated_v2"),
    _c("comm_sm_2004_borghesi", "sm", 2004,
       "Bartolomeo Borghesi", "Bartolomeo Borghesi",
       "Honoring Italian numismatist and epigrapher Bartolomeo Borghesi.",
       "Omaggio al numismatico ed epigrafista Bartolomeo Borghesi.",
       keywords=("borghesi",), source="curated_v2"),
    _c("comm_va_2004_foundation", "va", 2004,
       "75th Anniversary of State Foundation", "75° Anniversario della Fondazione",
       "75th anniversary of the Lateran Pacts founding Vatican City State.",
       "75° anniversario dei Patti Lateranensi e della fondazione dello Stato Vaticano.",
       keywords=("75", "foundation", "lateran", "fondazione", "patti"), source="curated_v2"),

    # --- Expanded clean curated 2€ commemoratives (EN + IT verified) ---
    # Austria
    _c("comm_at_2007_tor", "at", 2007, "Treaty of Rome (50th Anniversary)", "Trattati di Roma (50° Anniversario)",
       "Austrian issue of the joint 50th anniversary of the Treaty of Rome.",
       "Emissione austriaca della serie comune per il 50° anniversario dei Trattati di Roma.",
       keywords=("rom", "rome", "römische", "verträge", "treaty")),
    _c("comm_at_2009_emu", "at", 2009, "10 Years of Economic and Monetary Union", "10 Anni dell'Unione Economica e Monetaria",
       "Austrian issue marking ten years of the Economic and Monetary Union.",
       "Emissione austriaca per i dieci anni dell'Unione Economica e Monetaria.",
       keywords=("währungsunion", "emu", "wwu", "monetary")),
    _c("comm_at_2016_oenb", "at", 2016, "Austrian National Bank 200th Anniversary", "Bicentenario della Banca Nazionale Austriaca",
       "200th anniversary of the Oesterreichische Nationalbank.",
       "200° anniversario della fondazione della Banca nazionale austriaca.",
       keywords=("nationalbank", "oenb", "bank")),
    _c("comm_at_2018_republic", "at", 2018, "100 Years of the Republic of Austria", "100 Anni della Repubblica d'Austria",
       "Centenary of the founding of the Republic of Austria in 1918.",
       "Centenario della fondazione della Repubblica d'Austria nel 1918.",
       keywords=("republik", "republic", "1918")),
    _c("comm_at_2022_erasmus", "at", 2022, "Erasmus Programme (35th Anniversary)", "Programma Erasmus (35° Anniversario)",
       "Austrian issue marking 35 years of the Erasmus Programme.",
       "Emissione austriaca per il 35° anniversario del programma Erasmus.",
       keywords=("erasmus",)),

    # Belgium
    _c("comm_be_2005_bleu", "be", 2005, "Belgium–Luxembourg Economic Union", "Unione economica Belgio-Lussemburgo",
       "Joint Belgian commemorative marking the Belgium–Luxembourg Economic Union.",
       "Commemorativa belga dedicata all'Unione economica Belgio-Lussemburgo.",
       keywords=("luxembourg", "economic", "bleu", "belgium")),
    _c("comm_be_2006_atomium", "be", 2006, "Renovation of the Atomium", "Ristrutturazione dell'Atomium",
       "Reopening of the restored Atomium landmark in Brussels.",
       "Riapertura dell'Atomium restaurato a Bruxelles.",
       keywords=("atomium",)),
    _c("comm_be_2007_tor", "be", 2007, "Treaty of Rome (50th Anniversary)", "Trattati di Roma (50° Anniversario)",
       "Belgian issue of the joint 50th anniversary of the Treaty of Rome.",
       "Emissione belga per il 50° anniversario dei Trattati di Roma.",
       keywords=("rom", "rome", "römische", "verträge", "treaty")),
    _c("comm_be_2009_braille", "be", 2009, "Louis Braille Bicentenary", "Bicentenario di Louis Braille",
       "200th anniversary of the birth of Louis Braille, creator of the tactile alphabet.",
       "200° anniversario della nascita di Louis Braille, inventore del sistema tattile.",
       keywords=("braille",)),
    _c("comm_be_2018_may68", "be", 2018, "50th Anniversary of May 1968", "50° Anniversario del Maggio 1968",
       "Commemorating the student movement of May 1968 in Belgium.",
       "Commemorazione dei movimenti studenteschi del maggio 1968 in Belgio.",
       keywords=("1968", "may", "mai", "student")),
    _c("comm_be_2022_healthcare", "be", 2022, "Healthcare Sector Gratitude", "Omaggio al settore sanitario",
       "Recognizing Belgian healthcare workers during the COVID-19 pandemic.",
       "Riconoscimento agli operatori sanitari belgi durante la pandemia.",
       keywords=("gesundheit", "health", "soins", "zorg", "care")),
    _c("comm_be_2024_presidency", "be", 2024, "EU Council Presidency 2024", "Presidenza del Consiglio UE 2024",
       "Belgian Presidency of the Council of the European Union in early 2024.",
       "Presidenza belga del Consiglio dell'Unione europea nel 2024.",
       keywords=("presidency", "2024", "eu")),

    # Germany
    _c("comm_de_2008_hamburg", "de", 2008, "St. Michael's Church Hamburg", "Chiesa di San Michele ad Amburgo",
       "German federal states series featuring St. Michael's Church in Hamburg.",
       "Serie dei Länder tedeschi dedicata alla chiesa di San Michele ad Amburgo.",
       keywords=("hamburg", "michaelis", "michael"), mint="A"),
    _c("comm_de_2009_emu", "de", 2009, "10 Years of Economic and Monetary Union", "10 Anni dell'Unione Economica e Monetaria",
       "German issue marking ten years of the Economic and Monetary Union.",
       "Emissione tedesca per i dieci anni dell'Unione Economica e Monetaria.",
       keywords=("währungsunion", "emu", "wwu", "monetary"), mint="A"),
    _c("comm_de_2010_bremen", "de", 2010, "Bremen Town Hall and Roland", "Municipio di Brema e statua di Rolando",
       "German federal states series featuring Bremen's UNESCO-listed town hall.",
       "Serie dei Länder tedeschi dedicata al municipio di Brema patrimonio UNESCO.",
       keywords=("bremen", "roland", "rathaus"), mint="A"),
    _c("comm_de_2011_nrw", "de", 2011, "Cologne Cathedral", "Duomo di Colonia",
       "German federal states series depicting North Rhine-Westphalia and Cologne Cathedral.",
       "Serie dei Länder tedeschi dedicata alla Renania Settentrionale-Vestfalia e al Duomo di Colonia.",
       keywords=("köln", "cologne", "dom", "nrw", "nordrhein"), mint="A"),
    _c("comm_de_2012_bayern", "de", 2012, "Neuschwanstein Castle", "Castello di Neuschwanstein",
       "German federal states series celebrating Bavaria and Neuschwanstein Castle.",
       "Serie dei Länder tedeschi dedicata alla Baviera e al castello di Neuschwanstein.",
       keywords=("bayern", "bavaria", "neuschwanstein"), mint="A"),
    _c("comm_de_2013_baden", "de", 2013, "Maulbronn Abbey", "Abbazia di Maulbronn",
       "German federal states series depicting Maulbronn Monastery in Baden-Württemberg.",
       "Serie dei Länder tedeschi dedicata al monastero di Maulbronn nel Baden-Württemberg.",
       keywords=("maulbronn", "baden"), mint="A"),
    _c("comm_de_2015_unity", "de", 2015, "25 Years of German Unity", "25 Anni dell'Unità Tedesca",
       "Quarter-century anniversary of German reunification in 1990.",
       "Venticinquesimo anniversario della riunificazione tedesca del 1990.",
       keywords=("einheit", "unity", "reunification"), mint="A"),
    _c("comm_de_2018_schmidt", "de", 2018, "Helmut Schmidt (100th Birth Anniversary)", "Helmut Schmidt (Centenario della nascita)",
       "Centenary of the birth of former German Chancellor Helmut Schmidt.",
       "Centenario della nascita dell'ex cancelliere tedesco Helmut Schmidt.",
       keywords=("schmidt", "helmut"), mint="A"),
    _c("comm_de_2019_bundesrat", "de", 2019, "70 Years of the Bundesrat", "70 Anni del Bundesrat",
       "70th anniversary of the founding of Germany's Federal Council (Bundesrat).",
       "70° anniversario dell'istituzione del Consiglio federale tedesco (Bundesrat).",
       keywords=("bundesrat",), mint="A"),
    _c("comm_de_2019_mauerfall", "de", 2019, "30th Anniversary of the Fall of the Berlin Wall", "30° Anniversario della Caduta del Muro di Berlino",
       "Joint Franco-German motif marking 30 years since the fall of the Berlin Wall.",
       "Emissione che celebra i 30 anni dalla caduta del Muro di Berlino.",
       keywords=("mauerfall", "berlin wall", "mauer"), mint="A"),
    _c("comm_de_2020_kniefall", "de", 2020, "50 Years of the Warsaw Genuflection", "50 Anni della Genuflessione di Varsavia",
       "Remembering Chancellor Willy Brandt's historic gesture in Warsaw in 1970.",
       "Ricordo del gesto storico del cancelliere Willy Brandt a Varsavia nel 1970.",
       keywords=("kniefall", "warschau", "brandt"), mint="A"),
    _c("comm_de_2022_erasmus", "de", 2022, "Erasmus Programme (35th Anniversary)", "Programma Erasmus (35° Anniversario)",
       "German issue marking 35 years of the Erasmus Programme.",
       "Emissione tedesca per il 35° anniversario del programma Erasmus.",
       keywords=("erasmus",), mint="A"),
    _c("comm_de_2023_elbphilharmonie", "de", 2023, "Elbphilharmonie Hamburg", "Elbphilharmonie di Amburgo",
       "Second federal states series opening coin featuring the Elbphilharmonie.",
       "Seconda serie dei Länder tedeschi dedicata alla Elbphilharmonie di Amburgo.",
       keywords=("elbphilharmonie", "hamburg"), mint="A"),
    _c("comm_de_2024_mecklenburg", "de", 2024, "Königsstuhl (Mecklenburg-Vorpommern)", "Königsstuhl (Meclemburgo-Pomerania)",
       "German federal states series depicting the chalk cliffs of Jasmund National Park.",
       "Serie dei Länder tedeschi dedicata alle scogliere di gesso del Königsstuhl.",
       keywords=("königsstuhl", "mecklenburg", "vorpommern", "jasmund"), mint="A"),

    # Estonia
    _c("comm_ee_2019_tartu_uni", "ee", 2019, "University of Tartu Centenary", "Centenario dell'Università di Tartu",
       "100th anniversary of the Estonian-language University of Tartu.",
       "Centenario dell'Università di Tartu in lingua estone.",
       keywords=("tartu", "universit")),
    _c("comm_ee_2020_tartu_peace", "ee", 2020, "Peace Treaty of Tartu Centenary", "Centenario del Trattato di Pace di Tartu",
       "100th anniversary of the signing of the Treaty of Tartu in 1920.",
       "Centenario della firma del Trattato di Pace di Tartu nel 1920.",
       keywords=("frieden", "peace", "tartu")),
    _c("comm_ee_2022_ukraine", "ee", 2022, "Ukraine and Freedom (Slava Ukraini)", "Ucraina e Libertà (Slava Ukraini)",
       "Estonian coin supporting freedom and solidarity with Ukraine.",
       "Moneta estone dedicata alla libertà e alla solidarietà con l'Ucraina.",
       keywords=("ukrain", "slava")),

    # Spain
    _c("comm_es_2007_tor", "es", 2007, "Treaty of Rome (50th Anniversary)", "Trattati di Roma (50° Anniversario)",
       "Spanish issue of the joint 50th anniversary of the Treaty of Rome.",
       "Emissione spagnola per il 50° anniversario dei Trattati di Roma.",
       keywords=("rom", "rome", "römische", "treaty")),
    _c("comm_es_2009_emu", "es", 2009, "10 Years of Economic and Monetary Union", "10 Anni dell'Unione Economica e Monetaria",
       "Spanish issue marking ten years of the Economic and Monetary Union.",
       "Emissione spagnola per i dieci anni dell'Unione Economica e Monetaria.",
       keywords=("währungsunion", "emu", "wwu", "monetary")),
    _c("comm_es_2010_cordoba", "es", 2010, "Historic Centre of Córdoba", "Centro Storico di Cordova",
       "First coin in Spain's UNESCO World Heritage series depicting the Mosque-Cathedral.",
       "Prima moneta della serie UNESCO spagnola raffigurante la Moschea-Cattedrale di Cordova.",
       keywords=("cordoba", "córdoba", "mezquita")),
    _c("comm_es_2011_alhambra", "es", 2011, "Alhambra of Granada", "Alhambra di Granada",
       "Spain's UNESCO series featuring the Court of the Lions at the Alhambra.",
       "Serie UNESCO spagnola dedicata al Cortile dei Leoni dell'Alhambra di Granada.",
       keywords=("alhambra", "granada", "lions")),
    _c("comm_es_2014_park_guell", "es", 2014, "Works of Antoni Gaudí (Park Güell)", "Opere di Antoni Gaudí (Park Güell)",
       "UNESCO series honoring Antoni Gaudí and Park Güell in Barcelona.",
       "Serie UNESCO spagnola dedicata ad Antoni Gaudí e al Park Güell di Barcellona.",
       keywords=("guell", "güell", "gaudi", "gaudí")),
    _c("comm_es_2016_segovia", "es", 2016, "Old Town and Aqueduct of Segovia", "Città Vecchia e Acquedotto di Segovia",
       "UNESCO series depicting the Roman Aqueduct of Segovia.",
       "Serie UNESCO spagnola raffigurante l'acquedotto romano di Segovia.",
       keywords=("segovia", "aqueduct")),
    _c("comm_es_2020_mudejar", "es", 2020, "Mudéjar Architecture of Aragon", "Architettura Mudéjar d'Aragona",
       "UNESCO series highlighting the Tower of El Salvador in Teruel.",
       "Serie UNESCO spagnola dedicata alla Torre del Salvador di Teruel.",
       keywords=("mudejar", "mudéjar", "aragon", "teruel")),
    _c("comm_es_2022_elcano", "es", 2022, "Juan Sebastián Elcano", "Juan Sebastián Elcano",
       "500th anniversary of the first circumnavigation of the globe.",
       "500° anniversario della prima circumnavigazione del globo.",
       keywords=("elcano", "magellan")),
    _c("comm_es_2024_seville", "es", 2024, "Seville Cathedral and Alcázar", "Cattedrale e Alcázar di Siviglia",
       "UNESCO series showcasing the Cathedral, Alcázar and Archive of the Indies in Seville.",
       "Serie UNESCO dedicata alla Cattedrale, Alcázar e Archivio delle Indie di Siviglia.",
       keywords=("sevilla", "seville", "alcazar")),

    # Finland
    _c("comm_fi_2004_enlargement", "fi", 2004, "EU Enlargement 2004", "Allargamento dell'Unione europea 2004",
       "Celebrating the historic enlargement of the European Union to ten new members.",
       "Celebrazione dello storico allargamento dell'Unione europea a dieci nuovi Stati.",
       keywords=("enlargement", "erweiterung", "allargamento")),
    _c("comm_fi_2005_un", "fi", 2005, "United Nations 60th & Finland 50th", "60° Anniversario ONU e 50° Finlandia",
       "60 years of the United Nations and 50 years of Finland's UN membership.",
       "60° anniversario delle Nazioni Unite e 50° dell'ingresso finlandese nell'ONU.",
       keywords=("united nations", "nations", "vereinte nationen", "un ")),
    _c("comm_fi_2006_suffrage", "fi", 2006, "Universal and Equal Suffrage", "Suffragio universale e uguale",
       "Centenary of universal and equal voting rights in Finland.",
       "Centenario del suffragio universale e paritario in Finlandia.",
       keywords=("wahlen", "suffrage", "voting")),
    _c("comm_fi_2007_tor", "fi", 2007, "Treaty of Rome (50th Anniversary)", "Trattati di Roma (50° Anniversario)",
       "Finnish issue of the joint 50th anniversary of the Treaty of Rome.",
       "Emissione finlandese per il 50° anniversario dei Trattati di Roma.",
       keywords=("rom", "rome", "römische", "treaty")),
    _c("comm_fi_2015_sibelius", "fi", 2015, "Jean Sibelius (150th Birth Anniversary)", "Jean Sibelius (150° anniversario)",
       "150th anniversary of the birth of Finnish composer Jean Sibelius.",
       "150° anniversario della nascita del compositore finlandese Jean Sibelius.",
       keywords=("sibelius",)),
    _c("comm_fi_2017_independence", "fi", 2017, "100 Years of Finnish Independence", "100 Anni dell'Indipendenza della Finlandia",
       "Centenary of Finland's independence declared in December 1917.",
       "Centenario dell'indipendenza della Finlandia proclamata nel 1917.",
       keywords=("independence", "1917", "suomi")),

    # France
    _c("comm_fr_2010_appeal", "fr", 2010, "Appeal of 18 June 1940", "Appello del 18 giugno 1940",
       "70th anniversary of General Charles de Gaulle's Appeal of 18 June.",
       "70° anniversario dello storico Appello del 18 giugno del generale De Gaulle.",
       keywords=("gaulle", "18 juin", "june", "appel")),
    _c("comm_fr_2013_elysee", "fr", 2013, "50 Years of the Élysée Treaty", "50 Anni del Trattato dell'Eliseo",
       "Half-century of Franco-German friendship sealed by the Élysée Treaty.",
       "Cinquantesimo anniversario del Trattato dell'Eliseo tra Francia e Germania.",
       keywords=("elysee", "élysée", "elysée")),
    _c("comm_fr_2014_dday", "fr", 2014, "70th Anniversary of D-Day", "70° Anniversario dello Sbarco in Normandia",
       "Remembering the Normandy landings of 6 June 1944.",
       "Commemorazione dello Sbarco in Normandia del 6 giugno 1944.",
       keywords=("normand", "d-day", "dday", "1944")),
    _c("comm_fr_2015_peace", "fr", 2015, "70 Years of Peace in Europe", "70 Anni di Pace in Europa",
       "Celebrating seven decades of peace across Europe since 1945.",
       "Celebrazione dei settant'anni di pace in Europa dal 1945.",
       keywords=("paix", "peace", "frieden")),
    _c("comm_fr_2016_euro2016", "fr", 2016, "UEFA Euro 2016", "UEFA Euro 2016",
       "European Football Championship hosted by France in 2016.",
       "Campionato europeo di calcio ospitato in Francia nel 2016.",
       keywords=("uefa", "football", "2016")),
    _c("comm_fr_2017_rodin", "fr", 2017, "Auguste Rodin Centenary", "Centenario di Auguste Rodin",
       "100th anniversary of the death of French sculptor Auguste Rodin.",
       "Centenario della morte dello scultore francese Auguste Rodin.",
       keywords=("rodin",)),
    _c("comm_fr_2019_asterix", "fr", 2019, "60th Anniversary of Astérix", "60° Anniversario di Astérix",
       "60 years since the debut of the iconic comic character Astérix.",
       "60° anniversario dalla nascita del celebre personaggio a fumetti Astérix.",
       keywords=("asterix", "astérix")),
    _c("comm_fr_2022_chirac", "fr", 2022, "Jacques Chirac (90th Birth Anniversary)", "Jacques Chirac (90° anniversario)",
       "Honoring former French President Jacques Chirac on his 90th birth anniversary.",
       "Omaggio all'ex presidente francese Jacques Chirac nel 90° anniversario della nascita.",
       keywords=("chirac",)),
    _c("comm_fr_2023_rugby", "fr", 2023, "Rugby World Cup 2023", "Coppa del Mondo di Rugby 2023",
       "Rugby World Cup hosted across France in autumn 2023.",
       "Coppa del Mondo di Rugby ospitata in Francia nell'autunno 2023.",
       keywords=("rugby",)),
    _c("comm_fr_2024_notredame", "fr", 2024, "Notre-Dame de Paris Reopening", "Riapertura di Notre-Dame de Paris",
       "Celebrating the restoration and reopening of Notre-Dame Cathedral.",
       "Celebrazione del restauro e della riapertura della cattedrale di Notre-Dame.",
       keywords=("notre", "dame")),

    # Greece
    _c("comm_gr_2007_tor", "gr", 2007, "Treaty of Rome (50th Anniversary)", "Trattati di Roma (50° Anniversario)",
       "Greek issue of the joint 50th anniversary of the Treaty of Rome.",
       "Emissione greca per il 50° anniversario dei Trattati di Roma.",
       keywords=("rom", "rome", "römische", "treaty")),
    _c("comm_gr_2009_emu", "gr", 2009, "10 Years of Economic and Monetary Union", "10 Anni dell'Unione Economica e Monetaria",
       "Greek issue marking ten years of the Economic and Monetary Union.",
       "Emissione greca per i dieci anni dell'Unione Economica e Monetaria.",
       keywords=("währungsunion", "emu", "wwu", "monetary")),
    _c("comm_gr_2010_marathon", "gr", 2010, "2,500th Anniversary of the Battle of Marathon", "2500° Anniversario della Battaglia di Maratona",
       "Commemorating the historic Battle of Marathon of 490 BC.",
       "Commemorazione della storica Battaglia di Maratona del 490 a.C.",
       keywords=("marathon", "maratona")),
    _c("comm_gr_2013_crete", "gr", 2013, "Union of Crete with Greece", "Unione di Creta alla Grecia",
       "Centenary of the union of Crete with Greece in 1913.",
       "Centenario dell'unione di Creta alla Grecia nel 1913.",
       keywords=("crete", "kreta", "creta")),
    _c("comm_gr_2020_thermopylae", "gr", 2020, "2,500th Anniversary of the Battle of Thermopylae", "2500° Anniversario delle Termopili",
       "Honoring the ancient Battle of Thermopylae of 480 BC.",
       "Commemorazione della battaglia delle Termopili del 480 a.C.",
       keywords=("thermopyl", "termopil")),
    _c("comm_gr_2023_callas", "gr", 2023, "Maria Callas Centenary", "Centenario di Maria Callas",
       "100th anniversary of the birth of soprano Maria Callas.",
       "100° anniversario della nascita del soprano Maria Callas.",
       keywords=("callas",)),

    # Ireland
    _c("comm_ie_2007_tor", "ie", 2007, "Treaty of Rome (50th Anniversary)", "Trattati di Roma (50° Anniversario)",
       "Irish issue of the joint 50th anniversary of the Treaty of Rome.",
       "Emissione irlandese per il 50° anniversario dei Trattati di Roma.",
       keywords=("rom", "rome", "römische", "treaty")),
    _c("comm_ie_2009_emu", "ie", 2009, "10 Years of Economic and Monetary Union", "10 Anni dell'Unione Economica e Monetaria",
       "Irish issue marking ten years of the Economic and Monetary Union.",
       "Emissione irlandese per i dieci anni dell'Unione Economica e Monetaria.",
       keywords=("währungsunion", "emu", "wwu", "monetary")),
    _c("comm_ie_2016_hibernia", "ie", 2016, "Centenary of the 1916 Easter Rising", "Centenario della Rivolta di Pasqua 1916",
       "100th anniversary of the 1916 Easter Rising depicting Hibernia.",
       "Centenario della Rivolta di Pasqua del 1916 raffigurante la statua di Hibernia.",
       keywords=("hibernia", "easter", "1916")),

    # Italy
    _c("comm_it_2005_constitution", "it", 2005, "1st Anniversary of the European Constitution", "1° Anniversario della Costituzione europea",
       "First anniversary of the signing of the Treaty establishing a Constitution for Europe.",
       "Primo anniversario della firma del Trattato che istituisce una Costituzione per l'Europa.",
       keywords=("costituz", "constitution")),
    _c("comm_it_2008_human_rights", "it", 2008, "60 Years of the Universal Declaration of Human Rights", "60° Anniversario dei Diritti Umani",
       "60th anniversary of the Universal Declaration of Human Rights.",
       "60° anniversario della Dichiarazione universale dei diritti umani.",
       keywords=("human rights", "diritti", "menschenrecht")),
    _c("comm_it_2009_braille", "it", 2009, "Louis Braille Bicentenary", "Bicentenario di Louis Braille",
       "200th anniversary of the birth of Louis Braille.",
       "200° anniversario della nascita di Louis Braille.",
       keywords=("braille",)),
    _c("comm_it_2009_emu", "it", 2009, "10 Years of Economic and Monetary Union", "10 Anni dell'Unione Economica e Monetaria",
       "Italian issue marking ten years of the Economic and Monetary Union.",
       "Emissione italiana per i dieci anni dell'Unione Economica e Monetaria.",
       keywords=("währungsunion", "emu", "wwu", "monetary")),
    _c("comm_it_2010_cavour", "it", 2010, "Camillo Benso, Count of Cavour", "Camillo Benso, Conte di Cavour",
       "200th anniversary of the birth of statesman Camillo Benso di Cavour.",
       "Bicentenario della nascita dello statista Camillo Benso di Cavour.",
       keywords=("cavour",)),
    _c("comm_it_2011_unification", "it", 2011, "150 Years of Italian Unification", "150° Anniversario dell'Unità d'Italia",
       "Celebrating the 150th anniversary of the Unification of Italy (1861–2011).",
       "Celebrazione del 150° anniversario dell'Unità d'Italia (1861–2011).",
       keywords=("unit", "150", "1861")),
    _c("comm_it_2013_verdi", "it", 2013, "Giuseppe Verdi Bicentenary", "Bicentenario di Giuseppe Verdi",
       "200th anniversary of the birth of composer Giuseppe Verdi.",
       "Bicentenario della nascita del compositore Giuseppe Verdi.",
       keywords=("verdi",)),
    _c("comm_it_2013_boccaccio", "it", 2013, "Giovanni Boccaccio (700th Anniversary)", "Giovanni Boccaccio (700° anniversario)",
       "700th anniversary of the birth of writer Giovanni Boccaccio.",
       "700° anniversario della nascita dello scrittore Giovanni Boccaccio.",
       keywords=("boccaccio",)),
    _c("comm_it_2014_galileo", "it", 2014, "Galileo Galilei (450th Birth Anniversary)", "Galileo Galilei (450° anniversario)",
       "450th anniversary of the birth of scientist Galileo Galilei.",
       "450° anniversario della nascita dello scienziato Galileo Galilei.",
       keywords=("galile",)),
    _c("comm_it_2015_expo", "it", 2015, "Expo Milano 2015", "Expo Milano 2015",
       "Universal Exposition hosted in Milan on the theme Feeding the Planet.",
       "Esposizione universale ospitata a Milano sul tema Nutrire il Pianeta.",
       keywords=("expo", "milano", "milan")),
    _c("comm_it_2016_donatello", "it", 2016, "Donatello (550th Death Anniversary)", "Donatello (550° anniversario)",
       "550th anniversary of the death of Renaissance sculptor Donatello.",
       "550° anniversario della scomparsa dello scultore rinascimentale Donatello.",
       keywords=("donatello",)),
    _c("comm_it_2017_san_marco", "it", 2017, "400th Anniversary of Basilica of San Marco", "400° Anniversario della Basilica di San Marco",
       "400th anniversary of the completion of St. Mark's Basilica in Venice.",
       "400° anniversario del completamento della Basilica di San Marco a Venezia.",
       keywords=("marco", "venezia", "venice")),
    _c("comm_it_2018_constitution", "it", 2018, "70th Anniversary of the Italian Constitution", "70° Anniversario della Costituzione italiana",
       "70 years since the entry into force of the Constitution of the Italian Republic.",
       "70° anniversario dell'entrata in vigore della Costituzione della Repubblica Italiana.",
       keywords=("costituz", "constitution", "1948")),
    _c("comm_it_2019_leonardo", "it", 2019, "Leonardo da Vinci (500th Anniversary)", "Leonardo da Vinci (500° anniversario)",
       "500th anniversary of the death of Renaissance polymath Leonardo da Vinci.",
       "500° anniversario della morte di Leonardo da Vinci.",
       keywords=("leonardo", "vinci")),
    _c("comm_it_2020_firefighters", "it", 2020, "80 Years of the National Fire Corps", "80° Anniversario dei Vigili del Fuoco",
       "80th anniversary of the foundation of Italy's Corpo Nazionale dei Vigili del Fuoco.",
       "80° anniversario della fondazione del Corpo Nazionale dei Vigili del Fuoco.",
       keywords=("vigili", "fuoco", "fire")),
    _c("comm_it_2021_healthcare", "it", 2021, "Healthcare Professionals", "Professioni Sanitarie",
       "Tribute to Italian healthcare professionals with the inscription GRAZIE.",
       "Omaggio agli operatori sanitari italiani con la scritta GRAZIE.",
       keywords=("grazie", "sanit", "health")),
    _c("comm_it_2023_air_force", "it", 2023, "Italian Air Force Centenary", "Centenario dell'Aeronautica Militare",
       "100th anniversary of the foundation of Italy's Aeronautica Militare.",
       "Centenario della fondazione dell'Aeronautica Militare italiana.",
       keywords=("aeronautica", "air force")),
    _c("comm_it_2024_gdf", "it", 2024, "Guardia di Finanza 250th Anniversary", "250° Anniversario della Guardia di Finanza",
       "250th anniversary of the founding of Italy's Guardia di Finanza.",
       "250° anniversario della fondazione della Guardia di Finanza.",
       keywords=("finanza", "gdf")),

    # Lithuania
    _c("comm_lt_2015_language", "lt", 2015, "Lithuanian Language (AČIŪ)", "Lingua lituana (AČIŪ)",
       "First Lithuanian commemorative celebrating the national language.",
       "Prima moneta commemorativa lituana dedicata alla lingua nazionale.",
       keywords=("aciu", "ačiū", "language", "sprache")),
    _c("comm_lt_2019_sutartines", "lt", 2019, "Sutartinės Polyphonic Songs", "Canti polifonici Sutartinės",
       "UNESCO-listed traditional Lithuanian multipart singing.",
       "Tradizione lituana dei canti polifonici Sutartinės patrimonio UNESCO.",
       keywords=("sutartin",)),
    _c("comm_lt_2020_aukstaitija", "lt", 2020, "Aukštaitija Ethnographic Region", "Regione etnografica di Aukštaitija",
       "Lithuanian ethnographic regions series dedicated to Aukštaitija.",
       "Serie sulle regioni etnografiche lituane dedicata ad Aukštaitija.",
       keywords=("aukstaitija", "aukštaitija")),
    _c("comm_lt_2021_zuvintas", "lt", 2021, "Žuvintas Biosphere Reserve", "Riserva della Biosfera di Žuvintas",
       "Celebrating the UNESCO Žuvintas Biosphere Reserve in Lithuania.",
       "Celebrazione della Riserva della Biosfera UNESCO di Žuvintas.",
       keywords=("zuvint", "žuvint")),

    # Luxembourg
    _c("comm_lu_2004_monogram", "lu", 2004, "Effigy and Monogram of Grand Duke Henri", "Effigie e monogramma del Granduca Henri",
       "First Luxembourgish 2 euro commemorative depicting Grand Duke Henri.",
       "Prima commemorativa lussemburghese con il monogramma del Granduca Enrico.",
       keywords=("henri", "monogram")),
    _c("comm_lu_2005_adolphe", "lu", 2005, "Grand Duke Henri & Grand Duke Adolphe", "Granduca Henri e Granduca Adolfo",
       "50th birthday of Grand Duke Henri and centenary of Grand Duke Adolphe's death.",
       "50° compleanno del Granduca Enrico e centenario della morte del Granduca Adolfo.",
       keywords=("adolphe", "adolfo")),
    _c("comm_lu_2007_tor", "lu", 2007, "Treaty of Rome (50th Anniversary)", "Trattati di Roma (50° Anniversario)",
       "Luxembourgish issue of the joint 50th anniversary of the Treaty of Rome.",
       "Emissione lussemburghese per il 50° anniversario dei Trattati di Roma.",
       keywords=("rom", "rome", "römische", "treaty")),
    _c("comm_lu_2012_wedding", "lu", 2012, "Royal Wedding of Guillaume and Stéphanie", "Matrimonio reale di Guillaume e Stéphanie",
       "Commemorating the wedding of Hereditary Grand Duke Guillaume and Countess Stéphanie.",
       "Celebrazione delle nozze del Granduca ereditario Guglielmo e Stéphanie.",
       keywords=("wedding", "guillaume", "stephanie", "hochzeit")),

    # Latvia
    _c("comm_lv_2014_riga", "lv", 2014, "Riga European Capital of Culture", "Riga Capitale Europea della Cultura",
       "Celebrating Riga's designation as European Capital of Culture 2014.",
       "Celebrazione di Riga Capitale europea della cultura 2014.",
       keywords=("riga",)),
    _c("comm_lv_2015_stork", "lv", 2015, "Black Stork (Endangered Species)", "Cicogna nera (Specie protetta)",
       "Highlighting conservation of the endangered black stork in Latvia.",
       "Dedicata alla tutela della cicogna nera in Lettonia.",
       keywords=("stork", "storch", "cicogna")),

    # Malta
    _c("comm_mt_2011_elections", "mt", 2011, "First Elected Representatives (1849)", "Primi rappresentanti eletti (1849)",
       "First coin in Malta's Constitutional History series.",
       "Prima moneta della serie dedicata alla storia costituzionale di Malta.",
       keywords=("1849", "election", "constitutional")),
    _c("comm_mt_2015_flight", "mt", 2015, "First Flight from Malta Centenary", "Centenario del primo volo da Malta",
       "100th anniversary of the first flight launched from Malta in 1915.",
       "Centenario del primo volo decollato da Malta nel 1915.",
       keywords=("flight", "flug", "1915")),

    # Netherlands
    _c("comm_nl_2007_tor", "nl", 2007, "Treaty of Rome (50th Anniversary)", "Trattati di Roma (50° Anniversario)",
       "Dutch issue of the joint 50th anniversary of the Treaty of Rome.",
       "Emissione olandese per il 50° anniversario dei Trattati di Roma.",
       keywords=("rom", "rome", "römische", "treaty")),
    _c("comm_nl_2009_emu", "nl", 2009, "10 Years of Economic and Monetary Union", "10 Anni dell'Unione Economica e Monetaria",
       "Dutch issue marking ten years of the Economic and Monetary Union.",
       "Emissione olandese per i dieci anni dell'Unione Economica e Monetaria.",
       keywords=("währungsunion", "emu", "wwu", "monetary")),
    _c("comm_nl_2011_erasmus", "nl", 2011, "500 Years of In Praise of Folly (Erasmus)", "500 Anni dell'Elogio della Follia (Erasmo)",
       "Celebrating Desiderius Erasmus's landmark work published in 1511.",
       "500° anniversario della pubblicazione dell'Elogio della Follia di Erasmo da Rotterdam.",
       keywords=("erasmus", "folly", "lof")),
    _c("comm_nl_2013_kingdom", "nl", 2013, "200 Years of the Kingdom of the Netherlands", "200 Anni del Regno dei Paesi Bassi",
       "Bicentenary of the founding of the Kingdom of the Netherlands.",
       "Bicentenario della fondazione del Regno dei Paesi Bassi.",
       keywords=("kingdom", "koninkrijk", "200")),

    # Portugal
    _c("comm_pt_2007_tor", "pt", 2007, "Treaty of Rome (50th Anniversary)", "Trattati di Roma (50° Anniversario)",
       "Portuguese issue of the joint 50th anniversary of the Treaty of Rome.",
       "Emissione portoghese per il 50° anniversario dei Trattati di Roma.",
       keywords=("rom", "rome", "römische", "treaty")),
    _c("comm_pt_2009_lusophone", "pt", 2009, "2nd Lusophone Games", "II Giochi della Lusofonia",
       "Second edition of the Lusophone Games hosted in Lisbon.",
       "Seconda edizione dei Giochi della Lusofonia ospitata a Lisbona.",
       keywords=("lusof", "lisbon")),
    _c("comm_pt_2011_pinto", "pt", 2011, "Fernão Mendes Pinto", "Fernão Mendes Pinto",
       "500th anniversary of the birth of explorer and writer Fernão Mendes Pinto.",
       "500° anniversario della nascita dell'esploratore e scrittore Fernão Mendes Pinto.",
       keywords=("pinto", "fernao", "fernão")),
    _c("comm_pt_2016_rio", "pt", 2016, "Portuguese Team at Rio 2016", "Squadra Olimpica Portoghese a Rio 2016",
       "Honoring Portugal's Olympic athletes competing in Rio de Janeiro.",
       "Omaggio agli atleti portoghesi ai Giochi olimpici di Rio 2016.",
       keywords=("rio", "olymp")),
    _c("comm_pt_2023_wyd", "pt", 2023, "World Youth Day Lisbon 2023", "Giornata Mondiale della Gioventù Lisbona 2023",
       "World Youth Day gathering hosted in Lisbon in August 2023.",
       "Giornata Mondiale della Gioventù ospitata a Lisbona nell'agosto 2023.",
       keywords=("lisboa", "lisbon", "jmj", "youth")),

    # Slovenia
    _c("comm_si_2007_tor", "si", 2007, "Treaty of Rome (50th Anniversary)", "Trattati di Roma (50° Anniversario)",
       "Slovenian issue of the joint 50th anniversary of the Treaty of Rome.",
       "Emissione slovena per il 50° anniversario dei Trattati di Roma.",
       keywords=("rom", "rome", "römische", "treaty")),
    _c("comm_si_2008_trubar", "si", 2008, "Primož Trubar (500th Birth Anniversary)", "Primož Trubar (500° anniversario)",
       "500th anniversary of the birth of Slovene reformer Primož Trubar.",
       "500° anniversario della nascita del riformatore sloveno Primož Trubar.",
       keywords=("trubar",)),
    _c("comm_si_2015_emona", "si", 2015, "2,000 Years of Emona (Ljubljana)", "2000 Anni di Emona (Lubiana)",
       "Bimillennium of the founding of the Roman settlement Emona.",
       "Bimillenario della fondazione dell'insediamento romano di Emona.",
       keywords=("emona", "ljubljana")),

    # Slovakia
    _c("comm_sk_2009_velvet", "sk", 2009, "20 Years of the Velvet Revolution", "20° Anniversario della Rivoluzione di Velluto",
       "Marking 20 years since the peaceful Velvet Revolution of November 1989.",
       "20° anniversario della pacifica Rivoluzione di Velluto del novembre 1989.",
       keywords=("velvet", "1989", "samt")),
    _c("comm_sk_2013_cyril", "sk", 2013, "Saints Cyril and Methodius", "Santi Cirillo e Metodio",
       "1,150th anniversary of the mission of Saints Cyril and Methodius to Great Moravia.",
       "1150° anniversario della missione dei Santi Cirillo e Metodio nella Grande Moravia.",
       keywords=("cyril", "method", "kyrill")),

    # San Marino
    _c("comm_sm_2005_physics", "sm", 2005, "World Year of Physics 2005", "Anno Internazionale della Fisica 2005",
       "Commemorating the International Year of Physics honoring Albert Einstein.",
       "Celebrazione dell'Anno Internazionale della Fisica in onore di Albert Einstein.",
       keywords=("physic", "fisica", "galile", "2005")),
    _c("comm_sm_2006_columbus", "sm", 2006, "Christopher Columbus (500th Death Anniversary)", "Cristoforo Colombo (500° anniversario)",
       "500th anniversary of the death of explorer Christopher Columbus.",
       "500° anniversario della morte del navigatore Cristoforo Colombo.",
       keywords=("columbus", "colombo")),
    _c("comm_sm_2015_dante", "sm", 2015, "Dante Alighieri (750th Birth Anniversary)", "Dante Alighieri (750° anniversario)",
       "750th anniversary of the birth of Italian poet Dante Alighieri.",
       "750° anniversario della nascita del sommo poeta Dante Alighieri.",
       keywords=("dante",)),
    _c("comm_sm_2019_leonardo", "sm", 2019, "Leonardo da Vinci (500th Death Anniversary)", "Leonardo da Vinci (500° anniversario)",
       "500th anniversary of the death of Leonardo da Vinci.",
       "500° anniversario della morte di Leonardo da Vinci.",
       keywords=("leonardo", "vinci")),

    # Vatican City
    _c("comm_va_2005_wyd", "va", 2005, "20th World Youth Day Cologne", "XX Giornata Mondiale della Gioventù Colonia",
       "Celebration of the 20th World Youth Day held in Cologne in August 2005.",
       "Celebrazione della XX Giornata Mondiale della Gioventù a Colonia.",
       keywords=("cologn", "köln", "youth", "weltjugend")),
    _c("comm_va_2006_swiss_guard", "va", 2006, "500 Years of the Pontifical Swiss Guard", "500 Anni della Guardia Svizzera Pontificia",
       "Half-millennium of the Pontifical Swiss Guard founded in 1506.",
       "Cinquecentesimo anniversario della Guardia Svizzera Pontificia.",
       keywords=("swiss", "schweizer", "guardia")),
    _c("comm_va_2013_sede_vacante", "va", 2013, "Sede Vacante MMXIII", "Sede Vacante MMXIII",
       "Special commemorative coin marking the 2013 papal interregnum.",
       "Moneta commemorativa speciale per la Sede Vacante del 2013.",
       keywords=("sede", "vacante")),
    _c("comm_va_2015_families", "va", 2015, "8th World Meeting of Families", "VIII Incontro Mondiale delle Famiglie",
       "World Meeting of Families held in Philadelphia in September 2015.",
       "Incontro Mondiale delle Famiglie tenutosi a Filadelfia nel 2015.",
       keywords=("famil", "philadelphia")),
]

# Skip non-coin/edge/map images returned by Commons categories.
BAD_FILENAME_TOKENS = (
    "edge",
    "rand",
    "map",
    "carte",
    "reverse",
    "rückseite",
    "wertseite",
    "common side",
    "expected",
    "vector",
    "flag",
    "logo",
    "symbol",
    "collage",
    "set ",
    "starter",
)

# Spurious tokens from raw Commons filenames that must NEVER appear in catalog titles.
SPURIOUS_TITLE_PATTERNS = (
    re.compile(r"\bm[uü]nzkabinett\b", re.IGNORECASE),
    re.compile(r"\bberlin\s+\d{6,}\b", re.IGNORECASE),
    re.compile(r"\.(?:jpg|jpeg|png|webp|svg)\b", re.IGNORECASE),
    re.compile(r"\bmoeda comemorativa\b", re.IGNORECASE),
    re.compile(r"\bmohammad nemat\b", re.IGNORECASE),
    re.compile(r"\baus dem jahr\b", re.IGNORECASE),
    re.compile(r"\bq10\d{5,}\b", re.IGNORECASE),
    re.compile(r"\bherdenkingsmunt\b", re.IGNORECASE),
    re.compile(r"\brömische verträge\b", re.IGNORECASE),
    re.compile(r"\bwährungsunion\b", re.IGNORECASE),
    re.compile(r"\bgedenkmünzen?\b", re.IGNORECASE),
    re.compile(r"\b(?:2\s*euro\s*)?d[_\s]+30mauerfall\b", re.IGNORECASE),
)

STOPWORDS = {
    "euro", "eur", "coin", "coins", "moneta", "commemorative", "commemorativa",
    "anniversary", "anniversario", "years", "year", "jahre", "anni", "ans",
    "state", "stato", "republic", "repubblica", "europe", "europa", "european",
    "union", "unione", "program", "programme", "series", "serie", "deutschland",
    "bundesrepublik", "osterreich", "austria", "belgien", "belgium", "belgio",
    "italien", "italy", "italia", "espana", "spain", "spagna", "france",
    "francia", "germany", "germania", "finland", "finlandia", "greece",
    "grecia", "ireland", "irlanda", "portugal", "portogallo", "slovenia",
    "slovakia", "slovacchia", "estonia", "latvia", "lettonia", "lithuania",
    "lituania", "luxembourg", "lussemburgo", "malta", "netherlands", "paesi",
    "bassi", "cyprus", "cipro", "croatia", "croazia", "andorra", "monaco",
    "marino", "vatican", "vaticano", "citta", "city", "the", "and", "for",
    "with", "del", "della", "degli", "delle", "nel", "nella", "von", "der",
    "die", "das", "des",
}


def strip_html(raw: str | None) -> str:
    if not raw:
        return ""
    cleaned = re.sub(
        r"<span[^>]*display\s*:\s*none[^>]*>.*?</span>",
        "",
        raw,
        flags=re.IGNORECASE | re.DOTALL,
    )
    cleaned = re.sub(r"<[^>]+>", " ", cleaned)
    cleaned = html.unescape(cleaned)
    return re.sub(r"\s+", " ", cleaned).strip()


def slugify(text: str, max_len: int = 44) -> str:
    lowered = text.lower()
    lowered = re.sub(r"[^a-z0-9]+", "_", lowered).strip("_")
    return (lowered[:max_len].strip("_")) or "issue"


def normalize_semantic_title(text: str, issuer_id: str, year: int) -> str:
    """Strip issuer prefix, year, currency marker and punctuation for deduplication."""
    cleaned = text.lower()
    cleaned = cleaned.replace("€", " ").replace("—", " ").replace("–", " ")
    cleaned = re.sub(rf"\b{year}\b", " ", cleaned)
    cleaned = re.sub(r"\b2\s*(?:euro|eur)\b", " ", cleaned)
    _, _, name_en, name_it, _ = ISSUER_BY_ID[issuer_id]
    for prefix in (name_en.lower(), name_it.lower()):
        cleaned = re.sub(rf"\b{re.escape(prefix)}\b", " ", cleaned)
    return re.sub(r"[^a-z0-9]+", " ", cleaned).strip()


def distinctive_tokens(text: str) -> set[str]:
    norm = slugify(text, 120)
    return {
        t for t in norm.split("_")
        if len(t) >= 4 and not t.isdigit() and t not in STOPWORDS
    }


class PoliteHttpClient:
    def __init__(self, delay: float = 0.30, max_retries: int = 4) -> None:
        self.delay = max(0.0, delay)
        self.max_retries = max_retries
        self._last_request_ts = 0.0

    def get_json(self, url: str) -> dict[str, Any]:
        for attempt in range(self.max_retries + 1):
            elapsed = time.monotonic() - self._last_request_ts
            if elapsed < self.delay:
                time.sleep(self.delay - elapsed)
            self._last_request_ts = time.monotonic()

            req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
            try:
                with urllib.request.urlopen(req, timeout=25) as resp:
                    return json.loads(resp.read().decode("utf-8"))
            except urllib.error.HTTPError as exc:
                if exc.code in (429, 503) and attempt < self.max_retries:
                    retry_after_raw = exc.headers.get("Retry-After")
                    wait_s = (
                        float(retry_after_raw)
                        if retry_after_raw and retry_after_raw.isdigit()
                        else min(12.0, (2 ** attempt) * 1.5)
                    )
                    print(
                        f"  [HTTP {exc.code}] backing off {wait_s:.1f}s (attempt {attempt + 1})",
                        file=sys.stderr,
                    )
                    time.sleep(wait_s)
                    continue
                raise
            except (urllib.error.URLError, TimeoutError) as exc:
                if attempt < self.max_retries:
                    wait_s = min(8.0, (2 ** attempt) * 1.0)
                    print(
                        f"  [NET ERR] {exc}; retrying in {wait_s:.1f}s",
                        file=sys.stderr,
                    )
                    time.sleep(wait_s)
                    continue
                raise
        raise RuntimeError(f"Failed to fetch {url}")


def is_valid_coin_filename(title: str) -> bool:
    if not title.startswith("File:"):
        return False
    lower = title.lower()
    if not (
        lower.endswith(".jpg")
        or lower.endswith(".jpeg")
        or lower.endswith(".png")
        or lower.endswith(".webp")
    ):
        return False
    return not any(tok in lower for tok in BAD_FILENAME_TOKENS)


def parse_denom_from_filename(title: str) -> int | None:
    lower = title.lower()
    if re.search(r"\b2\s*(euro|eur|€)", lower):
        return 200
    if re.search(r"\b1\s*(euro|eur|€)", lower):
        return 100
    for c in (50, 20, 10, 5, 2, 1):
        if re.search(rf"\b{c}\s*(euro[\s_-]*cent|cent|c\b)", lower):
            return c
    return None


def is_spurious_title(text: str) -> str | None:
    for pattern in SPURIOUS_TITLE_PATTERNS:
        if pattern.search(text):
            return f"spurious pattern {pattern.pattern!r}"
    return None


def fetch_commons_category_files(
    client: PoliteHttpClient,
    category: str,
    limit: int = 80,
) -> list[str]:
    files: list[str] = []
    cmcontinue: str | None = None
    while len(files) < limit:
        params: dict[str, Any] = {
            "action": "query",
            "list": "categorymembers",
            "cmtitle": category,
            "cmtype": "file",
            "cmlimit": min(50, limit - len(files)),
            "format": "json",
        }
        if cmcontinue:
            params["cmcontinue"] = cmcontinue
        url = "https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(params)
        try:
            data = client.get_json(url)
        except Exception as exc:
            print(f"  [WARN] category {category}: {exc}", file=sys.stderr)
            break
        members = data.get("query", {}).get("categorymembers", [])
        for member in members:
            title = member.get("title", "")
            if is_valid_coin_filename(title):
                files.append(title)
        cmcontinue = data.get("continue", {}).get("cmcontinue")
        if not cmcontinue:
            break
    return files


def fetch_commons_imageinfo_batch(
    client: PoliteHttpClient,
    titles: list[str],
    thumb_width: int = 320,
) -> dict[str, tuple[str, str]]:
    """Return { 'File:...': (thumb_url, attribution_str) } in polite batches."""
    results: dict[str, tuple[str, str]] = {}
    unique_titles = list(dict.fromkeys(titles))
    batch_size = 35
    for idx in range(0, len(unique_titles), batch_size):
        chunk = unique_titles[idx : idx + batch_size]
        params = {
            "action": "query",
            "titles": "|".join(chunk),
            "prop": "imageinfo",
            "iiprop": "url|extmetadata",
            "iiurlwidth": thumb_width,
            "format": "json",
        }
        url = "https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(params)
        try:
            data = client.get_json(url)
        except Exception as exc:
            print(f"  [WARN] imageinfo batch failed: {exc}", file=sys.stderr)
            continue
        pages = data.get("query", {}).get("pages", {})
        for page in pages.values():
            title = page.get("title")
            infos = page.get("imageinfo")
            if not title or not infos:
                continue
            info = infos[0]
            thumb_url = info.get("thumburl") or info.get("url")
            if not thumb_url or not thumb_url.startswith("https://"):
                continue
            meta = info.get("extmetadata", {})
            artist = strip_html(meta.get("Artist", {}).get("value"))
            license_name = strip_html(meta.get("LicenseShortName", {}).get("value"))
            if not artist:
                artist = "Wikimedia Commons contributor"
            if len(artist) > 80:
                artist = artist[:77].rstrip() + "..."
            if license_name:
                attribution = f"{artist} — {license_name} (Wikimedia Commons)"
            else:
                attribution = f"{artist} (Wikimedia Commons)"
            results[title] = (thumb_url, attribution)
    return results


def fetch_wikidata_commemoratives(client: PoliteHttpClient) -> list[dict[str, Any]]:
    """Query Wikidata SPARQL for commemorative 2 euro coin items."""
    query = """
SELECT DISTINCT ?item ?labelEn ?labelIt ?descEn ?descIt ?cc ?year ?img WHERE {
  { ?item (wdt:P31|wdt:P279) wd:Q106093190 . }
  UNION { ?item (wdt:P31|wdt:P279) wd:Q106125986 . }
  UNION { ?item (wdt:P31|wdt:P279) wd:Q209401 . }
  FILTER(?item != wd:Q106125986 && ?item != wd:Q106093190 && ?item != wd:Q209401)
  OPTIONAL { ?item wdt:P17 ?c . ?c wdt:P297 ?cc . }
  OPTIONAL { ?item wdt:P571|wdt:P580|wdt:P585|wdt:P577 ?d . BIND(YEAR(?d) AS ?year) }
  OPTIONAL { ?item wdt:P18 ?img . }
  OPTIONAL { ?item rdfs:label ?labelEn FILTER(LANG(?labelEn)="en") }
  OPTIONAL { ?item rdfs:label ?labelIt FILTER(LANG(?labelIt)="it") }
  OPTIONAL { ?item schema:description ?descEn FILTER(LANG(?descEn)="en") }
  OPTIONAL { ?item schema:description ?descIt FILTER(LANG(?descIt)="it") }
}
LIMIT 600
"""
    url = "https://query.wikidata.org/sparql?" + urllib.parse.urlencode(
        {"format": "json", "query": query}
    )
    try:
        data = client.get_json(url)
    except Exception as exc:
        print(f"  [WARN] Wikidata SPARQL failed: {exc}", file=sys.stderr)
        return []

    parsed: list[dict[str, Any]] = []
    for row in data.get("results", {}).get("bindings", []):
        cc = row.get("cc", {}).get("value", "").lower()
        if cc not in ISSUER_BY_ID:
            continue
        year_raw = row.get("year", {}).get("value")
        year = int(year_raw) if year_raw and year_raw.isdigit() else None
        label_en = row.get("labelEn", {}).get("value", "").strip()
        label_it = row.get("labelIt", {}).get("value", "").strip()
        if not label_en and not label_it:
            continue
        qid = row["item"]["value"].rstrip("/").split("/")[-1]
        img_raw = row.get("img", {}).get("value")
        file_title: str | None = None
        if img_raw and "Special:FilePath/" in img_raw:
            fname = urllib.parse.unquote(img_raw.split("Special:FilePath/", 1)[1])
            candidate = f"File:{fname}"
            if is_valid_coin_filename(candidate):
                file_title = candidate
        parsed.append(
            {
                "qid": qid,
                "issuerId": cc,
                "year": year,
                "labelEn": label_en or None,
                "labelIt": label_it or None,
                "descEn": row.get("descEn", {}).get("value", "").strip() or None,
                "descIt": row.get("descIt", {}).get("value", "").strip() or None,
                "fileTitle": file_title,
            }
        )
    return parsed


def load_existing_catalog(path: Path) -> dict[str, Any] | None:
    if not path.exists():
        return None
    with path.open("r", encoding="utf-8") as fh:
        return json.load(fh)


def validate_catalog(
    payload: dict[str, Any],
    discarded_log: list[str],
) -> dict[str, int]:
    """Enforce mandatory catalog-data-quality.md rules; raises ValueError on failure."""
    errors: list[str] = []
    issuers = {i["id"] for i in payload.get("issuers", [])}
    items = payload.get("items", [])
    trans_en: dict[str, str] = payload.get("translations", {}).get("en", {})
    trans_it: dict[str, str] = payload.get("translations", {}).get("it", {})

    seen_ids: set[str] = set()
    seen_semantic_comms: set[tuple[str, int, str]] = set()
    it_fallback_keys = 0

    # Exact proper-noun keys that are legitimately identical in English and Italian.
    allowed_identical_proper_keys = {
        "euro.coin.comm_de_2009_saarland.theme",
        "euro.coin.comm_mc_2007_grace_kelly.title",
        "euro.coin.comm_sm_2004_borghesi.title",
    }

    for item in items:
        item_id = item.get("id", "")
        if not item_id or not ID_PATTERN.match(item_id):
            errors.append(f"Invalid item ID format: {item_id!r}")
        if item_id in seen_ids:
            errors.append(f"Duplicate item ID: {item_id!r}")
        seen_ids.add(item_id)

        issuer_id = item.get("issuerId")
        if issuer_id not in issuers:
            errors.append(f"Unknown issuerId {issuer_id!r} on item {item_id}")

        year = item.get("issueYear")
        if not isinstance(year, int) or year < 1999 or year > CURRENT_YEAR:
            errors.append(f"Invalid issueYear {year!r} on item {item_id}")

        title_key = item.get("titleKey", "")
        title_en = (trans_en.get(title_key) or "").strip()
        title_it = (trans_it.get(title_key) or "").strip()
        if not title_en and not title_it:
            errors.append(f"Missing both EN and IT title for {item_id} ({title_key})")
        if not title_en:
            errors.append(f"Missing mandatory EN base title for {item_id} ({title_key})")

        for text in (title_en, title_it):
            if not text:
                continue
            reason = is_spurious_title(text)
            if reason:
                errors.append(f"Spurious title on {item_id}: {reason} ({text!r})")

        if item.get("issueType") == "commemorative_2eur" and isinstance(year, int) and issuer_id in ISSUER_BY_ID:
            norm_en = normalize_semantic_title(title_en, issuer_id, year)
            sem_key = (issuer_id, year, norm_en)
            if sem_key in seen_semantic_comms:
                errors.append(
                    f"Semantic duplicate commemorative: {item_id} ({sem_key})"
                )
            seen_semantic_comms.add(sem_key)

        ref_url = (item.get("referenceImage") or {}).get("obverseUrl")
        if ref_url is not None and (
            not isinstance(ref_url, str) or not ref_url.startswith("https://")
        ):
            errors.append(f"Invalid referenceImage.obverseUrl on {item_id}: {ref_url!r}")

        # Verify all referenced keys exist in EN base and track clean IT->EN fallbacks.
        for key_field in ("titleKey", "descriptionKey", "themeKey"):
            k = item.get(key_field)
            if not k:
                continue
            val_en = (trans_en.get(k) or "").strip()
            val_it = (trans_it.get(k) or "").strip()
            if not val_en:
                errors.append(f"Missing mandatory EN key {k!r} on item {item_id}")
            if not val_it:
                it_fallback_keys += 1
            elif (
                val_it == val_en
                and len(val_en) >= 24
                and k not in allowed_identical_proper_keys
            ):
                # Reject copied English sentences placed inside translations.it
                errors.append(
                    f"Identical long EN/IT string on {k!r} ({item_id}): {val_en!r}"
                )

    # Extra global check: no long verbatim EN strings duplicated in IT
    for k, val_it in trans_it.items():
        val_en = trans_en.get(k)
        if (
            val_en is not None
            and k not in allowed_identical_proper_keys
            and val_it.strip() == val_en.strip()
            and len(val_en.strip()) >= 24
        ):
            errors.append(f"Untranslated English string copied to IT for key {k!r}: {val_en!r}")

    if errors:
        preview = "\n  - ".join(errors[:25])
        suffix = f"\n  ... and {len(errors) - 25} more" if len(errors) > 25 else ""
        raise ValueError(
            f"Catalog validation FAILED ({len(errors)} error(s)):\n  - {preview}{suffix}"
        )

    return {
        "it_fallback_keys": it_fallback_keys,
        "discarded_count": len(discarded_log),
    }


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Generate and validate v3.1.0 Euro Coins catalog JSON."
    )
    parser.add_argument(
        "--output",
        default="assets/catalogs/euro_coins_catalog.json",
        help="Output JSON file path.",
    )
    parser.add_argument(
        "--offline",
        action="store_true",
        help="Skip Wikidata/Wikimedia network calls (deterministic offline output).",
    )
    parser.add_argument(
        "--thumb-width",
        type=int,
        default=320,
        help="Wikimedia Commons thumbnail width in pixels.",
    )
    parser.add_argument(
        "--delay",
        type=float,
        default=0.30,
        help="Minimum delay in seconds between API requests.",
    )
    args = parser.parse_args()

    output_path = Path(args.output)
    existing = load_existing_catalog(output_path)

    existing_items_by_id: dict[str, dict[str, Any]] = {}
    if existing:
        for item in existing.get("items", []):
            existing_items_by_id[item["id"]] = item

    issuers_json = [
        {
            "id": cc,
            "isoCode": iso,
            "nameKey": f"euro.issuer.{cc}",
            "currencySystemId": "eur",
            "authorityKey": None,
        }
        for cc, iso, _, _, _ in ISSUERS
    ]

    items_by_id: dict[str, dict[str, Any]] = {}
    trans_en: dict[str, str] = {}
    trans_it: dict[str, str] = {}
    discarded_log: list[str] = []
    curated_keywords_by_id: dict[str, tuple[str, ...]] = {}

    for cc, _, name_en, name_it, _ in ISSUERS:
        trans_en[f"euro.issuer.{cc}"] = name_en
        trans_it[f"euro.issuer.{cc}"] = name_it

    # 1. Primary circulation coins (24 issuers x 8 denominations = 192 items).
    for cc, _, name_en, name_it, adoption_year in ISSUERS:
        map_version = "2nd_map_2007" if adoption_year >= 2007 else "1st_map_1999_2006"
        default_mint = "R" if cc == "it" else ("A" if cc == "de" else None)

        for denom in STANDARD_DENOMS:
            item_id = (
                "circ_de_200_a"
                if cc == "de" and denom == 200
                else f"circ_{cc}_{denom}"
            )
            old = existing_items_by_id.get(item_id)
            title_key = f"euro.coin.{item_id}.title"
            desc_key = f"euro.coin.{item_id}.desc"
            trans_en[title_key] = f"{name_en} {DENOM_LABEL_EN[denom]} ({adoption_year})"
            trans_it[title_key] = f"{name_it} {DENOM_LABEL_IT[denom]} ({adoption_year})"
            trans_en[desc_key] = (
                f"Standard Euro circulation coin issued by {name_en} since {adoption_year}."
            )
            trans_it[desc_key] = (
                f"Moneta ordinaria in euro emessa da {name_it} dal {adoption_year}."
            )
            ref_img = (
                old.get("referenceImage")
                if args.offline and old and old.get("referenceImage")
                else {
                    "obverseUrl": None,
                    "reverseUrl": None,
                    "obverseAsset": None,
                    "reverseAsset": None,
                    "attribution": DEFAULT_ATTRIBUTION,
                }
            )
            items_by_id[item_id] = {
                "id": item_id,
                "currencySystemId": "eur",
                "issuerId": cc,
                "itemKind": "coin",
                "denominationMinor": denom,
                "denominationLabelKey": f"euro.denom.{denom}",
                "issueYear": adoption_year,
                "mintmark": default_mint,
                "issueType": "circulation",
                "titleKey": title_key,
                "descriptionKey": desc_key,
                "themeKey": None,
                "mintage": old.get("mintage") if old else None,
                "extraAttributes": {
                    "series": "1st_series",
                    "mapVersion": map_version,
                    "variantGroup": item_id,
                    "isMintVariant": False,
                    "isSecondarySeries": False,
                },
                "referenceImage": ref_img,
            }

    # 2. German mint variants (D, F, G, J across all 8 denominations = 32 items).
    for denom in STANDARD_DENOMS:
        for mint in ("D", "F", "G", "J"):
            item_id = f"circ_de_{denom}_{mint.lower()}"
            old = existing_items_by_id.get(item_id)
            title_key = f"euro.coin.{item_id}.title"
            desc_key = f"euro.coin.{item_id}.desc"
            trans_en[title_key] = f"Germany {DENOM_LABEL_EN[denom]} (Mint {mint})"
            trans_it[title_key] = f"Germania {DENOM_LABEL_IT[denom]} (Zecca {mint})"
            trans_en[desc_key] = (
                f"German {DENOM_LABEL_EN[denom]} circulation coin struck at mint {mint}."
            )
            trans_it[desc_key] = (
                f"Moneta ordinaria tedesca da {DENOM_LABEL_IT[denom]} coniata dalla zecca {mint}."
            )
            ref_img = (
                old.get("referenceImage")
                if args.offline and old and old.get("referenceImage")
                else {
                    "obverseUrl": None,
                    "reverseUrl": None,
                    "obverseAsset": None,
                    "reverseAsset": None,
                    "attribution": DEFAULT_ATTRIBUTION,
                }
            )
            items_by_id[item_id] = {
                "id": item_id,
                "currencySystemId": "eur",
                "issuerId": "de",
                "itemKind": "coin",
                "denominationMinor": denom,
                "denominationLabelKey": f"euro.denom.{denom}",
                "issueYear": 2002,
                "mintmark": mint,
                "issueType": "circulation",
                "titleKey": title_key,
                "descriptionKey": desc_key,
                "themeKey": None,
                "mintage": old.get("mintage") if old else None,
                "extraAttributes": {
                    "series": "1st_series",
                    "mapVersion": "1st_map_1999_2006",
                    "variantGroup": f"circ_de_{denom}",
                    "isMintVariant": True,
                    "isSecondarySeries": False,
                },
                "referenceImage": ref_img,
            }

    # 3. Secondary series / 2nd map / monarch changes (60 items).
    for spec in SECONDARY_SERIES_SPECS:
        cc = spec["issuerId"]
        _, _, name_en, name_it, _ = ISSUER_BY_ID[cc]
        year = spec["year"]
        for denom in spec["denoms"]:
            item_id = f"circ_{cc}_{denom}_{spec['series']}"
            old = existing_items_by_id.get(item_id)
            title_key = f"euro.coin.{item_id}.title"
            desc_key = f"euro.coin.{item_id}.desc"
            trans_en[title_key] = f"{name_en} {DENOM_LABEL_EN[denom]} — {spec['enTitle']}"
            trans_it[title_key] = f"{name_it} {DENOM_LABEL_IT[denom]} — {spec['itTitle']}"
            trans_en[desc_key] = spec["enDesc"]
            trans_it[desc_key] = spec["itDesc"]
            ref_img = (
                old.get("referenceImage")
                if args.offline and old and old.get("referenceImage")
                else {
                    "obverseUrl": None,
                    "reverseUrl": None,
                    "obverseAsset": None,
                    "reverseAsset": None,
                    "attribution": DEFAULT_ATTRIBUTION,
                }
            )
            items_by_id[item_id] = {
                "id": item_id,
                "currencySystemId": "eur",
                "issuerId": cc,
                "itemKind": "coin",
                "denominationMinor": denom,
                "denominationLabelKey": f"euro.denom.{denom}",
                "issueYear": year,
                "mintmark": "R" if cc == "it" else None,
                "issueType": "circulation",
                "titleKey": title_key,
                "descriptionKey": desc_key,
                "themeKey": None,
                "mintage": None,
                "extraAttributes": {
                    "series": spec["series"],
                    "mapVersion": spec["mapVersion"],
                    "variantGroup": f"circ_{cc}_{denom}",
                    "isMintVariant": False,
                    "isSecondarySeries": True,
                },
                "referenceImage": ref_img,
            }

    # 4. Curated, clean, bilingual 2€ commemorative items (including all 24 v2 IDs).
    comm_semantic_keys: set[tuple[str, int, str]] = set()
    for spec in CURATED_COMMEMORATIVES:
        item_id = spec["id"]
        cc = spec["issuerId"]
        year = spec["year"]
        _, _, name_en, name_it, _ = ISSUER_BY_ID[cc]
        title_en = f"{name_en} {year} — {spec['enTheme']}"
        title_it = f"{name_it} {year} — {spec['itTheme']}"
        sem_key = (cc, year, normalize_semantic_title(title_en, cc, year))
        if item_id in items_by_id or sem_key in comm_semantic_keys:
            discarded_log.append(f"duplicate curated commemorative skipped: {item_id}")
            continue
        comm_semantic_keys.add(sem_key)
        curated_keywords_by_id[item_id] = spec["keywords"]

        old = existing_items_by_id.get(item_id)
        title_key = f"euro.coin.{item_id}.title"
        desc_key = f"euro.coin.{item_id}.desc"
        theme_key = f"euro.coin.{item_id}.theme"
        trans_en[title_key] = title_en
        trans_it[title_key] = title_it
        trans_en[theme_key] = spec["enTheme"]
        trans_it[theme_key] = spec["itTheme"]
        trans_en[desc_key] = spec["enDesc"]
        trans_it[desc_key] = spec["itDesc"]

        ref_img = (
            old.get("referenceImage")
            if args.offline and old and old.get("referenceImage")
            else {
                "obverseUrl": None,
                "reverseUrl": None,
                "obverseAsset": None,
                "reverseAsset": None,
                "attribution": DEFAULT_ATTRIBUTION,
            }
        )
        items_by_id[item_id] = {
            "id": item_id,
            "currencySystemId": "eur",
            "issuerId": cc,
            "itemKind": "coin",
            "denominationMinor": 200,
            "denominationLabelKey": "euro.denom.200",
            "issueYear": year,
            "mintmark": spec["mintmark"],
            "issueType": "commemorative_2eur",
            "titleKey": title_key,
            "descriptionKey": desc_key,
            "themeKey": theme_key,
            "mintage": old.get("mintage") if old else None,
            "extraAttributes": {
                "series": "commemorative_2eur",
                "source": spec["source"],
                "isMintVariant": False,
                "isSecondarySeries": False,
            },
            "referenceImage": ref_img,
        }

    # 5. Live Wikidata SPARQL enrichment + Wikimedia Commons image-only matching.
    if not args.offline:
        client = PoliteHttpClient(delay=args.delay)
        item_to_file: dict[str, str] = {}

        def find_matching_comm_id(cc: str, year: int, candidate_text: str) -> str | None:
            lower = candidate_text.lower()
            cand_tokens = distinctive_tokens(candidate_text)
            best_id: str | None = None
            best_score = 0
            for ex_id, ex_item in items_by_id.items():
                if (
                    ex_item["issueType"] != "commemorative_2eur"
                    or ex_item["issuerId"] != cc
                    or int(ex_item["issueYear"]) != year
                ):
                    continue
                score = 0
                for kw in curated_keywords_by_id.get(ex_id, ()):
                    kl = kw.lower().strip()
                    if len(kl) >= 4 and not kl.isdigit() and kl in lower:
                        score += 2
                ex_text = (
                    f"{trans_en.get(ex_item['titleKey'], '')} "
                    f"{trans_it.get(ex_item['titleKey'], '')}"
                )
                overlap = cand_tokens & distinctive_tokens(ex_text)
                score += sum(2 if len(t) >= 5 else 1 for t in overlap)
                if score > best_score and score >= 2:
                    best_score = score
                    best_id = ex_id
            return best_id

        print("Fetching structured commemorative 2 euro items from Wikidata SPARQL...")
        wd_rows = fetch_wikidata_commemoratives(client)
        print(f"  Retrieved {len(wd_rows)} Wikidata records.")
        for row in wd_rows:
            cc = row["issuerId"]
            year = row["year"]
            if not isinstance(year, int) or year < 2004 or year > CURRENT_YEAR:
                discarded_log.append(
                    f"wikidata {row['qid']}: invalid/missing year {year!r}"
                )
                continue
            label_en = row["labelEn"]
            label_it = row["labelIt"]
            if not label_en:
                # Require mandatory EN fallback base
                discarded_log.append(
                    f"wikidata {row['qid']}: missing EN base label"
                )
                continue
            spurious_reason = is_spurious_title(label_en) or (
                is_spurious_title(label_it) if label_it else None
            )
            if spurious_reason:
                discarded_log.append(
                    f"wikidata {row['qid']}: {spurious_reason} ({label_en!r})"
                )
                continue

            dup_id = find_matching_comm_id(
                cc, year, f"{label_en} {label_it or ''}"
            )
            norm_en = normalize_semantic_title(label_en, cc, year)
            if dup_id is not None or (cc, year, norm_en) in comm_semantic_keys:
                if dup_id and dup_id not in item_to_file and row["fileTitle"]:
                    item_to_file[dup_id] = row["fileTitle"]
                discarded_log.append(
                    f"wikidata {row['qid']}: duplicate of {dup_id or norm_en}"
                )
                continue

            item_id = f"comm_{cc}_{year}_{row['qid'].lower()}"
            if item_id in items_by_id:
                discarded_log.append(f"wikidata {row['qid']}: duplicate id {item_id}")
                continue
            comm_semantic_keys.add((cc, year, norm_en))
            _, _, name_en, name_it, _ = ISSUER_BY_ID[cc]
            title_key = f"euro.coin.{item_id}.title"
            desc_key = f"euro.coin.{item_id}.desc"
            theme_key = f"euro.coin.{item_id}.theme"

            trans_en[title_key] = f"{name_en} {year} — {label_en}"
            trans_en[theme_key] = label_en
            trans_en[desc_key] = (
                row["descEn"]
                or f"2 Euro commemorative coin issued by {name_en} in {year}."
            )
            # Strict IT->EN rule: only store IT strings if Wikidata provides authentic IT text.
            if label_it and (label_it.strip() != label_en.strip() or len(label_en.strip()) < 24):
                trans_it[title_key] = f"{name_it} {year} — {label_it}"
                trans_it[theme_key] = label_it
            if row["descIt"] and row["descIt"].strip() != (row["descEn"] or "").strip():
                trans_it[desc_key] = row["descIt"]
            elif label_it:
                trans_it[desc_key] = (
                    f"Moneta commemorativa da 2 euro emessa da {name_it} nel {year}."
                )

            items_by_id[item_id] = {
                "id": item_id,
                "currencySystemId": "eur",
                "issuerId": cc,
                "itemKind": "coin",
                "denominationMinor": 200,
                "denominationLabelKey": "euro.denom.200",
                "issueYear": year,
                "mintmark": "R" if cc == "it" else None,
                "issueType": "commemorative_2eur",
                "titleKey": title_key,
                "descriptionKey": desc_key,
                "themeKey": theme_key,
                "mintage": None,
                "extraAttributes": {
                    "series": "commemorative_2eur",
                    "wikidataId": row["qid"],
                    "source": "wikidata",
                    "isMintVariant": False,
                    "isSecondarySeries": False,
                },
                "referenceImage": {
                    "obverseUrl": None,
                    "reverseUrl": None,
                    "obverseAsset": None,
                    "reverseAsset": None,
                    "attribution": DEFAULT_ATTRIBUTION,
                },
            }
            if row["fileTitle"]:
                item_to_file[item_id] = row["fileTitle"]

        print("Scanning Wikimedia Commons categories strictly for thumbnail previews...")
        for cc, _, _, _, _ in ISSUERS:
            commons_country = ISSUER_COMMONS_NAME[cc]

            # Circulation previews
            circ_cat = f"Category:Euro coins of {commons_country}"
            circ_files = fetch_commons_category_files(client, circ_cat, limit=25)
            for fname in circ_files:
                denom = parse_denom_from_filename(fname)
                if denom is None:
                    continue
                target_id = (
                    "circ_de_200_a"
                    if cc == "de" and denom == 200
                    else f"circ_{cc}_{denom}"
                )
                if target_id in items_by_id and target_id not in item_to_file:
                    item_to_file[target_id] = fname
                if cc == "de" and target_id in item_to_file:
                    for mint in ("D", "F", "G", "J"):
                        mid = f"circ_de_{denom}_{mint.lower()}"
                        if mid in items_by_id and mid not in item_to_file:
                            item_to_file[mid] = item_to_file[target_id]

            # Commemorative 2€ previews ONLY (never creates catalog entries!)
            comm_cat = f"Category:Commemorative 2 euro coins of {commons_country}"
            comm_files = fetch_commons_category_files(client, comm_cat, limit=60)
            for fname in comm_files:
                year_match = re.search(r"\b(20(?:0[4-9]|1\d|2[0-6]))\b", fname)
                if not year_match:
                    continue
                year = int(year_match.group(1))
                stem = Path(fname[5:]).stem.replace("_", " ")
                matched_id = find_matching_comm_id(cc, year, stem)
                if matched_id is not None and matched_id not in item_to_file:
                    item_to_file[matched_id] = fname
                elif matched_id is None:
                    discarded_log.append(
                        f"commons preview unmatched (no item created): {cc} {year} {fname}"
                    )

        print(f"Resolving thumbnails + licenses for {len(item_to_file)} matched Commons files...")
        file_meta = fetch_commons_imageinfo_batch(
            client,
            list(item_to_file.values()),
            thumb_width=args.thumb_width,
        )
        attached_urls = 0
        for item_id, fname in item_to_file.items():
            resolved = file_meta.get(fname)
            if not resolved:
                continue
            thumb_url, attribution = resolved
            items_by_id[item_id]["referenceImage"] = {
                "obverseUrl": thumb_url,
                "reverseUrl": None,
                "obverseAsset": None,
                "reverseAsset": None,
                "attribution": attribution,
            }
            attached_urls += 1
        print(f"  Attached {attached_urls} verified Wikimedia Commons thumbnail URLs.")

    ordered_items = sorted(
        items_by_id.values(),
        key=lambda x: (
            x["issuerId"],
            0 if x["issueType"] == "circulation" else 1,
            int(x["denominationMinor"]),
            int(x["issueYear"]),
            x["id"],
        ),
    )

    payload = {
        "catalogVersion": CATALOG_VERSION,
        "moduleId": MODULE_ID,
        "updatedAt": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "generator": "tools/generate_euro_catalog.py",
        "currencySystems": [
            {
                "id": "eur",
                "code": "EUR",
                "nameKey": "euro.currency.eur",
                "symbol": "€",
                "minorUnitFactor": 100,
                "era": "modern",
            }
        ],
        "issuers": issuers_json,
        "items": ordered_items,
        "translations": {
            "en": dict(sorted(trans_en.items())),
            "it": dict(sorted(trans_it.items())),
        },
    }

    # Mandatory quality gate before touching the output file!
    stats = validate_catalog(payload, discarded_log)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    with output_path.open("w", encoding="utf-8") as fh:
        json.dump(payload, fh, ensure_ascii=False, indent=2)
        fh.write("\n")

    circ_primary = sum(
        1
        for x in ordered_items
        if x["issueType"] == "circulation"
        and not x["extraAttributes"].get("isMintVariant")
        and not x["extraAttributes"].get("isSecondarySeries")
    )
    circ_mints = sum(
        1 for x in ordered_items if x["extraAttributes"].get("isMintVariant")
    )
    circ_secondary = sum(
        1 for x in ordered_items if x["extraAttributes"].get("isSecondarySeries")
    )
    comm_curated = sum(
        1
        for x in ordered_items
        if x["issueType"] == "commemorative_2eur"
        and x["extraAttributes"].get("source", "").startswith("curated")
    )
    comm_wikidata = sum(
        1
        for x in ordered_items
        if x["issueType"] == "commemorative_2eur"
        and x["extraAttributes"].get("source") == "wikidata"
    )
    comm_total = comm_curated + comm_wikidata
    with_urls = sum(
        1 for x in ordered_items if x["referenceImage"].get("obverseUrl")
    )
    without_urls = len(ordered_items) - with_urls

    print("\n=== REPORT DI GENERAZIONE CATALOGO EURO ===")
    print(f"File: {output_path} ({output_path.stat().st_size} bytes) — v{CATALOG_VERSION}")
    print(f"Emittenti: {len(issuers_json)}")
    print(
        f"Totale ordinarie: {circ_primary + circ_mints + circ_secondary} "
        f"(base={circ_primary}, zecche_DE={circ_mints}, serie_secondarie={circ_secondary})"
    )
    print(
        f"Totale commemorative: {comm_total} "
        f"(curate={comm_curated}, wikidata={comm_wikidata})"
    )
    print(f"Totale monete: {len(ordered_items)}")
    print(f"Con immagine: {with_urls} | Senza immagine: {without_urls}")
    print(
        f"Chiavi EN: {len(trans_en)} | Chiavi IT: {len(trans_it)} | "
        f"Fallback IT->EN: {stats['it_fallback_keys']}"
    )
    print(f"Scartate / Duplicate / Commons non abbinati: {stats['discarded_count']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
