import 'package:drift/drift.dart';

import '../../core/domain/collection_item.dart';
import '../../core/domain/collection_module.dart';
import '../../core/domain/field_schema.dart';
import '../../core/domain/filter_spec.dart';
import '../../core/domain/module_scanner.dart';
import '../../core/domain/module_settings.dart';
import '../../core/domain/module_stats.dart';
import '../../core/domain/ownership_state.dart';
import '../../core/localization/module_localization.dart';
import 'data/euro_coins_catalog_loader.dart';
import 'data/euro_coins_repository.dart';
import 'data/euro_coins_seed.dart';
import 'domain/numismatic_models.dart';
import 'l10n/euro_coins_l10n.dart';
import 'scanner/euro_coins_scanner.dart';

/// Independent plugin module cataloging Eurozone and microstate coins.
class EuroCoinsModule implements CollectionModule {
  EuroCoinsModule({
    EuroCoinsRepository? repository,
    EuroCoinsLocalizationProvider? localizationProvider,
    EuroCoinsCatalogData? catalogOverride,
    String? catalogJsonOverride,
    String catalogAssetPath = EuroCoinsCatalogLoader.defaultAssetPath,
  }) : _localization = localizationProvider ?? EuroCoinsLocalizationProvider(),
       _catalogOverride = catalogOverride,
       _catalogJsonOverride = catalogJsonOverride,
       _catalogAssetPath = catalogAssetPath,
       _repository =
           repository ??
           EuroCoinsRepository(
             moduleId: moduleId,
             catalogOverride: catalogOverride,
             catalogJsonOverride: catalogJsonOverride,
             catalogAssetPath: catalogAssetPath,
           ) {
    _scanner = AssistedStubEuroCoinsScanner(repository: _repository);
  }

  static const String moduleId = 'euro_coins';
  static const String moduleVersion = '2.1.0';
  static const String defaultCatalogVersion = '3.0.0';

  static const String settingRequireReversePhoto = 'require_reverse_photo';
  static const String settingShowDeprecatedItems = 'show_deprecated_items';
  static const String settingDefaultCurrency = 'default_currency';
  static const String settingCollectionMode = 'collection_mode';

  static const Set<String> supportedCurrencies = {'EUR', 'USD', 'GBP', 'CHF'};

  final EuroCoinsRepository _repository;
  final EuroCoinsLocalizationProvider _localization;
  final EuroCoinsCatalogData? _catalogOverride;
  final String? _catalogJsonOverride;
  final String _catalogAssetPath;
  late final AssistedStubEuroCoinsScanner _scanner;

  bool _requireReversePhoto = false;
  bool _showDeprecatedItems = false;
  String _defaultCurrency = 'EUR';
  EuroCollectionMode _collectionMode = EuroCollectionMode.byTypeCountry;

  @override
  ModuleMetadata get metadata => ModuleMetadata(
    id: moduleId,
    version: moduleVersion,
    author: 'Digital Archive Team',
    titleKey: 'euro.module.title',
    descriptionKey: 'euro.module.description',
    iconName: 'monetization_on',
    categoryFieldId: 'issuer',
    dbFileName: 'module_euro_coins.sqlite',
    defaultCurrencyCode: _defaultCurrency,
    catalogVersion: _repository.activeCatalogVersion ?? defaultCatalogVersion,
    extensionCapabilities: const ['ancient_coins', 'world_coins', 'banknotes'],
  );

  @override
  ModuleLocalizationProvider get localization => _localization;

