import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'collection_item.dart';
import 'filter_spec.dart';

/// Shape of the guided viewfinder overlay shown by the reusable scanner screen.
enum ScanMaskShape {
  circular,
  rectangular,
  freeform,
}

/// Identifies the active recognition backend powering an [ObjectScanner].
enum ScannerEngineMode {
  assistedManual,
  localMl,
  remoteApi,
}

/// Captured photo pair passed from the scanner UI into an [ObjectScanner].
@immutable
class ScanCaptureInput {
  const ScanCaptureInput({
    required this.obversePhotoPath,
    this.reversePhotoPath,
    required this.activeLocale,
  });

  final String obversePhotoPath;
  final String? reversePhotoPath;
  final Locale activeLocale;
}

/// Single candidate match returned by an [ObjectScanner].
@immutable
class ScanCandidate {
  const ScanCandidate({
    required this.itemId,
    required this.titleKey,
    this.subtitleKey,
    this.descriptionKey,
    required this.confidence,
    this.extractedFields = const {},
  });

  final String itemId;
  final String titleKey;
  final String? subtitleKey;
  final String? descriptionKey;
  final double confidence;
  final Map<String, Object?> extractedFields;
}

/// Outcome of invoking [ObjectScanner.scan].
///
/// When [isAutomaticMatch] is `false` (e.g. [ScannerEngineMode.assistedManual]),
/// the UI presents a transparent notice and assisted field pickers without
/// pretending automatic ML recognition ran.
@immutable
class ScanResult {
  const ScanResult({
    required this.engineMode,
    required this.isAutomaticMatch,
    this.statusMessageKey,
    this.candidates = const [],
    this.extractedFields = const {},
    required this.capture,
  });

  final ScannerEngineMode engineMode;
  final bool isAutomaticMatch;
  final String? statusMessageKey;
  final List<ScanCandidate> candidates;
  final Map<String, Object?> extractedFields;
  final ScanCaptureInput capture;
}

/// Declarative definition of a field editable during assisted scan confirmation.
@immutable
class ScannerFieldSpec {
  const ScannerFieldSpec({
    required this.fieldId,
    required this.labelKey,
    this.options = const [],
    this.isRequired = false,
    this.isInteger = false,
  });

  final String fieldId;
  final String labelKey;
  final List<FilterOption> options;
  final bool isRequired;
  final bool isInteger;
}

/// Pluggable recognition engine implemented by modules supporting scanning.
abstract interface class ObjectScanner {
  ScannerEngineMode get engineMode;

  Future<ScanResult> scan(ScanCaptureInput input);

  Future<List<CollectionItem>> findMatchingItems(
    Map<String, Object?> fields, {
    String? searchText,
    String? locale,
    int limit = 12,
  });
}

/// Optional capability exposed by a [CollectionModule] to enable camera/gallery
/// scanning and assisted confirmation inside the domain-agnostic scanner flow.
@immutable
class ModuleScannerCapability {
  const ModuleScannerCapability({
    required this.scanner,
    this.maskShape = ScanMaskShape.freeform,
    this.supportsReversePhoto = true,
    this.requiresReversePhoto = false,
    this.assistedFields = const [],
    this.noticeKey,
  });

  final ObjectScanner scanner;
  final ScanMaskShape maskShape;
  final bool supportsReversePhoto;
  final bool requiresReversePhoto;
  final List<ScannerFieldSpec> assistedFields;
  final String? noticeKey;
}
