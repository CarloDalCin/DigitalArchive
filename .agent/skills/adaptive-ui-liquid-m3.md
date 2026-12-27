---
name: adaptive-ui-liquid-m3
description: Regole UI per mantenere Material 3 pulito su Android e un vero stile Liquid Glass / ibrido M3 su iOS in Flutter.
---

# Regole di Design: Material 3 + Liquid Glass

## Principio Base
- Non mescolare vecchi pattern iOS piatti (bordi grigi netti, header opachi, `CupertinoListSection` spenta) con componenti moderni.
- **Material 3** fornisce: sistema di color token semantici (`colorScheme`), accessibilità, contrasto minimo (4.5:1 per il testo), tipografia e feedback tattile.
- **Liquid Glass** fornisce: profondità ottica e livelli flottanti, **solo dove ha senso**.

## Dove usare l'effetto vetro (Liquid Glass)
- **SI:** barra di navigazione inferiore flottante a pillola, barra di ricerca/filtri sticky, badge sopra le foto, bottom sheet modali (`showModalBottomSheet`).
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