  @override
  final List<FieldDefinition> fieldSchema = const [
    FieldDefinition(
      id: 'issuer',
      labelKey: 'euro.field.issuer',
      type: FieldType.enumKey,
      isLocalizable: true,
      isSubtitle: true,
      showInList: true,
      showInDetail: true,
      groupKey: 'euro.group.identification',
    ),
    FieldDefinition(
      id: 'denomination',
      labelKey: 'euro.field.denomination',
      type: FieldType.enumKey,
      isLocalizable: true,
      isBadge: true,
      showInList: true,
      showInDetail: true,
      groupKey: 'euro.group.identification',
    ),
    FieldDefinition(
      id: 'year',
      labelKey: 'euro.field.year',
      type: FieldType.integer,
      isBadge: true,
      showInList: true,
      showInDetail: true,
      groupKey: 'euro.group.identification',
    ),
    FieldDefinition(
      id: 'issueType',
      labelKey: 'euro.field.issue_type',
      type: FieldType.enumKey,
      isLocalizable: true,
      isBadge: true,
      showInList: true,
      showInDetail: true,
      groupKey: 'euro.group.identification',
    ),
    FieldDefinition(
      id: 'currency',
      labelKey: 'euro.field.currency',
      type: FieldType.currency,
      isLocalizable: true,
      showInList: false,
      showInDetail: true,
      groupKey: 'euro.group.identification',
    ),
    FieldDefinition(
      id: 'mintmark',
      labelKey: 'euro.field.mintmark',
      type: FieldType.text,
      showInList: true,
      showInDetail: true,
      groupKey: 'euro.group.details',
    ),
    FieldDefinition(
      id: 'theme',
      labelKey: 'euro.field.theme',
      type: FieldType.text,
      isLocalizable: true,
      isPrimaryTitle: true,
      showInList: false,
      showInDetail: true,
      groupKey: 'euro.group.details',
    ),
    FieldDefinition(
      id: 'mintage',
      labelKey: 'euro.field.mintage',
      type: FieldType.integer,
      showInList: false,
      showInDetail: true,
      groupKey: 'euro.group.details',
    ),
    FieldDefinition(
      id: 'description',
      labelKey: 'euro.field.description',
      type: FieldType.text,
      isLocalizable: true,
      showInList: false,
      showInDetail: true,
      groupKey: 'euro.group.details',
    ),
  ];

  static final List<FilterOption> _issuerOptions = List.unmodifiable([
    for (final issuerId in EuroCoinsSeed.issuersIds)
      FilterOption(value: issuerId, labelKey: 'euro.issuer.$issuerId'),
  ]);

  static final List<FilterOption> _denominationOptions = List.unmodifiable([
    for (final denom in EuroCoinsSeed.standardDenominations)
      FilterOption(value: denom.toString(), labelKey: 'euro.denom.$denom'),
  ]);

  static final List<FilterOption> _issueTypeOptions = List.unmodifiable([
    for (final type in EuroIssueType.values)
      FilterOption(
        value: type.storageKey,
        labelKey: 'euro.issue_type.${type.storageKey}',
      ),
  ]);

  static final List<FilterOption> _mintmarkOptions = List.unmodifiable([
    for (final mark in EuroCoinsSeed.activeMintmarks)
      FilterOption(value: mark, labelKey: 'euro.mintmark.$mark'),
  ]);

  static final List<ScannerFieldSpec> _assistedScannerFields = List.unmodifiable([
    ScannerFieldSpec(
      fieldId: 'issuer',
      labelKey: 'euro.field.issuer',
      options: _issuerOptions,
    ),
    ScannerFieldSpec(
      fieldId: 'denomination',
      labelKey: 'euro.field.denomination',
      options: _denominationOptions,
    ),
    ScannerFieldSpec(
      fieldId: 'issueType',
      labelKey: 'euro.field.issue_type',
      options: _issueTypeOptions,
    ),
    const ScannerFieldSpec(
      fieldId: 'year',
      labelKey: 'euro.field.year',
      isInteger: true,
    ),
    ScannerFieldSpec(
      fieldId: 'mintmark',
      labelKey: 'euro.field.mintmark',
      options: _mintmarkOptions,
    ),
  ]);

  @override
  late final List<FilterDefinition> supportedFilters = List.unmodifiable([
    FilterDefinition(
      id: 'issuer',
      fieldId: 'issuer',
      labelKey: 'euro.filter.issuer',
      kind: FilterKind.multiSelect,
      options: _issuerOptions,
    ),
    FilterDefinition(
      id: 'denomination',
      fieldId: 'denomination',
      labelKey: 'euro.filter.denomination',
      kind: FilterKind.multiSelect,
      options: _denominationOptions,
    ),
    FilterDefinition(
      id: 'issueType',
      fieldId: 'issueType',
      labelKey: 'euro.filter.issue_type',
      kind: FilterKind.singleSelect,
      quickFilter: true,
      options: _issueTypeOptions,
    ),
    const FilterDefinition(
      id: 'year',
      fieldId: 'year',
      labelKey: 'euro.filter.year',
      kind: FilterKind.integerRange,
      minInt: 1999,
      maxInt: 2026,
    ),
    FilterDefinition(
      id: 'mintmark',
      fieldId: 'mintmark',
      labelKey: 'euro.filter.mintmark',
      kind: FilterKind.multiSelect,
      options: _mintmarkOptions,
    ),
    const FilterDefinition(
      id: 'ownership',
      fieldId: 'ownership',
      labelKey: 'euro.filter.ownership',
      kind: FilterKind.ownershipStatus,
      quickFilter: true,
    ),
  ]);

