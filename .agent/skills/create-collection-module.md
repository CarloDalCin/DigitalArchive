---
name: create-collection-module
description: Guida passo-passo per creare un nuovo modulo/plugin di collezione (es. banconote, monete antiche, francobolli) rispettando l'architettura isolata di DigitalArchive.
---

# Creazione di un Nuovo Modulo (`lib/modules/<module_id>/`)

## Regola Fondamentale
Un nuovo modulo deve essere **totalmente auto-contenuto**. È vietato modificare file di dominio esistenti dentro `lib/core/` o altri moduli in `lib/modules/` (unica eccezione: la registrazione del modulo nel `ModuleRegistry` centrale in `lib/app/`).

## Struttura obbligatoria della cartella
lib/modules/<module_id>/
├── <module_id>_module.dart        # Implementazione di CollectionModule
├── data/
│   ├── <module_id>_database.dart  # DB Drift/SQLite isolato + FTS5
│   ├── <module_id>_catalog_loader.dart
│   └── <module_id>_repository.dart
├── l10n/
│   └── <module_id>_l10n.dart      # Traduzioni federate (almeno `it` e `en`)
├── settings/
│   └── <module_id>_settings.dart  # Preferenze specifiche del modulo
└── scanner/                       # Opzionale: se il modulo supporta scansione
    └── <module_id>_scanner.dart

## Checklist di Implementazione
1. **Dati & Catalogo esterno:**
   - Metti i dati del catalogo in `assets/catalogs/<module_id>_catalog.json` (mai hardcoded in Dart) con campo `catalogVersion`.
   - Aggiungi un eventuale script generatore/validatore in `tools/` seguendo `catalog-data-quality.md`.
   - Usa upsert idempotente basato su `catalog_meta` per non cancellare né corrompere `user_ownerships`, note o foto dell'utente.
2. **Contratto `CollectionModule`:**
   - Dichiara metadata (`id`, versione, lingue supportate, icone).
   - Definisci lo schema dinamico dei campi (`FieldDefinition`), raggruppati per livello (*essenziale* vs *altri dettagli*).
   - Implementa `exportData()` e `importData(Map<String, dynamic>)`.
   - Esponi `settingsSchema` per le preferenze del modulo (verranno mostrate automaticamente nella schermata Impostazioni).
   - Se applicabile, implementa `ModuleScannerCapability` / `ObjectScanner` (mantenendo lo scanner pluggabile e trasparente).
3. **Stato di possesso e Immagini:**
   - Usa sempre lo stato derivato da `quantity` (`0` = Mancante, `1` = Posseduto, `>= 2` = Doppione).
   - Mantieni sempre separati `referenceImage*` (cache in `preview_cache/<module_id>/`) e `userPhoto*` (salvate in `photos/<module_id>/`).
4. **Localizzazione federata:**
   - Fornisci tutte le chiavi sia in inglese (`en`, fallback obbligatorio) sia in italiano (`it`).
   - Non hardcodare mai stringhe visibili nei widget o nel repository.
5. **UI e Stile:**
   - Non creare schermate clone di catalogo/dettaglio: lascia che il core renderizzi tutto tramite i componenti adattivi e `GlassSurface` (`adaptive-ui-liquid-m3.md`).
6. **Test minimi obbligatori (`test/modules/<module_id>/`):**
   - Caricamento e validazione del catalogo JSON.
   - Filtri, ordinamento (con `Locale` attiva) e ricerca FTS5.
   - Export/Import JSON round-trip senza perdita di dati utente.
   - Fallback localizzazione (`it` -> `en` -> chiave).
