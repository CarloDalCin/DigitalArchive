import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/domain/collection_module.dart';
import '../../core/domain/module_stats.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_screen.dart';
import '../shared/icon_mapper.dart';
import '../stats/stats_screen.dart';

/// Home / Library screen showing all enabled installed collection modules with
/// live completion progress and quick navigation to catalog or statistics.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final activeLocale = Localizations.localeOf(context);
    final modules = ref.watch(enabledModulesProvider);

    return AdaptivePageScaffold(
      title: l10n.tabLibrary,
      trailingActions: [
        AdaptiveBarAction(
          icon: Icons.storefront_outlined,
          cupertinoIcon: CupertinoIcons.bag,
          tooltip: l10n.managePlugins,
          onPressed: () => ref.read(rootTabIndexProvider.notifier).selectTab(1),
        ),
      ],
      body: modules.isEmpty
          ? _EmptyLibraryState(
              l10n: l10n,
              onOpenStore: () =>
                  ref.read(rootTabIndexProvider.notifier).selectTab(1),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: modules.length,
              itemBuilder: (context, index) => _ModuleSummaryCard(
                module: modules[index],
                activeLocale: activeLocale,
              ),
            ),
    );
  }
}

class _ModuleSummaryCard extends ConsumerWidget {
  const _ModuleSummaryCard({
    required this.module,
    required this.activeLocale,
  });

  final CollectionModule module;
  final Locale activeLocale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final localizer = ref.watch(federatedLocalizerProvider);
    final statsAsync = ref.watch(moduleStatsProvider(module.metadata.id));
    final title = localizer.translate(
      module.localization,
      activeLocale,
      module.metadata.titleKey,
    );
    final description = localizer.translate(
      module.localization,
      activeLocale,
      module.metadata.descriptionKey,
    );
    final primaryColor = adaptivePrimaryColor(context);
    final secondaryText = adaptiveSecondaryTextColor(context);
    final stats = statsAsync.value ?? ModuleStats.empty(module.metadata.id);
    final percentText = (stats.completionRatio * 100).toStringAsFixed(1);

    return AdaptiveCard(
      onTap: () => pushAdaptivePage(
        context,
        (_) => CatalogScreen(moduleId: module.metadata.id),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  resolveModuleIcon(context, module.metadata.iconName),
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'v${module.metadata.version}',
                      style: TextStyle(fontSize: 12, color: secondaryText),
                    ),
                  ],
                ),
              ),
              AdaptiveBadge(
                label: '$percentText%',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14, color: secondaryText),
          ),
          const SizedBox(height: 14),
          AdaptiveProgressBar(value: stats.completionRatio, height: 8),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.itemsOwnedRatio(stats.possessedItems, stats.totalItems),
                  style: TextStyle(fontSize: 13, color: secondaryText),
                ),
              ),
              AdaptiveButton(
                label: l10n.statsButton,
                variant: AdaptiveButtonVariant.text,
                icon: Icons.bar_chart_outlined,
                cupertinoIcon: CupertinoIcons.chart_bar,
                onPressed: () => pushAdaptivePage(
                  context,
                  (_) => StatsScreen(moduleId: module.metadata.id),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyLibraryState extends StatelessWidget {
  const _EmptyLibraryState({
    required this.l10n,
    required this.onOpenStore,
  });

  final AppLocalizations l10n;
  final VoidCallback onOpenStore;

  @override
  Widget build(BuildContext context) {
    final secondary = adaptiveSecondaryTextColor(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCupertino(context)
                  ? CupertinoIcons.collections
                  : Icons.collections_bookmark_outlined,
              size: 56,
              color: secondary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.libraryEmptyTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.libraryEmptyMessage,
              style: TextStyle(fontSize: 14, color: secondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            AdaptiveButton(
              label: l10n.openPluginStore,
              icon: Icons.storefront_outlined,
              cupertinoIcon: CupertinoIcons.bag,
              onPressed: onOpenStore,
            ),
          ],
        ),
      ),
    );
  }
}
