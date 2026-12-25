import 'package:flutter/foundation.dart';

import 'collection_item.dart';
import 'ownership_state.dart';

enum FilterKind {
  singleSelect,
  multiSelect,
  integerRange,
  boolean,
  ownershipStatus,
}

enum FilterCombinator {
  and('AND'),
  or('OR');

  const FilterCombinator(this.sqlKeyword);
  final String sqlKeyword;
}

@immutable
class FilterOption {
  const FilterOption({
    required this.value,
    required this.labelKey,
  });

  final String value;
  final String labelKey;
}

@immutable
class FilterDefinition {
  const FilterDefinition({
    required this.id,
    required this.fieldId,
    required this.labelKey,
    required this.kind,
    this.options = const [],
    this.minInt,
    this.maxInt,
    this.quickFilter = false,
  });

  final String id;
  final String fieldId;
  final String labelKey;
  final FilterKind kind;
  final List<FilterOption> options;
  final int? minInt;
  final int? maxInt;
  final bool quickFilter;
}

@immutable
class FilterCriterion {
  const FilterCriterion({
    required this.fieldId,
    this.values = const {},
    this.minInt,
    this.maxInt,
    this.boolValue,
  });

  final String fieldId;
  final Set<String> values;
  final int? minInt;
  final int? maxInt;
  final bool? boolValue;

  bool get isEmpty =>
      values.isEmpty && minInt == null && maxInt == null && boolValue == null;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FilterCriterion &&
        other.fieldId == fieldId &&
        setEquals(other.values, values) &&
        other.minInt == minInt &&
        other.maxInt == maxInt &&
        other.boolValue == boolValue;
  }

  @override
  int get hashCode =>
      Object.hash(fieldId, Object.hashAllUnordered(values), minInt, maxInt, boolValue);
}

@immutable
class FilterGroup {
  const FilterGroup({
    required this.combinator,
    required this.criteria,
  });

  final FilterCombinator combinator;
  final List<FilterCriterion> criteria;

  bool get isEmpty => criteria.every((c) => c.isEmpty);
}

@immutable
class SortOption {
  const SortOption({
    required this.id,
    required this.labelKey,
    required this.fieldId,
    this.defaultAscending = true,
  });

  final String id;
  final String labelKey;
  final String fieldId;
  final bool defaultAscending;
}

@immutable
class FilterQuery {
  const FilterQuery({
    this.searchText = '',
    this.locale,
    this.combinator = FilterCombinator.and,
    this.criteria = const [],
    this.groups = const [],
    this.ownershipStatuses = const {},
    this.sortBy,
    this.ascending = true,
    this.limit,
    this.offset = 0,
  });

  final String searchText;
  final String? locale;
  final FilterCombinator combinator;
  final List<FilterCriterion> criteria;
  final List<FilterGroup> groups;
  final Set<OwnershipStatus> ownershipStatuses;
  final String? sortBy;
  final bool ascending;
  final int? limit;
  final int offset;

  bool get hasActiveFilters =>
      criteria.any((c) => !c.isEmpty) ||
      groups.any((g) => !g.isEmpty) ||
      ownershipStatuses.isNotEmpty;

  int get activeFilterCount {
    var count = 0;
    for (final c in criteria) {
      if (!c.isEmpty) count++;
    }
    for (final g in groups) {
      if (!g.isEmpty) count++;
    }
    if (ownershipStatuses.isNotEmpty) count++;
    return count;
  }

  FilterQuery copyWith({
    String? searchText,
    String? locale,
    bool clearLocale = false,
    FilterCombinator? combinator,
    List<FilterCriterion>? criteria,
    List<FilterGroup>? groups,
    Set<OwnershipStatus>? ownershipStatuses,
    String? sortBy,
    bool clearSortBy = false,
    bool? ascending,
    int? limit,
    bool clearLimit = false,
    int? offset,
  }) {
    return FilterQuery(
      searchText: searchText ?? this.searchText,
      locale: clearLocale ? null : (locale ?? this.locale),
      combinator: combinator ?? this.combinator,
      criteria: criteria ?? this.criteria,
      groups: groups ?? this.groups,
      ownershipStatuses: ownershipStatuses ?? this.ownershipStatuses,
      sortBy: clearSortBy ? null : (sortBy ?? this.sortBy),
      ascending: ascending ?? this.ascending,
      limit: clearLimit ? null : (limit ?? this.limit),
      offset: offset ?? this.offset,
    );
  }
}

/// Pure Dart evaluator for [FilterQuery] used by unit tests and in-memory modules.
class FilterQueryEvaluator {
  const FilterQueryEvaluator();

