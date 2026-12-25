# Creare un nuovo modulo (`CollectionModule` v2)

Digital Archive mantiene la UI principale (Libreria, Catalogo, Scanner, Ricerca, Filtri, Dettaglio, Statistiche, Store Plugin, Impostazioni) completamente **agnostica rispetto al dominio**.

---

## 1. Struttura delle cartelle del modulo

```text
assets/catalogs/<module_id>_catalog.json   # Fonte dati versionata separata dal codice
lib/modules/<module_id>/
├── <module_id>_module.dart                # Implementazione di CollectionModule
├── domain/                                # Modelli del dominio + estensioni
├── data/
│   ├── <module_id>_database.dart          # Drift DB isolato (+ FTS5, CatalogMeta, soft-deprecation)
│   ├── <module_id>_catalog_loader.dart    # Loader e sync idempotente JSON -> SQLite
│   └── <module_id>_repository.dart        # Query, filtri AND/OR, statistiche, import/export JSON
├── scanner/
│   └── <module_id>_scanner.dart           # Implementazione opzionale di ObjectScanner
└── l10n/
    └── <module_id>_l10n.dart              # Traduzioni UI federate del modulo
```

---

## 2. Separare codice e dati (JSON versionato + migrazioni sicure)

Non inserire centinaia di elementi hardcoded in Dart: crea un file JSON versionato con `catalogVersion`, `currencySystems`, `issuers`, `items` e `translations`.

Regole di sicurezza per `syncCatalog(...)`:
- Confronta `catalogVersion` con la tabella `catalog_meta`.
- Esegui **upsert idempotente** su `currency_systems`, `issuers`, `item_translations` e `catalog_items` (impostando `is_deprecated = false`).
- Per gli ID presenti in SQLite ma assenti nella nuova versione JSON: **non cancellare mai righe** (per evitare `ON DELETE CASCADE` sui dati utente!). Imposta `is_deprecated = 1` (*soft-deprecation*).
- Nelle query di default nascondi gli elementi deprecati **tranne** quelli con `user_ownerships` valorizzato (stato possesso, note o foto locali).

### Immagini ufficiali di riferimento vs Foto utente
- `ItemReferenceMedia` (nel catalogo): `obverseUrl`, `reverseUrl`, `obverseAsset`, `reverseAsset`, `attribution` (preferire fonti aperte es. Wikimedia Commons con attribuzione esplicita).
- `ItemOwnership` (dati utente): `userPhotoObversePath`, `userPhotoReversePath` salvati da `PhotoStorageService` in `<appDocs>/photos/<moduleId>/`.

---

## 3. Localizzazione federata (`ModuleLocalizationProvider`)

`FederatedLocalizer.translate(provider, activeLocale, key)` applica la catena:
1. `activeLocale` completo (es. `it_IT`)
2. `activeLocale.languageCode` (es. `it`)
3. Inglese (`en`)
4. `provider.baseLocale`
5. Chiave raw

Quando il loader JSON carica le traduzioni del catalogo, registralo nel provider tramite `localization.registerTranslations(locale, entries)` così la UI risolve sia etichette UI sia nomi/descrizioni degli elementi.

---

## 4. Aggiungere il supporto allo Scanner (`ModuleScannerCapability`)

Se il modulo supporta l'acquisizione da fotocamera/galleria, restituisci una `ModuleScannerCapability` da `CollectionModule.scannerCapability` (altrimenti `null`):

```dart
@override
ModuleScannerCapability get scannerCapability => ModuleScannerCapability(
  scanner: myScanner, // implementa ObjectScanner
  maskShape: ScanMaskShape.circular, // o rectangular / freeform
  supportsReversePhoto: true,
  requiresReversePhoto: _requireReversePhoto,
  noticeKey: 'my_mod.scanner.ml_inactive_notice',
  assistedFields: const [
    ScannerFieldSpec(fieldId: 'country', labelKey: 'my_mod.field.country', options: [...]),
    ScannerFieldSpec(fieldId: 'year', labelKey: 'my_mod.field.year', isInteger: true),
  ],
);
```

- Se non esiste ancora un modello ML, restituisci `ScannerEngineMode.assistedManual` e `isAutomaticMatch: false` con un `statusMessageKey` chiaro: la UI mostrerà il badge trasparente *"Modalità assistita · ML non attivo"* e la selezione rapida collegata a `findMatchingItems(...)`.
- In futuro potrai sostituire solo `ObjectScanner` con un motore TFLite on-device o un'API remota **senza toccare** `ScannerScreen` né `ScanConfirmationSheet`.

---

## 5. Esporre Impostazioni specifiche (`ModuleSettingDefinition`)

Dichiara i toggle/scelte del modulo in `settingsSchema` e gestiscili in `currentSettings` / `applySetting(key, value)`. `ModuleRegistry` li persiste automaticamente in `CoreDatabase` (`module_setting:<moduleId>:<key>`) e li riapplica all'avvio:

```dart
@override
List<ModuleSettingDefinition> get settingsSchema => const [
  ModuleSettingDefinition(
    key: 'require_reverse_photo',
    labelKey: 'my_mod.setting.require_reverse',
    type: ModuleSettingType.boolean,
    defaultValue: false,
  ),
];
```

---

## 6. Implementare Import/Export JSON (`exportData` / `importData`)

- `exportData()` esporta un oggetto JSON con `module`, `catalogVersion` e lista `items` (includendo `ownership`, note e path foto).
- `importData(payload, {bool merge = true})` ripristina `user_ownerships`, salta con un warning gli ID sconosciuti senza sollevare eccezioni, aggiorna FTS5 e restituisce `ImportResult(importedCount, updatedCount, skippedCount, warnings)`.
- `BackupFileService` gestisce automaticamente salvataggio in `<appDocs>/backups/`, `share_plus` e `file_picker`.

---

## 7. Registrazione e Verifica

1. Aggiungi `assets/catalogs/<module_id>_catalog.json` in `pubspec.yaml`.
2. Aggiorna `assets/plugin_store/catalog.json` e `store/catalog.json`.
3. Registra la factory in `lib/app/bootstrap.dart`.
4. Esegui:
   ```bash
   flutter gen-l10n
   dart run build_runner build
   flutter analyze
   flutter test
   ```
