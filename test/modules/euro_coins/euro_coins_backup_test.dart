import 'package:digital_archive/core/domain/filter_spec.dart';
import 'package:digital_archive/core/domain/ownership_state.dart';
import 'package:digital_archive/modules/euro_coins/data/euro_coins_repository.dart';
import 'package:digital_archive/modules/euro_coins/euro_coins_module.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EuroCoinsRepository repository;
  late EuroCoinsModule module;

  setUp(() async {
    repository = EuroCoinsRepository();
    module = EuroCoinsModule(repository: repository);
    await module.initialize(executor: NativeDatabase.memory());
    await module.seedIfEmpty();
  });

  tearDown(() async {
    await module.dispose();
  });

  test('exportData -> resetUserData -> importData restores all user metadata',
      () async {
    final acquired1 = DateTime.utc(2025, 8, 12);
    final updated1 = DateTime.utc(2026, 2, 14, 9, 30);
    await module.upsertOwnership(
      'comm_it_2004_wfp',
      ItemOwnership(
        status: OwnershipStatus.owned,
        quantity: 1,
        conditionGrade: ConditionGrade.unc,
        purchasePriceMinor: 650,
        purchaseCurrency: 'EUR',
        acquiredAt: acquired1,
        notes: 'BackupNoteWfp',
        userPhotoObversePath: '/photos/wfp_obv.jpg',
        userPhotoReversePath: '/photos/wfp_rev.jpg',
        updatedAt: updated1,
      ),
    );

    final updated2 = DateTime.utc(2026, 3, 2, 18);
    await module.upsertOwnership(
      'circ_de_200_j',
      ItemOwnership(
        status: OwnershipStatus.duplicate,
        quantity: 3,
        conditionGrade: ConditionGrade.xf,
        purchasePriceMinor: 890,
        purchaseCurrency: 'CHF',
        notes: 'HamburgMintBackup',
        userPhotoObversePath: '/photos/de_j_obv.jpg',
        updatedAt: updated2,
      ),
    );

    final exported = await module.exportData();
    expect(exported['module'], 'euro_coins');
    expect((exported['ownerships'] as List), hasLength(2));

    await module.resetUserData();
    expect((await module.getStats()).possessedItems, 0);
    expect(
      await module.queryItems(const FilterQuery(searchText: 'BackupNoteWfp')),
      isEmpty,
    );

    final result = await module.importData(exported);
    expect(result.importedCount, 2);
    expect(result.updatedCount, 0);
    expect(result.skippedCount, 0);
    expect(result.warnings, isEmpty);

    final wfp = await module.getItemById('comm_it_2004_wfp');
    expect(wfp!.ownership.status, OwnershipStatus.owned);
    expect(wfp.ownership.quantity, 1);
    expect(wfp.ownership.conditionGrade, ConditionGrade.unc);
    expect(wfp.ownership.purchasePriceMinor, 650);
    expect(wfp.ownership.purchaseCurrency, 'EUR');
    expect(wfp.ownership.acquiredAt, acquired1);
    expect(wfp.ownership.notes, 'BackupNoteWfp');
    expect(wfp.ownership.userPhotoObversePath, '/photos/wfp_obv.jpg');
    expect(wfp.ownership.userPhotoReversePath, '/photos/wfp_rev.jpg');
    expect(wfp.ownership.updatedAt, updated1);

    final deJ = await module.getItemById('circ_de_200_j');
    expect(deJ!.ownership.status, OwnershipStatus.duplicate);
    expect(deJ.ownership.quantity, 3);
    expect(deJ.ownership.conditionGrade, ConditionGrade.xf);
    expect(deJ.ownership.purchasePriceMinor, 890);
    expect(deJ.ownership.purchaseCurrency, 'CHF');
    expect(deJ.ownership.notes, 'HamburgMintBackup');
    expect(deJ.ownership.userPhotoObversePath, '/photos/de_j_obv.jpg');
    expect(deJ.ownership.userPhotoReversePath, isNull);
    expect(deJ.ownership.updatedAt, updated2);

    // Restored notes must be immediately searchable in FTS5.
    final noteSearch = await module.queryItems(
      const FilterQuery(searchText: 'BackupNoteWfp'),
    );
    expect(noteSearch.map((e) => e.id).toList(), ['comm_it_2004_wfp']);
  });

  test('importData skips unknown item IDs with warning and supports merge modes',
      () async {
    await module.upsertOwnership(
      'circ_fr_100',
      ItemOwnership(
        status: OwnershipStatus.owned,
        quantity: 1,
        notes: 'Existing item',
        updatedAt: DateTime.utc(2026, 1, 1),
      ),
    );

    final mergePayload = {
      'module': 'euro_coins',
      'ownerships': [
        {
          'itemId': 'circ_fr_100',
          'status': 'duplicate',
          'quantity': 2,
          'updatedAt': DateTime.utc(2026, 4, 1).millisecondsSinceEpoch,
        },
        {
          'itemId': 'comm_xx_9999_unknown',
          'status': 'owned',
          'quantity': 1,
          'updatedAt': DateTime.utc(2026, 4, 1).millisecondsSinceEpoch,
        },
        {
          'itemId': 'circ_cy_200',
          'status': 'owned',
          'quantity': 1,
          'purchaseCurrency': 'GBP',
          'updatedAt': DateTime.utc(2026, 4, 1).millisecondsSinceEpoch,
        },
      ],
    };

    final mergeResult = await module.importData(mergePayload, merge: true);
    expect(mergeResult.importedCount, 1);
    expect(mergeResult.updatedCount, 1);
    expect(mergeResult.skippedCount, 1);
    expect(mergeResult.warnings, hasLength(1));
    expect(mergeResult.warnings.first, contains('comm_xx_9999_unknown'));

    expect((await module.getItemById('circ_fr_100'))!.ownership.quantity, 2);
    expect(
      (await module.getItemById('circ_cy_200'))!.ownership.purchaseCurrency,
      'GBP',
    );

    // Replace mode clears unrelated existing items.
    final replaceResult = await module.importData(
      {
        'module': 'euro_coins',
        'items': [
          {
            'id': 'circ_mt_50',
            'ownership': {
              'status': 'owned',
              'quantity': 1,
              'purchaseCurrency': 'USD',
              'updatedAt': DateTime.utc(2026, 5, 1).millisecondsSinceEpoch,
            },
          },
        ],
      },
      merge: false,
    );
    expect(replaceResult.importedCount, 1);
    expect(replaceResult.updatedCount, 0);
    expect(replaceResult.skippedCount, 0);
    expect(
      (await module.getItemById('circ_fr_100'))!.ownership.status,
      OwnershipStatus.missing,
    );
    expect(
      (await module.getItemById('circ_mt_50'))!.ownership.purchaseCurrency,
      'USD',
    );
  });
}
