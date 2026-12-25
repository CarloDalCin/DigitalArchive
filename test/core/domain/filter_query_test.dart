import 'package:digital_archive/core/domain/collection_item.dart';
import 'package:digital_archive/core/domain/filter_spec.dart';
import 'package:digital_archive/core/domain/ownership_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const evaluator = FilterQueryEvaluator();

  final items = [
    CollectionItem(
      id: 'it_200_2004',
      moduleId: 'euro_coins',
      titleKey: 't.it_2004',
      categoryKey: 'c.it',
      categoryValue: 'it',
      fields: const {
        'issuer': 'it',
        'denomination': 200,
        'year': 2004,
        'issueType': 'commemorative_2eur',
      },
      ownership: ItemOwnership(
        status: OwnershipStatus.owned,
        quantity: 1,
        notes: 'Roma WFP',
        updatedAt: DateTime.utc(2026, 1, 1),
      ),
    ),
    CollectionItem(
      id: 'it_100_2002',
      moduleId: 'euro_coins',
      titleKey: 't.it_100',
      categoryKey: 'c.it',
      categoryValue: 'it',
      fields: const {
        'issuer': 'it',
        'denomination': 100,
        'year': 2002,
        'issueType': 'circulation',
      },
      ownership: ItemOwnership.empty(),
    ),
    CollectionItem(
      id: 'fr_200_2024',
      moduleId: 'euro_coins',
      titleKey: 't.fr_2024',
      categoryKey: 'c.fr',
      categoryValue: 'fr',
      fields: const {
        'issuer': 'fr',
        'denomination': 200,
        'year': 2024,
        'issueType': 'commemorative_2eur',
      },
      ownership: ItemOwnership(
        status: OwnershipStatus.duplicate,
        quantity: 3,
        updatedAt: DateTime.utc(2026, 1, 2),
      ),
    ),
    CollectionItem(
      id: 'de_50_2002',
      moduleId: 'euro_coins',
      titleKey: 't.de_50',
      categoryKey: 'c.de',
      categoryValue: 'de',
      fields: const {
        'issuer': 'de',
        'denomination': 50,
        'year': 2002,
        'issueType': 'circulation',
      },
      ownership: ItemOwnership.empty(),
    ),
  ];

  group('FilterQueryEvaluator', () {
    test('combines criteria with AND', () {
      const query = FilterQuery(
        combinator: FilterCombinator.and,
        criteria: [
          FilterCriterion(fieldId: 'issuer', values: {'it'}),
          FilterCriterion(fieldId: 'issueType', values: {'commemorative_2eur'}),
        ],
      );

      final result = evaluator.apply(items, query);
      expect(result.map((e) => e.id), ['it_200_2004']);
    });

    test('combines criteria with OR', () {
      const query = FilterQuery(
        combinator: FilterCombinator.or,
        criteria: [
          FilterCriterion(fieldId: 'issuer', values: {'fr'}),
          FilterCriterion(fieldId: 'denomination', values: {'50'}),
        ],
      );

      final result = evaluator.apply(items, query);
      expect(result.map((e) => e.id), ['fr_200_2024', 'de_50_2002']);
    });

    test('evaluates nested groups and integer ranges', () {
      const query = FilterQuery(
        combinator: FilterCombinator.and,
        criteria: [
          FilterCriterion(fieldId: 'year', minInt: 2003, maxInt: 2024),
        ],
        groups: [
          FilterGroup(
            combinator: FilterCombinator.or,
            criteria: [
              FilterCriterion(fieldId: 'issuer', values: {'it'}),
              FilterCriterion(fieldId: 'issuer', values: {'fr'}),
            ],
          ),
        ],
      );

      final result = evaluator.apply(items, query);
      expect(result.map((e) => e.id), ['it_200_2004', 'fr_200_2024']);
    });

    test('filters by ownership status and sorts ascending/descending', () {
      const asc = FilterQuery(
        ownershipStatuses: {OwnershipStatus.owned, OwnershipStatus.duplicate},
        sortBy: 'year',
        ascending: true,
      );
      expect(
        evaluator.apply(items, asc).map((e) => e.id),
        ['it_200_2004', 'fr_200_2024'],
      );

      const desc = FilterQuery(
        sortBy: 'denomination',
        ascending: false,
      );
      expect(
        evaluator.apply(items, desc).map((e) => e.id),
        ['fr_200_2024', 'it_200_2004', 'it_100_2002', 'de_50_2002'],
      );
    });
  });
}
