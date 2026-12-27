# Generatore Catalogo Euro (`tools/`)

Script esterno al codice Flutter (Python 3 stdlib, **zero dipendenze pip**) per generare, validare e aggiornare [`assets/catalogs/euro_coins_catalog.json`](../assets/catalogs/euro_coins_catalog.json) (`v3.1.0`).

## Cosa genera

- **24 emittenti** dell'area Euro (20 paesi Eurozona + Andorra, Monaco, San Marino, Città del Vaticano) con anni reali di adozione.
- **192 monete ordinarie primarie** (24 × 8 tagli `1c–2€`), preservando tutti i 220 ID `v2.0.0`.
- **32 varianti di zecca tedesca** (`D, F, G, J` su tutti gli 8 tagli), marcate con `"isMintVariant": true`.
- **60 serie secondarie / cambi mappa e sovrano** (es. 2ª mappa 2007/2008, re Filippo BE, Felipe VI ES, Guglielmo Alessandro NL, principi/papi MC/VA, restyling SM/FR), marcate con `"isSecondarySeries": true`.
- **139 commemorative da 2€ (2004–2025)** da dataset curato bilingue (`it`/`en`) verificato + arricchimento opzionale **Wikidata SPARQL** deduplicato semanticamente.
  - Le categorie **Wikimedia Commons** non generano più voci di catalogo da nomi file grezzi: vengono usate **esclusivamente** per abbinare thumbnail open-license (`320px`) e stringa `attribution` (`Artista — Licenza (Wikimedia Commons)`) agli item strutturati.
  - Dove un'anteprima manca o non è abbinabile con alta confidenza tematica, `obverseUrl` resta `null`.

## Validazione obbligatoria (`validate_catalog`)

In conformità con [`.agent/skills/catalog-data-quality.md`](../.agent/skills/catalog-data-quality.md), lo script blocca la scrittura del JSON se rileva anche un solo errore:

1. **ID univoci e deterministici** (`^[a-z0-9_]+$`).
2. **Nessun record incompleto o spurio** (`issuerId` valido, `1999 <= issueYear <= anno corrente`, filtro pattern grezzi di filename come `Münzkabinett`, `.jpg`, `Q106...`).
3. **Deduplica semantica** su `(issuerId, issueYear, titolo normalizzato)`.
4. **Coerenza lingue (`it`/`en`)**: nessuna frase inglese copiata dentro `translations.it`. Per eventuali voci Wikidata prive di traduzione italiana autentica, la chiave viene omessa da `it` così `FederatedLocalizer` applica il fallback `it -> en -> chiave`.
5. **Report di generazione** completo stampato a fine esecuzione (`ordinarie`, `commemorative`, `con/senza immagine`, `chiavi EN/IT`, `fallback IT->EN`, `scartate/duplicate/non abbinate`).

## Uso

```bash
# Generazione online completa (Wikidata + thumbnail Wikimedia Commons con rate-limiting e retry su 429/503)
python3 tools/generate_euro_catalog.py --delay 0.30

# Rigenerazione deterministica offline (senza chiamate di rete)
python3 tools/generate_euro_catalog.py --offline
```

Il file generato viene sincronizzato in modo sicuro nell'app tramite `EuroCoinsCatalogLoader.syncCatalog(...)`: gli ID rimossi o aggiornati non cancellano mai `user_ownerships`, note o foto personali (*soft-deprecation*).
