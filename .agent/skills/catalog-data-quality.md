---
name: catalog-data-quality
description: Standard di validazione, deduplica e struttura pulita per i cataloghi JSON generati da script esterni.
---

# Qualità dei Dati del Catalogo (Generator & Validation)

## Requisiti obbligatori prima di salvare un catalogo JSON
Ogni script in `tools/` deve includere un passo esplicito di **validazione e pulizia** (`validate_catalog`) che blocca la generazione se trova errori:
1. **ID univoci e deterministici:** nessun duplicato; formato leggibile e stabile (es. `comm_2024_it_01`, `circ_de_200_j`).
2. **Nessun record incompleto o spurio:** scarta o segnala in un log separato gli item senza `issuerId`, `issueYear` valido (1999–anno corrente), o titolo mancante sia in `it` che in `en`.
3. **Deduplica semantica:** verifica che non esistano due commemorative con stesso `(issuerId, issueYear, titolo normalizzato)`.
4. **Coerenza lingue:** non inserire stringhe inglesi dentro `translations.it` come se fossero tradotte; se manca la traduzione italiana, lascia il fallback gestito dall'app o segnalalo nel report.
5. **Report di generazione:** alla fine stampa sempre un riepilogo leggibile (`totale ordinarie`, `totale commemorative`, `con immagine`, `senza immagine`, `scartate/duplicate`) così l'utente può controllare subito cosa c'è dentro il JSON.
