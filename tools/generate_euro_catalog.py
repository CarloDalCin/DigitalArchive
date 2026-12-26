#!/usr/bin/env python3
"""Generate versioned assets/catalogs/euro_coins_catalog.json (v3.0.0).

Features:
- Preserves all 220 v2.0.0 catalog IDs so existing user ownerships stay valid.
- Generates primary circulation coins (24 issuers x 8 denominations = 192),
  German mint variants (D, F, G, J across all 8 denominations = 32), and
  key secondary series / map & monarch changes (marked isSecondarySeries).
- Queries Wikidata SPARQL and Wikimedia Commons country categories (2004-2026)
  to enrich commemorative 2 euro coins with real entries, compressed thumbnails
  (~320px), and clean Artist + License attribution strings.
- Uses stdlib only, polite rate-limiting, descriptive User-Agent, and retry
  with exponential backoff on HTTP 429 / 503.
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
    "DigitalArchiveCatalogGenerator/3.0 "
    "(https://github.com/CarloDalCin/DigitalArchive; Python stdlib)"
)

CATALOG_VERSION = "3.0.0"
MODULE_ID = "euro_coins"
STANDARD_DENOMS = [1, 2, 5, 10, 20, 50, 100, 200]
GERMAN_MINTS = ["A", "D", "F", "G", "J"]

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


def strip_html(raw: str | None) -> str:
    if not raw:
        return ""
    # Remove hidden duplicate spans commonly used on Wikimedia Commons Artist fields.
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


class PoliteHttpClient:
    def __init__(self, delay: float = 0.35, max_retries: int = 4) -> None:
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
    if not (lower.endswith(".jpg") or lower.endswith(".jpeg") or lower.endswith(".png") or lower.endswith(".webp")):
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


def parse_commemorative_from_filename(title: str) -> tuple[int, str] | None:
    """Extract (year, clean_theme) from a Wikimedia Commons 2€ commemorative filename."""
    stem = Path(title[5:]).stem
    stem = stem.replace("_", " ")
    year_match = re.search(r"\b(20(?:0[4-9]|1\d|2[0-6]))\b", stem)
    if not year_match:
        return None
    year = int(year_match.group(1))

    cleaned = stem
    cleaned = re.sub(r"^(2\s*(?:€|euro|eur)\s*(?:cc|commemorative)?\s*[-–]?\s*)", "", cleaned, flags=re.IGNORECASE)
    cleaned = re.sub(rf"\b{year}\b", "", cleaned)
    cleaned = re.sub(r"\([^)]*\)", "", cleaned)
    cleaned = re.sub(r"\b(?:obverse|coin|gedenkmünze|commemorative|coinage)\b", "", cleaned, flags=re.IGNORECASE)
    cleaned = re.sub(r"\s*[-–,]+\s*", " ", cleaned)
    cleaned = re.sub(r"\s+", " ", cleaned).strip(" -–.,")
    if len(cleaned) < 4:
        return None
    return year, cleaned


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
            if not thumb_url:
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
                "labelEn": label_en or label_it,
                "labelIt": label_it or label_en,
                "descEn": row.get("descEn", {}).get("value", "").strip(),
                "descIt": row.get("descIt", {}).get("value", "").strip(),
                "fileTitle": file_title,
            }
        )
    return parsed


def load_existing_catalog(path: Path) -> dict[str, Any] | None:
    if not path.exists():
        return None
    with path.open("r", encoding="utf-8") as fh:
        return json.load(fh)


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate v3.0.0 Euro Coins catalog JSON.")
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
        default=0.35,
        help="Minimum delay in seconds between API requests.",
    )
    args = parser.parse_args()

    output_path = Path(args.output)
    existing = load_existing_catalog(output_path)

    existing_items_by_id: dict[str, dict[str, Any]] = {}
    existing_en: dict[str, str] = {}
    existing_it: dict[str, str] = {}
    if existing:
        for item in existing.get("items", []):
            existing_items_by_id[item["id"]] = item
        existing_en = dict(existing.get("translations", {}).get("en", {}))
        existing_it = dict(existing.get("translations", {}).get("it", {}))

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
                if cc == "de" and denom == 200 and "circ_de_200_a" in existing_items_by_id
                else f"circ_{cc}_{denom}"
            )
            old = existing_items_by_id.get(item_id)
            title_key = f"euro.coin.{item_id}.title"
            desc_key = f"euro.coin.{item_id}.desc"
            trans_en[title_key] = existing_en.get(
                title_key, f"{name_en} {DENOM_LABEL_EN[denom]} ({adoption_year})"
            )
            trans_it[title_key] = existing_it.get(
                title_key, f"{name_it} {DENOM_LABEL_IT[denom]} ({adoption_year})"
            )
            trans_en[desc_key] = existing_en.get(
                desc_key,
                f"Standard Euro circulation coin issued by {name_en} since {adoption_year}.",
            )
            trans_it[desc_key] = existing_it.get(
                desc_key,
                f"Moneta ordinaria in euro emessa da {name_it} dal {adoption_year}.",
            )

            items_by_id[item_id] = {
                "id": item_id,
                "currencySystemId": "eur",
                "issuerId": cc,
                "itemKind": "coin",
                "denominationMinor": denom,
                "denominationLabelKey": f"euro.denom.{denom}",
                "issueYear": old["issueYear"] if old else adoption_year,
                "mintmark": old.get("mintmark", default_mint) if old else default_mint,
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
                "referenceImage": (
                    old.get("referenceImage")
                    if old and old.get("referenceImage")
                    else {
                        "obverseUrl": None,
                        "reverseUrl": None,
                        "obverseAsset": None,
                        "reverseAsset": None,
                        "attribution": DEFAULT_ATTRIBUTION,
                    }
                ),
            }

    # 2. German mint variants (D, F, G, J across all 8 denominations = 32 items).
    for denom in STANDARD_DENOMS:
        for mint in ("D", "F", "G", "J"):
            item_id = f"circ_de_{denom}_{mint.lower()}"
            old = existing_items_by_id.get(item_id)
            title_key = f"euro.coin.{item_id}.title"
            desc_key = f"euro.coin.{item_id}.desc"
            trans_en[title_key] = existing_en.get(
                title_key, f"Germany {DENOM_LABEL_EN[denom]} (Mint {mint})"
            )
            trans_it[title_key] = existing_it.get(
                title_key, f"Germania {DENOM_LABEL_IT[denom]} (Zecca {mint})"
            )
            trans_en[desc_key] = existing_en.get(
                desc_key,
                f"German {DENOM_LABEL_EN[denom]} circulation coin struck at mint {mint}.",
            )
            trans_it[desc_key] = existing_it.get(
                desc_key,
                f"Moneta ordinaria tedesca da {DENOM_LABEL_IT[denom]} coniata dalla zecca {mint}.",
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
                "referenceImage": {
                    "obverseUrl": None,
                    "reverseUrl": None,
                    "obverseAsset": None,
                    "reverseAsset": None,
                    "attribution": DEFAULT_ATTRIBUTION,
                },
            }

    # 3. Secondary series / 2nd map / monarch changes.
    for spec in SECONDARY_SERIES_SPECS:
        cc = spec["issuerId"]
        _, _, name_en, name_it, _ = ISSUER_BY_ID[cc]
        year = spec["year"]
        for denom in spec["denoms"]:
            item_id = f"circ_{cc}_{denom}_{spec['series']}"
            title_key = f"euro.coin.{item_id}.title"
            desc_key = f"euro.coin.{item_id}.desc"
            trans_en[title_key] = f"{name_en} {DENOM_LABEL_EN[denom]} — {spec['enTitle']}"
            trans_it[title_key] = f"{name_it} {DENOM_LABEL_IT[denom]} — {spec['itTitle']}"
            trans_en[desc_key] = spec["enDesc"]
            trans_it[desc_key] = spec["itDesc"]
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
                "referenceImage": {
                    "obverseUrl": None,
                    "reverseUrl": None,
                    "obverseAsset": None,
                    "reverseAsset": None,
                    "attribution": DEFAULT_ATTRIBUTION,
                },
            }

    # 4. Preserve ALL existing commemorative 2 euro items (24 core items from v2).
    comm_dedup_keys: set[tuple[str, int, str]] = set()
    for item_id, old in existing_items_by_id.items():
        if old.get("issueType") != "commemorative_2eur":
            continue
        title_key = old["titleKey"]
        desc_key = old.get("descriptionKey")
        theme_key = old.get("themeKey")
        if title_key in existing_en:
            trans_en[title_key] = existing_en[title_key]
        if title_key in existing_it:
            trans_it[title_key] = existing_it[title_key]
        if desc_key:
            trans_en[desc_key] = existing_en.get(desc_key, trans_en.get(title_key, ""))
            trans_it[desc_key] = existing_it.get(desc_key, trans_it.get(title_key, ""))
        if theme_key:
            trans_en[theme_key] = existing_en.get(theme_key, trans_en.get(title_key, ""))
            trans_it[theme_key] = existing_it.get(theme_key, trans_it.get(title_key, ""))

        copied = dict(old)
        extra = dict(copied.get("extraAttributes") or {})
        extra.setdefault("series", "commemorative_2eur")
        extra.setdefault("isMintVariant", False)
        extra.setdefault("isSecondarySeries", False)
        copied["extraAttributes"] = extra
        items_by_id[item_id] = copied

        norm_theme = slugify(trans_en.get(title_key, item_id), 24)
        comm_dedup_keys.add((old["issuerId"], int(old["issueYear"]), norm_theme))

    # 5. Live Wikidata SPARQL + Wikimedia Commons enrichment.
    if not args.offline:
        client = PoliteHttpClient(delay=args.delay)
        item_to_file: dict[str, str] = {}

        STOPWORDS = {
            "euro", "coin", "coins", "moneta", "commemorative", "commemorativa",
            "anniversary", "anniversario", "years", "jahre", "anni", "ans",
            "treaty", "trattato", "state", "stato", "republic", "repubblica",
            "europe", "europa", "european", "union", "unione", "program", "programm",
            "series", "serie", "deutschland", "bundesrepublik", "osterreich",
            "belgien", "italien", "espana", "france", "deutsch", "pièce", "piece",
            "allemande", "euros", "commémorative", "commemorative", "münzkabinett",
            "munzkabinett", "berlin", "roemische", "romische", "vertraege", "vertrage",
        }

        def distinctive_tokens(text: str) -> set[str]:
            norm = slugify(text, 120)
            return {
                t for t in norm.split("_")
                if len(t) >= 5 and t not in STOPWORDS
            }

        def find_duplicate_comm(cc: str, year: int, text: str) -> str | None:
            cand_tokens = distinctive_tokens(text)
            for ex_id, ex_item in items_by_id.items():
                if (
                    ex_item["issueType"] == "commemorative_2eur"
                    and ex_item["issuerId"] == cc
                    and int(ex_item["issueYear"]) == year
                ):
                    ex_text = (
                        f"{trans_en.get(ex_item['titleKey'], '')} "
                        f"{trans_it.get(ex_item['titleKey'], '')}"
                    )
                    if cand_tokens & distinctive_tokens(ex_text):
                        return ex_id
                    if "rome" in ex_text.lower() or "roma" in ex_text.lower() or "römische" in ex_text.lower() or "римський" in text.lower():
                        if "römische" in text.lower() or "rome" in text.lower() or "roma" in text.lower() or "римський" in text.lower():
                            return ex_id
                    if "treaty" in text.lower() and "treaty" in ex_text.lower():
                        return ex_id
                    if "holst" in text.lower() and "holst" in ex_text.lower():
                        return ex_id
            return None

        print("Fetching commemorative 2 euro coins from Wikidata SPARQL...")
        wd_rows = fetch_wikidata_commemoratives(client)
        print(f"  Retrieved {len(wd_rows)} Wikidata records.")
        for row in wd_rows:
            cc = row["issuerId"]
            year = row["year"] or 0
            if year < 2004 or year > 2026:
                continue
            key_theme = slugify(row["labelEn"], 24)
            dedup = (cc, year, key_theme)
            dup_id = find_duplicate_comm(cc, year, f"{row['labelEn']} {row['labelIt']}")
            if dedup in comm_dedup_keys or dup_id is not None:
                if dup_id and dup_id not in item_to_file and row["fileTitle"]:
                    item_to_file[dup_id] = row["fileTitle"]
                continue
            item_id = f"comm_{cc}_{year}_{row['qid'].lower()}"
            if item_id in items_by_id:
                continue
            comm_dedup_keys.add(dedup)
            _, _, name_en, name_it, _ = ISSUER_BY_ID[cc]
            title_key = f"euro.coin.{item_id}.title"
            desc_key = f"euro.coin.{item_id}.desc"
            theme_key = f"euro.coin.{item_id}.theme"
            trans_en[title_key] = row["labelEn"]
            trans_it[title_key] = row["labelIt"]
            trans_en[theme_key] = row["labelEn"]
            trans_it[theme_key] = row["labelIt"]
            trans_en[desc_key] = (
                row["descEn"]
                or f"2 Euro commemorative coin issued by {name_en} in {year}."
            )
            trans_it[desc_key] = (
                row["descIt"]
                or f"Moneta commemorativa da 2 euro emessa da {name_it} nel {year}."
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

        print("Scanning Wikimedia Commons country categories (circulation + commemoratives)...")
        for cc, _, name_en, name_it, _ in ISSUERS:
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
                    if cc == "de" and denom == 200 and "circ_de_200_a" in items_by_id
                    else f"circ_{cc}_{denom}"
                )
                if target_id in items_by_id and target_id not in item_to_file:
                    item_to_file[target_id] = fname
                # Also map Germany's A mint image across D/F/G/J mint variants
                if cc == "de" and target_id in item_to_file:
                    for mint in ("D", "F", "G", "J"):
                        mid = f"circ_de_{denom}_{mint.lower()}"
                        if mid in items_by_id and mid not in item_to_file:
                            item_to_file[mid] = item_to_file[target_id]

            # Commemorative 2€ coins from Commons category
            comm_cat = f"Category:Commemorative 2 euro coins of {commons_country}"
            comm_files = fetch_commons_category_files(client, comm_cat, limit=50)
            for fname in comm_files:
                parsed = parse_commemorative_from_filename(fname)
                if not parsed:
                    continue
                year, theme = parsed
                norm_theme = slugify(theme, 24)

                # Try attaching image to existing matching commemorative of same country+year
                dup_id = find_duplicate_comm(cc, year, theme)
                if dup_id is not None:
                    if dup_id not in item_to_file:
                        item_to_file[dup_id] = fname
                    continue

                dedup = (cc, year, norm_theme)
                if dedup in comm_dedup_keys:
                    continue
                # Skip purely non-Latin/short duplicate slug entries when ASCII theme is empty
                if not re.search(r"[a-zA-Z]{4,}", theme):
                    continue
                item_id = f"comm_{cc}_{year}_{slugify(theme, 28)}"
                if item_id in items_by_id:
                    continue
                comm_dedup_keys.add(dedup)
                title_key = f"euro.coin.{item_id}.title"
                desc_key = f"euro.coin.{item_id}.desc"
                theme_key = f"euro.coin.{item_id}.theme"
                trans_en[title_key] = f"{name_en} 2€ {year} — {theme}"
                trans_it[title_key] = f"{name_it} 2€ {year} — {theme}"
                trans_en[theme_key] = theme
                trans_it[theme_key] = theme
                trans_en[desc_key] = (
                    f"2 Euro commemorative coin issued by {name_en} in {year}: {theme}."
                )
                trans_it[desc_key] = (
                    f"Moneta commemorativa da 2 euro emessa da {name_it} nel {year}: {theme}."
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
                        "source": "wikimedia_commons",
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
                item_to_file[item_id] = fname

        print(f"Resolving thumbnails + licenses for {len(item_to_file)} Commons files...")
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

    # Verify 100% EN/IT key parity
    en_keys = set(trans_en.keys())
    it_keys = set(trans_it.keys())
    if en_keys != it_keys:
        missing_it = sorted(en_keys - it_keys)[:10]
        missing_en = sorted(it_keys - en_keys)[:10]
        raise RuntimeError(
            f"Translation parity mismatch! missing_it={missing_it}, missing_en={missing_en}"
        )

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
    comm_count = sum(
        1 for x in ordered_items if x["issueType"] == "commemorative_2eur"
    )
    with_urls = sum(
        1 for x in ordered_items if x["referenceImage"].get("obverseUrl")
    )

    print(
        f"WROTE {output_path} ({output_path.stat().st_size} bytes): "
        f"{len(issuers_json)} issuers, {len(ordered_items)} total items "
        f"(primary={circ_primary}, mint_variants={circ_mints}, "
        f"secondary_series={circ_secondary}, commemoratives={comm_count}, "
        f"with_preview_url={with_urls}, keys_per_locale={len(trans_en)})"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
