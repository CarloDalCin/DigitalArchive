// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Digital Archive';

  @override
  String get tabLibrary => 'Libreria';

  @override
  String get tabStore => 'Store Plugin';

  @override
  String get tabSettings => 'Impostazioni';

  @override
  String get libraryEmptyTitle => 'Nessuna collezione attiva';

  @override
  String get libraryEmptyMessage =>
      'Installa o abilita un plugin dallo Store Plugin per iniziare a catalogare.';

  @override
  String get openPluginStore => 'Apri Store Plugin';

  @override
  String get managePlugins => 'Gestisci plugin';

  @override
  String completionLabel(String percent) {
    return '$percent% completato';
  }

  @override
  String itemsOwnedRatio(int owned, int total) {
    return '$owned / $total posseduti';
  }

  @override
  String get statsButton => 'Statistiche';

  @override
  String get statsTitle => 'Statistiche Collezione';

  @override
  String get statsTotalItems => 'Totale elementi';

  @override
  String get statsOwned => 'Posseduti';

  @override
  String get statsMissing => 'Mancanti';

  @override
  String get statsDuplicates => 'Doppioni';

  @override
  String get statsTotalQuantity => 'Quantità totale';

  @override
  String get statsCompletion => 'Completamento';

  @override
  String get statsByCategory => 'Completamento per categoria';

  @override
  String get statsEmpty => 'Nessun elemento disponibile per le statistiche.';

  @override
  String get searchPlaceholder => 'Cerca nel catalogo...';

  @override
  String get viewList => 'Vista lista';

  @override
  String get viewGrid => 'Vista griglia';

  @override
  String get sortButton => 'Ordina';

  @override
  String get filtersButton => 'Filtri';

  @override
  String get filtersTitle => 'Filtri e Ordinamento';

  @override
  String get filterCombinator => 'Combina filtri';

  @override
  String get filterAnd => 'TUTTI (AND)';

  @override
  String get filterOr => 'ALMENO UNO (OR)';

  @override
  String get filterOwnership => 'Stato di possesso';

  @override
  String get filterYearFrom => 'Da';

  @override
  String get filterYearTo => 'A';

  @override
  String get filterAny => 'Qualsiasi';

  @override
  String get filterReset => 'Azzera';

  @override
  String get filterApply => 'Applica';

  @override
  String get filterAll => 'Tutti';

  @override
  String get sortOrder => 'Ordina per';

  @override
  String get sortAscending => 'Crescente';

  @override
  String get sortDescending => 'Decrescente';

  @override
  String get noResultsTitle => 'Nessun risultato';

  @override
  String get noResultsMessage =>
      'Prova a modificare la ricerca o a rimuovere i filtri attivi.';

  @override
  String get clearFilters => 'Rimuovi filtri';

  @override
  String get ownershipMissing => 'Mancante';

  @override
  String get ownershipOwned => 'Posseduto';

  @override
  String get ownershipDuplicate => 'Doppione';

  @override
  String get gradeProof => 'Fondo Specchio (FS / Proof)';

  @override
  String get gradeUnc => 'Fior di Conio (FDC / UNC)';

  @override
  String get gradeAu => 'Splendido+ (SPL+ / AU)';

  @override
  String get gradeXf => 'Splendido (SPL / XF)';

  @override
  String get gradeVf => 'Bellissimo (BB / VF)';

  @override
  String get gradeF => 'Molto Bello (MB / F)';

  @override
  String get gradeVg => 'Bello (B / VG)';

  @override
  String get gradeG => 'Discreto (D / G)';

  @override
  String get gradeUnspecified => 'Non specificato';

  @override
  String get detailTitle => 'Scheda Elemento';

  @override
  String get detailAttributes => 'Dettagli';

  @override
  String get detailOwnershipSection => 'Possesso e Stato';

  @override
  String get detailStatus => 'Stato';

  @override
  String get detailCondition => 'Conservazione';

  @override
  String get detailQuantity => 'Quantità';

  @override
  String get detailPurchasePrice => 'Prezzo d\'acquisto (€)';

  @override
  String get detailPurchasePriceHint => 'es. 2,50';

  @override
  String get detailAcquiredDate => 'Data di acquisizione';

  @override
  String get detailAcquiredDateNone => 'Non impostata';

  @override
  String get detailNotes => 'Note personali';

  @override
  String get detailNotesHint =>
      'Posizione raccoglitore, provenienza, dettagli...';

  @override
  String get detailSave => 'Salva';

  @override
  String get detailSaved => 'Salvato';

  @override
  String get quickToggleOwned => 'Segnato come posseduto';

  @override
  String get quickToggleMissing => 'Segnato come mancante';

  @override
  String get storeTitle => 'Store Plugin';

  @override
  String get storeSearchPlaceholder => 'Cerca plugin...';

  @override
  String get storeFilterAll => 'Tutti';

  @override
  String get storeFilterInstalled => 'Installati';

  @override
  String get storeFilterAvailable => 'Disponibili';

  @override
  String get storeFilterComingSoon => 'In arrivo';

  @override
  String get storeBadgeInstalled => 'Installato';

  @override
  String get storeBadgeDisabled => 'Disabilitato';

  @override
  String get storeBadgeAvailable => 'Disponibile';

  @override
  String get storeBadgeComingSoon => 'In arrivo';

  @override
  String get storeNoResults => 'Nessun plugin corrisponde alla ricerca.';

  @override
  String get pluginDetailTitle => 'Dettagli Plugin';

  @override
  String pluginVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get pluginAuthor => 'Autore';

  @override
  String get pluginCategory => 'Categoria';

  @override
  String get pluginDatabase => 'Database isolato';

  @override
  String get pluginLanguages => 'Lingue supportate';

  @override
  String get pluginSchemaPreview => 'Campi dello schema dati';

  @override
  String get pluginInstall => 'Installa plugin';

  @override
  String get pluginInstalling => 'Installazione...';

  @override
  String get pluginEnabled => 'Abilitato in libreria';

  @override
  String get pluginUninstall => 'Disinstalla plugin';

  @override
  String get pluginUninstallTitle => 'Disinstallare il plugin?';

  @override
  String pluginUninstallMessage(String name) {
    return 'Verrà rimosso \"$name\" ed eliminato definitivamente il suo database locale isolato, incluse note e dati di possesso.';
  }

  @override
  String get pluginExportJson => 'Esporta backup JSON';

  @override
  String get pluginExportTitle => 'Backup esportato';

  @override
  String pluginExportSummary(int count) {
    return '$count elementi esportati in JSON.';
  }

  @override
  String get copyJson => 'Copia JSON';

  @override
  String get copiedToClipboard => 'Copiato negli appunti';

  @override
  String get pluginComingSoonNotice =>
      'Questa estensione è prevista per una prossima versione: qui trovi l\'anteprima dello schema dati.';

  @override
  String pluginActionError(String error) {
    return 'Operazione non riuscita: $error';
  }

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsLanguageSection => 'Lingua';

  @override
  String get settingsLanguageSystem => 'Sistema';

  @override
  String get settingsLanguageItalian => 'Italiano';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageHint =>
      'I moduli non ancora tradotti nella lingua attiva usano automaticamente l\'inglese come fallback.';

  @override
  String get settingsModulesSection => 'Moduli installati';

  @override
  String get settingsNoModules => 'Nessun modulo installato al momento.';

  @override
  String get settingsModuleStatusEnabled => 'Attivo';

  @override
  String get settingsModuleStatusDisabled => 'Disabilitato';

  @override
  String settingsSupportedLocalesLabel(String locales) {
    return 'Lingue: $locales';
  }

  @override
  String get settingsAppInfoSection => 'Informazioni';

  @override
  String get settingsVersionLabel => 'Versione';

  @override
  String get settingsOfflineBadge =>
      'Offline-first · SQLite isolato per modulo';

  @override
  String get cancel => 'Annulla';

  @override
  String get confirm => 'Conferma';

  @override
  String get close => 'Chiudi';

  @override
  String get retry => 'Riprova';

  @override
  String get clear => 'Pulisci';

  @override
  String get errorGeneric => 'Si è verificato un errore.';
}