  @override
  final List<SortOption> sortOptions = const [
    SortOption(
      id: 'issuer',
      labelKey: 'euro.sort.issuer',
      fieldId: 'issuer',
      defaultAscending: true,
    ),
    SortOption(
      id: 'denomination',
      labelKey: 'euro.sort.denomination',
      fieldId: 'denomination',
      defaultAscending: true,
    ),
    SortOption(
      id: 'year',
      labelKey: 'euro.sort.year',
      fieldId: 'year',
      defaultAscending: false,
    ),
    SortOption(
      id: 'title',
      labelKey: 'euro.sort.title',
      fieldId: 'title',
      defaultAscending: true,
    ),
    SortOption(
      id: 'ownership',
      labelKey: 'euro.sort.ownership',
      fieldId: 'ownership',
      defaultAscending: true,
    ),
  ];

  @override
  ModuleScannerCapability get scannerCapability => ModuleScannerCapability(
    scanner: _scanner,
    maskShape: ScanMaskShape.circular,
    supportsReversePhoto: true,
    requiresReversePhoto: _requireReversePhoto,
    noticeKey: AssistedStubEuroCoinsScanner.noticeKey,
    assistedFields: _assistedScannerFields,
  );

  @override
  final List<ModuleSettingDefinition> settingsSchema = const [
    ModuleSettingDefinition(
      key: settingRequireReversePhoto,
      labelKey: 'euro.setting.require_reverse_photo',
      descriptionKey: 'euro.setting.require_reverse_photo_desc',
      type: ModuleSettingType.boolean,
      defaultValue: false,
    ),
    ModuleSettingDefinition(
      key: settingShowDeprecatedItems,
      labelKey: 'euro.setting.show_deprecated_items',
      descriptionKey: 'euro.setting.show_deprecated_items_desc',
      type: ModuleSettingType.boolean,
      defaultValue: false,
    ),
    ModuleSettingDefinition(
      key: settingDefaultCurrency,
      labelKey: 'euro.setting.default_currency',
      descriptionKey: 'euro.setting.default_currency_desc',
      type: ModuleSettingType.singleChoice,
      defaultValue: 'EUR',
      options: [
        ModuleSettingOption(value: 'EUR', labelKey: 'euro.currency.eur'),
        ModuleSettingOption(value: 'USD', labelKey: 'euro.currency.usd'),
        ModuleSettingOption(value: 'GBP', labelKey: 'euro.currency.gbp'),
        ModuleSettingOption(value: 'CHF', labelKey: 'euro.currency.chf'),
      ],
    ),
    ModuleSettingDefinition(
      key: settingCollectionMode,
      labelKey: 'euro.setting.collection_mode',
      descriptionKey: 'euro.setting.collection_mode_desc',
      type: ModuleSettingType.singleChoice,
      defaultValue: 'by_type_country',
      options: [
        ModuleSettingOption(
          value: 'by_type_country',
          labelKey: 'euro.collection_mode.by_type_country',
        ),
        ModuleSettingOption(
          value: 'by_year_series',
          labelKey: 'euro.collection_mode.by_year_series',
        ),
        ModuleSettingOption(
          value: 'with_german_mints',
          labelKey: 'euro.collection_mode.with_german_mints',
        ),
      ],
    ),
  ];

  @override
  Map<String, Object?> get currentSettings => Map.unmodifiable({
    settingRequireReversePhoto: _requireReversePhoto,
    settingShowDeprecatedItems: _showDeprecatedItems,
    settingDefaultCurrency: _defaultCurrency,
    settingCollectionMode: _collectionMode.storageKey,
  });

  @override
  Future<void> applySetting(String key, Object value) async {
    switch (key) {
      case settingRequireReversePhoto:
        _requireReversePhoto = _parseBool(value);
      case settingShowDeprecatedItems:
        _showDeprecatedItems = _parseBool(value);
        _repository.setIncludeDeprecated(_showDeprecatedItems);
      case settingDefaultCurrency:
        final normalized = value.toString().trim().toUpperCase();
        if (supportedCurrencies.contains(normalized)) {
          _defaultCurrency = normalized;
        }
      case settingCollectionMode:
        _collectionMode = EuroCollectionMode.fromStorageKey(value.toString());
        _repository.setCollectionMode(_collectionMode);
    }
  }

  static bool _parseBool(Object value) {
    if (value is bool) return value;
    return value.toString().trim().toLowerCase() == 'true';
  }

