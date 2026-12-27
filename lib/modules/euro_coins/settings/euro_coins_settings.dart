import '../../../core/domain/module_settings.dart';
import '../domain/numismatic_models.dart';

/// Encapsulates plugin-specific settings schema, defaults, validation, and
/// runtime state for the `euro_coins` module.
///
/// Settings are persisted by the host registry under the isolated namespace
/// `module_settings.euro_coins.*` and exposed dynamically via
/// `CollectionModule.settingsSchema` without leaking domain concepts into core.
class EuroCoinsSettings {
  EuroCoinsSettings({
    this._requireReversePhoto = false,
    this._showDeprecatedItems = false,
    String defaultCurrency = 'EUR',
    this._collectionMode = EuroCollectionMode.byTypeCountry,
  }) : _defaultCurrency = supportedCurrencies.contains(defaultCurrency)
           ? defaultCurrency
           : 'EUR';

  static const String keyRequireReversePhoto = 'require_reverse_photo';
  static const String keyShowDeprecatedItems = 'show_deprecated_items';
  static const String keyDefaultCurrency = 'default_currency';
  static const String keyCollectionMode = 'collection_mode';

  static const Set<String> supportedCurrencies = {'EUR', 'USD', 'GBP', 'CHF'};

  bool _requireReversePhoto;
  bool _showDeprecatedItems;
  String _defaultCurrency;
  EuroCollectionMode _collectionMode;

  bool get requireReversePhoto => _requireReversePhoto;
  bool get showDeprecatedItems => _showDeprecatedItems;
  String get defaultCurrency => _defaultCurrency;
  EuroCollectionMode get collectionMode => _collectionMode;

  static const List<ModuleSettingDefinition> schema = [
    ModuleSettingDefinition(
      key: keyRequireReversePhoto,
      labelKey: 'euro.setting.require_reverse_photo',
      descriptionKey: 'euro.setting.require_reverse_photo_desc',
      type: ModuleSettingType.boolean,
      defaultValue: false,
    ),
    ModuleSettingDefinition(
      key: keyShowDeprecatedItems,
      labelKey: 'euro.setting.show_deprecated_items',
      descriptionKey: 'euro.setting.show_deprecated_items_desc',
      type: ModuleSettingType.boolean,
      defaultValue: false,
    ),
    ModuleSettingDefinition(
      key: keyDefaultCurrency,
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
      key: keyCollectionMode,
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

  Map<String, Object?> get currentValues => Map.unmodifiable({
    keyRequireReversePhoto: _requireReversePhoto,
    keyShowDeprecatedItems: _showDeprecatedItems,
    keyDefaultCurrency: _defaultCurrency,
    keyCollectionMode: _collectionMode.storageKey,
  });

  /// Applies a setting value locally, returning true if the key was recognized.
  bool apply(String key, Object value) {
    switch (key) {
      case keyRequireReversePhoto:
        _requireReversePhoto = _parseBool(value);
        return true;
      case keyShowDeprecatedItems:
        _showDeprecatedItems = _parseBool(value);
        return true;
      case keyDefaultCurrency:
        final normalized = value.toString().trim().toUpperCase();
        if (supportedCurrencies.contains(normalized)) {
          _defaultCurrency = normalized;
        }
        return true;
      case keyCollectionMode:
        _collectionMode = EuroCollectionMode.fromStorageKey(value.toString());
        return true;
      default:
        return false;
    }
  }

  static bool _parseBool(Object value) {
    if (value is bool) return value;
    return value.toString().trim().toLowerCase() == 'true';
  }
}
