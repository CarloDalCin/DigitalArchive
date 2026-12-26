import '../../../core/domain/collection_item.dart';
import '../../../core/domain/filter_spec.dart';
import '../../../core/domain/module_scanner.dart';
import '../data/euro_coins_repository.dart';

/// Honest assisted-manual scanner implementation for Euro coins.
///
/// Performs no fake image heuristics or mocked coin guesses: captured photos
/// are preserved as-is and the user selects identifying attributes to query the
/// live SQLite catalog directly.
class AssistedStubEuroCoinsScanner implements ObjectScanner {
  AssistedStubEuroCoinsScanner({required this._repository});

  final EuroCoinsRepository _repository;

  static const String noticeKey = 'euro.scanner.ml_inactive_notice';

  @override
  ScannerEngineMode get engineMode => ScannerEngineMode.assistedManual;

  @override
  Future<ScanResult> scan(ScanCaptureInput input) async {
    return ScanResult(
      engineMode: ScannerEngineMode.assistedManual,
      isAutomaticMatch: false,
      statusMessageKey: noticeKey,
      candidates: const [],
      extractedFields: const {},
      capture: input,
    );
  }

  @override
  Future<List<CollectionItem>> findMatchingItems(
    Map<String, Object?> fields, {
    String? searchText,
    String? locale,
    int limit = 12,
  }) {
    final criteria = <FilterCriterion>[];

    final issuer = _extractString(fields['issuer']);
    if (issuer != null) {
      criteria.add(FilterCriterion(fieldId: 'issuer', values: {issuer}));
    }

    final denomination = _extractInt(fields['denomination']);
    if (denomination != null) {
      criteria.add(
        FilterCriterion(
          fieldId: 'denomination',
          values: {denomination.toString()},
        ),
      );
    }

    final issueType = _extractString(fields['issueType']);
    if (issueType != null) {
      criteria.add(FilterCriterion(fieldId: 'issueType', values: {issueType}));
    }

    final year = _extractInt(fields['year']);
    if (year != null) {
      criteria.add(FilterCriterion(fieldId: 'year', values: {year.toString()}));
    }

    final mintmark = _extractString(fields['mintmark']);
    if (mintmark != null) {
      criteria.add(FilterCriterion(fieldId: 'mintmark', values: {mintmark}));
    }

    return _repository.queryItems(
      FilterQuery(
        searchText: searchText ?? '',
        locale: locale,
        combinator: FilterCombinator.and,
        criteria: criteria,
        sortBy: 'issuer',
        ascending: true,
        limit: limit,
      ),
      includeAllVariants: true,
    );
  }

  static String? _extractString(Object? raw) {
    if (raw == null) return null;
    final trimmed = raw.toString().trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static int? _extractInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return null;
      return int.tryParse(trimmed);
    }
    return null;
  }
}
