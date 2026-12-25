import 'dart:ui';

import 'package:digital_archive/core/domain/module_scanner.dart';
import 'package:digital_archive/modules/euro_coins/data/euro_coins_repository.dart';
import 'package:digital_archive/modules/euro_coins/euro_coins_module.dart';
import 'package:digital_archive/modules/euro_coins/scanner/euro_coins_scanner.dart';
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

  test('scannerCapability exposes honest circular assisted-manual metadata',
      () async {
    final capability = module.scannerCapability;
    expect(capability.maskShape, ScanMaskShape.circular);
    expect(capability.supportsReversePhoto, isTrue);
    expect(capability.requiresReversePhoto, isFalse);
    expect(capability.noticeKey, AssistedStubEuroCoinsScanner.noticeKey);
    expect(capability.scanner.engineMode, ScannerEngineMode.assistedManual);

    final fieldIds = capability.assistedFields.map((f) => f.fieldId).toList();
    expect(fieldIds, ['issuer', 'denomination', 'issueType', 'year', 'mintmark']);

    final issuerField = capability.assistedFields.firstWhere(
      (f) => f.fieldId == 'issuer',
    );
    expect(issuerField.options, hasLength(24));

    await module.applySetting('require_reverse_photo', true);
    expect(module.scannerCapability.requiresReversePhoto, isTrue);
  });

  test('scan returns assistedManual result with no fabricated guesses',
      () async {
    const capture = ScanCaptureInput(
      obversePhotoPath: '/tmp/coin_obverse.jpg',
      reversePhotoPath: '/tmp/coin_reverse.jpg',
      activeLocale: Locale('it'),
    );

    final result = await module.scannerCapability.scanner.scan(capture);
    expect(result.engineMode, ScannerEngineMode.assistedManual);
    expect(result.isAutomaticMatch, isFalse);
    expect(result.statusMessageKey, 'euro.scanner.ml_inactive_notice');
    expect(result.candidates, isEmpty);
    expect(result.extractedFields, isEmpty);
    expect(result.capture.obversePhotoPath, '/tmp/coin_obverse.jpg');
    expect(result.capture.reversePhotoPath, '/tmp/coin_reverse.jpg');
  });

  test('findMatchingItems queries live catalog by assisted attributes',
      () async {
    final scanner = module.scannerCapability.scanner;

    final germanMintG = await scanner.findMatchingItems({
      'issuer': 'de',
      'denomination': '200',
      'issueType': 'circulation',
      'mintmark': 'G',
    });
    expect(germanMintG.map((e) => e.id).toList(), ['circ_de_200_g']);

    final graceKelly = await scanner.findMatchingItems(
      {
        'issuer': 'mc',
        'year': 2007,
        'issueType': 'commemorative_2eur',
      },
      searchText: 'Grace',
      locale: 'en',
    );
    expect(graceKelly.map((e) => e.id).toList(), ['comm_mc_2007_grace_kelly']);

    final cyprus2008 = await scanner.findMatchingItems({
      'issuer': 'cy',
      'denomination': 100,
      'year': '2008',
    });
    expect(cyprus2008.map((e) => e.id).toList(), ['circ_cy_100']);
  });
}
