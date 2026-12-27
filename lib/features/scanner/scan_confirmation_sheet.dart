import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/domain/collection_item.dart';
import '../../core/domain/collection_module.dart';
import '../../core/domain/module_scanner.dart';
import '../../core/domain/ownership_state.dart';
import '../../core/localization/module_localization.dart';
import '../../l10n/app_localizations.dart';

/// Shows an adaptive Material 3 / Cupertino confirmation sheet after scanning
/// or picking an item photo.
///
/// Returns the saved [CollectionItem] ID when confirmed, or `null` when
/// cancelled (or `'__retake__'` if the user requests retaking the photo).
Future<String?> showScanConfirmationSheet({
  required BuildContext context,
  required CollectionModule module,
  required ModuleScannerCapability capability,
  required ScanResult result,
  required FederatedLocalizer localizer,
  required Locale activeLocale,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showAdaptiveModalSheet<String>(
    context: context,
    title: l10n.scannerAssistedTitle,
    builder: (_) => _ScanConfirmationContent(
      module: module,
      capability: capability,
      result: result,
      localizer: localizer,
      activeLocale: activeLocale,
    ),
  );
}

class _ScanConfirmationContent extends ConsumerStatefulWidget {
  const _ScanConfirmationContent({
    required this.module,
    required this.capability,
    required this.result,
    required this.localizer,
    required this.activeLocale,
  });

  final CollectionModule module;
  final ModuleScannerCapability capability;
  final ScanResult result;
  final FederatedLocalizer localizer;
  final Locale activeLocale;

  @override
  ConsumerState<_ScanConfirmationContent> createState() =>
      _ScanConfirmationContentState();
}

class _ScanConfirmationContentState
    extends ConsumerState<_ScanConfirmationContent> {
  final Map<String, Object?> _selectedFields = {};
  final Map<String, TextEditingController> _intControllers = {};
  final TextEditingController _notesController = TextEditingController();

  List<CollectionItem> _matches = const [];
  CollectionItem? _selectedItem;
  bool _loadingMatches = true;
  bool _saving = false;
  bool _attachPhotos = true;

  ConditionGrade? _grade;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _grade = ref.read(defaultConditionProvider).grade;
    _selectedFields.addAll(widget.result.extractedFields);

    for (final field in widget.capability.assistedFields) {
      if (field.isInteger) {
        final initial = _selectedFields[field.fieldId];
        _intControllers[field.fieldId] = TextEditingController(
          text: initial != null ? '$initial' : '',
        );
      }
    }
    _refreshMatches();
  }

  @override
  void dispose() {
    for (final c in _intControllers.values) {
      c.dispose();
    }
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _refreshMatches() async {
    setState(() => _loadingMatches = true);
    try {
      final matches = await widget.capability.scanner.findMatchingItems(
        Map.of(_selectedFields),
        locale: widget.activeLocale.languageCode,
        limit: 12,
      );
      if (!mounted) return;
      CollectionItem? nextSelected = _selectedItem;
      if (nextSelected == null ||
          !matches.any((m) => m.id == nextSelected!.id)) {
        nextSelected = matches.length == 1 ? matches.first : null;
      }
      setState(() {
        _matches = matches;
        _selectedItem = nextSelected;
        _loadingMatches = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _matches = const [];
          _loadingMatches = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final secondary = adaptiveSecondaryTextColor(context);
    final loc = widget.localizer;
    final prov = widget.module.localization;
    final locale = widget.activeLocale;
    final capture = widget.result.capture;

    final noticeKey =
        widget.result.statusMessageKey ?? widget.capability.noticeKey;
    final noticeText = noticeKey != null
        ? loc.translate(prov, locale, noticeKey)
        : null;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: [
                if (!widget.result.isAutomaticMatch) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: adaptiveWarningContainerColor(context).withValues(
                        alpha: 0.45,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: adaptiveWarningForegroundColor(context)
                            .withValues(alpha: 0.30),
                        width: 0.8,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AdaptiveBadge(
                          label: l10n.scannerAssistedBadge,
                          color: adaptiveWarningContainerColor(context),
                          textColor: adaptiveWarningForegroundColor(context),
                        ),
                        if (noticeText != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            noticeText,
                            style: const TextStyle(fontSize: 13, height: 1.35),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    _PhotoThumbnail(
                      path: capture.obversePhotoPath,
                      label: l10n.detailObversePhoto,
                    ),
                    if (capture.reversePhotoPath != null) ...[
                      const SizedBox(width: 10),
                      _PhotoThumbnail(
                        path: capture.reversePhotoPath!,
                        label: l10n.detailReversePhoto,
                      ),
                    ],
                    const Spacer(),
                    AdaptiveButton(
                      label: l10n.scannerRetake,
                      variant: AdaptiveButtonVariant.text,
                      icon: Icons.refresh_outlined,
                      cupertinoIcon: CupertinoIcons.refresh,
                      onPressed: () =>
                          Navigator.of(context).pop('__retake__'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.scannerAssistedSubtitle,
                  style: TextStyle(fontSize: 13, color: secondary),
                ),
                for (final spec in widget.capability.assistedFields) ...[
                  const SizedBox(height: 12),
                  Text(
                    loc.translate(prov, locale, spec.labelKey),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: secondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (spec.isInteger)
                    AdaptiveTextField(
                      controller: _intControllers[spec.fieldId],
                      placeholder: 'e.g. 2002',
                      keyboardType: TextInputType.number,
                      onChanged: (raw) {
                        final parsed = int.tryParse(raw.trim());
                        if (parsed == null) {
                          _selectedFields.remove(spec.fieldId);
                        } else {
                          _selectedFields[spec.fieldId] = parsed;
                        }
                        _refreshMatches();
                      },
                    )
                  else
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final opt in spec.options) ...[
                            AdaptiveChip(
                              label: loc.translate(prov, locale, opt.labelKey),
                              selected: _selectedFields[spec.fieldId] == opt.value,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedFields[spec.fieldId] = opt.value;
                                  } else {
                                    _selectedFields.remove(spec.fieldId);
                                  }
                                });
                                _refreshMatches();
                              },
                            ),
                            const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 16),
                Text(
                  l10n.scannerMatchingItems,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: secondary,
                  ),
                ),
                const SizedBox(height: 8),
                if (_loadingMatches)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: AdaptiveProgressIndicator()),
                  )
                else if (_matches.isEmpty)
                  Text(
                    l10n.scannerNoMatches,
                    style: TextStyle(fontSize: 13, color: secondary),
                  )
                else
                  Column(
                    children: [
                      for (final item in _matches)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: _MatchOptionRow(
                            item: item,
                            isSelected: _selectedItem?.id == item.id,
                            title: loc.translate(prov, locale, item.titleKey),
                            subtitle: item.subtitleKey != null
                                ? loc.translate(prov, locale, item.subtitleKey!)
                                : '',
                            onTap: () => setState(() => _selectedItem = item),
                          ),
                        ),
                    ],
                  ),
                if (_selectedItem != null) ...[
                  const AdaptiveDivider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n.detailQuantity,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (_quantity >= 2)
                              AdaptiveBadge(
                                label: l10n.duplicateBadge(_quantity),
                                color: adaptiveDuplicateContainerColor(context),
                                textColor: adaptiveDuplicateForegroundColor(
                                  context,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AdaptiveIconButton(
                            icon: Icons.remove_circle_outline,
                            cupertinoIcon: CupertinoIcons.minus_circle,
                            onPressed: _quantity > 1
                                ? () => setState(() => _quantity--)
                                : null,
                          ),
                          SizedBox(
                            width: 30,
                            child: Text(
                              '$_quantity',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          AdaptiveIconButton(
                            icon: Icons.add_circle_outline,
                            cupertinoIcon: CupertinoIcons.plus_circle,
                            onPressed: () => setState(() => _quantity++),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final g in ConditionGrade.values) ...[
                          AdaptiveChip(
                            label: _shortGradeLabel(g, l10n),
                            selected: _grade == g,
                            onSelected: (selected) => setState(
                              () => _grade = selected ? g : null,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AdaptiveTextField(
                    controller: _notesController,
                    label: l10n.detailNotes,
                    placeholder: l10n.detailNotesHint,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.scannerAttachPhotos,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      AdaptiveSwitch(
                        value: _attachPhotos,
                        onChanged: (v) => setState(() => _attachPhotos = v),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const AdaptiveDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: AdaptiveButton(
                    label: l10n.cancel,
                    variant: AdaptiveButtonVariant.secondary,
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _saving
                      ? const Center(child: AdaptiveProgressIndicator())
                      : AdaptiveButton(
                          label: l10n.scannerAddToCatalog,
                          onPressed: _selectedItem == null
                              ? null
                              : () => _confirmSave(l10n),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSave(AppLocalizations l10n) async {
    final target = _selectedItem;
    if (target == null) return;

    setState(() => _saving = true);
    try {
      String? obversePath = target.ownership.userPhotoObversePath;
      String? reversePath = target.ownership.userPhotoReversePath;

      if (_attachPhotos) {
        final photoService = ref.read(photoStorageServiceProvider);
        final capture = widget.result.capture;
        if (File(capture.obversePhotoPath).existsSync()) {
          obversePath = await photoService.saveUserPhoto(
            moduleId: widget.module.metadata.id,
            itemId: target.id,
            side: 'obverse',
            sourcePath: capture.obversePhotoPath,
          );
        }
        if (capture.reversePhotoPath != null &&
            File(capture.reversePhotoPath!).existsSync()) {
          reversePath = await photoService.saveUserPhoto(
            moduleId: widget.module.metadata.id,
            itemId: target.id,
            side: 'reverse',
            sourcePath: capture.reversePhotoPath!,
          );
        }
      }

      final notes = _notesController.text.trim();
      final mergedNotes = notes.isNotEmpty ? notes : target.ownership.notes;

      final updated = target.ownership.copyWith(
        status: OwnershipStatus.fromQuantity(_quantity),
        quantity: _quantity,
        conditionGrade: _grade ?? target.ownership.conditionGrade,
        notes: mergedNotes,
        userPhotoObversePath: obversePath,
        userPhotoReversePath: reversePath,
        updatedAt: DateTime.now().toUtc(),
      );

      await widget.module.upsertOwnership(target.id, updated);
      if (mounted) {
        Navigator.of(context).pop(target.id);
      }
    } catch (e) {
      if (mounted) {
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _shortGradeLabel(ConditionGrade grade, AppLocalizations l10n) {
    return switch (grade) {
      ConditionGrade.circulated => l10n.gradeCirculated,
      ConditionGrade.proof => 'FS / Proof',
      ConditionGrade.unc => 'FDC / UNC',
      ConditionGrade.au => 'SPL+ / AU',
      ConditionGrade.xf => 'SPL / XF',
      ConditionGrade.vf => 'BB / VF',
      ConditionGrade.f => 'MB / F',
      ConditionGrade.vg => 'B / VG',
      ConditionGrade.g => 'D / G',
    };
  }
}

class _PhotoThumbnail extends StatelessWidget {
  const _PhotoThumbnail({
    required this.path,
    required this.label,
  });

  final String path;
  final String label;

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 64,
            height: 64,
            child: file.existsSync()
                ? Image.file(file, fit: BoxFit.cover)
                : ColoredBox(
                    color: adaptiveGroupedBackgroundColor(context),
                    child: Icon(
                      isCupertino(context)
                          ? CupertinoIcons.photo
                          : Icons.photo_outlined,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: adaptiveSecondaryTextColor(context),
          ),
        ),
      ],
    );
  }
}

class _MatchOptionRow extends StatelessWidget {
  const _MatchOptionRow({
    required this.item,
    required this.isSelected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final CollectionItem item;
  final bool isSelected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = adaptivePrimaryColor(context);
    final secondary = adaptiveSecondaryTextColor(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? primary.withValues(alpha: 0.12)
              : adaptiveSurfaceColor(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? primary : adaptiveSeparatorColor(context),
            width: isSelected ? 1.5 : 0.6,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: secondary),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              isCupertino(context)
                  ? (isSelected
                        ? CupertinoIcons.check_mark_circled_solid
                        : CupertinoIcons.circle)
                  : (isSelected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked),
              color: isSelected ? primary : secondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
