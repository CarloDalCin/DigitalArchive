import 'package:flutter/foundation.dart';

/// Completion statistics for a single category (e.g. a country issuer).
@immutable
class CategoryStat {
  const CategoryStat({
    required this.categoryValue,
    required this.categoryLabelKey,
    required this.totalCount,
    required this.ownedCount,
    required this.duplicateCount,
    required this.missingCount,
  });

  final String categoryValue;
  final String categoryLabelKey;
  final int totalCount;
  final int ownedCount;
  final int duplicateCount;
  final int missingCount;

  /// Ratio from 0.0 to 1.0 of distinct catalog items possessed (owned + duplicate).
  double get completionRatio =>
      totalCount == 0 ? 0.0 : ((ownedCount + duplicateCount) / totalCount).clamp(0.0, 1.0);
}

/// Aggregated statistics for an entire [CollectionModule].
@immutable
class ModuleStats {
  const ModuleStats({
    required this.moduleId,
    required this.totalItems,
    required this.ownedItems,
    required this.duplicateItems,
    required this.missingItems,
    required this.totalQuantity,
    required this.byCategory,
  });

  factory ModuleStats.empty(String moduleId) {
    return ModuleStats(
      moduleId: moduleId,
      totalItems: 0,
      ownedItems: 0,
      duplicateItems: 0,
      missingItems: 0,
      totalQuantity: 0,
      byCategory: const [],
    );
  }

  final String moduleId;
  final int totalItems;

  /// Items whose status is strictly `owned`.
  final int ownedItems;

  /// Items whose status is `duplicate` (still counts as possessed in completion).
  final int duplicateItems;

  final int missingItems;
  final int totalQuantity;
  final List<CategoryStat> byCategory;

  /// Distinct items possessed (`ownedItems + duplicateItems`).
  int get possessedItems => ownedItems + duplicateItems;

  /// Ratio from 0.0 to 1.0 of distinct items possessed.
  double get completionRatio =>
      totalItems == 0 ? 0.0 : (possessedItems / totalItems).clamp(0.0, 1.0);
}
