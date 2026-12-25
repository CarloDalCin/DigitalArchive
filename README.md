# Digital Archive

Catalogo digitale modulare **offline-first** costruito in **Flutter** con interfaccia adattiva nativa (**Material 3** su Android, **Cupertino** su iOS).

Ogni tipologia di collezione (monete, banconote, francobolli, ecc.) vive come **modulo/estensione indipendente** con schema dati proprio, filtri dinamici, traduzioni federate, scanner assistito pluggabile, impostazioni dedicate e database **SQLite/Drift** isolato con ricerca **FTS5**.

---

## Novità v2.0.0

- **Separazione Codice / Dati (`catalogVersion` + Soft-Deprecation):** il catalogo Euro è ora esterno in [`assets/catalogs/euro_coins_catalog.json`](assets/catalogs/euro_coins_catalog.json) (`v2.0.0`) con **tutti i 24 emittenti** (20 paesi Eurozona + 4 microstati), **196 monete ordinarie `1c–2€`** (incluse zecche tedesche `A/D/F/G/J`) e **24 commemorative `2€`** = **220 monete totali**. Gli aggiornamenti futuri del JSON marcano gli elementi rimossi con `is_deprecated = 1` senza mai cancellare `user_ownerships`, note o foto utente.
- **Pipeline di scansione riutilizzabile (`ObjectScanner`):**
  - Viewfinder fotocamera con maschera guida adattabile (`circular`, `rectangular`, `freeform`), supporto fronte/retro opzionale o obbligatorio e fallback galleria.
  - Motore `AssistedStubEuroCoinsScanner` trasparente (nessuna euristica finta sull'immagine): salva la foto, segnala che il riconoscimento ML automatico non è ancora attivo e propone la **selezione assistita rapida** pronta per TFLite o API future senza cambiare la UI.
  - Sheet adattiva M3/Cupertino di conferma con modifica rapida stato/conservazione/quantità/note e allegato foto locali.
- **Immagini di riferimento vs Foto utente:** `ItemReferenceMedia` (catalogo ufficiale con attribuzione) è separato dai path locali `userPhotoObversePath` / `userPhotoReversePath` salvati per modulo via [`PhotoStorageService`](lib/core/storage/photo_storage_service.dart).
- **Impostazioni strutturate & Backup nativo JSON:**
  - Aspetto e Lingua: lingua (`Sistema` / `Italiano` / `English`) e tema esplicito (`Sistema` / `Chiaro` / `Scuro`) sia su Material 3 che su Cupertino.
  - Gestione Moduli con impostazioni specifiche dichiarative (`ModuleSettingsScreen`).
  - Esportazione/importazione di veri file `.json` (directory locale + `share_plus` + `file_picker`), pulizia foto orfane, reset sicuro e stato permessi (`permission_handler`).

---

## Architettura

```text
assets/
├── catalogs/euro_coins_catalog.json     # Fonte dati versionata (24 emittenti, 220 monete, EN/IT)
└── plugin_store/catalog.json            # Manifest locale del Plugin Store
lib/
├── app/                                 # Bootstrap (typed overrides), Provider Riverpod, shell M3/Cupertino
├── core/
│   ├── adaptive_ui/                     # Componenti adattivi nativi puri M3/Cupertino
│   ├── database/                        # CoreDatabase (Drift) + ModuleDbFactory isolata
│   ├── diagnostics/                     # PermissionDiagnosticsService (fotocamera/galleria)
│   ├── domain/                          # CollectionModule, ObjectScanner, ModuleSettingDefinition, ItemReferenceMedia
│   ├── localization/                    # FederatedLocalizer, AppLocalePreference
│   ├── registry/                        # ModuleRegistry (settings, backup globale, cleanup foto)
│   ├── storage/                         # PhotoStorageService + BackupFileService (share_plus/file_picker)
│   ├── store/                           # Modelli e repository del Plugin Store
│   └── theme/                           # AppThemePreference (System / Light / Dark)
├── features/                            # Schermate agnostiche (Home, Catalogo, Dettaglio, Scanner, Stats, Store, Settings)
├── l10n/                                # Traduzioni core (.arb IT/EN)
└── modules/euro_coins/                  # Modulo v2 (DB Drift v2 + FTS5, Loader JSON, AssistedStubEuroCoinsScanner)
docs/CREATING_A_MODULE.md                # Guida completa per creare un nuovo modulo
```

---

## Comandi di Build e Verifica

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build
flutter analyze
flutter test

# Build Android Release (universal + split per ABI)
flutter build apk --release
flutter build apk --release --split-per-abi

# Build iOS senza firma (su macOS / GitHub Actions)
flutter build ios --release --no-codesign
```

---

## Release & CI/CD

Il workflow GitHub Actions [`.github/workflows/release.yml`](.github/workflows/release.yml) si attiva su ogni tag `v*` pubblicando automaticamente i 4 APK Android (`universal`, `arm64-v8a`, `armeabi-v7a`, `x86_64`) e i pacchetti iOS unsigned (`DigitalArchive-<tag>-ios-unsigned.ipa` e `.app.zip`).

Consulta la guida per sviluppare nuovi plugin in [docs/CREATING_A_MODULE.md](docs/CREATING_A_MODULE.md).