# Digital Archive

Catalogo digitale modulare **offline-first** costruito in **Flutter** con interfaccia adattiva nativa (**Material 3** su Android, **Cupertino** su iOS).

Ogni tipologia di collezione (monete, banconote, francobolli, ecc.) vive come **modulo/estensione indipendente** con schema dati proprio, filtri dinamici, traduzioni federate e database **SQLite/Drift** isolato con ricerca **FTS5**.

---

## Funzionalità principali (v1.0.0)

- **Architettura modulare (Plugin Registry):** UI principale completamente agnostica rispetto al dominio. I moduli implementano il contratto comune `CollectionModule`.
- **UI Nativa Adattiva:** componenti puri Material 3 su Android e Cupertino su iOS (tab bar, navigation bar, search bar, sheet modali, switch, segmented control, dialog, date picker).
- **Localizzazione federata (IT / EN):** `flutter_localizations` + `.arb` per il core e `ModuleLocalizationProvider` per ciascun modulo, con fallback automatico `lingua attiva → inglese (en) → lingua base modulo → chiave raw`.
- **Persistenza offline isolata (Drift + SQLite + FTS5):**
  - `core_app.sqlite` per preferenze utente (inclusa la lingua) e registro moduli installati.
  - `module_<id>.sqlite` isolato per ogni collezione, installabile/esportabile/rimovibile senza toccare gli altri moduli.
- **Plugin Store integrato:** ricerca, filtro per stato (`Installati`, `Disponibili`, `In arrivo`), anteprima schema, installazione/disinstallazione, toggle abilitazione, esportazione backup JSON e roadmap dei prossimi moduli (`ancient_coins`, `world_coins`, `world_banknotes`, `postage_stamps`).
- **Modulo `euro_coins` incluso:** 24 emittenti dell'area Euro (20 paesi + 4 microstati), serie ordinarie `1c–2€` con zecche tedesche (`A`, `D`, `F`, `G`, `J`) e 20 commemorative da `2€`, con estensioni tipizzate predisposte per monete antiche, monete estere e banconote.

---

## Architettura

```text
lib/
├── app/                         # Bootstrap, Provider Riverpod, shell adattiva Material/Cupertino
├── core/
│   ├── adaptive_ui/             # Componenti adattivi nativi (zero dipendenze UI esterne)
│   ├── database/                # CoreDatabase (Drift) + ModuleDbFactory isolata
│   ├── domain/                  # CollectionModule, FieldDefinition, FilterQuery, ItemOwnership
│   ├── localization/            # ModuleLocalizationProvider, FederatedLocalizer, LocaleController
│   ├── registry/                # ModuleRegistry (install, enable/disable, uninstall)
│   └── store/                   # Modelli e repository del Plugin Store (assets/plugin_store/catalog.json)
├── features/                    # Schermate agnostiche (Home, Catalogo, Dettaglio, Statistiche, Store, Impostazioni)
├── l10n/                        # Traduzioni core (.arb IT/EN)
└── modules/
    └── euro_coins/              # Primo modulo MVP auto-contenuto + DB Drift/FTS5 isolato
store/
└── catalog.json                 # Copia pubblica del manifest dello store
docs/
└── CREATING_A_MODULE.md         # Guida completa per creare un nuovo modulo
```

---

## Requisiti e Comandi di Build

- **Flutter** >= 3.50 (Dart >= 3.14)
- **Android SDK** 35/36 & **OpenJDK 21** (per APK Android)
- **macOS + Xcode** (per build iOS locale; automatizzata su GitHub Actions `macos-latest`)

```bash
# 1. Dipendenze
flutter pub get

# 2. Genera localizzazioni core e codice Drift
flutter gen-l10n
dart run build_runner build

# 3. Analisi statica e test
flutter analyze
flutter test

# 4. Build Android Release (universal + split per ABI)
flutter build apk --release
flutter build apk --release --split-per-abi

# 5. Build iOS senza firma (solo su macOS)
flutter build ios --release --no-codesign
```

---

## Creare un nuovo modulo

Consulta la guida passo-passo in [docs/CREATING_A_MODULE.md](docs/CREATING_A_MODULE.md).

---

## Release & CI/CD

Il workflow GitHub Actions [`.github/workflows/release.yml`](.github/workflows/release.yml) si attiva su ogni tag `v*` (o manualmente via `workflow_dispatch`):
- Compila e testa il progetto su Linux e pubblica gli APK Android (`universal`, `arm64-v8a`, `armeabi-v7a`, `x86_64`).
- Compila il pacchetto iOS (`--no-codesign`) su `macos-latest` e allega `DigitalArchive-ios-unsigned.ipa` e `DigitalArchive-ios-app.zip` alla stessa Release.

> **Nota iOS:** i pacchetti iOS pubblicati in release sono *unsigned* (per firma locale tramite Xcode/AltStore/Sideloadly o profilo Apple Developer personale).

---

## English Summary

**Digital Archive** is an offline-first modular collection catalog built in Flutter with native adaptive UI (**Material 3** on Android, **Cupertino** on iOS). Each collection type runs as an independent `CollectionModule` with its own dynamic schema, filters, federated translations (`active → en → module baseLocale → raw key`), and isolated Drift/SQLite + FTS5 database. v1.0.0 ships with the in-app **Plugin Store** and the **`euro_coins`** module (120 seeded coins across 24 Euro issuers).