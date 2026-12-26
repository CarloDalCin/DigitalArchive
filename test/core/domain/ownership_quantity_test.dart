import 'package:digital_archive/core/domain/ownership_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OwnershipStatus.fromQuantity', () {
    test('derives missing, owned, and duplicate strictly from quantity', () {
      expect(OwnershipStatus.fromQuantity(-3), OwnershipStatus.missing);
      expect(OwnershipStatus.fromQuantity(0), OwnershipStatus.missing);
      expect(OwnershipStatus.fromQuantity(1), OwnershipStatus.owned);
      expect(OwnershipStatus.fromQuantity(2), OwnershipStatus.duplicate);
      expect(OwnershipStatus.fromQuantity(5), OwnershipStatus.duplicate);
    });
  });

  group('ItemOwnership quantity helpers', () {
    test('copyWithQuantity clamps negatives, updates status and seeds default grade only from 0', () {
      final base = ItemOwnership.empty();
      expect(base.isOwned, isFalse);
      expect(base.isDuplicate, isFalse);

      final clamped = base.copyWithQuantity(
        -2,
        defaultGradeIfAcquiring: ConditionGrade.circulated,
      );
      expect(clamped.quantity, 0);
      expect(clamped.status, OwnershipStatus.missing);
      expect(clamped.conditionGrade, isNull);

      final acquired = base.copyWithQuantity(
        1,
        defaultGradeIfAcquiring: ConditionGrade.circulated,
      );
      expect(acquired.quantity, 1);
      expect(acquired.status, OwnershipStatus.owned);
      expect(acquired.isOwned, isTrue);
      expect(acquired.isDuplicate, isFalse);
      expect(acquired.conditionGrade, ConditionGrade.circulated);

      final upgraded = acquired.copyWithQuantity(
        2,
        defaultGradeIfAcquiring: ConditionGrade.unc,
      );
      expect(upgraded.quantity, 2);
      expect(upgraded.status, OwnershipStatus.duplicate);
      expect(upgraded.isDuplicate, isTrue);
      // Preserves existing grade instead of overwriting.
      expect(upgraded.conditionGrade, ConditionGrade.circulated);
    });

    test('fromJson derives status from quantity when status is omitted', () {
      final missing = ItemOwnership.fromJson({'quantity': 0});
      expect(missing.status, OwnershipStatus.missing);

      final owned = ItemOwnership.fromJson({'quantity': 1});
      expect(owned.status, OwnershipStatus.owned);

      final dup = ItemOwnership.fromJson({'quantity': 3});
      expect(dup.status, OwnershipStatus.duplicate);
    });
  });
}
