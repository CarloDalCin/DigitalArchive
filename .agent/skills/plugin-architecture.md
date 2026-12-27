---
name: plugin-architecture
description: Contratto rigoroso per isolare impostazioni, dati, UI e localizzazione dentro ciascun modulo/plugin.
---

# Architettura Modulare Stretta (Core vs Plugin)

## Regola d'Oro
Il codice dentro `lib/core/` e `lib/features/` **non deve mai sapere** dell'esistenza di `euro_coins`, monete, zecche o valute specifiche. Ogni riferimento a un dominio specifico fuori da `lib/modules/<id>/` è un bug architetturale.

## Impostazioni Isolate per Plugin
- **Le impostazioni del core** contengono solo preferenze globali dell'app:
  - Lingua, Tema, Valuta predefinita per prezzi, Download anteprime immagini, Gestione moduli, Backup/Ripristino globale, Info.
- **Le impostazioni di un plugin** (es. `modalità collezione Euro`, `includi zecche tedesche`, `filtri predefiniti`) **devono vivere dentro il modulo** (`lib/modules/<id>/settings/`), esposte tramite il contratto `CollectionModule`:
  - `List<ModuleSettingDefinition> get settingsSchema` (o `Widget buildSettingsSection(BuildContext)`).
  - Persistenza su namespace isolato (`module_settings.<moduleId>.*` o tabella dentro il DB del modulo).
- La schermata `SettingsScreen` del core non deve avere `if (module.id == 'euro_coins')` o switch specifici: si limita a iterare sui moduli attivi e renderizzare una voce *"Impostazioni <nome modulo>"* solo se il modulo ne dichiara.

## Dati & Immagini
- Ogni modulo gestisce il proprio file JSON/SQLite versionato e le proprie chiavi di localizzazione (`it`/`en` obbligatorie, fallback `en`).
- Le modifiche alle impostazioni del plugin non devono mai sporcare lo schema del database centrale.
