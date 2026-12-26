import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/domain/collection_item.dart';
import '../../core/domain/collection_module.dart';
import '../../core/domain/field_schema.dart';
import '../../core/domain/filter_spec.dart';
import '../../core/domain/ownership_state.dart';
import '../../core/localization/module_localization.dart';
import '../../core/preferences/app_preferences.dart';
import '../../core/storage/preview_image_cache_service.dart';
import '../../l10n/app_localizations.dart';
import '../item_detail/item_detail_screen.dart';
import '../scanner/scanner_screen.dart';
import '../stats/stats_screen.dart';
import 'filter_sheet.dart';

/// Domain-agnostic catalog screen supporting locale-aware FTS search & sorting,
/// optional scanner trigger, list/grid views, quick filters, and quick toggle.
class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({
    super.key,
    required this.moduleId,
  });

  final String moduleId;

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeLocale = Localizations.localeOf(context);
    final module = ref.watch(moduleRegistryProvider).getModule(widget.moduleId);
    final localizer = ref.watch(federatedLocalizerProvider);
    final previewCache = ref.watch(previewImageCacheServiceProvider);
    final previewPolicy = ref.watch(previewDownloadPolicyProvider);

    if (module == null) {
      return AdaptivePageScaffold(
        title: widget.moduleId,
        body: Center(child: Text(l10n.errorGeneric)),
      );
    }

    final viewState = ref.watch(catalogQueryProvider(widget.moduleId));
    final itemsAsync = ref.watch(
      catalogItemsProvider((
        moduleId: widget.moduleId,
        localeCode: activeLocale.languageCode,
      )),
    );
    final moduleTitle = localizer.translate(
      module.localization,
      activeLocale,
      module.metadata.titleKey,
    );

    final activeFilterCount = viewState.query.activeFilterCount;

    return AdaptivePageScaffold(
      title: moduleTitle,
      trailingActions: [
        if (module.scannerCapability != null)
          AdaptiveBarAction(
            icon: Icons.camera_alt_outlined,
            cupertinoIcon: CupertinoIcons.camera,
            tooltip: l10n.scanButton,
            onPressed: () => pushAdaptivePage<String>(
              context,
              (_) => ScannerScreen(moduleId: widget.moduleId),
            ),
          ),
        AdaptiveBarAction(
          icon: viewState.isGrid
              ? Icons.view_list_outlined
              : Icons.grid_view_outlined,
          cupertinoIcon: viewState.isGrid
              ? CupertinoIcons.list_bullet
              : CupertinoIcons.square_grid_2x2,
          tooltip: viewState.isGrid ? l10n.viewList : l10n.viewGrid,
          onPressed: () => ref
              .read(catalogQueryProvider(widget.moduleId).notifier)
              .toggleViewMode(),
        ),
        AdaptiveBarAction(
          icon: Icons.bar_chart_outlined,
          cupertinoIcon: CupertinoIcons.chart_bar,
          tooltip: l10n.statsButton,
          onPressed: () => pushAdaptivePage(
            context,
            (_) => StatsScreen(moduleId: widget.moduleId),
          ),
        ),
        AdaptiveBarAction(
          icon: activeFilterCount > 0
              ? Icons.filter_alt
              : Icons.filter_alt_outlined,
          cupertinoIcon: activeFilterCount > 0
              ? CupertinoIcons.slider_horizontal_3
              : CupertinoIcons.line_horizontal_3_decrease,
          tooltip: l10n.filtersButton,
          onPressed: () => _openFilters(
            context,
            module,
            viewState.query,
            localizer,
            activeLocale,
          ),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: AdaptiveSearchBar(
              controller: _searchController,
              placeholder: l10n.searchPlaceholder,
              onChanged: (value) => ref
                  .read(catalogQueryProvider(widget.moduleId).notifier)
                  .setSearchText(value),
              onClear: () => ref
                  .read(catalogQueryProvider(widget.moduleId).notifier)
                  .setSearchText(''),
            ),
          ),
          _QuickFilterRow(
            module: module,
            query: viewState.query,
            localizer: localizer,
            activeLocale: activeLocale,
            onQueryChanged: (next) => ref
                .read(catalogQueryProvider(widget.moduleId).notifier)
                .setQuery(next),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: AdaptiveProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.errorGeneric,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        err.toString(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: adaptiveSecondaryTextColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isCupertino(context)
                                ? CupertinoIcons.search
                                : Icons.search_off_outlined,
                            size: 48,
                            color: adaptiveSecondaryTextColor(context),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.noResultsTitle,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.noResultsMessage,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: adaptiveSecondaryTextColor(context),
                            ),
                          ),
                          if (viewState.query.hasActiveFilters ||
                              viewState.query.searchText.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            AdaptiveButton(
                              label: l10n.clearFilters,
                              variant: AdaptiveButtonVariant.secondary,
                              onPressed: () {
                                _searchController.clear();
                                ref
                                    .read(
                                      catalogQueryProvider(widget.moduleId)
                                          .notifier,
                                    )
                                    .setQuery(
                                      FilterQuery(
                                        sortBy: viewState.query.sortBy,
                                        ascending: viewState.query.ascending,
                                      ),
                                    );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }

                if (viewState.isGrid) {
                  return GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.90,
                        ),
                    itemCount: items.length,
                    itemBuilder: (context, index) => _CatalogGridTile(
                      module: module,
                      item: items[index],
                      localizer: localizer,
                      activeLocale: activeLocale,
                      previewCache: previewCache,
                      previewPolicy: previewPolicy,
                      onQuickToggle: () =>
                          _toggleOwnership(context, module, items[index], l10n),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  itemCount: items.length,
                  itemBuilder: (context, index) => _CatalogListRow(
                    module: module,
                    item: items[index],
                    localizer: localizer,
                    activeLocale: activeLocale,
                    previewCache: previewCache,
                    previewPolicy: previewPolicy,
                    onQuickToggle: () =>
                        _toggleOwnership(context, module, items[index], l10n),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openFilters(
    BuildContext context,
    CollectionModule module,
    FilterQuery currentQuery,
    FederatedLocalizer localizer,
    Locale activeLocale,
  ) async {
    final result = await showCatalogFilterSheet(
      context: context,
      module: module,
      currentQuery: currentQuery,
      localizer: localizer,
      activeLocale: activeLocale,
    );
    if (result != null) {
      ref.read(catalogQueryProvider(widget.moduleId).notifier).setQuery(result);
    }
  }

  Future<void> _toggleOwnership(
    BuildContext context,
    CollectionModule module,
    CollectionItem item,
    AppLocalizations l10n,
  ) async {
    final defaultGrade = ref.read(defaultConditionProvider).grade;
    final nowOwned = !item.ownership.isOwned;
    final nextQty = nowOwned ? 1 : 0;
    final nextOwnership = item.ownership.copyWithQuantity(
      nextQty,
      defaultGradeIfAcquiring: defaultGrade,
    );
    await module.upsertOwnership(item.id, nextOwnership);
    if (context.mounted) {
      showAdaptiveFeedbackBanner(
        context,
        nowOwned ? l10n.quickToggleOwned : l10n.quickToggleMissing,
      );
    }
  }
}

class _QuickFilterRow extends StatelessWidget {
  const _QuickFilterRow({
    required this.module,
    required this.query,
    required this.localizer,
    required this.activeLocale,
    required this.onQueryChanged,
  });

  final CollectionModule module;
  final FilterQuery query;
  final FederatedLocalizer localizer;
  final Locale activeLocale;
  final ValueChanged<FilterQuery> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final quickDefs = module.supportedFilters
        .where((d) => d.quickFilter && d.kind != FilterKind.ownershipStatus)
        .toList();

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          AdaptiveChip(
            label: l10n.filterAll,
            selected: query.ownershipStatuses.isEmpty,
            onSelected: (_) => onQueryChanged(
              query.copyWith(ownershipStatuses: const {}),
            ),
          ),
          const SizedBox(width: 8),
          AdaptiveChip(
            label: l10n.ownershipOwned,
            selected: query.ownershipStatuses.length == 1 &&
                query.ownershipStatuses.contains(OwnershipStatus.owned),
            onSelected: (selected) => onQueryChanged(
              query.copyWith(
                ownershipStatuses:
                    selected ? {OwnershipStatus.owned} : const {},
              ),
            ),
          ),
          const SizedBox(width: 8),
          AdaptiveChip(
            label: l10n.ownershipMissing,
            selected: query.ownershipStatuses.length == 1 &&
                query.ownershipStatuses.contains(OwnershipStatus.missing),
            onSelected: (selected) => onQueryChanged(
              query.copyWith(
                ownershipStatuses:
                    selected ? {OwnershipStatus.missing} : const {},
              ),
            ),
          ),
          for (final def in quickDefs)
            for (final opt in def.options) ...[
              const SizedBox(width: 8),
              AdaptiveChip(
                label: localizer.translate(
                  module.localization,
                  activeLocale,
                  opt.labelKey,
                ),
                selected: query.criteria.any(
                  (c) => c.fieldId == def.fieldId && c.values.contains(opt.value),
                ),
                onSelected: (selected) {
                  final nextCriteria = query.criteria
                      .where((c) => c.fieldId != def.fieldId)
                      .toList();
                  if (selected) {
                    nextCriteria.add(
                      FilterCriterion(fieldId: def.fieldId, values: {opt.value}),
                    );
                  }
                  onQueryChanged(query.copyWith(criteria: nextCriteria));
                },
              ),
            ],
        ],
      ),
    );
  }
}

class _CatalogListRow extends StatelessWidget {
  const _CatalogListRow({
    required this.module,
    required this.item,
    required this.localizer,
    required this.activeLocale,
    required this.previewCache,
    required this.previewPolicy,
    required this.onQuickToggle,
  });

  final CollectionModule module;
  final CollectionItem item;
  final FederatedLocalizer localizer;
  final Locale activeLocale;
  final PreviewImageCacheService previewCache;
  final PreviewDownloadPolicy previewPolicy;
  final VoidCallback onQuickToggle;

  @override
  Widget build(BuildContext context) {
    final badgeText = _resolveBadgeText(module, item, localizer, activeLocale);
    final title = localizer.translate(
      module.localization,
      activeLocale,
      item.titleKey,
    );
    final subtitle = item.subtitleKey != null
        ? localizer.translate(
            module.localization,
            activeLocale,
            item.subtitleKey!,
          )
        : '';
    final secondary = adaptiveSecondaryTextColor(context);

    return AdaptiveCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      onTap: () => pushAdaptivePage(
        context,
        (_) => ItemDetailScreen(moduleId: module.metadata.id, itemId: item.id),
      ),
      child: Row(
        children: [
          ReferencePreviewImage(
            moduleId: module.metadata.id,
            media: item.referenceMedia,
            cacheService: previewCache,
            policy: previewPolicy,
            size: 44,
            placeholderLabel: badgeText,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle.isNotEmpty || item.ownership.quantity >= 2) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (subtitle.isNotEmpty)
                        Flexible(
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, color: secondary),
                          ),
                        ),
                      if (item.ownership.quantity >= 2) ...[
                        if (subtitle.isNotEmpty) const SizedBox(width: 6),
                        AdaptiveBadge(
                          label: 'x${item.ownership.quantity}',
                          color: const Color(0xFF2563EB).withValues(
                            alpha: 0.14,
                          ),
                          textColor: const Color(0xFF1D4ED8),
                        ),
                      ],
                      if (item.ownership.hasUserPhotos) ...[
                        const SizedBox(width: 6),
                        Icon(
                          isCupertino(context)
                              ? CupertinoIcons.photo_fill
                              : Icons.photo_camera_outlined,
                          size: 13,
                          color: adaptivePrimaryColor(context),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          _OwnershipToggleIcon(
            status: OwnershipStatus.fromQuantity(item.ownership.quantity),
            onPressed: onQuickToggle,
          ),
        ],
      ),
    );
  }
}

