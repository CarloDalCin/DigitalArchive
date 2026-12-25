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
  String get gradeUnspecified => 'Not specified';

  @override
  String get detailTitle => 'Item Details';

  @override
  String get detailAttributes => 'Attributes';

  @override
  String get detailOwnershipSection => 'Ownership & Tracking';

  @override
  String get detailStatus => 'Status';

  @override
  String get detailCondition => 'Condition grade';

  @override
  String get detailQuantity => 'Quantity';

  @override
  String get detailPurchasePrice => 'Purchase price (€)';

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
  String get quickToggleOwned => 'Marked as owned';

  @override
  String get quickToggleMissing => 'Marked as missing';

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
    return 'This will remove \"$name\" and permanently delete its isolated local database including ownership notes.';
  }

  @override
  String get pluginExportJson => 'Export JSON backup';

  @override
  String get pluginExportTitle => 'Backup exported';

  @override
  String pluginExportSummary(int count) {
    return '$count items exported to JSON.';
  }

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
  String get settingsModulesSection => 'Installed modules';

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
  String get settingsAppInfoSection => 'About';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get settingsOfflineBadge =>
      'Offline-first · Isolated SQLite per module';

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
  String get errorGeneric => 'Something went wrong.';
}