  @override
  CollectionItem fromJson(Map<String, dynamic> json) {
    final rawFields = json['fields'];
    final fields = rawFields is Map
        ? rawFields.map((key, value) => MapEntry(key.toString(), value))
        : <String, Object?>{};

    final rawLocalizable = json['localizableFieldKeys'];
    final localizableFieldKeys = rawLocalizable is Iterable
        ? rawLocalizable.whereType<String>().toSet()
        : const <String>{};

    final rawOwnership = json['ownership'];
    final ownership = rawOwnership is Map<String, dynamic>
        ? ItemOwnership.fromJson(rawOwnership)
        : (rawOwnership is Map
              ? ItemOwnership.fromJson(
                  rawOwnership.map((k, v) => MapEntry(k.toString(), v)),
                )
              : ItemOwnership.empty());

    final rawRefMedia = json['referenceMedia'];
    final referenceMedia = rawRefMedia is Map<String, dynamic>
        ? ItemReferenceMedia.fromJson(rawRefMedia)
        : (rawRefMedia is Map
              ? ItemReferenceMedia.fromJson(
                  rawRefMedia.map((k, v) => MapEntry(k.toString(), v)),
                )
              : const ItemReferenceMedia());

    final rawExtra = json['extraAttributes'];
    final extraAttributes = rawExtra is Map
        ? rawExtra.map((key, value) => MapEntry(key.toString(), value))
        : const <String, Object?>{};

    return CollectionItem(
      id: json['id'] as String,
      moduleId: (json['moduleId'] as String?) ?? moduleId,
      titleKey: json['titleKey'] as String,
      subtitleKey: json['subtitleKey'] as String?,
      descriptionKey: json['descriptionKey'] as String?,
      categoryKey: json['categoryKey'] as String,
      categoryValue: json['categoryValue'] as String,
      fields: fields,
      localizableFieldKeys: localizableFieldKeys,
      ownership: ownership,
      referenceMedia: referenceMedia,
      isDeprecated: json['isDeprecated'] as bool? ?? false,
      extraAttributes: extraAttributes,
    );
  }

  @override
  Map<String, dynamic> toJson(CollectionItem item) {
    return {
      'id': item.id,
      'moduleId': item.moduleId,
      'titleKey': item.titleKey,
      'subtitleKey': item.subtitleKey,
      'descriptionKey': item.descriptionKey,
      'categoryKey': item.categoryKey,
      'categoryValue': item.categoryValue,
      'fields': Map<String, dynamic>.from(item.fields),
      'localizableFieldKeys': item.localizableFieldKeys.toList(growable: false),
      'ownership': item.ownership.toJson(),
      'referenceMedia': item.referenceMedia.toJson(),
      'isDeprecated': item.isDeprecated,
      'extraAttributes': Map<String, dynamic>.from(item.extraAttributes),
    };
  }

  /// Syncs a parsed catalog bundle into the module repository and localization.
  Future<void> syncCatalogData(EuroCoinsCatalogData catalog) {
    return _repository.syncCatalogData(catalog, _localization);
  }

  @override
  Future<void> initialize({required QueryExecutor executor}) {
    return _repository.initialize(executor: executor);
  }

  @override
  Future<void> seedIfEmpty() {
    return _repository.seedIfEmpty(
      localization: _localization,
      catalogOverride: _catalogOverride,
      catalogJsonOverride: _catalogJsonOverride,
      catalogAssetPath: _catalogAssetPath,
    );
  }

  @override
  Future<void> dispose() => _repository.dispose();

  @override
  Future<List<CollectionItem>> queryItems(FilterQuery query) {
    return _repository.queryItems(query);
  }

  @override
  Stream<List<CollectionItem>> watchItems(FilterQuery query) {
    return _repository.watchItems(query);
  }

  @override
  Future<CollectionItem?> getItemById(String itemId) {
    return _repository.getItemById(itemId);
  }

  @override
  Future<void> upsertOwnership(String itemId, ItemOwnership ownership) {
    return _repository.upsertOwnership(itemId, ownership);
  }

  @override
  Future<ModuleStats> getStats() => _repository.getStats();

  @override
  Stream<ModuleStats> watchStats() => _repository.watchStats();

  @override
  Future<Map<String, dynamic>> exportData() => _repository.exportData();

  @override
  Future<ImportResult> importData(
    Map<String, dynamic> payload, {
    bool merge = true,
  }) {
    return _repository.importData(payload, merge: merge);
  }

  @override
  Future<void> resetUserData() => _repository.resetUserData();
}
