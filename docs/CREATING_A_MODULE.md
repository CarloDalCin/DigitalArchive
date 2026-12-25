# Creare un nuovo modulo (`CollectionModule`)

Digital Archive è progettato affinché l'interfaccia principale (Libreria, Catalogo, Ricerca, Filtri, Scheda elemento, Statistiche, Store Plugin, Impostazioni) sia completamente **agnostica rispetto al dominio**.

Questa guida descrive passo-passo come creare, localizzare, testare e registrare un nuovo modulo (es. `ancient_coins`, `world_banknotes` o `postage_stamps`).

---

## 1. Struttura delle cartelle del modulo

Ogni modulo vive in una cartella autonoma sotto `lib/modules/<module_id>/`:

```text
lib/modules/<module_id>/
├── <module_id>_module.dart          # Implementazione di CollectionModule
├── domain/                          # Modelli specifici del dominio + estensioni
├── data/
│   ├── <module_id>_database.dart    # Drift DB isolato (+ FTS5)
│   ├── <module_id>_repository.dart  # Query, filtri AND/OR, statistiche, export JSON
│   └── <module_id>_seed.dart        # Seed data idempotenti
└── l10n/
    └── <module_id>_l10n.dart        # Traduzioni federate del modulo
```

---

## 2. Implementare `ModuleLocalizationProvider`

Ogni modulo gestisce autonomamente le proprie traduzioni (senza modificare i file `.arb` del core).  
Usa `MapModuleLocalizationProvider` oppure implementa direttamente `ModuleLocalizationProvider`:

```dart
import 'dart:ui';
import 'package:digital_archive/core/localization/module_localization.dart';

class PostageStampsLocalizationProvider extends MapModuleLocalizationProvider {
  PostageStampsLocalizationProvider()
      : super(
          baseLocale: const Locale('en'),
          initialTranslations: {
            const Locale('en'): const {
              'stamps.module.title': 'Postage Stamps',
              'stamps.module.description': 'Philatelic catalog by country and year.',
              'stamps.field.country': 'Country',
              'stamps.field.perforation': 'Perforation',
            },
            const Locale('it'): const {
              'stamps.module.title': 'Francobolli',
              'stamps.module.description': 'Catalogo filatelico per paese e anno.',
              'stamps.field.country': 'Paese',
              'stamps.field.perforation': 'Dentellatura',
            },
          },
        );
}
```

### Catena di fallback garantita
`FederatedLocalizer.translate(provider, activeLocale, key)` risolve automaticamente in questo ordine:
1. `activeLocale` completo (es. `it_IT`)
2. `activeLocale.languageCode` (es. `it`)
3. Inglese (`en`)
4. `provider.baseLocale` del modulo
5. La chiave raw (`key`)

È anche possibile caricare language pack aggiuntivi a runtime tramite:
```dart
provider.registerTranslations(const Locale('fr'), {'stamps.module.title': 'Timbres'});
```

---

## 3. Definire il database isolato (Drift + SQLite + FTS5)

Crea una classe `@DriftDatabase` dedicata con un proprio nome file (es. `module_postage_stamps.sqlite`).  
Per evitare duplicazioni per lingua:
- Salva solo **chiavi di traduzione** nelle righe di catalogo (`titleKey`, `descriptionKey`, `categoryKey`).
- Memorizza i testi localizzati nella tabella `item_translations (entity_key, locale, text)`.
- Crea una tabella virtuale **FTS5** in `onCreate`:

```sql
CREATE VIRTUAL TABLE catalog_search_fts USING fts5(
  item_id UNINDEXED,
  locale UNINDEXED,
  search_text,
  tokenize='unicode61 remove_diacritics 2'
);
```

Quando l'utente aggiorna le note personali in `upsertOwnership`, re-indicizza la riga FTS corrispondente così anche le note risultano ricercabili istantaneamente offline.

---

## 4. Implementare il contratto `CollectionModule`

Il tuo modulo deve implementare:
- `metadata`: `id`, `version`, `author`, `titleKey`, `descriptionKey`, `iconName`, `categoryFieldId`, `dbFileName`.
- `localization`: istanza di `ModuleLocalizationProvider`.
- `fieldSchema`: lista ordinata di `FieldDefinition`. Imposta:
  - `isPrimaryTitle: true` per il titolo della card/griglia
  - `isSubtitle: true` per il sottotitolo
  - `isBadge: true` per il badge sintetico (es. anno o taglio)
  - `isLocalizable: true` per i campi il cui valore è una chiave i18n
- `supportedFilters`: lista di `FilterDefinition` (`singleSelect`, `multiSelect`, `integerRange`, `boolean`, `ownershipStatus`).
- `sortOptions`: lista di `SortOption`.
- `initialize({required QueryExecutor executor})`, `seedIfEmpty()`, `dispose()`.
- `queryItems(FilterQuery)`, `watchItems(FilterQuery)`, `getItemById(String)`.
- `upsertOwnership(String, ItemOwnership)`, `getStats()`, `watchStats()`.
- `fromJson`, `toJson`, `exportData()`, `resetUserData()`.

---

## 5. Punti di estensione numismatici esistenti

Il modulo `euro_coins` espone già un modello sealed estensibile (`lib/modules/euro_coins/domain/numismatic_models.dart`) serializzato nel campo JSON `extra_attributes_json`:
- `AncientCoinExtension`: `historicalPeriod`, `mintCity`, `issuingAuthority`, `metal`, `weightGrams`, `diameterMm`.
- `WorldCoinExtension`: `currencyCode`, `alloy`, `edgeType`.
- `BanknoteExtension`: `serialPrefix`, `serialNumber`, `signature`, `printerCode`, `paperType`.

---

## 6. Registrare il modulo nel Plugin Store e in `bootstrap.dart`

1. Aggiungi (o aggiorna da `"comingSoon"` a `"available"`) la voce in:
   - `assets/plugin_store/catalog.json`
   - `store/catalog.json`
2. Registra la factory in `lib/app/bootstrap.dart`:
   ```dart
   registry.registerFactory('postage_stamps', () => PostageStampsModule());
   ```
3. Esegui la generazione codice e i test:
   ```bash
   dart run build_runner build
   flutter test
   ```

---

## 7. Test consigliati per ogni nuovo modulo

- Idempotenza di `seedIfEmpty()`.
- Ricerca FTS5 nelle lingue supportate, insensitive agli accenti e su note personali.
- Combinazione filtri `AND` e `OR`.
- CRUD sullo stato di possesso (`missing`, `owned`, `duplicate`) e ricalcolo di `getStats()`.
- Roundtrip JSON (`toJson`/`fromJson`) ed `exportData()`.
