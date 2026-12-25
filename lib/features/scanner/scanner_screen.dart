import 'dart:io';

import 'package:camera/camera.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/domain/module_scanner.dart';
import '../../l10n/app_localizations.dart';
import 'scan_confirmation_sheet.dart';
import 'scanner_overlay.dart';

/// Reusable, domain-agnostic scanner screen supporting live camera preview with
/// guided overlay masks, optional/required obverse+reverse capture, gallery
/// fallback, and handoff to [showScanConfirmationSheet].
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({
    super.key,
    required this.moduleId,
  });

  final String moduleId;

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  CameraController? _cameraController;
  bool _cameraReady = false;
  bool _cameraFailed = false;
  bool _capturing = false;

  String? _obversePath;
  String? _reversePath;
  bool _capturingReverse = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _cameraFailed = true);
        return;
      }
      final preferred = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        preferred,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _cameraReady = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _cameraFailed = true;
          _cameraReady = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final module = ref.watch(moduleRegistryProvider).getModule(widget.moduleId);
    final capability = module?.scannerCapability;

    if (module == null || capability == null) {
      return AdaptivePageScaffold(
        title: l10n.scannerTitle,
        body: Center(child: Text(l10n.errorGeneric)),
      );
    }

    final stepLabel = _capturingReverse
        ? (capability.requiresReversePhoto
              ? l10n.scannerStepReverseRequired
              : l10n.scannerStepReverse)
        : l10n.scannerStepObverse;

    return AdaptivePageScaffold(
      title: l10n.scannerTitle,
      body: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(16),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_cameraReady && _cameraController != null)
                    CameraPreview(_cameraController!)
                  else
                    _CameraFallbackView(
                      failed: _cameraFailed,
                      message: l10n.scannerCameraUnavailable,
                    ),
                  ScannerOverlay(
                    maskShape: capability.maskShape,
                    label: stepLabel,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_obversePath != null || _reversePath != null) ...[
                  Row(
                    children: [
                      if (_obversePath != null)
                        _CapturedChip(
                          path: _obversePath!,
                          label: l10n.detailObversePhoto,
                          onClear: () => setState(() {
                            _obversePath = null;
                            _capturingReverse = false;
                          }),
                        ),
                      if (_reversePath != null) ...[
                        const SizedBox(width: 8),
                        _CapturedChip(
                          path: _reversePath!,
                          label: l10n.detailReversePhoto,
                          onClear: () => setState(() => _reversePath = null),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  children: [
                    Expanded(
                      child: AdaptiveButton(
                        label: l10n.scannerPickGallery,
                        variant: AdaptiveButtonVariant.secondary,
                        icon: Icons.photo_library_outlined,
                        cupertinoIcon: CupertinoIcons.photo,
                        onPressed: _capturing ? null : _pickFromGallery,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AdaptiveButton(
                        label: l10n.scannerTakePhoto,
                        icon: Icons.camera_alt_outlined,
                        cupertinoIcon: CupertinoIcons.camera,
                        onPressed: (_capturing || !_cameraReady)
                            ? null
                            : _captureFromCamera,
                      ),
                    ),
                  ],
                ),
                if (_obversePath != null && capability.supportsReversePhoto) ...[
                  const SizedBox(height: 8),
                  if (!capability.requiresReversePhoto || _reversePath != null)
                    SizedBox(
                      width: double.infinity,
                      child: AdaptiveButton(
                        label: _reversePath == null
                            ? l10n.scannerSkipReverse
                            : l10n.scannerContinue,
                        variant: AdaptiveButtonVariant.text,
                        onPressed: _capturing ? null : _proceedToConfirmation,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _captureFromCamera() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;

    setState(() => _capturing = true);
    try {
      final shot = await controller.takePicture();
      await _handleCapturedPath(shot.path);
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  Future<void> _pickFromGallery() async {
    setState(() => _capturing = true);
    try {
      final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        await _handleCapturedPath(picked.path);
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  Future<void> _handleCapturedPath(String path) async {
    final module = ref.read(moduleRegistryProvider).getModule(widget.moduleId);
    final capability = module?.scannerCapability;
    if (capability == null || !mounted) return;

    if (!_capturingReverse) {
      setState(() {
        _obversePath = path;
        if (capability.supportsReversePhoto) {
          _capturingReverse = true;
        }
      });
      if (!capability.supportsReversePhoto) {
        await _proceedToConfirmation();
      }
    } else {
      setState(() => _reversePath = path);
      await _proceedToConfirmation();
    }
  }

  Future<void> _proceedToConfirmation() async {
    final obverse = _obversePath;
    final module = ref.read(moduleRegistryProvider).getModule(widget.moduleId);
    final capability = module?.scannerCapability;
    if (obverse == null || module == null || capability == null || !mounted) {
      return;
    }

    final activeLocale = Localizations.localeOf(context);
    final localizer = ref.read(federatedLocalizerProvider);
    final l10n = AppLocalizations.of(context)!;

    final result = await capability.scanner.scan(
      ScanCaptureInput(
        obversePhotoPath: obverse,
        reversePhotoPath: _reversePath,
        activeLocale: activeLocale,
      ),
    );
    if (!mounted) return;

    final outcome = await showScanConfirmationSheet(
      context: context,
      module: module,
      capability: capability,
      result: result,
      localizer: localizer,
      activeLocale: activeLocale,
    );

    if (!mounted) return;
    if (outcome == '__retake__') {
      setState(() {
        _obversePath = null;
        _reversePath = null;
        _capturingReverse = false;
      });
    } else if (outcome != null) {
      showAdaptiveFeedbackBanner(context, l10n.scannerSavedToCatalog);
      Navigator.of(context).pop(outcome);
    }
  }
}

class _CameraFallbackView extends StatelessWidget {
  const _CameraFallbackView({
    required this.failed,
    required this.message,
  });

  final bool failed;
  final String message;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF111827),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: failed
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      CupertinoIcons.camera,
                      color: CupertinoColors.white,
                      size: 42,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: CupertinoColors.white,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ],
                )
              : const AdaptiveProgressIndicator(color: CupertinoColors.white),
        ),
      ),
    );
  }
}

class _CapturedChip extends StatelessWidget {
  const _CapturedChip({
    required this.path,
    required this.label,
    required this.onClear,
  });

  final String path;
  final String label;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
      decoration: BoxDecoration(
        color: adaptiveSurfaceColor(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: adaptiveSeparatorColor(context), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: 28,
              height: 28,
              child: file.existsSync()
                  ? Image.file(file, fit: BoxFit.cover)
                  : const Icon(CupertinoIcons.photo, size: 16),
            ),
          ),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onClear,
            child: Icon(
              isCupertino(context) ? CupertinoIcons.xmark_circle_fill : Icons.close,
              size: 16,
              color: adaptiveSecondaryTextColor(context),
            ),
          ),
        ],
      ),
    );
  }
}