class _CatalogGridTile extends StatelessWidget {
  const _CatalogGridTile({
    required this.module,
    required this.item,
    required this.localizer,
    required this.activeLocale,
    required this.previewCache,
    required this.previewPolicy,
    required this.onQuickToggle,
  });

  final CollectionModule module;
  final CollectionItem item;
  final FederatedLocalizer localizer;
  final Locale activeLocale;
  final PreviewImageCacheService previewCache;
  final PreviewDownloadPolicy previewPolicy;
  final VoidCallback onQuickToggle;

  @override
  Widget build(BuildContext context) {
    final badgeText = _resolveBadgeText(module, item, localizer, activeLocale);
    final title = localizer.translate(
      module.localization,
      activeLocale,
      item.titleKey,
    );
    final subtitle = item.subtitleKey != null
        ? localizer.translate(
            module.localization,
            activeLocale,
            item.subtitleKey!,
          )
        : '';
    final secondary = adaptiveSecondaryTextColor(context);

    return AdaptiveCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      onTap: () => pushAdaptivePage(
        context,
        (_) => ItemDetailScreen(moduleId: module.metadata.id, itemId: item.id),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReferencePreviewImage(
                moduleId: module.metadata.id,
                media: item.referenceMedia,
                cacheService: previewCache,
                policy: previewPolicy,
                size: 56,
                placeholderLabel: badgeText,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _OwnershipToggleIcon(
                    status: OwnershipStatus.fromQuantity(
                      item.ownership.quantity,
                    ),
                    onPressed: onQuickToggle,
                  ),
                  if (item.ownership.quantity >= 2)
                    AdaptiveBadge(
                      label: 'x${item.ownership.quantity}',
                      color: const Color(0xFF2563EB).withValues(alpha: 0.14),
                      textColor: const Color(0xFF1D4ED8),
                    ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Flexible(
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: secondary),
                  ),
                ),
                if (item.ownership.hasUserPhotos) ...[
                  const SizedBox(width: 4),
                  Icon(
                    isCupertino(context)
                        ? CupertinoIcons.photo_fill
                        : Icons.photo_camera_outlined,
                    size: 12,
                    color: adaptivePrimaryColor(context),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _OwnershipToggleIcon extends StatelessWidget {
  const _OwnershipToggleIcon({
    required this.status,
    required this.onPressed,
  });

  final OwnershipStatus status;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final (materialIcon, cupertinoIcon, color) = switch (status) {
      OwnershipStatus.owned => (
          Icons.check_circle,
          CupertinoIcons.check_mark_circled_solid,
          const Color(0xFF1B8A5A),
        ),
      OwnershipStatus.duplicate => (
          Icons.library_add_check,
          CupertinoIcons.plus_circle_fill,
          const Color(0xFF2563EB),
        ),
      OwnershipStatus.missing => (
          Icons.radio_button_unchecked,
          CupertinoIcons.circle,
          adaptiveSecondaryTextColor(context),
        ),
    };

    return AdaptiveIconButton(
      icon: materialIcon,
      cupertinoIcon: cupertinoIcon,
      color: color,
      onPressed: onPressed,
    );
  }
}

String? _resolveBadgeText(
  CollectionModule module,
  CollectionItem item,
  FederatedLocalizer localizer,
  Locale activeLocale,
) {
  FieldDefinition? badgeField;
  for (final f in module.fieldSchema) {
    if (f.isBadge) {
      badgeField = f;
      break;
    }
  }
  if (badgeField == null) return null;
  final raw = item.fields[badgeField.id];
  if (raw == null) return null;
  final str = raw.toString();
  if (badgeField.isLocalizable ||
      item.localizableFieldKeys.contains(badgeField.id)) {
    return localizer.translate(module.localization, activeLocale, str);
  }
  return str;
}
