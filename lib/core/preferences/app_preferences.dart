import '../domain/ownership_state.dart';

/// Global default currency used for purchase prices when an item has none set.
enum DefaultCurrencyPreference {
  eur('EUR', '€'),
  usd('USD', r'$'),
  gbp('GBP', '£'),
  chf('CHF', 'CHF');

  const DefaultCurrencyPreference(this.code, this.symbol);

  final String code;
  final String symbol;

  String get displayLabel => symbol == code ? code : '$code $symbol';

  static DefaultCurrencyPreference fromStorageValue(String? raw) {
    return DefaultCurrencyPreference.values.firstWhere(
      (c) => c.code.toUpperCase() == raw?.toUpperCase(),
      orElse: () => DefaultCurrencyPreference.eur,
    );
  }
}

/// Controls when official reference preview images may be downloaded remotely.
enum PreviewDownloadPolicy {
  always('always'),
  wifiOnly('wifi_only'),
  disabled('disabled');

  const PreviewDownloadPolicy(this.storageValue);

  final String storageValue;

  static PreviewDownloadPolicy fromStorageValue(String? raw) {
    return PreviewDownloadPolicy.values.firstWhere(
      (p) => p.storageValue == raw,
      orElse: () => PreviewDownloadPolicy.wifiOnly,
    );
  }
}

/// Default condition grade auto-applied when marking a new item as owned.
enum DefaultConditionPreference {
  none('none', null),
  circulated('circulated', ConditionGrade.circulated),
  unc('unc', ConditionGrade.unc),
  au('au', ConditionGrade.au),
  vf('vf', ConditionGrade.vf);

  const DefaultConditionPreference(this.storageValue, this.grade);

  final String storageValue;
  final ConditionGrade? grade;

  static DefaultConditionPreference fromStorageValue(String? raw) {
    return DefaultConditionPreference.values.firstWhere(
      (p) => p.storageValue == raw,
      orElse: () => DefaultConditionPreference.circulated,
    );
  }
}

const String kDefaultCurrencyPreferenceKey = 'default_currency';
const String kPreviewDownloadPolicyKey = 'preview_download_policy';
const String kDefaultConditionPreferenceKey = 'default_condition_grade';
