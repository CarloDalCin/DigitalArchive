import 'package:flutter/foundation.dart';

import 'ownership_state.dart';

/// Domain-agnostic representation of any cataloged item returned by a module.
@immutable
class CollectionItem {
  const CollectionItem({
    required this.id,
    required this.moduleId,
    required this.titleKey,
    this.subtitleKey,
    this.descriptionKey,
    required this.categoryKey,
    required this.categoryValue,
    required this.fields,
    this.localizableFieldKeys = const {},
    required this.ownership,
    this.extraAttributes = const {},
  });

  final String id;
  final String moduleId;
  final String titleKey;
  final String? subtitleKey;
  final String? descriptionKey;
  final String categoryKey;
  final String categoryValue;

  /// Raw field values keyed by [FieldDefinition.id].
  final Map<String, Object?> fields;

  /// Subset of field keys whose string value represents a translation key.
  final Set<String> localizableFieldKeys;

  final ItemOwnership ownership;

  /// Future-proof extension payload (e.g. ancient coin metal/weight, banknote serials).
  final Map<String, Object?> extraAttributes;

  CollectionItem copyWith({
    String? id,
    String? moduleId,
    String? titleKey,
    String? subtitleKey,
    String? descriptionKey,
    String? categoryKey,
    String? categoryValue,
    Map<String, Object?>? fields,
    Set<String>? localizableFieldKeys,
    ItemOwnership? ownership,
    Map<String, Object?>? extraAttributes,
  }) {
    return CollectionItem(
      id: id ?? this.id,
      moduleId: moduleId ?? this.moduleId,
      titleKey: titleKey ?? this.titleKey,
      subtitleKey: subtitleKey ?? this.subtitleKey,
      descriptionKey: descriptionKey ?? this.descriptionKey,
      categoryKey: categoryKey ?? this.categoryKey,
      categoryValue: categoryValue ?? this.categoryValue,
      fields: fields ?? this.fields,
      localizableFieldKeys: localizableFieldKeys ?? this.localizableFieldKeys,
      ownership: ownership ?? this.ownership,
      extraAttributes: extraAttributes ?? this.extraAttributes,
    );
  }
}