  List<CollectionItem> apply(
    List<CollectionItem> items,
    FilterQuery query, {
    String Function(String key)? translate,
  }) {
    final normalizedSearch = query.searchText.trim().toLowerCase();

    final filtered = items.where((item) {
      if (normalizedSearch.isNotEmpty) {
        if (!_matchesSearch(item, normalizedSearch, translate)) {
          return false;
        }
      }

      if (query.ownershipStatuses.isNotEmpty &&
          !query.ownershipStatuses.contains(item.ownership.status)) {
        return false;
      }

      final activeCriteria = query.criteria.where((c) => !c.isEmpty).toList();
      final activeGroups = query.groups.where((g) => !g.isEmpty).toList();
      if (activeCriteria.isEmpty && activeGroups.isEmpty) {
        return true;
      }

      final results = <bool>[
        for (final c in activeCriteria) matchesCriterion(item, c),
        for (final g in activeGroups) matchesGroup(item, g),
      ];

      return query.combinator == FilterCombinator.and
          ? results.every((r) => r)
          : results.any((r) => r);
    }).toList();

    if (query.sortBy != null && query.sortBy!.isNotEmpty) {
      filtered.sort((a, b) {
        final cmp = _compareByField(a, b, query.sortBy!, translate);
        if (cmp != 0) {
          return query.ascending ? cmp : -cmp;
        }
        return a.id.compareTo(b.id);
      });
    }

    final start = query.offset.clamp(0, filtered.length);
    if (query.limit == null) {
      return filtered.sublist(start);
    }
    final end = (start + query.limit!).clamp(start, filtered.length);
    return filtered.sublist(start, end);
  }

  bool matchesGroup(CollectionItem item, FilterGroup group) {
    final active = group.criteria.where((c) => !c.isEmpty).toList();
    if (active.isEmpty) return true;
    return group.combinator == FilterCombinator.and
        ? active.every((c) => matchesCriterion(item, c))
        : active.any((c) => matchesCriterion(item, c));
  }

  bool matchesCriterion(CollectionItem item, FilterCriterion criterion) {
    if (criterion.isEmpty) return true;
    if (criterion.fieldId == 'ownership') {
      return criterion.values.contains(item.ownership.status.storageKey);
    }

    final raw = item.fields[criterion.fieldId];
    if (criterion.boolValue != null) {
      return raw == criterion.boolValue;
    }

    if (criterion.minInt != null || criterion.maxInt != null) {
      final intVal = raw is num
          ? raw.toInt()
          : (raw is String ? int.tryParse(raw) : null);
      if (intVal == null) return false;
      if (criterion.minInt != null && intVal < criterion.minInt!) return false;
      if (criterion.maxInt != null && intVal > criterion.maxInt!) return false;
    }

    if (criterion.values.isNotEmpty) {
      if (raw == null) return false;
      final stringVal = raw.toString();
      if (!criterion.values.contains(stringVal)) return false;
    }

    return true;
  }

  bool _matchesSearch(
    CollectionItem item,
    String needle,
    String Function(String key)? translate,
  ) {
    final buffer = StringBuffer()
      ..write(item.id)
      ..write(' ')
      ..write(item.titleKey)
      ..write(' ')
      ..write(item.categoryValue)
      ..write(' ');

    if (translate != null) {
      buffer.write(translate(item.titleKey));
      buffer.write(' ');
      if (item.subtitleKey != null) {
        buffer.write(translate(item.subtitleKey!));
        buffer.write(' ');
      }
      if (item.descriptionKey != null) {
        buffer.write(translate(item.descriptionKey!));
        buffer.write(' ');
      }
    }

    for (final entry in item.fields.entries) {
      final val = entry.value;
      if (val == null) continue;
      final str = val.toString();
      buffer.write(str);
      buffer.write(' ');
      if (translate != null && item.localizableFieldKeys.contains(entry.key)) {
        buffer.write(translate(str));
        buffer.write(' ');
      }
    }

    if (item.ownership.notes != null) {
      buffer.write(item.ownership.notes);
    }

    return buffer.toString().toLowerCase().contains(needle);
  }

  int _compareByField(
    CollectionItem a,
    CollectionItem b,
    String fieldId,
    String Function(String key)? translate,
  ) {
    if (fieldId == 'ownership') {
      return a.ownership.status.index.compareTo(b.ownership.status.index);
    }
    if (fieldId == 'title') {
      final ta = translate != null ? translate(a.titleKey) : a.titleKey;
      final tb = translate != null ? translate(b.titleKey) : b.titleKey;
      return ta.toLowerCase().compareTo(tb.toLowerCase());
    }

    final va = a.fields[fieldId];
    final vb = b.fields[fieldId];
    if (va == null && vb == null) return 0;
    if (va == null) return 1;
    if (vb == null) return -1;

    if (va is num && vb is num) {
      return va.compareTo(vb);
    }

    final sa = (translate != null && a.localizableFieldKeys.contains(fieldId))
        ? translate(va.toString())
        : va.toString();
    final sb = (translate != null && b.localizableFieldKeys.contains(fieldId))
        ? translate(vb.toString())
        : vb.toString();
    return sa.toLowerCase().compareTo(sb.toLowerCase());
  }
}
