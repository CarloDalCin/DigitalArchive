import 'package:flutter/foundation.dart';

/// Tracks the collector's possession state for a single catalog item.
enum OwnershipStatus {
  missing('missing'),
  owned('owned'),
  duplicate('duplicate');

  const OwnershipStatus(this.storageKey);

  final String storageKey;

  static OwnershipStatus fromStorageKey(String? raw) {
    return OwnershipStatus.values.firstWhere(
      (s) => s.storageKey == raw,
      orElse: () => OwnershipStatus.missing,
    );
  }
}

/// Standardized conservation grading scale (widely used in numismatics).
enum ConditionGrade {
  proof('proof'),
  unc('unc'),
  au('au'),
  xf('xf'),
  vf('vf'),
  f('f'),
  vg('vg'),
  g('g');

  const ConditionGrade(this.storageKey);

  final String storageKey;

  static ConditionGrade? fromStorageKey(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final grade in ConditionGrade.values) {
      if (grade.storageKey == raw) return grade;
    }
    return null;
  }
}

/// Immutable ownership metadata attached to any [CollectionItem].
@immutable
class ItemOwnership {
  const ItemOwnership({
    required this.status,
    required this.quantity,
    this.conditionGrade,
    this.purchasePriceMinor,
    this.purchaseCurrency = 'EUR',
    this.acquiredAt,
    this.notes,
    required this.updatedAt,
  });

  factory ItemOwnership.empty() {
    return ItemOwnership(
      status: OwnershipStatus.missing,
      quantity: 0,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  factory ItemOwnership.fromJson(Map<String, dynamic> json) {
    return ItemOwnership(
      status: OwnershipStatus.fromStorageKey(json['status'] as String?),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      conditionGrade: ConditionGrade.fromStorageKey(
        json['conditionGrade'] as String?,
      ),
      purchasePriceMinor: (json['purchasePriceMinor'] as num?)?.toInt(),
      purchaseCurrency: (json['purchaseCurrency'] as String?) ?? 'EUR',
      acquiredAt: json['acquiredAt'] is int
          ? DateTime.fromMillisecondsSinceEpoch(
              json['acquiredAt'] as int,
              isUtc: true,
            )
          : (json['acquiredAt'] is String
                ? DateTime.tryParse(json['acquiredAt'] as String)
                : null),
      notes: json['notes'] as String?,
      updatedAt: json['updatedAt'] is int
          ? DateTime.fromMillisecondsSinceEpoch(
              json['updatedAt'] as int,
              isUtc: true,
            )
          : DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  final OwnershipStatus status;
  final int quantity;
  final ConditionGrade? conditionGrade;
  final int? purchasePriceMinor;
  final String? purchaseCurrency;
  final DateTime? acquiredAt;
  final String? notes;
  final DateTime updatedAt;

  bool get isOwned =>
      status == OwnershipStatus.owned || status == OwnershipStatus.duplicate;

  ItemOwnership copyWith({
    OwnershipStatus? status,
    int? quantity,
    ConditionGrade? conditionGrade,
    bool clearConditionGrade = false,
    int? purchasePriceMinor,
    bool clearPurchasePrice = false,
    String? purchaseCurrency,
    DateTime? acquiredAt,
    bool clearAcquiredAt = false,
    String? notes,
    bool clearNotes = false,
    DateTime? updatedAt,
  }) {
    return ItemOwnership(
      status: status ?? this.status,
      quantity: quantity ?? this.quantity,
      conditionGrade: clearConditionGrade
          ? null
          : (conditionGrade ?? this.conditionGrade),
      purchasePriceMinor: clearPurchasePrice
          ? null
          : (purchasePriceMinor ?? this.purchasePriceMinor),
      purchaseCurrency: purchaseCurrency ?? this.purchaseCurrency,
      acquiredAt: clearAcquiredAt ? null : (acquiredAt ?? this.acquiredAt),
      notes: clearNotes ? null : (notes ?? this.notes),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status.storageKey,
      'quantity': quantity,
      'conditionGrade': conditionGrade?.storageKey,
      'purchasePriceMinor': purchasePriceMinor,
      'purchaseCurrency': purchaseCurrency,
      'acquiredAt': acquiredAt?.toUtc().millisecondsSinceEpoch,
      'notes': notes,
      'updatedAt': updatedAt.toUtc().millisecondsSinceEpoch,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ItemOwnership &&
        other.status == status &&
        other.quantity == quantity &&
        other.conditionGrade == conditionGrade &&
        other.purchasePriceMinor == purchasePriceMinor &&
        other.purchaseCurrency == purchaseCurrency &&
        other.acquiredAt == acquiredAt &&
        other.notes == notes &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    status,
    quantity,
    conditionGrade,
    purchasePriceMinor,
    purchaseCurrency,
    acquiredAt,
    notes,
    updatedAt,
  );
}
