import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/domain/collection_item.dart';
import '../../core/domain/collection_module.dart';
import '../../core/domain/field_schema.dart';
import '../../core/domain/ownership_state.dart';
import '../../l10n/app_localizations.dart';

/// Domain-agnostic item detail screen with grouped schema attributes, separated
/// Reference Media vs User Photos cards, and full ownership tracking.
class ItemDetailScreen extends ConsumerStatefulWidget {
  const ItemDetailScreen({
    super.key,
    required this.moduleId,
    required this.itemId,
  });

  final String moduleId;
  final String itemId;

  @override
  ConsumerState<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends ConsumerState<ItemDetailScreen> {
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  CollectionItem? _item;
  bool _loading = true;
  bool _saving = false;
  bool _detailsExpanded = false;

  ConditionGrade? _grade;
  int _quantity = 0;
  DateTime? _acquiredAt;
  String? _userObversePath;
  String? _userReversePath;

  @override
  void initState() {
    super.initState();
    _loadItem();
  }

  @override
  void dispose() {
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadItem() async {
    final module = ref.read(moduleRegistryProvider).getModule(widget.moduleId);
    final item = await module?.getItemById(widget.itemId);
    if (!mounted) return;
    if (item != null) {
      _grade = item.ownership.conditionGrade;
      _quantity = item.ownership.quantity;
      _acquiredAt = item.ownership.acquiredAt;
      _userObversePath = item.ownership.userPhotoObversePath;
      _userReversePath = item.ownership.userPhotoReversePath;
      if (item.ownership.purchasePriceMinor != null) {
        _priceController.text =
            (item.ownership.purchasePriceMinor! / 100.0).toStringAsFixed(2);
      }
      _notesController.text = item.ownership.notes ?? '';
      _detailsExpanded =
          item.ownership.hasUserPhotos ||
          item.ownership.purchasePriceMinor != null ||
          item.ownership.acquiredAt != null ||
          (item.ownership.notes != null &&
              item.ownership.notes!.trim().isNotEmpty);
    }
    setState(() {
      _item = item;
      _loading = false;
    });
  }

  void _applyQuantity(int nextQuantity) {
    final clamped = nextQuantity < 0 ? 0 : nextQuantity;
    if (_quantity <= 0 && clamped > 0 && _grade == null) {
      _grade = ref.read(defaultConditionProvider).grade;
    }
    _quantity = clamped;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeLocale = Localizations.localeOf(context);
    final module = ref.watch(moduleRegistryProvider).getModule(widget.moduleId);
    final localizer = ref.watch(federatedLocalizerProvider);
    final previewCache = ref.watch(previewImageCacheServiceProvider);
    final previewPolicy = ref.watch(previewDownloadPolicyProvider);
    final defaultCurrency = ref.watch(defaultCurrencyProvider);

    if (_loading) {
      return AdaptivePageScaffold(
        title: l10n.detailTitle,
        body: const Center(child: AdaptiveProgressIndicator()),
      );
    }

    final item = _item;
    if (module == null || item == null) {
      return AdaptivePageScaffold(
        title: l10n.detailTitle,
        body: Center(child: Text(l10n.errorGeneric)),
      );
    }

    final title = localizer.translate(
      module.localization,
      activeLocale,
      item.titleKey,
    );
    final description = item.descriptionKey != null
        ? localizer.translate(
            module.localization,
            activeLocale,
            item.descriptionKey!,
          )
        : null;
    final secondary = adaptiveSecondaryTextColor(context);
    final currencyCode =
        item.ownership.purchaseCurrency ?? defaultCurrency.code;
    final priceLabel = l10n.detailPurchasePriceWithCurrency(currencyCode);
    final primaryBadgeLabel = _resolvePrimaryBadge(
      module,
      item,
      localizer,
      activeLocale,
    );
    final badges = _collectBadgeLabels(module, item, localizer, activeLocale);

    return AdaptivePageScaffold(
      title: l10n.detailTitle,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          // --- Level 1: Essential Header + Official Preview ---
          AdaptiveCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.isDeprecated) ...[
                  AdaptiveBadge(
                    label: l10n.detailDeprecatedBadge,
                    color: adaptiveWarningContainerColor(context),
                    textColor: adaptiveWarningForegroundColor(context),
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReferencePreviewImage(
                      moduleId: module.metadata.id,
                      media: item.referenceMedia,
                      cacheService: previewCache,
                      policy: previewPolicy,
                      size: 76,
                      placeholderLabel: primaryBadgeLabel,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (item.subtitleKey != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              localizer.translate(
                                module.localization,
                                activeLocale,
                                item.subtitleKey!,
                              ),
                              style: TextStyle(fontSize: 14, color: secondary),
                            ),
                          ],
                          if (badges.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final badge in badges)
                                  AdaptiveBadge(label: badge),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if (description != null && description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    description,
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                ],
                if (item.referenceMedia.attribution != null &&
                    item.referenceMedia.attribution!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    item.referenceMedia.attribution!,
                    style: TextStyle(fontSize: 11, color: secondary),
                  ),
                ],
              ],
            ),
          ),

          // --- Level 1: Unified Ownership (derived from quantity) ---
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Text(
              l10n.detailOwnershipSection,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: secondary,
              ),
            ),
          ),
          AdaptiveCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            l10n.detailOwnedToggle,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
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
                    AdaptiveSwitch(
                      value: _quantity > 0,
                      onChanged: (owned) => setState(() {
                        _applyQuantity(owned ? (_quantity < 1 ? 1 : _quantity) : 0);
                      }),
                    ),
                  ],
                ),
                const AdaptiveDivider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.detailQuantity,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AdaptiveIconButton(
                          icon: Icons.remove_circle_outline,
                          cupertinoIcon: CupertinoIcons.minus_circle,
                          onPressed: _quantity > 0
                              ? () => setState(() => _applyQuantity(_quantity - 1))
                              : null,
                        ),
                        SizedBox(
                          width: 36,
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
                          onPressed: () =>
                              setState(() => _applyQuantity(_quantity + 1)),
                        ),
                      ],
                    ),
                  ],
                ),
                if (_quantity >= 1) ...[
                  const AdaptiveDivider(height: 20),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _pickGrade(context, l10n),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.detailCondition,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            _gradeLabel(_grade, l10n),
                            style: TextStyle(fontSize: 14, color: secondary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // --- Level 2: Collapsible "More details" ---
          AdaptiveCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      setState(() => _detailsExpanded = !_detailsExpanded),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.detailMoreDetails,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Icon(
                        isCupertino(context)
                            ? (_detailsExpanded
                                  ? CupertinoIcons.chevron_up
                                  : CupertinoIcons.chevron_down)
                            : (_detailsExpanded
                                  ? Icons.expand_less
                                  : Icons.expand_more),
                        color: secondary,
                        size: 20,
                      ),
                    ],
                  ),
                ),
                if (_detailsExpanded) ...[
                  const AdaptiveDivider(height: 20),
                  Text(
                    l10n.detailUserPhotosSection,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _UserPhotoSlot(
                          label: l10n.detailObversePhoto,
                          path: _userObversePath,
                          addLabel: l10n.detailAddPhoto,
                          removeLabel: l10n.detailRemovePhoto,
                          onAdd: () =>
                              _pickAndAttachPhoto('obverse', module, item, l10n),
                          onRemove: _userObversePath == null
                              ? null
                              : () =>
                                    _removePhoto('obverse', module, item, l10n),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _UserPhotoSlot(
                          label: l10n.detailReversePhoto,
                          path: _userReversePath,
                          addLabel: l10n.detailAddPhoto,
                          removeLabel: l10n.detailRemovePhoto,
                          onAdd: () =>
                              _pickAndAttachPhoto('reverse', module, item, l10n),
                          onRemove: _userReversePath == null
                              ? null
                              : () =>
                                    _removePhoto('reverse', module, item, l10n),
                        ),
                      ),
                    ],
                  ),
                  const AdaptiveDivider(height: 20),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _pickDate(context, l10n),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.detailAcquiredDate,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          _acquiredAt == null
                              ? l10n.detailAcquiredDateNone
                              : DateFormat.yMMMd(
                                  activeLocale.toString(),
                                ).format(_acquiredAt!),
                          style: TextStyle(fontSize: 14, color: secondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdaptiveTextField(
                    controller: _priceController,
                    label: priceLabel,
                    placeholder: l10n.detailPurchasePriceHint,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdaptiveTextField(
                    controller: _notesController,
                    label: l10n.detailNotes,
                    placeholder: l10n.detailNotesHint,
                    minLines: 2,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 12),
                  ..._buildAttributeRowsInCard(
                    module,
                    item,
                    l10n,
                    activeLocale,
                    secondary,
                  ),
                ],
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: SizedBox(
              width: double.infinity,
              child: _saving
                  ? const Center(child: AdaptiveProgressIndicator())
                  : AdaptiveButton(
                      label: l10n.detailSave,
                      icon: Icons.save_outlined,
                      cupertinoIcon: CupertinoIcons.check_mark,
                      onPressed: () => _save(context, module, item, l10n),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  String? _resolvePrimaryBadge(
    CollectionModule module,
    CollectionItem item,
    dynamic localizer,
    Locale activeLocale,
  ) {
    for (final field in module.fieldSchema) {
      if (!field.isBadge) continue;
      final raw = item.fields[field.id];
      if (raw == null) continue;
      final str = raw.toString();
      if (field.isLocalizable || item.localizableFieldKeys.contains(field.id)) {
        return localizer.translate(module.localization, activeLocale, str)
            as String;
      }
      return str;
    }
    return null;
  }

  List<String> _collectBadgeLabels(
    CollectionModule module,
    CollectionItem item,
    dynamic localizer,
    Locale activeLocale,
  ) {
    final labels = <String>[];
    for (final field in module.fieldSchema) {
      if (!field.isBadge) continue;
      final raw = item.fields[field.id];
      if (raw == null || raw.toString().isEmpty) continue;
      final str = raw.toString();
      final text =
          (field.isLocalizable || item.localizableFieldKeys.contains(field.id))
          ? localizer.translate(module.localization, activeLocale, str)
                as String
          : str;
      if (text.isNotEmpty) labels.add(text);
    }
    return labels;
  }

  List<Widget> _buildAttributeRowsInCard(
    CollectionModule module,
    CollectionItem item,
    AppLocalizations l10n,
    Locale activeLocale,
    Color secondary,
  ) {
    final localizer = ref.watch(federatedLocalizerProvider);
    final rows = <Widget>[];
    for (final FieldDefinition field in module.fieldSchema) {
      if (!field.showInDetail) continue;
      final raw = item.fields[field.id];
      if (raw == null || raw.toString().isEmpty) continue;
      final valueText =
          (field.isLocalizable || item.localizableFieldKeys.contains(field.id))
          ? localizer.translate(
              module.localization,
              activeLocale,
              raw.toString(),
            )
          : raw.toString();
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  localizer.translate(
                    module.localization,
                    activeLocale,
                    field.labelKey,
                  ),
                  style: TextStyle(fontSize: 13, color: secondary),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  valueText,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (rows.isEmpty) return const [];
    return [
      const AdaptiveDivider(height: 16),
      Text(
        l10n.detailAttributes,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 6),
      ...rows,
    ];
  }

  Future<void> _pickAndAttachPhoto(
    String side,
    CollectionModule module,
    CollectionItem item,
    AppLocalizations l10n,
  ) async {
    try {
      final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      final savedPath = await ref
          .read(photoStorageServiceProvider)
          .saveUserPhoto(
            moduleId: module.metadata.id,
            itemId: item.id,
            side: side,
            sourcePath: picked.path,
          );
      if (!mounted) return;
      setState(() {
        if (side == 'obverse') {
          _userObversePath = savedPath;
        } else {
          _userReversePath = savedPath;
        }
      });
      await _persistCurrentOwnership(module, item);
      if (mounted) {
        showAdaptiveFeedbackBanner(context, l10n.detailPhotoSaved);
      }
    } catch (e) {
      if (mounted) {
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    }
  }

  Future<void> _removePhoto(
    String side,
    CollectionModule module,
    CollectionItem item,
    AppLocalizations l10n,
  ) async {
    final targetPath = side == 'obverse' ? _userObversePath : _userReversePath;
    await ref.read(photoStorageServiceProvider).deletePhoto(targetPath);
    if (!mounted) return;
    setState(() {
      if (side == 'obverse') {
        _userObversePath = null;
      } else {
        _userReversePath = null;
      }
    });
    await _persistCurrentOwnership(module, item);
    if (mounted) {
      showAdaptiveFeedbackBanner(context, l10n.detailPhotoRemoved);
    }
  }

  Future<void> _pickGrade(BuildContext context, AppLocalizations l10n) async {
    final picked = await showAdaptiveModalSheet<(ConditionGrade?,)>(
      context: context,
      title: l10n.detailCondition,
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        children: [
          AdaptiveListTile(
            title: Text(l10n.gradeUnspecified),
            onTap: () => Navigator.of(sheetContext).pop((null,)),
          ),
          for (final g in ConditionGrade.values)
            AdaptiveListTile(
              title: Text(_gradeLabel(g, l10n)),
              onTap: () => Navigator.of(sheetContext).pop((g,)),
            ),
        ],
      ),
    );
    if (picked != null && mounted) {
      setState(() => _grade = picked.$1);
    }
  }

  Future<void> _pickDate(BuildContext context, AppLocalizations l10n) async {
    final picked = await showAdaptiveDatePicker(
      context: context,
      initialDate: _acquiredAt ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      doneLabel: l10n.confirm,
      cancelLabel: l10n.cancel,
    );
    if (picked != null && mounted) {
      setState(() => _acquiredAt = picked);
    }
  }

  Future<void> _persistCurrentOwnership(
    CollectionModule module,
    CollectionItem item,
  ) async {
    final rawPrice = _priceController.text.trim().replaceAll(',', '.');
    final parsedPrice = double.tryParse(rawPrice);
    final priceMinor = parsedPrice != null ? (parsedPrice * 100).round() : null;
    final notes = _notesController.text.trim();
    final defaultCurrency = ref.read(defaultCurrencyProvider);

    final updated = ItemOwnership(
      status: OwnershipStatus.fromQuantity(_quantity),
      quantity: _quantity,
      conditionGrade: _grade,
      purchasePriceMinor: priceMinor,
      purchaseCurrency:
          item.ownership.purchaseCurrency ?? defaultCurrency.code,
      acquiredAt: _acquiredAt,
      notes: notes.isEmpty ? null : notes,
      userPhotoObversePath: _userObversePath,
      userPhotoReversePath: _userReversePath,
      updatedAt: DateTime.now().toUtc(),
    );

    await module.upsertOwnership(item.id, updated);
    if (mounted) {
      setState(() => _item = item.copyWith(ownership: updated));
    }
  }

  Future<void> _save(
    BuildContext context,
    CollectionModule module,
    CollectionItem item,
    AppLocalizations l10n,
  ) async {
    setState(() => _saving = true);
    try {
      await _persistCurrentOwnership(module, item);
      if (context.mounted) {
        showAdaptiveFeedbackBanner(context, l10n.detailSaved);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _gradeLabel(ConditionGrade? grade, AppLocalizations l10n) {
    return switch (grade) {
      ConditionGrade.proof => l10n.gradeProof,
      ConditionGrade.unc => l10n.gradeUnc,
      ConditionGrade.au => l10n.gradeAu,
      ConditionGrade.xf => l10n.gradeXf,
      ConditionGrade.vf => l10n.gradeVf,
      ConditionGrade.f => l10n.gradeF,
      ConditionGrade.vg => l10n.gradeVg,
      ConditionGrade.g => l10n.gradeG,
      ConditionGrade.circulated => l10n.gradeCirculated,
      null => l10n.gradeUnspecified,
    };
  }
}

class _UserPhotoSlot extends StatelessWidget {
  const _UserPhotoSlot({
    required this.label,
    required this.path,
    required this.addLabel,
    required this.removeLabel,
    required this.onAdd,
    this.onRemove,
  });

  final String label;
  final String? path;
  final String addLabel;
  final String removeLabel;
  final VoidCallback onAdd;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final file = path != null && path!.isNotEmpty ? File(path!) : null;
    final exists = file != null && file.existsSync();
    final secondary = adaptiveSecondaryTextColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: secondary),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 110,
            color: adaptiveGroupedBackgroundColor(context),
            child: exists
                ? Image.file(file, fit: BoxFit.cover)
                : Center(
                    child: Icon(
                      isCupertino(context)
                          ? CupertinoIcons.camera
                          : Icons.add_a_photo_outlined,
                      color: secondary,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AdaptiveButton(
              label: addLabel,
              variant: AdaptiveButtonVariant.text,
              onPressed: onAdd,
            ),
            if (onRemove != null)
              AdaptiveButton(
                label: removeLabel,
                variant: AdaptiveButtonVariant.text,
                onPressed: onRemove,
              ),
          ],
        ),
      ],
    );
  }
}
