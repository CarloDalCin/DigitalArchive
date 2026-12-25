import 'package:drift/drift.dart';

import '../../core/domain/collection_item.dart';
import '../../core/domain/collection_module.dart';
import '../../core/domain/field_schema.dart';
import '../../core/domain/filter_spec.dart';
import '../../core/domain/module_stats.dart';
import '../../core/domain/ownership_state.dart';
import '../../core/localization/module_localization.dart';
import 'data/euro_coins_repository.dart';
import 'data/euro_coins_seed.dart';
import 'domain/numismatic_models.dart';
import 'l10n/euro_coins_l10n.dart';

/// Independent plugin module cataloging Eurozone and microstate coins.
class EuroCoinsModule implements CollectionModule {
  EuroCoinsModule({
    EuroCoinsRepository? repository,
    EuroCoinsLocalizationProvider? localizationProvider,
  }) : _repository = repository ?? EuroCoinsRepository(moduleId: moduleId),
       _localization = localizationProvider ?? EuroCoinsLocalizationProvider();

  static const String moduleId = 'euro_coins';

  final EuroCoinsRepository _repository;
  final EuroCoinsLocalizationProvider _localization;

  @override
  final ModuleMetadata metadata = const ModuleMetadata(
    id: moduleId,
    version: '1.0.0',
    author: 'Digital Archive Team',
    titleKey: 'euro.module.title',
    descriptionKey: 'euro.module.description',
    iconName: 'monetization_on',
    categoryFieldId: 'issuer',
    dbFileName: 'module_euro_coins.sqlite',
    extensionCapabilities: ['ancient_coins', 'world_coins', 'banknotes'],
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

  @override
  late final List<FilterDefinition> supportedFilters = List.unmodifiable([
    FilterDefinition(
      id: 'issuer',
      fieldId: 'issuer',
      labelKey: 'euro.filter.issuer',
      kind: FilterKind.multiSelect,
      options: [
        for (final issuer in EuroCoinsSeed.issuers)
          FilterOption(value: issuer.id, labelKey: issuer.nameKey),
      ],
    ),
    FilterDefinition(
      id: 'denomination',
      fieldId: 'denomination',
      labelKey: 'euro.filter.denomination',
      kind: FilterKind.multiSelect,
      options: [
        for (final denom in EuroCoinsSeed.standardDenominations)
          FilterOption(
            value: denom.toString(),
            labelKey: 'euro.denom.$denom',
          ),
      ],
    ),
    FilterDefinition(
      id: 'issueType',
      fieldId: 'issueType',
      labelKey: 'euro.filter.issue_type',
      kind: FilterKind.singleSelect,
      quickFilter: true,
      options: [
        for (final type in EuroIssueType.values)
          FilterOption(
            value: type.storageKey,
            labelKey: 'euro.issue_type.${type.storageKey}',
          ),
      ],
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
      options: [
        for (final mark in EuroCoinsSeed.activeMintmarks)
          FilterOption(value: mark, labelKey: 'euro.mintmark.$mark'),
      ],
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
      'extraAttributes': Map<String, dynamic>.from(item.extraAttributes),
    };
  }

  @override
  Future<void> initialize({required QueryExecutor executor}) {
    return _repository.initialize(executor: executor);
  }

  @override
  Future<void> seedIfEmpty() => _repository.seedIfEmpty();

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
  Future<void> resetUserData() => _repository.resetUserData();
}
