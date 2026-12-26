import 'package:flutter/foundation.dart';

/// Tracks the collector's possession state for a single catalog item.
///
/// In v2.1+, UI workflows derive this strictly from `quantity` via
/// [OwnershipStatus.fromQuantity] so state and quantity can never diverge.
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

  /// Derives the canonical [OwnershipStatus] directly from item [quantity].
  static OwnershipStatus fromQuantity(int quantity) {
    if (quantity <= 0) return OwnershipStatus.missing;
    if (quantity == 1) return OwnershipStatus.owned;
    return OwnershipStatus.duplicate;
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
  g('g'),
  circulated('circulated');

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
///
/// User-captured local photo paths ([userPhotoObversePath],
/// [userPhotoReversePath]) live here strictly separated from official catalog
/// reference media ([ItemReferenceMedia]).
@immutable
class ItemOwnership {
  const ItemOwnership({
    required this.status,
    required this.quantity,
    this.conditionGrade,
    this.purchasePriceMinor,
    this.purchaseCurrency,
    this.acquiredAt,
    this.notes,
    this.userPhotoObversePath,
    this.userPhotoReversePath,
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
    final quantity = (json['quantity'] as num?)?.toInt() ?? 0;
    final rawStatus = json['status'] as String?;
    final parsedStatus = rawStatus != null
        ? OwnershipStatus.fromStorageKey(rawStatus)
        : OwnershipStatus.fromQuantity(quantity);

    return ItemOwnership(
      status: parsedStatus,
      quantity: quantity,
      conditionGrade: ConditionGrade.fromStorageKey(
        json['conditionGrade'] as String?,
      ),
      purchasePriceMinor: (json['purchasePriceMinor'] as num?)?.toInt(),
      purchaseCurrency: json['purchaseCurrency'] as String?,
      acquiredAt: json['acquiredAt'] is int
          ? DateTime.fromMillisecondsSinceEpoch(
              json['acquiredAt'] as int,
              isUtc: true,
            )
          : (json['acquiredAt'] is String
                ? DateTime.tryParse(json['acquiredAt'] as String)
                : null),
      notes: json['notes'] as String?,
      userPhotoObversePath: json['userPhotoObversePath'] as String?,
      userPhotoReversePath: json['userPhotoReversePath'] as String?,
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
  final String? userPhotoObversePath;
  final String? userPhotoReversePath;
  final DateTime updatedAt;

  bool get isOwned =>
      quantity > 0 ||
      status == OwnershipStatus.owned ||
      status == OwnershipStatus.duplicate;

  bool get isDuplicate => quantity >= 2;

  bool get hasUserPhotos =>
      (userPhotoObversePath != null && userPhotoObversePath!.isNotEmpty) ||
      (userPhotoReversePath != null && userPhotoReversePath!.isNotEmpty);

  bool get hasUserData =>
      status != OwnershipStatus.missing ||
      quantity > 0 ||
      conditionGrade != null ||
      purchasePriceMinor != null ||
      acquiredAt != null ||
      (notes != null && notes!.trim().isNotEmpty) ||
      hasUserPhotos;

  /// Updates [quantity] (clamping negatives to `0`), derives [status] via
  /// [OwnershipStatus.fromQuantity], and optionally seeds
  /// [defaultGradeIfAcquiring] when transitioning from `0` to `>= 1` without an
  /// existing grade.
  ItemOwnership copyWithQuantity(
    int nextQuantity, {
    ConditionGrade? defaultGradeIfAcquiring,
    DateTime? updatedAt,
  }) {
    final q = nextQuantity < 0 ? 0 : nextQuantity;
    final nextStatus = OwnershipStatus.fromQuantity(q);
    final shouldSeedGrade =
        quantity <= 0 &&
        q > 0 &&
        conditionGrade == null &&
        defaultGradeIfAcquiring != null;

    return copyWith(
      status: nextStatus,
      quantity: q,
      conditionGrade: shouldSeedGrade ? defaultGradeIfAcquiring : null,
      updatedAt: updatedAt ?? DateTime.now().toUtc(),
    );
  }

  ItemOwnership copyWith({
    OwnershipStatus? status,
    int? quantity,
    ConditionGrade? conditionGrade,
    bool clearConditionGrade = false,
    int? purchasePriceMinor,
    bool clearPurchasePrice = false,
    String? purchaseCurrency,
    bool clearPurchaseCurrency = false,
    DateTime? acquiredAt,
    bool clearAcquiredAt = false,
    String? notes,
    bool clearNotes = false,
    String? userPhotoObversePath,
    bool clearUserPhotoObverse = false,
    String? userPhotoReversePath,
    bool clearUserPhotoReverse = false,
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
      purchaseCurrency: clearPurchaseCurrency
          ? null
          : (purchaseCurrency ?? this.purchaseCurrency),
      acquiredAt: clearAcquiredAt ? null : (acquiredAt ?? this.acquiredAt),
      notes: clearNotes ? null : (notes ?? this.notes),
      userPhotoObversePath: clearUserPhotoObverse
          ? null
          : (userPhotoObversePath ?? this.userPhotoObversePath),
      userPhotoReversePath: clearUserPhotoReverse
          ? null
          : (userPhotoReversePath ?? this.userPhotoReversePath),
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
      'userPhotoObversePath': userPhotoObversePath,
      'userPhotoReversePath': userPhotoReversePath,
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
        other.userPhotoObversePath == userPhotoObversePath &&
        other.userPhotoReversePath == userPhotoReversePath &&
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
    userPhotoObversePath,
    userPhotoReversePath,
    updatedAt,
  );
}
