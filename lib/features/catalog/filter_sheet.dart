import 'package:cupertino_ui/cupertino_ui.dart';

import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/domain/collection_module.dart';
import '../../core/domain/filter_spec.dart';
import '../../core/domain/ownership_state.dart';
import '../../core/localization/module_localization.dart';
import '../../l10n/app_localizations.dart';

/// Shows a dynamic, schema-driven adaptive filter & sort sheet for any
/// [CollectionModule].
Future<FilterQuery?> showCatalogFilterSheet({
  required BuildContext context,
  required CollectionModule module,
  required FilterQuery currentQuery,
  required FederatedLocalizer localizer,
  required Locale activeLocale,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showAdaptiveModalSheet<FilterQuery>(
    context: context,
    title: l10n.filtersTitle,
    builder: (sheetContext) => _CatalogFilterSheetContent(
      module: module,
      initialQuery: currentQuery,
      localizer: localizer,
      activeLocale: activeLocale,
    ),
  );
}

class _CatalogFilterSheetContent extends StatefulWidget {
  const _CatalogFilterSheetContent({
    required this.module,
    required this.initialQuery,
    required this.localizer,
    required this.activeLocale,
  });

  final CollectionModule module;
  final FilterQuery initialQuery;
  final FederatedLocalizer localizer;
  final Locale activeLocale;

  @override
  State<_CatalogFilterSheetContent> createState() =>
      _CatalogFilterSheetContentState();
}

class _CatalogFilterSheetContentState extends State<_CatalogFilterSheetContent> {
  late FilterCombinator _combinator;
  late Set<OwnershipStatus> _ownershipStatuses;
  late Map<String, Set<String>> _selectedValues;
  late Map<String, TextEditingController> _minControllers;
  late Map<String, TextEditingController> _maxControllers;
  late String? _sortBy;
  late bool _ascending;

  @override
  void initState() {
    super.initState();
    _combinator = widget.initialQuery.combinator;
    _ownershipStatuses = Set.of(widget.initialQuery.ownershipStatuses);
    _selectedValues = {};
    _minControllers = {};
    _maxControllers = {};
    _sortBy = widget.initialQuery.sortBy ??
        (widget.module.sortOptions.isNotEmpty
            ? widget.module.sortOptions.first.fieldId
            : null);
    _ascending = widget.initialQuery.ascending;

    for (final c in widget.initialQuery.criteria) {
      if (c.values.isNotEmpty) {
        _selectedValues[c.fieldId] = Set.of(c.values);
      }
      if (c.minInt != null) {
        _minControllers[c.fieldId] = TextEditingController(text: '${c.minInt}');
      }
      if (c.maxInt != null) {
        _maxControllers[c.fieldId] = TextEditingController(text: '${c.maxInt}');
      }
    }

    for (final def in widget.module.supportedFilters) {
      if (def.kind == FilterKind.integerRange) {
        _minControllers.putIfAbsent(def.fieldId, TextEditingController.new);
        _maxControllers.putIfAbsent(def.fieldId, TextEditingController.new);
      }
    }
  }

  @override
  void dispose() {
    for (final c in _minControllers.values) {
      c.dispose();
    }
    for (final c in _maxControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final secondary = adaptiveSecondaryTextColor(context);
    final loc = widget.localizer;
    final prov = widget.module.localization;
    final locale = widget.activeLocale;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: [
                Text(
                  l10n.filterCombinator,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: secondary,
                  ),
                ),
                const SizedBox(height: 8),
                AdaptiveSegmentedControl<FilterCombinator>(
                  segments: {
                    FilterCombinator.and: l10n.filterAnd,
                    FilterCombinator.or: l10n.filterOr,
                  },
                  selected: _combinator,
                  onChanged: (value) => setState(() => _combinator = value),
                ),
                const SizedBox(height: 16),
                if (widget.module.sortOptions.isNotEmpty) ...[
                  Text(
                    l10n.sortOrder,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: secondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final sort in widget.module.sortOptions)
                        AdaptiveChip(
                          label: loc.translate(prov, locale, sort.labelKey),
                          selected: _sortBy == sort.fieldId,
                          onSelected: (_) => setState(() {
                            if (_sortBy == sort.fieldId) {
                              _ascending = !_ascending;
                            } else {
                              _sortBy = sort.fieldId;
                              _ascending = sort.defaultAscending;
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AdaptiveSegmentedControl<bool>(
                    segments: {
                      true: l10n.sortAscending,
                      false: l10n.sortDescending,
                    },
                    selected: _ascending,
                    onChanged: (value) => setState(() => _ascending = value),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(
                  l10n.filterOwnership,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: secondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ownershipChip(OwnershipStatus.owned, l10n.ownershipOwned),
                    _ownershipChip(
                      OwnershipStatus.missing,
                      l10n.ownershipMissing,
                    ),
                    _ownershipChip(
                      OwnershipStatus.duplicate,
                      l10n.ownershipDuplicate,
                    ),
                  ],
                ),
                for (final def in widget.module.supportedFilters)
                  if (def.kind != FilterKind.ownershipStatus) ...[
                    const SizedBox(height: 18),
                    Text(
                      loc.translate(prov, locale, def.labelKey),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: secondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildFilterControl(def, loc, prov, locale, l10n),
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
                    label: l10n.filterReset,
                    variant: AdaptiveButtonVariant.secondary,
                    onPressed: _reset,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AdaptiveButton(
                    label: l10n.filterApply,
                    onPressed: _apply,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ownershipChip(OwnershipStatus status, String label) {
    final selected = _ownershipStatuses.contains(status);
    return AdaptiveChip(
      label: label,
      selected: selected,
      onSelected: (next) {
        setState(() {
          if (next) {
            _ownershipStatuses.add(status);
          } else {
            _ownershipStatuses.remove(status);
          }
        });
      },
    );
  }

  Widget _buildFilterControl(
    FilterDefinition def,
    FederatedLocalizer loc,
    dynamic prov,
    Locale locale,
    AppLocalizations l10n,
  ) {
    if (def.kind == FilterKind.integerRange) {
      return Row(
        children: [
          Expanded(
            child: AdaptiveTextField(
              controller: _minControllers[def.fieldId],
              label: l10n.filterYearFrom,
              placeholder: def.minInt?.toString() ?? '',
              keyboardType: TextInputType.number,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AdaptiveTextField(
              controller: _maxControllers[def.fieldId],
              label: l10n.filterYearTo,
              placeholder: def.maxInt?.toString() ?? '',
              keyboardType: TextInputType.number,
            ),
          ),
        ],
      );
    }

    final current = _selectedValues[def.fieldId] ?? const <String>{};
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in def.options)
          AdaptiveChip(
            label: loc.translate(
              widget.module.localization,
              locale,
              option.labelKey,
            ),
            selected: current.contains(option.value),
            onSelected: (next) {
              setState(() {
                final set = _selectedValues.putIfAbsent(
                  def.fieldId,
                  () => <String>{},
                );
                if (def.kind == FilterKind.singleSelect) {
                  set.clear();
                  if (next) set.add(option.value);
                } else {
                  if (next) {
                    set.add(option.value);
                  } else {
                    set.remove(option.value);
                  }
                }
              });
            },
          ),
      ],
    );
  }

  void _reset() {
    setState(() {
      _combinator = FilterCombinator.and;
      _ownershipStatuses.clear();
      _selectedValues.clear();
      for (final c in _minControllers.values) {
        c.clear();
      }
      for (final c in _maxControllers.values) {
        c.clear();
      }
      _sortBy = widget.module.sortOptions.isNotEmpty
          ? widget.module.sortOptions.first.fieldId
          : null;
      _ascending = widget.module.sortOptions.isNotEmpty
          ? widget.module.sortOptions.first.defaultAscending
          : true;
    });
  }

  void _apply() {
    final criteria = <FilterCriterion>[];

    _selectedValues.forEach((fieldId, values) {
      if (values.isNotEmpty) {
        criteria.add(
          FilterCriterion(fieldId: fieldId, values: Set.of(values)),
        );
      }
    });

    for (final def in widget.module.supportedFilters) {
      if (def.kind == FilterKind.integerRange) {
        final minVal = int.tryParse(
          _minControllers[def.fieldId]?.text.trim() ?? '',
        );
        final maxVal = int.tryParse(
          _maxControllers[def.fieldId]?.text.trim() ?? '',
        );
        if (minVal != null || maxVal != null) {
          criteria.add(
            FilterCriterion(
              fieldId: def.fieldId,
              minInt: minVal,
              maxInt: maxVal,
            ),
          );
        }
      }
    }

    Navigator.of(context).pop(
      widget.initialQuery.copyWith(
        combinator: _combinator,
        criteria: criteria,
        ownershipStatuses: Set.of(_ownershipStatuses),
        sortBy: _sortBy,
        ascending: _ascending,
      ),
    );
  }
}
