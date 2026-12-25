import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../localization/module_localization.dart';
import 'collection_item.dart';
import 'field_schema.dart';
import 'filter_spec.dart';
import 'module_scanner.dart';
import 'module_settings.dart';
import 'module_stats.dart';
import 'ownership_state.dart';

/// Static descriptor advertised by a [CollectionModule].
@immutable
class ModuleMetadata {
  const ModuleMetadata({
    required this.id,
    required this.version,
    required this.author,
    required this.titleKey,
    required this.descriptionKey,
    required this.iconName,
    required this.categoryFieldId,
    required this.dbFileName,
    this.defaultCurrencyCode,
    this.catalogVersion,
    this.extensionCapabilities = const [],
  });

  final String id;
  final String version;
  final String author;
  final String titleKey;
  final String descriptionKey;
  final String iconName;
  final String categoryFieldId;
  final String dbFileName;
  final String? defaultCurrencyCode;
  final String? catalogVersion;
  final List<String> extensionCapabilities;
}

/// Summary returned after restoring user ownership data from a JSON backup.
@immutable
class ImportResult {
  const ImportResult({
    required this.importedCount,
    required this.updatedCount,
    required this.skippedCount,
    this.warnings = const [],
  });

  final int importedCount;
  final int updatedCount;
  final int skippedCount;
  final List<String> warnings;

  int get totalProcessed => importedCount + updatedCount;
}

/// Plugin contract that every independent collection module must implement.
abstract interface class CollectionModule {
  ModuleMetadata get metadata;
  ModuleLocalizationProvider get localization;

  List<FieldDefinition> get fieldSchema;
  List<FilterDefinition> get supportedFilters;
  List<SortOption> get sortOptions;

  /// Optional camera/gallery scanning capability. Return `null` if unsupported.
  ModuleScannerCapability? get scannerCapability;

  /// Declarative module-specific settings surfaced inside the global Settings UI.
  List<ModuleSettingDefinition> get settingsSchema;

  /// Current runtime setting values keyed by [ModuleSettingDefinition.key].
  Map<String, Object?> get currentSettings;

  /// Applies a single module setting (persisted externally by [ModuleRegistry]).
  Future<void> applySetting(String key, Object value);

  // Portable serialization / backup
  CollectionItem fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson(CollectionItem item);

  // Lifecycle & isolated persistence
  Future<void> initialize({required QueryExecutor executor});
  Future<void> seedIfEmpty();
  Future<void> dispose();

  // Queries, FTS search, combined AND/OR filters, ownership, and stats
  Future<List<CollectionItem>> queryItems(FilterQuery query);
  Stream<List<CollectionItem>> watchItems(FilterQuery query);
  Future<CollectionItem?> getItemById(String itemId);
  Future<void> upsertOwnership(String itemId, ItemOwnership ownership);
  Future<ModuleStats> getStats();
  Stream<ModuleStats> watchStats();
  Future<Map<String, dynamic>> exportData();
  Future<ImportResult> importData(
    Map<String, dynamic> payload, {
    bool merge = true,
  });
  Future<void> resetUserData();
}
