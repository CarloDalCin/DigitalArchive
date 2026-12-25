import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/domain/collection_item.dart';
import '../../core/domain/collection_module.dart';
import '../../core/domain/field_schema.dart';
import '../../core/domain/ownership_state.dart';
import '../../l10n/app_localizations.dart';

/// Domain-agnostic item detail screen rendering dynamic schema attributes and
/// full ownership tracking (status, grade, quantity, price, acquired date, notes).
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

  CollectionItem? _item;
  bool _loading = true;
  bool _saving = false;

  OwnershipStatus _status = OwnershipStatus.missing;
  ConditionGrade? _grade;
  int _quantity = 0;
  DateTime? _acquiredAt;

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
      _status = item.ownership.status;
      _grade = item.ownership.conditionGrade;
      _quantity = item.ownership.quantity;
      _acquiredAt = item.ownership.acquiredAt;
      if (item.ownership.purchasePriceMinor != null) {
        _priceController.text =
            (item.ownership.purchasePriceMinor! / 100.0).toStringAsFixed(2);
      }
      _notesController.text = item.ownership.notes ?? '';
    }
    setState(() {
      _item = item;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeLocale = Localizations.localeOf(context);
    final module = ref.watch(moduleRegistryProvider).getModule(widget.moduleId);
    final localizer = ref.watch(federatedLocalizerProvider);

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

    return AdaptivePageScaffold(
      title: l10n.detailTitle,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          AdaptiveCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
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
                if (description != null && description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    description,
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                ],
              ],
            ),
          ),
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
                AdaptiveSegmentedControl<OwnershipStatus>(
                  segments: {
                    OwnershipStatus.missing: l10n.ownershipMissing,
                    OwnershipStatus.owned: l10n.ownershipOwned,
                    OwnershipStatus.duplicate: l10n.ownershipDuplicate,
                  },
                  selected: _status,
                  onChanged: (next) {
                    setState(() {
                      _status = next;
                      switch (next) {
                        case OwnershipStatus.missing:
                          _quantity = 0;
                        case OwnershipStatus.owned:
                          if (_quantity < 1) _quantity = 1;
                        case OwnershipStatus.duplicate:
                          if (_quantity < 2) _quantity = 2;
                      }
                    });
                  },
                ),
                const SizedBox(height: 14),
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
                              ? () => setState(() {
                                    _quantity--;
                                    if (_quantity == 0) {
                                      _status = OwnershipStatus.missing;
                                    } else if (_quantity == 1) {
                                      _status = OwnershipStatus.owned;
                                    }
                                  })
                              : null,
                        ),
                        SizedBox(
                          width: 34,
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
                          onPressed: () => setState(() {
                            _quantity++;
                            if (_quantity == 1) {
                              _status = OwnershipStatus.owned;
                            } else if (_quantity >= 2) {
                              _status = OwnershipStatus.duplicate;
                            }
                          }),
                        ),
                      ],
                    ),
                  ],
                ),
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
                            : DateFormat.yMMMd(activeLocale.toString())
                                .format(_acquiredAt!),
                        style: TextStyle(fontSize: 14, color: secondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AdaptiveTextField(
                  controller: _priceController,
                  label: l10n.detailPurchasePrice,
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
                const SizedBox(height: 16),
                SizedBox(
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
              ],
            ),
          ),
          _buildAttributesSection(module, item, l10n, activeLocale),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildAttributesSection(
    CollectionModule module,
    CollectionItem item,
    AppLocalizations l10n,
    Locale activeLocale,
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
        AdaptiveListTile(
          title: Text(
            localizer.translate(module.localization, activeLocale, field.labelKey),
          ),
          additionalInfo: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 190),
            child: Text(
              valueText,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );
    }

    if (rows.isEmpty) return const SizedBox.shrink();
    return AdaptiveListSection(
      header: l10n.detailAttributes,
      children: rows,
    );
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
      firstDate: DateTime(1999),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      doneLabel: l10n.confirm,
      cancelLabel: l10n.cancel,
    );
    if (picked != null && mounted) {
      setState(() => _acquiredAt = picked);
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
      final rawPrice = _priceController.text.trim().replaceAll(',', '.');
      final parsedPrice = double.tryParse(rawPrice);
      final priceMinor = parsedPrice != null ? (parsedPrice * 100).round() : null;
      final notes = _notesController.text.trim();

      final updated = ItemOwnership(
        status: _status,
        quantity: _quantity,
        conditionGrade: _grade,
        purchasePriceMinor: priceMinor,
        purchaseCurrency: item.ownership.purchaseCurrency ?? 'EUR',
        acquiredAt: _acquiredAt,
        notes: notes.isEmpty ? null : notes,
        updatedAt: DateTime.now().toUtc(),
      );

      await module.upsertOwnership(item.id, updated);
      if (context.mounted) {
        setState(() {
          _item = item.copyWith(ownership: updated);
        });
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
      null => l10n.gradeUnspecified,
    };
  }
}
