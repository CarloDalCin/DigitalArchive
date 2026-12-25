import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/domain/module_stats.dart';
import '../../l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Domain-agnostic quick statistics screen for any [CollectionModule].
class StatsScreen extends ConsumerWidget {
  const StatsScreen({
    super.key,
    required this.moduleId,
  });

  final String moduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final activeLocale = Localizations.localeOf(context);
    final module = ref.watch(moduleRegistryProvider).getModule(moduleId);
    final localizer = ref.watch(federatedLocalizerProvider);
    final statsAsync = ref.watch(moduleStatsProvider(moduleId));

    final moduleTitle = module == null
        ? l10n.statsTitle
        : localizer.translate(
            module.localization,
            activeLocale,
            module.metadata.titleKey,
          );

    return AdaptivePageScaffold(
      title: moduleTitle,
      body: statsAsync.when(
        loading: () => const Center(child: AdaptiveProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (stats) {
          if (stats.totalItems == 0) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.statsEmpty),
              ),
            );
          }

          final sortedCategories = List<CategoryStat>.from(stats.byCategory)
            ..sort((a, b) {
              final cmp = b.completionRatio.compareTo(a.completionRatio);
              if (cmp != 0) return cmp;
              final la = module == null
                  ? a.categoryLabelKey
                  : localizer.translate(
                      module.localization,
                      activeLocale,
                      a.categoryLabelKey,
                    );
              final lb = module == null
                  ? b.categoryLabelKey
                  : localizer.translate(
                      module.localization,
                      activeLocale,
                      b.categoryLabelKey,
                    );
              return la.toLowerCase().compareTo(lb.toLowerCase());
            });

          final percent = (stats.completionRatio * 100).toStringAsFixed(1);
          final secondary = adaptiveSecondaryTextColor(context);

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              AdaptiveCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.statsCompletion,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        AdaptiveBadge(label: '$percent%'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AdaptiveProgressBar(value: stats.completionRatio, height: 10),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _MetricPill(
                          label: l10n.statsTotalItems,
                          value: '${stats.totalItems}',
                        ),
                        _MetricPill(
                          label: l10n.statsOwned,
                          value: '${stats.ownedItems}',
                        ),
                        _MetricPill(
                          label: l10n.statsMissing,
                          value: '${stats.missingItems}',
                        ),
                        _MetricPill(
                          label: l10n.statsDuplicates,
                          value: '${stats.duplicateItems}',
                        ),
                        _MetricPill(
                          label: l10n.statsTotalQuantity,
                          value: '${stats.totalQuantity}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  l10n.statsByCategory,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: secondary,
                  ),
                ),
              ),
              for (final cat in sortedCategories)
                AdaptiveCard(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              module == null
                                  ? cat.categoryLabelKey
                                  : localizer.translate(
                                      module.localization,
                                      activeLocale,
                                      cat.categoryLabelKey,
                                    ),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${cat.ownedCount + cat.duplicateCount}/${cat.totalCount} (${(cat.completionRatio * 100).toStringAsFixed(0)}%)',
                            style: TextStyle(
                              fontSize: 13,
                              color: secondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AdaptiveProgressBar(value: cat.completionRatio, height: 6),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final secondary = adaptiveSecondaryTextColor(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: adaptiveGroupedBackgroundColor(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: adaptiveSeparatorColor(context), width: 0.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: secondary),
          ),
        ],
      ),
    );
  }
}
