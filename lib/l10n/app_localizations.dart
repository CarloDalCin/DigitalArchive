import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital Archive'**
  String get appTitle;

  /// No description provided for @tabLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get tabLibrary;

  /// No description provided for @tabStore.
  ///
  /// In en, this message translates to:
  /// **'Plugin Store'**
  String get tabStore;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No active collections'**
  String get libraryEmptyTitle;

  /// No description provided for @libraryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Install or enable a collection plugin from the Plugin Store to start cataloging.'**
  String get libraryEmptyMessage;

  /// No description provided for @openPluginStore.
  ///
  /// In en, this message translates to:
  /// **'Open Plugin Store'**
  String get openPluginStore;

  /// No description provided for @managePlugins.
  ///
  /// In en, this message translates to:
  /// **'Manage plugins'**
  String get managePlugins;

  /// No description provided for @completionLabel.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String completionLabel(String percent);

  /// No description provided for @itemsOwnedRatio.
  ///
  /// In en, this message translates to:
  /// **'{owned} / {total} owned'**
  String itemsOwnedRatio(int owned, int total);

  /// No description provided for @statsButton.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statsButton;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Collection Statistics'**
  String get statsTitle;

  /// No description provided for @statsTotalItems.
  ///
  /// In en, this message translates to:
  /// **'Total items'**
  String get statsTotalItems;

  /// No description provided for @statsOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get statsOwned;

  /// No description provided for @statsMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get statsMissing;

  /// No description provided for @statsDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get statsDuplicates;

  /// No description provided for @statsTotalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Total quantity'**
  String get statsTotalQuantity;

  /// No description provided for @statsCompletion.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get statsCompletion;

  /// No description provided for @statsByCategory.
  ///
  /// In en, this message translates to:
  /// **'Completion by category'**
  String get statsByCategory;

  /// No description provided for @statsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items available for statistics.'**
  String get statsEmpty;

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search catalog...'**
  String get searchPlaceholder;

  /// No description provided for @viewList.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get viewList;

  /// No description provided for @viewGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get viewGrid;

  /// No description provided for @sortButton.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortButton;

  /// No description provided for @filtersButton.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersButton;

  /// No description provided for @filtersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters & Sort'**
  String get filtersTitle;

  /// No description provided for @filterCombinator.
  ///
  /// In en, this message translates to:
  /// **'Combine filters'**
  String get filterCombinator;

  /// No description provided for @filterAnd.
  ///
  /// In en, this message translates to:
  /// **'ALL (AND)'**
  String get filterAnd;

  /// No description provided for @filterOr.
  ///
  /// In en, this message translates to:
  /// **'ANY (OR)'**
  String get filterOr;

  /// No description provided for @filterOwnership.
  ///
  /// In en, this message translates to:
  /// **'Ownership status'**
  String get filterOwnership;

  /// No description provided for @filterYearFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get filterYearFrom;

  /// No description provided for @filterYearTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get filterYearTo;

  /// No description provided for @filterAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get filterAny;

  /// No description provided for @filterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get filterReset;

  /// No description provided for @filterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get filterApply;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @sortOrder.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortOrder;

  /// No description provided for @sortAscending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get sortAscending;

  /// No description provided for @sortDescending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get sortDescending;

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching items'**
  String get noResultsTitle;

  /// No description provided for @noResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search or clearing active filters.'**
  String get noResultsMessage;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @ownershipMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get ownershipMissing;

  /// No description provided for @ownershipOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get ownershipOwned;

  /// No description provided for @ownershipDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get ownershipDuplicate;

  /// No description provided for @gradeProof.
  ///
  /// In en, this message translates to:
  /// **'Proof'**
  String get gradeProof;

  /// No description provided for @gradeUnc.
  ///
  /// In en, this message translates to:
  /// **'UNC (Uncirculated)'**
  String get gradeUnc;

  /// No description provided for @gradeAu.
  ///
  /// In en, this message translates to:
  /// **'AU (About Uncirculated)'**
  String get gradeAu;

  /// No description provided for @gradeXf.
  ///
  /// In en, this message translates to:
  /// **'XF (Extremely Fine)'**
  String get gradeXf;

  /// No description provided for @gradeVf.
  ///
  /// In en, this message translates to:
  /// **'VF (Very Fine)'**
  String get gradeVf;

  /// No description provided for @gradeF.
  ///
  /// In en, this message translates to:
  /// **'F (Fine)'**
  String get gradeF;

  /// No description provided for @gradeVg.
  ///
  /// In en, this message translates to:
  /// **'VG (Very Good)'**
  String get gradeVg;

  /// No description provided for @gradeG.
  ///
  /// In en, this message translates to:
  /// **'G (Good)'**
  String get gradeG;

  /// No description provided for @gradeCirculated.
  ///
  /// In en, this message translates to:
  /// **'Circulated'**
  String get gradeCirculated;

  /// No description provided for @gradeUnspecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get gradeUnspecified;

  /// No description provided for @duplicateBadge.
  ///
  /// In en, this message translates to:
  /// **'Duplicate (x{count})'**
  String duplicateBadge(int count);

  /// No description provided for @detailTitle.
  ///
  /// In en, this message translates to:
  /// **'Item Details'**
  String get detailTitle;

  /// No description provided for @detailAttributes.
  ///
  /// In en, this message translates to:
  /// **'Attributes'**
  String get detailAttributes;

  /// No description provided for @detailOwnershipSection.
  ///
  /// In en, this message translates to:
  /// **'Ownership & Tracking'**
  String get detailOwnershipSection;

  /// No description provided for @detailOwnedToggle.
  ///
  /// In en, this message translates to:
  /// **'In collection'**
  String get detailOwnedToggle;

  /// No description provided for @detailMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get detailMoreDetails;

  /// No description provided for @detailStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get detailStatus;

  /// No description provided for @detailCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition grade'**
  String get detailCondition;

  /// No description provided for @detailQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get detailQuantity;

  /// No description provided for @detailPurchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Purchase price'**
  String get detailPurchasePrice;

  /// No description provided for @detailPurchasePriceWithCurrency.
  ///
  /// In en, this message translates to:
  /// **'Purchase price ({currency})'**
  String detailPurchasePriceWithCurrency(String currency);

  /// No description provided for @detailPurchasePriceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2.50'**
  String get detailPurchasePriceHint;

  /// No description provided for @detailAcquiredDate.
  ///
  /// In en, this message translates to:
  /// **'Acquired date'**
  String get detailAcquiredDate;

  /// No description provided for @detailAcquiredDateNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get detailAcquiredDateNone;

  /// No description provided for @detailNotes.
  ///
  /// In en, this message translates to:
  /// **'Personal notes'**
  String get detailNotes;

  /// No description provided for @detailNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Mint condition, tray location, provenance...'**
  String get detailNotesHint;

  /// No description provided for @detailSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get detailSave;

  /// No description provided for @detailSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get detailSaved;

  /// No description provided for @detailDeprecatedBadge.
  ///
  /// In en, this message translates to:
  /// **'Retired from latest catalog'**
  String get detailDeprecatedBadge;

  /// No description provided for @detailReferenceMediaSection.
  ///
  /// In en, this message translates to:
  /// **'Reference image'**
  String get detailReferenceMediaSection;

  /// No description provided for @detailReferenceMediaEmpty.
  ///
  /// In en, this message translates to:
  /// **'No official reference image bundled offline for this item.'**
  String get detailReferenceMediaEmpty;

  /// No description provided for @detailUserPhotosSection.
  ///
  /// In en, this message translates to:
  /// **'Your photos'**
  String get detailUserPhotosSection;

  /// No description provided for @detailObversePhoto.
  ///
  /// In en, this message translates to:
  /// **'Obverse'**
  String get detailObversePhoto;

  /// No description provided for @detailReversePhoto.
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get detailReversePhoto;

  /// No description provided for @detailAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get detailAddPhoto;

  /// No description provided for @detailRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get detailRemovePhoto;

  /// No description provided for @detailPhotoSaved.
  ///
  /// In en, this message translates to:
  /// **'Photo attached'**
  String get detailPhotoSaved;

  /// No description provided for @detailPhotoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Photo removed'**
  String get detailPhotoRemoved;

  /// No description provided for @quickToggleOwned.
  ///
  /// In en, this message translates to:
  /// **'Marked as owned'**
  String get quickToggleOwned;

  /// No description provided for @quickToggleMissing.
  ///
  /// In en, this message translates to:
  /// **'Marked as missing'**
  String get quickToggleMissing;

  /// No description provided for @scanButton.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanButton;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Item'**
  String get scannerTitle;

  /// No description provided for @scannerStepObverse.
  ///
  /// In en, this message translates to:
  /// **'Step 1: Obverse'**
  String get scannerStepObverse;

  /// No description provided for @scannerStepReverse.
  ///
  /// In en, this message translates to:
  /// **'Step 2: Reverse (optional)'**
  String get scannerStepReverse;

  /// No description provided for @scannerStepReverseRequired.
  ///
  /// In en, this message translates to:
  /// **'Step 2: Reverse (required)'**
  String get scannerStepReverseRequired;

  /// No description provided for @scannerTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get scannerTakePhoto;

  /// No description provided for @scannerPickGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get scannerPickGallery;

  /// No description provided for @scannerRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get scannerRetake;

  /// No description provided for @scannerSkipReverse.
  ///
  /// In en, this message translates to:
  /// **'Continue without reverse'**
  String get scannerSkipReverse;

  /// No description provided for @scannerContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue to confirmation'**
  String get scannerContinue;

  /// No description provided for @scannerCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera preview is unavailable on this device or permission was denied. You can still pick a photo from your gallery.'**
  String get scannerCameraUnavailable;

  /// No description provided for @scannerAssistedBadge.
  ///
  /// In en, this message translates to:
  /// **'Assisted mode · ML inactive'**
  String get scannerAssistedBadge;

  /// No description provided for @scannerAssistedTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm item details'**
  String get scannerAssistedTitle;

  /// No description provided for @scannerAssistedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select fields below to locate the exact catalog item.'**
  String get scannerAssistedSubtitle;

  /// No description provided for @scannerMatchingItems.
  ///
  /// In en, this message translates to:
  /// **'Matching catalog items'**
  String get scannerMatchingItems;

  /// No description provided for @scannerNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No items match these criteria. Adjust your selection.'**
  String get scannerNoMatches;

  /// No description provided for @scannerSelectMatch.
  ///
  /// In en, this message translates to:
  /// **'Select an item to add it to your catalog.'**
  String get scannerSelectMatch;

  /// No description provided for @scannerAttachPhotos.
  ///
  /// In en, this message translates to:
  /// **'Attach captured photo(s) to this item'**
  String get scannerAttachPhotos;

  /// No description provided for @scannerAddToCatalog.
  ///
  /// In en, this message translates to:
  /// **'Add to catalog'**
  String get scannerAddToCatalog;

  /// No description provided for @scannerSavedToCatalog.
  ///
  /// In en, this message translates to:
  /// **'Saved to catalog'**
  String get scannerSavedToCatalog;

  /// No description provided for @storeTitle.
  ///
  /// In en, this message translates to:
  /// **'Plugin Store'**
  String get storeTitle;

  /// No description provided for @storeSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search plugins...'**
  String get storeSearchPlaceholder;

  /// No description provided for @storeFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get storeFilterAll;

  /// No description provided for @storeFilterInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get storeFilterInstalled;

  /// No description provided for @storeFilterAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get storeFilterAvailable;

  /// No description provided for @storeFilterComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get storeFilterComingSoon;

  /// No description provided for @storeBadgeInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get storeBadgeInstalled;

  /// No description provided for @storeBadgeDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get storeBadgeDisabled;

  /// No description provided for @storeBadgeAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get storeBadgeAvailable;

  /// No description provided for @storeBadgeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get storeBadgeComingSoon;

  /// No description provided for @storeNoResults.
  ///
  /// In en, this message translates to:
  /// **'No plugins match your search.'**
  String get storeNoResults;

  /// No description provided for @pluginDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Plugin Details'**
  String get pluginDetailTitle;

  /// No description provided for @pluginVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String pluginVersion(String version);

  /// No description provided for @pluginAuthor.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get pluginAuthor;

  /// No description provided for @pluginCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get pluginCategory;

  /// No description provided for @pluginDatabase.
  ///
  /// In en, this message translates to:
  /// **'Isolated database'**
  String get pluginDatabase;

  /// No description provided for @pluginLanguages.
  ///
  /// In en, this message translates to:
  /// **'Supported languages'**
  String get pluginLanguages;

  /// No description provided for @pluginSchemaPreview.
  ///
  /// In en, this message translates to:
  /// **'Data schema fields'**
  String get pluginSchemaPreview;

  /// No description provided for @pluginInstall.
  ///
  /// In en, this message translates to:
  /// **'Install plugin'**
  String get pluginInstall;

  /// No description provided for @pluginInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing...'**
  String get pluginInstalling;

  /// No description provided for @pluginEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled in library'**
  String get pluginEnabled;

  /// No description provided for @pluginUninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall plugin'**
  String get pluginUninstall;

  /// No description provided for @pluginUninstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Uninstall plugin?'**
  String get pluginUninstallTitle;

  /// No description provided for @pluginUninstallMessage.
  ///
  /// In en, this message translates to:
  /// **'This will remove \"{name}\" and permanently delete its isolated local database including ownership notes and local photos.'**
  String pluginUninstallMessage(String name);

  /// No description provided for @pluginExportJson.
  ///
  /// In en, this message translates to:
  /// **'Export JSON backup'**
  String get pluginExportJson;

  /// No description provided for @pluginImportJson.
  ///
  /// In en, this message translates to:
  /// **'Import JSON backup'**
  String get pluginImportJson;

  /// No description provided for @pluginExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get pluginExportTitle;

  /// No description provided for @pluginExportSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} items exported to {fileName}.'**
  String pluginExportSummary(int count, String fileName);

  /// No description provided for @pluginImportSummary.
  ///
  /// In en, this message translates to:
  /// **'Imported {imported}, updated {updated}, skipped {skipped}.'**
  String pluginImportSummary(int imported, int updated, int skipped);

  /// No description provided for @shareFile.
  ///
  /// In en, this message translates to:
  /// **'Share file'**
  String get shareFile;

  /// No description provided for @copyJson.
  ///
  /// In en, this message translates to:
  /// **'Copy JSON'**
  String get copyJson;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @pluginComingSoonNotice.
  ///
  /// In en, this message translates to:
  /// **'This extension is planned for a future release and its schema is shown as a preview.'**
  String get pluginComingSoonNotice;

  /// No description provided for @pluginActionError.
  ///
  /// In en, this message translates to:
  /// **'Operation failed: {error}'**
  String pluginActionError(String error);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Preferences'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageItalian.
  ///
  /// In en, this message translates to:
  /// **'Italiano'**
  String get settingsLanguageItalian;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Modules without a translation in the active language fall back automatically to English.'**
  String get settingsLanguageHint;

  /// No description provided for @settingsThemeSection.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeSection;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsUiStyle.
  ///
  /// In en, this message translates to:
  /// **'Interface style'**
  String get settingsUiStyle;

  /// No description provided for @uiStyleNative.
  ///
  /// In en, this message translates to:
  /// **'Native device (Default)'**
  String get uiStyleNative;

  /// No description provided for @uiStyleNativeDesc.
  ///
  /// In en, this message translates to:
  /// **'Material 3 on Android, Liquid Glass on iOS'**
  String get uiStyleNativeDesc;

  /// No description provided for @uiStyleMaterial3.
  ///
  /// In en, this message translates to:
  /// **'Material 3'**
  String get uiStyleMaterial3;

  /// No description provided for @uiStyleMaterial3Desc.
  ///
  /// In en, this message translates to:
  /// **'Native Android Material 3 components and expressive colors'**
  String get uiStyleMaterial3Desc;

  /// No description provided for @uiStyleLiquidGlass.
  ///
  /// In en, this message translates to:
  /// **'Liquid Glass'**
  String get uiStyleLiquidGlass;

  /// No description provided for @uiStyleLiquidGlassDesc.
  ///
  /// In en, this message translates to:
  /// **'Native iOS Cupertino components with frosted glass and fluid motion'**
  String get uiStyleLiquidGlassDesc;

  /// No description provided for @uiStyleFusion.
  ///
  /// In en, this message translates to:
  /// **'Material 3 × Liquid Glass'**
  String get uiStyleFusion;

  /// No description provided for @uiStyleFusionDesc.
  ///
  /// In en, this message translates to:
  /// **'Fluid liquid animations and light frosted glass with bold Material 3 buttons and colors'**
  String get uiStyleFusionDesc;

  /// No description provided for @settingsDefaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get settingsDefaultCurrency;

  /// No description provided for @settingsCollectionSection.
  ///
  /// In en, this message translates to:
  /// **'Collection & Images'**
  String get settingsCollectionSection;

  /// No description provided for @settingsPreviewDownload.
  ///
  /// In en, this message translates to:
  /// **'Download preview images'**
  String get settingsPreviewDownload;

  /// No description provided for @previewPolicyAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get previewPolicyAlways;

  /// No description provided for @previewPolicyWifi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi only'**
  String get previewPolicyWifi;

  /// No description provided for @previewPolicyDisabled.
  ///
  /// In en, this message translates to:
  /// **'Off (offline)'**
  String get previewPolicyDisabled;

  /// No description provided for @settingsDefaultCondition.
  ///
  /// In en, this message translates to:
  /// **'Default condition'**
  String get settingsDefaultCondition;

  /// No description provided for @settingsCollectionMode.
  ///
  /// In en, this message translates to:
  /// **'Collection mode'**
  String get settingsCollectionMode;

  /// No description provided for @settingsClearPreviewCache.
  ///
  /// In en, this message translates to:
  /// **'Clear preview cache'**
  String get settingsClearPreviewCache;

  /// No description provided for @settingsPreviewCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Preview cache cleared (user photos untouched).'**
  String get settingsPreviewCacheCleared;

  /// No description provided for @settingsModulesSection.
  ///
  /// In en, this message translates to:
  /// **'Modules'**
  String get settingsModulesSection;

  /// No description provided for @settingsModuleSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Module Settings'**
  String get settingsModuleSettingsTitle;

  /// No description provided for @settingsModulePreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsModulePreferences;

  /// No description provided for @settingsNoModules.
  ///
  /// In en, this message translates to:
  /// **'No modules currently installed.'**
  String get settingsNoModules;

  /// No description provided for @settingsModuleStatusEnabled.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get settingsModuleStatusEnabled;

  /// No description provided for @settingsModuleStatusDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get settingsModuleStatusDisabled;

  /// No description provided for @settingsSupportedLocalesLabel.
  ///
  /// In en, this message translates to:
  /// **'Languages: {locales}'**
  String settingsSupportedLocalesLabel(String locales);

  /// No description provided for @settingsDataSection.
  ///
  /// In en, this message translates to:
  /// **'Data & Backup'**
  String get settingsDataSection;

  /// No description provided for @settingsExportAll.
  ///
  /// In en, this message translates to:
  /// **'Export global backup (JSON)'**
  String get settingsExportAll;

  /// No description provided for @settingsImportFile.
  ///
  /// In en, this message translates to:
  /// **'Import backup from file (JSON)'**
  String get settingsImportFile;

  /// No description provided for @settingsLocalBackups.
  ///
  /// In en, this message translates to:
  /// **'Saved local backups'**
  String get settingsLocalBackups;

  /// No description provided for @settingsNoLocalBackups.
  ///
  /// In en, this message translates to:
  /// **'No local backup files saved yet.'**
  String get settingsNoLocalBackups;

  /// No description provided for @settingsPhotoStorage.
  ///
  /// In en, this message translates to:
  /// **'Local photos storage'**
  String get settingsPhotoStorage;

  /// No description provided for @settingsCleanupPhotos.
  ///
  /// In en, this message translates to:
  /// **'Clean unused photos'**
  String get settingsCleanupPhotos;

  /// No description provided for @settingsCleanupResult.
  ///
  /// In en, this message translates to:
  /// **'Removed {count} unused photo(s).'**
  String settingsCleanupResult(int count);

  /// No description provided for @settingsResetAll.
  ///
  /// In en, this message translates to:
  /// **'Reset user data'**
  String get settingsResetAll;

  /// No description provided for @settingsResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset collection data?'**
  String get settingsResetTitle;

  /// No description provided for @settingsResetMessage.
  ///
  /// In en, this message translates to:
  /// **'This clears ownership state, notes, and local photos while keeping catalog definitions intact.'**
  String get settingsResetMessage;

  /// No description provided for @settingsResetConfirmStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Final confirmation'**
  String get settingsResetConfirmStep2Title;

  /// No description provided for @settingsResetConfirmStep2Message.
  ///
  /// In en, this message translates to:
  /// **'Are you sure? Ownership states, purchase prices, notes, and personal photos will be permanently deleted.'**
  String get settingsResetConfirmStep2Message;

  /// No description provided for @settingsResetDone.
  ///
  /// In en, this message translates to:
  /// **'User data reset.'**
  String get settingsResetDone;

  /// No description provided for @settingsDiagnosticsSection.
  ///
  /// In en, this message translates to:
  /// **'Info & Diagnostics'**
  String get settingsDiagnosticsSection;

  /// No description provided for @settingsInfoSection.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get settingsInfoSection;

  /// No description provided for @settingsDiagnosticsRow.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get settingsDiagnosticsRow;

  /// No description provided for @settingsAppInfoSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAppInfoSection;

  /// No description provided for @settingsVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersionLabel;

  /// No description provided for @settingsOfflineBadge.
  ///
  /// In en, this message translates to:
  /// **'Offline-first · Isolated SQLite per module'**
  String get settingsOfflineBadge;

  /// No description provided for @settingsCameraPermission.
  ///
  /// In en, this message translates to:
  /// **'Camera permission'**
  String get settingsCameraPermission;

  /// No description provided for @settingsPhotosPermission.
  ///
  /// In en, this message translates to:
  /// **'Photo library permission'**
  String get settingsPhotosPermission;

  /// No description provided for @settingsOpenSystemSettings.
  ///
  /// In en, this message translates to:
  /// **'Open system settings'**
  String get settingsOpenSystemSettings;

  /// No description provided for @permGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get permGranted;

  /// No description provided for @permDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get permDenied;

  /// No description provided for @permPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied permanently'**
  String get permPermanentlyDenied;

  /// No description provided for @permRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted'**
  String get permRestricted;

  /// No description provided for @permLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited'**
  String get permLimited;

  /// No description provided for @permUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get permUnavailable;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errorGeneric;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
