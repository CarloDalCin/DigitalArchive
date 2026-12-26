// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Digital Archive';

  @override
  String get tabLibrary => 'Library';

  @override
  String get tabStore => 'Plugin Store';

  @override
  String get tabSettings => 'Settings';

  @override
  String get libraryEmptyTitle => 'No active collections';

  @override
  String get libraryEmptyMessage =>
      'Install or enable a collection plugin from the Plugin Store to start cataloging.';

  @override
  String get openPluginStore => 'Open Plugin Store';

  @override
  String get managePlugins => 'Manage plugins';

  @override
  String completionLabel(String percent) {
    return '$percent% complete';
  }

  @override
  String itemsOwnedRatio(int owned, int total) {
    return '$owned / $total owned';
  }

  @override
  String get statsButton => 'Stats';

  @override
  String get statsTitle => 'Collection Statistics';

  @override
  String get statsTotalItems => 'Total items';

  @override
  String get statsOwned => 'Owned';

  @override
  String get statsMissing => 'Missing';

  @override
  String get statsDuplicates => 'Duplicates';

  @override
  String get statsTotalQuantity => 'Total quantity';

  @override
  String get statsCompletion => 'Completion';

  @override
  String get statsByCategory => 'Completion by category';

  @override
  String get statsEmpty => 'No items available for statistics.';

  @override
  String get searchPlaceholder => 'Search catalog...';

  @override
  String get viewList => 'List view';

  @override
  String get viewGrid => 'Grid view';

  @override
  String get sortButton => 'Sort';

  @override
  String get filtersButton => 'Filters';

  @override
  String get filtersTitle => 'Filters & Sort';

  @override
  String get filterCombinator => 'Combine filters';

  @override
  String get filterAnd => 'ALL (AND)';

  @override
  String get filterOr => 'ANY (OR)';

  @override
  String get filterOwnership => 'Ownership status';

  @override
  String get filterYearFrom => 'From';

  @override
  String get filterYearTo => 'To';

  @override
  String get filterAny => 'Any';

  @override
  String get filterReset => 'Reset';

  @override
  String get filterApply => 'Apply';

  @override
  String get filterAll => 'All';

  @override
  String get sortOrder => 'Sort by';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';

  @override
  String get noResultsTitle => 'No matching items';

  @override
  String get noResultsMessage =>
      'Try adjusting your search or clearing active filters.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get ownershipMissing => 'Missing';

  @override
  String get ownershipOwned => 'Owned';

  @override
  String get ownershipDuplicate => 'Duplicate';

  @override
  String get gradeProof => 'Proof';

  @override
  String get gradeUnc => 'UNC (Uncirculated)';

  @override
  String get gradeAu => 'AU (About Uncirculated)';

  @override
  String get gradeXf => 'XF (Extremely Fine)';

  @override
  String get gradeVf => 'VF (Very Fine)';

  @override
  String get gradeF => 'F (Fine)';

  @override
  String get gradeVg => 'VG (Very Good)';

  @override
  String get gradeG => 'G (Good)';

  @override
  String get gradeCirculated => 'Circulated';

  @override
  String get gradeUnspecified => 'Not specified';

  @override
  String duplicateBadge(int count) {
    return 'Duplicate (x$count)';
  }

  @override
  String get detailTitle => 'Item Details';

  @override
  String get detailAttributes => 'Attributes';

  @override
  String get detailOwnershipSection => 'Ownership & Tracking';

  @override
  String get detailOwnedToggle => 'In collection';

  @override
  String get detailMoreDetails => 'More details';

  @override
  String get detailStatus => 'Status';

  @override
  String get detailCondition => 'Condition grade';

  @override
  String get detailQuantity => 'Quantity';

  @override
  String get detailPurchasePrice => 'Purchase price';

  @override
  String detailPurchasePriceWithCurrency(String currency) {
    return 'Purchase price ($currency)';
  }

  @override
  String get detailPurchasePriceHint => 'e.g. 2.50';

  @override
  String get detailAcquiredDate => 'Acquired date';

  @override
  String get detailAcquiredDateNone => 'Not set';

  @override
  String get detailNotes => 'Personal notes';

  @override
  String get detailNotesHint => 'Mint condition, tray location, provenance...';

  @override
  String get detailSave => 'Save';

  @override
  String get detailSaved => 'Saved';

  @override
  String get detailDeprecatedBadge => 'Retired from latest catalog';

  @override
  String get detailReferenceMediaSection => 'Reference image';

  @override
  String get detailReferenceMediaEmpty =>
      'No official reference image bundled offline for this item.';

  @override
  String get detailUserPhotosSection => 'Your photos';

  @override
  String get detailObversePhoto => 'Obverse';

  @override
  String get detailReversePhoto => 'Reverse';

  @override
  String get detailAddPhoto => 'Add photo';

  @override
  String get detailRemovePhoto => 'Remove';

  @override
  String get detailPhotoSaved => 'Photo attached';

  @override
  String get detailPhotoRemoved => 'Photo removed';

  @override
  String get quickToggleOwned => 'Marked as owned';

  @override
  String get quickToggleMissing => 'Marked as missing';

  @override
  String get scanButton => 'Scan';

  @override
  String get scannerTitle => 'Scan Item';

  @override
  String get scannerStepObverse => 'Step 1: Obverse';

  @override
  String get scannerStepReverse => 'Step 2: Reverse (optional)';

  @override
  String get scannerStepReverseRequired => 'Step 2: Reverse (required)';

  @override
  String get scannerTakePhoto => 'Capture';

  @override
  String get scannerPickGallery => 'Gallery';

  @override
  String get scannerRetake => 'Retake';

  @override
  String get scannerSkipReverse => 'Continue without reverse';

  @override
  String get scannerContinue => 'Continue to confirmation';

  @override
  String get scannerCameraUnavailable =>
      'Camera preview is unavailable on this device or permission was denied. You can still pick a photo from your gallery.';

  @override
  String get scannerAssistedBadge => 'Assisted mode · ML inactive';

  @override
  String get scannerAssistedTitle => 'Confirm item details';

  @override
  String get scannerAssistedSubtitle =>
      'Select fields below to locate the exact catalog item.';

  @override
  String get scannerMatchingItems => 'Matching catalog items';

  @override
  String get scannerNoMatches =>
      'No items match these criteria. Adjust your selection.';

  @override
  String get scannerSelectMatch => 'Select an item to add it to your catalog.';

  @override
  String get scannerAttachPhotos => 'Attach captured photo(s) to this item';

  @override
  String get scannerAddToCatalog => 'Add to catalog';

  @override
  String get scannerSavedToCatalog => 'Saved to catalog';

  @override
  String get storeTitle => 'Plugin Store';

  @override
  String get storeSearchPlaceholder => 'Search plugins...';

  @override
  String get storeFilterAll => 'All';

  @override
  String get storeFilterInstalled => 'Installed';

  @override
  String get storeFilterAvailable => 'Available';

  @override
  String get storeFilterComingSoon => 'Coming soon';

  @override
  String get storeBadgeInstalled => 'Installed';

  @override
  String get storeBadgeDisabled => 'Disabled';

  @override
  String get storeBadgeAvailable => 'Available';

  @override
  String get storeBadgeComingSoon => 'Coming soon';

  @override
  String get storeNoResults => 'No plugins match your search.';

  @override
  String get pluginDetailTitle => 'Plugin Details';

  @override
  String pluginVersion(String version) {
    return 'Version $version';
  }

  @override
  String get pluginAuthor => 'Author';

  @override
  String get pluginCategory => 'Category';

  @override
  String get pluginDatabase => 'Isolated database';

  @override
  String get pluginLanguages => 'Supported languages';

  @override
  String get pluginSchemaPreview => 'Data schema fields';

  @override
  String get pluginInstall => 'Install plugin';

  @override
  String get pluginInstalling => 'Installing...';

  @override
  String get pluginEnabled => 'Enabled in library';

  @override
  String get pluginUninstall => 'Uninstall plugin';

  @override
  String get pluginUninstallTitle => 'Uninstall plugin?';

  @override
  String pluginUninstallMessage(String name) {
    return 'This will remove \"$name\" and permanently delete its isolated local database including ownership notes and local photos.';
  }

  @override
  String get pluginExportJson => 'Export JSON backup';

  @override
  String get pluginImportJson => 'Import JSON backup';

  @override
  String get pluginExportTitle => 'Backup saved';

  @override
  String pluginExportSummary(int count, String fileName) {
    return '$count items exported to $fileName.';
  }

  @override
  String pluginImportSummary(int imported, int updated, int skipped) {
    return 'Imported $imported, updated $updated, skipped $skipped.';
  }

  @override
  String get shareFile => 'Share file';

  @override
  String get copyJson => 'Copy JSON';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get pluginComingSoonNotice =>
      'This extension is planned for a future release and its schema is shown as a preview.';

  @override
  String pluginActionError(String error) {
    return 'Operation failed: $error';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearanceSection => 'Appearance & Preferences';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsLanguageItalian => 'Italiano';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageHint =>
      'Modules without a translation in the active language fall back automatically to English.';

  @override
  String get settingsThemeSection => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsUiStyle => 'Interface style';

  @override
  String get uiStyleNative => 'Native device (Default)';

  @override
  String get uiStyleNativeDesc => 'Material 3 on Android, Liquid Glass on iOS';

  @override
  String get uiStyleMaterial3 => 'Material 3';

  @override
  String get uiStyleMaterial3Desc =>
      'Native Android Material 3 components and expressive colors';

  @override
  String get uiStyleLiquidGlass => 'Liquid Glass';

  @override
  String get uiStyleLiquidGlassDesc =>
      'Native iOS Cupertino components with frosted glass and fluid motion';

  @override
  String get uiStyleFusion => 'Material 3 × Liquid Glass';

  @override
  String get uiStyleFusionDesc =>
      'Fluid liquid animations and light frosted glass with bold Material 3 buttons and colors';

  @override
  String get settingsDefaultCurrency => 'Default currency';

  @override
  String get settingsCollectionSection => 'Collection & Images';

  @override
  String get settingsPreviewDownload => 'Download preview images';

  @override
  String get previewPolicyAlways => 'Always';

  @override
  String get previewPolicyWifi => 'Wi-Fi only';

  @override
  String get previewPolicyDisabled => 'Off (offline)';

  @override
  String get settingsDefaultCondition => 'Default condition';

  @override
  String get settingsCollectionMode => 'Collection mode';

  @override
  String get settingsClearPreviewCache => 'Clear preview cache';

  @override
  String get settingsPreviewCacheCleared =>
      'Preview cache cleared (user photos untouched).';

  @override
  String get settingsModulesSection => 'Modules';

  @override
  String get settingsModuleSettingsTitle => 'Module Settings';

  @override
  String get settingsModulePreferences => 'Preferences';

  @override
  String get settingsNoModules => 'No modules currently installed.';

  @override
  String get settingsModuleStatusEnabled => 'Active';

  @override
  String get settingsModuleStatusDisabled => 'Disabled';

  @override
  String settingsSupportedLocalesLabel(String locales) {
    return 'Languages: $locales';
  }

  @override
  String get settingsDataSection => 'Data & Backup';

  @override
  String get settingsExportAll => 'Export global backup (JSON)';

  @override
  String get settingsImportFile => 'Import backup from file (JSON)';

  @override
  String get settingsLocalBackups => 'Saved local backups';

  @override
  String get settingsNoLocalBackups => 'No local backup files saved yet.';

  @override
  String get settingsPhotoStorage => 'Local photos storage';

  @override
  String get settingsCleanupPhotos => 'Clean unused photos';

  @override
  String settingsCleanupResult(int count) {
    return 'Removed $count unused photo(s).';
  }

  @override
  String get settingsResetAll => 'Reset user data';

  @override
  String get settingsResetTitle => 'Reset collection data?';

  @override
  String get settingsResetMessage =>
      'This clears ownership state, notes, and local photos while keeping catalog definitions intact.';

  @override
  String get settingsResetConfirmStep2Title => 'Final confirmation';

  @override
  String get settingsResetConfirmStep2Message =>
      'Are you sure? Ownership states, purchase prices, notes, and personal photos will be permanently deleted.';

  @override
  String get settingsResetDone => 'User data reset.';

  @override
  String get settingsDiagnosticsSection => 'Info & Diagnostics';

  @override
  String get settingsInfoSection => 'Info';

  @override
  String get settingsDiagnosticsRow => 'Diagnostics';

  @override
  String get settingsAppInfoSection => 'About';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get settingsOfflineBadge =>
      'Offline-first · Isolated SQLite per module';

  @override
  String get settingsCameraPermission => 'Camera permission';

  @override
  String get settingsPhotosPermission => 'Photo library permission';

  @override
  String get settingsOpenSystemSettings => 'Open system settings';

  @override
  String get permGranted => 'Granted';

  @override
  String get permDenied => 'Denied';

  @override
  String get permPermanentlyDenied => 'Denied permanently';

  @override
  String get permRestricted => 'Restricted';

  @override
  String get permLimited => 'Limited';

  @override
  String get permUnavailable => 'Unavailable';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Retry';

  @override
  String get clear => 'Clear';

  @override
  String get delete => 'Delete';

  @override
  String get errorGeneric => 'Something went wrong.';
}
