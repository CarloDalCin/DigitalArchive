import 'package:flutter/foundation.dart';

import 'ownership_state.dart';

/// Official reference imagery metadata belonging to the catalog definition.
///
/// Kept strictly distinct from local user-captured photos on [ItemOwnership]
/// so catalog updates never overwrite collector photos and licensing/attribution
/// remain explicit.
@immutable
class ItemReferenceMedia {
  const ItemReferenceMedia({
    this.obverseUrl,
    this.reverseUrl,
    this.obverseAsset,
    this.reverseAsset,
    this.attribution,
  });

  factory ItemReferenceMedia.fromJson(Map<String, dynamic> json) {
    return ItemReferenceMedia(
      obverseUrl: json['obverseUrl'] as String?,
      reverseUrl: json['reverseUrl'] as String?,
      obverseAsset: json['obverseAsset'] as String?,
      reverseAsset: json['reverseAsset'] as String?,
      attribution: json['attribution'] as String?,
    );
  }

  final String? obverseUrl;
  final String? reverseUrl;
  final String? obverseAsset;
  final String? reverseAsset;
  final String? attribution;

  bool get hasAny =>
      (obverseAsset != null && obverseAsset!.isNotEmpty) ||
      (reverseAsset != null && reverseAsset!.isNotEmpty) ||
      (obverseUrl != null && obverseUrl!.isNotEmpty) ||
      (reverseUrl != null && reverseUrl!.isNotEmpty);

  Map<String, dynamic> toJson() {
    return {
      'obverseUrl': obverseUrl,
      'reverseUrl': reverseUrl,
      'obverseAsset': obverseAsset,
      'reverseAsset': reverseAsset,
      'attribution': attribution,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ItemReferenceMedia &&
        other.obverseUrl == obverseUrl &&
        other.reverseUrl == reverseUrl &&
        other.obverseAsset == obverseAsset &&
        other.reverseAsset == reverseAsset &&
        other.attribution == attribution;
  }

  @override
  int get hashCode => Object.hash(
    obverseUrl,
    reverseUrl,
    obverseAsset,
    reverseAsset,
    attribution,
  );
}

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
    this.referenceMedia = const ItemReferenceMedia(),
    this.isDeprecated = false,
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

  /// Official/reference catalog imagery, separate from [ItemOwnership] user photos.
  final ItemReferenceMedia referenceMedia;

  /// Marks items retired in newer catalog versions without deleting user data.
  final bool isDeprecated;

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
    ItemReferenceMedia? referenceMedia,
    bool? isDeprecated,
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
      referenceMedia: referenceMedia ?? this.referenceMedia,
      isDeprecated: isDeprecated ?? this.isDeprecated,
      extraAttributes: extraAttributes ?? this.extraAttributes,
    );
  }
}
