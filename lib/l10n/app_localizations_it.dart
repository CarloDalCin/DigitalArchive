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
  String get gradeCirculated => 'Circolata';

  @override
  String get gradeUnspecified => 'Non specificato';

  @override
  String duplicateBadge(int count) {
    return 'Doppione (x$count)';
  }

  @override
  String get detailTitle => 'Scheda Elemento';

  @override
  String get detailAttributes => 'Dettagli';

  @override
  String get detailOwnershipSection => 'Possesso e Stato';

  @override
  String get detailOwnedToggle => 'Posseduta';

  @override
  String get detailMoreDetails => 'Altri dettagli';

  @override
  String get detailStatus => 'Stato';

  @override
  String get detailCondition => 'Conservazione';

  @override
  String get detailQuantity => 'Quantità';

  @override
  String get detailPurchasePrice => 'Prezzo d\'acquisto';

  @override
  String detailPurchasePriceWithCurrency(String currency) {
    return 'Prezzo d\'acquisto ($currency)';
  }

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
  String get detailDeprecatedBadge => 'Ritirato dall\'ultima versione catalogo';

  @override
  String get detailReferenceMediaSection => 'Immagine di riferimento';

  @override
  String get detailReferenceMediaEmpty =>
      'Nessuna immagine ufficiale di riferimento inclusa offline per questo elemento.';

  @override
  String get detailUserPhotosSection => 'Le tue foto';

  @override
  String get detailObversePhoto => 'Fronte';

  @override
  String get detailReversePhoto => 'Retro';

  @override
  String get detailAddPhoto => 'Aggiungi foto';

  @override
  String get detailRemovePhoto => 'Rimuovi';

  @override
  String get detailPhotoSaved => 'Foto allegata';

  @override
  String get detailPhotoRemoved => 'Foto rimossa';

  @override
  String get quickToggleOwned => 'Segnato come posseduto';

  @override
  String get quickToggleMissing => 'Segnato come mancante';

  @override
  String get scanButton => 'Scansiona';

  @override
  String get scannerTitle => 'Scansiona elemento';

  @override
  String get scannerStepObverse => 'Passo 1: Fronte';

  @override
  String get scannerStepReverse => 'Passo 2: Retro (opzionale)';

  @override
  String get scannerStepReverseRequired => 'Passo 2: Retro (obbligatorio)';

  @override
  String get scannerTakePhoto => 'Scatta';

  @override
  String get scannerPickGallery => 'Galleria';

  @override
  String get scannerRetake => 'Rifai foto';

  @override
  String get scannerSkipReverse => 'Continua senza retro';

  @override
  String get scannerContinue => 'Vai alla conferma';

  @override
  String get scannerCameraUnavailable =>
      'Anteprima fotocamera non disponibile su questo dispositivo o permesso negato. Puoi selezionare una foto dalla galleria.';

  @override
  String get scannerAssistedBadge => 'Modalità assistita · ML non attivo';

  @override
  String get scannerAssistedTitle => 'Conferma dettagli elemento';

  @override
  String get scannerAssistedSubtitle =>
      'Seleziona i campi qui sotto per individuare l\'elemento nel catalogo.';

  @override
  String get scannerMatchingItems => 'Elementi corrispondenti';

  @override
  String get scannerNoMatches =>
      'Nessun elemento corrisponde ai criteri scelti. Modifica la selezione.';

  @override
  String get scannerSelectMatch =>
      'Seleziona un elemento per aggiungerlo al catalogo.';

  @override
  String get scannerAttachPhotos => 'Allega la foto scattata all\'elemento';

  @override
  String get scannerAddToCatalog => 'Aggiungi al catalogo';

  @override
  String get scannerSavedToCatalog => 'Salvato nel catalogo';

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
    return 'Verrà rimosso \"$name\" ed eliminato definitivamente il suo database locale isolato, incluse note e foto locali.';
  }

  @override
  String get pluginExportJson => 'Esporta backup JSON';

  @override
  String get pluginImportJson => 'Importa backup JSON';

  @override
  String get pluginExportTitle => 'Backup salvato';

  @override
  String pluginExportSummary(int count, String fileName) {
    return '$count elementi esportati in $fileName.';
  }

  @override
  String pluginImportSummary(int imported, int updated, int skipped) {
    return 'Importati $imported, aggiornati $updated, saltati $skipped.';
  }

  @override
  String get shareFile => 'Condividi file';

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
  String get settingsAppearanceSection => 'Aspetto e Preferenze';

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
  String get settingsThemeSection => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Chiaro';

  @override
  String get settingsThemeDark => 'Scuro';

  @override
  String get settingsUiStyle => 'Stile interfaccia';

  @override
  String get uiStyleNative => 'Nativo dispositivo (Predefinito)';

  @override
  String get uiStyleNativeDesc => 'Material 3 su Android, Liquid Glass su iOS';

  @override
  String get uiStyleMaterial3 => 'Material 3';

  @override
  String get uiStyleMaterial3Desc =>
      'Componenti nativi Material 3 e colori espressivi';

  @override
  String get uiStyleLiquidGlass => 'Liquid Glass';

  @override
  String get uiStyleLiquidGlassDesc =>
      'Componenti nativi iOS Cupertino con vetro satinato e animazioni fluide';

  @override
  String get uiStyleFusion => 'Material 3 × Liquid Glass';

  @override
  String get uiStyleFusionDesc =>
      'Animazioni fluide Liquid Glass e leggera trasparenza frosted uniti a tasti bold e colori Material 3';

  @override
  String get settingsDefaultCurrency => 'Valuta predefinita';

  @override
  String get settingsCollectionSection => 'Collezione e Immagini';

  @override
  String get settingsPreviewDownload => 'Download anteprime immagini';

  @override
  String get previewPolicyAlways => 'Sempre';

  @override
  String get previewPolicyWifi => 'Solo Wi-Fi';

  @override
  String get previewPolicyDisabled => 'Disattivo';

  @override
  String get settingsDefaultCondition => 'Conservazione predefinita';

  @override
  String get settingsCollectionMode => 'Modalità collezione';

  @override
  String get settingsClearPreviewCache => 'Svuota cache anteprime';

  @override
  String get settingsPreviewCacheCleared =>
      'Cache anteprime svuotata (le foto personali restano intatte).';

  @override
  String get settingsModulesSection => 'Moduli';

  @override
  String get settingsModuleSettingsTitle => 'Impostazioni modulo';

  @override
  String get settingsModulePreferences => 'Preferenze';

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
  String get settingsDataSection => 'Dati e Backup';

  @override
  String get settingsExportAll => 'Esporta backup globale (JSON)';

  @override
  String get settingsImportFile => 'Importa backup da file (JSON)';

  @override
  String get settingsLocalBackups => 'Backup locali salvati';

  @override
  String get settingsNoLocalBackups => 'Nessun file di backup locale salvato.';

  @override
  String get settingsPhotoStorage => 'Spazio foto locali';

  @override
  String get settingsCleanupPhotos => 'Pulisci foto inutilizzate';

  @override
  String settingsCleanupResult(int count) {
    return 'Rimosse $count foto inutilizzate.';
  }

  @override
  String get settingsResetAll => 'Azzera dati utente';

  @override
  String get settingsResetTitle => 'Azzerare i dati della collezione?';

  @override
  String get settingsResetMessage =>
      'Verranno eliminati stato di possesso, note e foto locali mantenendo intatto il catalogo.';

  @override
  String get settingsResetConfirmStep2Title => 'Conferma definitiva';

  @override
  String get settingsResetConfirmStep2Message =>
      'Sei davvero sicuro? Stati di possesso, prezzi, note e foto personali verranno eliminati definitivamente.';

  @override
  String get settingsResetDone => 'Dati utente azzerati.';

  @override
  String get settingsDiagnosticsSection => 'Info e Diagnostica';

  @override
  String get settingsInfoSection => 'Info';

  @override
  String get settingsDiagnosticsRow => 'Diagnostica';

  @override
  String get settingsAppInfoSection => 'Informazioni';

  @override
  String get settingsVersionLabel => 'Versione';

  @override
  String get settingsOfflineBadge =>
      'Offline-first · SQLite isolato per modulo';

  @override
  String get settingsCameraPermission => 'Permesso fotocamera';

  @override
  String get settingsPhotosPermission => 'Permesso galleria';

  @override
  String get settingsOpenSystemSettings => 'Apri impostazioni di sistema';

  @override
  String get permGranted => 'Concesso';

  @override
  String get permDenied => 'Negato';

  @override
  String get permPermanentlyDenied => 'Negato definitivamente';

  @override
  String get permRestricted => 'Limitato (sistema)';

  @override
  String get permLimited => 'Accesso limitato';

  @override
  String get permUnavailable => 'Non disponibile';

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
  String get delete => 'Elimina';

  @override
  String get errorGeneric => 'Si è verificato un errore.';
}
