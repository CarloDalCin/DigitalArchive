---
name: adaptive-ui-liquid-m3
description: Regole UI per mantenere Material 3 pulito su Android e un vero stile Liquid Glass / ibrido M3 su iOS in Flutter (incluso il bridge opzionale SwiftUI Platform Views).
---

# Regole di Design: Material 3 + Liquid Glass

## Principio Base
- Non mescolare vecchi pattern iOS piatti (bordi grigi netti, header opachi, `CupertinoListSection` spenta) con componenti moderni.
- **Material 3** fornisce: sistema di color token semantici (`colorScheme`), accessibilità, contrasto minimo (4.5:1 per il testo), tipografia e feedback tattile.
- **Liquid Glass** fornisce: profondità ottica e livelli flottanti, **solo dove ha senso**.

## Modalità `RenderStyle` (Persistite nel Core)
L'utente sceglie tra due soli stili in *Impostazioni → Aspetto e Preferenze* (`kUiStylePreferenceKey = 'ui_style'`):
- **`RenderStyle.native` (default):**
  - **Android / Linux / Windows:** Material 3 puro.
  - **iOS:** attiva opzionalmente il bridge SwiftUI/UIKit (`NativeIosBridge` su `MethodChannel('digital_archive/native_ios')`) **solo** per:
    1. **Tab Bar / Navigation Dock inferiore** (`UiKitView` con `viewType: 'digital_archive/native_tab_bar'`, Liquid Glass nativo `.glassEffect()` su iOS 26+ e `.ultraThinMaterial` su iOS 15–25).
    2. **Sheet / Action Sheet modali** (`showAdaptiveActionSheet` con `UISheetPresentationController` e detent `medium`/`large`).
  - Tutto il resto dell'app (liste, griglie, schede, database, plugin) resta in Flutter.
  - **Fallback obbligatorio:** se la piattaforma non è iOS, nei `widget test`, oppure se il bridge lancia `MissingPluginException` / `isAvailable == false`, l'app torna automaticamente al renderer Flutter `GlassSurface` (`_FloatingGlassNavDock` e `showAdaptiveModalSheet`) senza crash.
- **`RenderStyle.fusion`:** renderer Flutter ibrido **Material 3 + `GlassSurface`** su entrambe le piattaforme (senza Platform Views native).

## Dove usare l'effetto vetro (Liquid Glass)
- **SI:** barra di navigazione inferiore flottante a pillola, barra di ricerca/filtri sticky, badge sopra le foto, bottom sheet modali (`showModalBottomSheet` / `showAdaptiveActionSheet`).
- **NO:** schede dense di testo, liste lunghe scorrevoli, input di form ripetuti (abbassano il contrasto e causano cali di FPS per eccesso di `BackdropFilter`).

## Parametri tecnici del "Vetro" in Flutter
- Usa sempre un widget riutilizzabile `GlassSurface` centralizzato nel core (mai `BackdropFilter` sparsi a mano).
- **Blur:** `ImageFilter.blur(sigmaX: 18, sigmaY: 18)` (non esagerare oltre 24).
- **Fill:** colore `surface` con opacità `0.68–0.78` in Light mode e `0.55–0.65` in Dark mode (mai trasparente al 100%).
- **Bordo luce (speculare):** `Border.all(width: 0.8, color: Colors.white.withOpacity(0.28))` in Light mode / `0.14` in Dark mode.
- **Raggi di curvatura:** pillole (`999`) per barre di navigazione e chip, `24–28` per sheet e card principali, `16` per elementi interni.
- **Accessibilità / Performance:** se l'utente ha ridotto le animazioni/trasparenze, fai fallback a superficie solida `surfaceContainerHigh`.

## Cosa evitare
- Mai hardcodare colori (`Colors.grey`, `Colors.blue`, `#FFFFFF`): usa sempre `Theme.of(context).colorScheme`.
- Mai duplicare un intero albero widget se basta adattare i token di `GlassSurface`, raggi e icone.
- Nel bridge SwiftUI (`NativeTabBarFactory.swift`), mantenere sempre una mappa `viewId -> weak ref` e rimuovere la voce in `deinit` per evitare memory leak al cambio `RenderStyle`.
