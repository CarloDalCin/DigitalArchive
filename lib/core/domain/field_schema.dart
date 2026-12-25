import 'package:flutter/foundation.dart';

/// Supported semantic field types for dynamic schema-driven rendering.
enum FieldType {
  text,
  integer,
  decimal,
  enumKey,
  boolean,
  date,
  currency,
}

/// Describes a single attribute exposed by a [CollectionModule].
///
/// The UI reads this schema to build list cards, grid tiles, and detail screens
/// without knowing anything about the underlying domain.
@immutable
class FieldDefinition {
  const FieldDefinition({
    required this.id,
    required this.labelKey,
    required this.type,
    this.isLocalizable = false,
    this.isPrimaryTitle = false,
    this.isSubtitle = false,
    this.isBadge = false,
    this.showInList = false,
    this.showInDetail = true,
    this.groupKey,
  });

  final String id;
  final String labelKey;
  final FieldType type;
  final bool isLocalizable;
  final bool isPrimaryTitle;
  final bool isSubtitle;
  final bool isBadge;
  final bool showInList;
  final bool showInDetail;
  final String? groupKey;
}
