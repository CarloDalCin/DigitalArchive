import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart';

import 'plugin_store_models.dart';

const String kDefaultStoreAssetPath = 'assets/plugin_store/catalog.json';

/// Loads and filters the local Plugin Store manifest (with optional raw JSON injection for tests).
class PluginStoreRepository {
  PluginStoreRepository({
    this.assetPath = kDefaultStoreAssetPath,
    this.rawJsonOverride,
  });

  final String assetPath;
  final String? rawJsonOverride;

  List<PluginStoreEntry>? _cachedEntries;

  Future<List<PluginStoreEntry>> loadCatalog({bool forceReload = false}) async {
    if (!forceReload && _cachedEntries != null) {
      return _cachedEntries!;
    }

    final raw = rawJsonOverride ?? await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final list = (decoded['plugins'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(PluginStoreEntry.fromJson)
        .toList(growable: false);

    _cachedEntries = list;
    return list;
  }

  List<PluginStoreEntry> filterEntries({
    required List<PluginStoreEntry> entries,
    required Set<String> installedIds,
    required Locale locale,
    PluginStoreFilter filter = PluginStoreFilter.all,
    String searchQuery = '',
  }) {
    final needle = searchQuery.trim().toLowerCase();

    return entries.where((entry) {
      final isInstalled = installedIds.contains(entry.id);

      final matchesFilter = switch (filter) {
        PluginStoreFilter.all => true,
        PluginStoreFilter.installed => isInstalled,
        PluginStoreFilter.available =>
          entry.availability == PluginAvailability.available && !isInstalled,
        PluginStoreFilter.comingSoon =>
          entry.availability == PluginAvailability.comingSoon,
      };
      if (!matchesFilter) return false;

      if (needle.isEmpty) return true;
      final haystack = [
        entry.id,
        entry.category,
        entry.author,
        entry.localizedName(locale),
        entry.localizedSummary(locale),
        entry.localizedDescription(locale),
        ...entry.names.values,
        ...entry.schemaFields,
      ].join(' ').toLowerCase();

      return haystack.contains(needle);
    }).toList(growable: false);
  }
}
