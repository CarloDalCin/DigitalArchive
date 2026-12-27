import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/store/plugin_store_models.dart';
import '../../l10n/app_localizations.dart';
import '../shared/icon_mapper.dart';
import 'plugin_detail_screen.dart';

/// In-app Plugin Store listing installable, installed, and upcoming extensions.
class PluginStoreScreen extends ConsumerStatefulWidget {
  const PluginStoreScreen({super.key});

  @override
  ConsumerState<PluginStoreScreen> createState() => _PluginStoreScreenState();
}

class _PluginStoreScreenState extends ConsumerState<PluginStoreScreen> {
  final TextEditingController _searchController = TextEditingController();
  PluginStoreFilter _filter = PluginStoreFilter.all;
  String _searchText = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeLocale = Localizations.localeOf(context);
    final entriesAsync = ref.watch(pluginStoreEntriesProvider);
    final recordsAsync = ref.watch(installedModuleRecordsProvider);
    final registry = ref.watch(moduleRegistryProvider);
    final repo = ref.watch(pluginStoreRepositoryProvider);

    final installedIds = (recordsAsync.value ?? registry.getInstalledRecords())
        .map((r) => r.moduleId)
        .toSet();

    return AdaptivePageScaffold(
      title: l10n.storeTitle,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: AdaptiveSearchBar(
              controller: _searchController,
              placeholder: l10n.storeSearchPlaceholder,
              onChanged: (value) => setState(() => _searchText = value),
              onClear: () => setState(() => _searchText = ''),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildFilterChip(l10n.storeFilterAll, PluginStoreFilter.all),
                const SizedBox(width: 8),
                _buildFilterChip(
                  l10n.storeFilterInstalled,
                  PluginStoreFilter.installed,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  l10n.storeFilterAvailable,
                  PluginStoreFilter.available,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  l10n.storeFilterComingSoon,
                  PluginStoreFilter.comingSoon,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: entriesAsync.when(
              loading: () => const Center(child: AdaptiveProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.pluginActionError(err.toString())),
                ),
              ),
              data: (entries) {
                final filtered = repo.filterEntries(
                  entries: entries,
                  installedIds: installedIds,
                  locale: activeLocale,
                  filter: _filter,
                  searchQuery: _searchText,
                );

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.storeNoResults,
                        style: TextStyle(
                          color: adaptiveSecondaryTextColor(context),
                        ),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final entry = filtered[index];
                    final isInstalled = installedIds.contains(entry.id);
                    final isEnabled = registry.isEnabled(entry.id);
                    return _StoreEntryCard(
                      entry: entry,
                      activeLocale: activeLocale,
                      isInstalled: isInstalled,
                      isEnabled: isEnabled,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, PluginStoreFilter value) {
    return AdaptiveChip(
      label: label,
      selected: _filter == value,
      onSelected: (_) => setState(() => _filter = value),
    );
  }
}

class _StoreEntryCard extends StatelessWidget {
  const _StoreEntryCard({
    required this.entry,
    required this.activeLocale,
    required this.isInstalled,
    required this.isEnabled,
  });

  final PluginStoreEntry entry;
  final Locale activeLocale;
  final bool isInstalled;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final primary = adaptivePrimaryColor(context);
    final secondary = adaptiveSecondaryTextColor(context);

    final (badgeLabel, badgeColor, badgeTextColor) = switch ((
      isInstalled,
      isEnabled,
      entry.availability,
    )) {
      (true, true, _) => (
          l10n.storeBadgeInstalled,
          adaptiveSuccessColor(context).withValues(alpha: 0.14),
          adaptiveSuccessColor(context),
        ),
      (true, false, _) => (
          l10n.storeBadgeDisabled,
          adaptiveWarningContainerColor(context),
          adaptiveWarningForegroundColor(context),
        ),
      (false, _, PluginAvailability.available) => (
          l10n.storeBadgeAvailable,
          primary.withValues(alpha: 0.14),
          primary,
        ),
      _ => (
          l10n.storeBadgeComingSoon,
          secondary.withValues(alpha: 0.14),
          secondary,
        ),
    };

    return AdaptiveCard(
      onTap: () => pushAdaptivePage(
        context,
        (_) => PluginDetailScreen(entry: entry),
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
                  color: primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  resolveModuleIcon(context, entry.iconName),
                  color: primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.localizedName(activeLocale),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${entry.author} · v${entry.version}',
                      style: TextStyle(fontSize: 12, color: secondary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AdaptiveBadge(
                label: badgeLabel,
                color: badgeColor,
                textColor: badgeTextColor,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            entry.localizedSummary(activeLocale),
            style: TextStyle(fontSize: 14, color: secondary),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final localeCode in entry.supportedLocales)
                AdaptiveBadge(
                  label: localeCode.toUpperCase(),
                  color: secondary.withValues(alpha: 0.12),
                  textColor: secondary,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
