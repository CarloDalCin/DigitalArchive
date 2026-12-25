import 'package:flutter/foundation.dart';

/// Supported value types for module-specific preferences exposed in Settings.
enum ModuleSettingType {
  boolean,
  singleChoice,
}

@immutable
class ModuleSettingOption {
  const ModuleSettingOption({
    required this.value,
    required this.labelKey,
  });

  final String value;
  final String labelKey;
}

/// Declarative setting exposed by a [CollectionModule] inside the Settings UI.
@immutable
class ModuleSettingDefinition {
  const ModuleSettingDefinition({
    required this.key,
    required this.labelKey,
    this.descriptionKey,
    required this.type,
    required this.defaultValue,
    this.options = const [],
  });

  final String key;
  final String labelKey;
  final String? descriptionKey;
  final ModuleSettingType type;
  final Object defaultValue;
  final List<ModuleSettingOption> options;
}
