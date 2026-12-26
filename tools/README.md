# Generatore Catalogo Euro (`tools/`)

Script esterno al codice Flutter (Python 3 stdlib, **zero dipendenze pip**) per generare e aggiornare [`assets/catalogs/euro_coins_catalog.json`](../assets/catalogs/euro_coins_catalog.json) (`v3.0.0`).

## Cosa genera

- **24 emittenti** dell'area Euro (20 paesi Eurozona + Andorra, Monaco, San Marino, Città del Vaticano) con anni reali di adozione.
- **192 monete ordinarie primarie** (24 × 8 tagli `1c–2€`), con tutti gli ID `v2.0.0` preservati.
- **32 varianti di zecca tedesca** (`D, F, G, J` su tutti gli 8 tagli), marcate con `"isMintVariant": true`.
- **Serie secondarie / cambi mappa e sovrano** (es. 2ª mappa 2007/2008, re Filippo BE, Felipe VI ES, Guglielmo Alessandro NL, principi/papi MC/VA, restyling SM/FR), marcate con `"isSecondarySeries": true`.
- **Commemorative da 2€ (2004–2026)** via **Wikidata SPARQL** + categorie **Wikimedia Commons** per paese (con deduplica e preservazione dei 24 ID `v2.0.0`).
- **Anteprime immagini open-license:** URL thumbnail compressi (`320px`) da Wikimedia Commons API `imageinfo` + stringa `attribution` (`Artista — Licenza (Wikimedia Commons)`). Dove non disponibili, il campo `obverseUrl` resta `null` senza fallire.

## Uso

```bash
# Generazione online completa (Wikidata + Wikimedia Commons con rate-limiting e retry su 429/503)
python3 tools/generate_euro_catalog.py

# Opzioni utili
python3 tools/generate_euro_catalog.py --thumb-width 320 --delay 0.40 --output assets/catalogs/euro_coins_catalog.json

# Rigenerazione deterministica offline (senza chiamate di rete)
python3 tools/generate_euro_catalog.py --offline
```

Il file generato viene sincronizzato in modo sicuro nell'app tramite `EuroCoinsCatalogLoader.syncCatalog(...)`: gli ID rimossi o aggiornati non cancellano mai `user_ownerships`, note o foto personali (*soft-deprecation*).
