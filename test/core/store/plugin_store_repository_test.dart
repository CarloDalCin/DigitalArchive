import 'dart:io';
import 'dart:ui';

import 'package:digital_archive/core/store/plugin_store_models.dart';
import 'package:digital_archive/core/store/plugin_store_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PluginStoreRepository', () {
    test('parses bundled catalog.json manifest and localizes entries', () async {
      final raw = await File('assets/plugin_store/catalog.json').readAsString();
      final repo = PluginStoreRepository(rawJsonOverride: raw);

      final entries = await repo.loadCatalog();
      expect(entries.length, greaterThanOrEqualTo(5));

      final euro = entries.firstWhere((e) => e.id == 'euro_coins');
      expect(euro.availability, PluginAvailability.available);
      expect(euro.localizedName(const Locale('it')), 'Monete Euro');
      expect(euro.localizedName(const Locale('en')), 'Euro Coins');
      expect(euro.localizedName(const Locale('de')), 'Euro Coins');
    });

    test('filters by status and search text', () async {
      final raw = await File('assets/plugin_store/catalog.json').readAsString();
      final repo = PluginStoreRepository(rawJsonOverride: raw);
      final entries = await repo.loadCatalog();

      final installed = repo.filterEntries(
        entries: entries,
        installedIds: const {'euro_coins'},
        locale: const Locale('it'),
        filter: PluginStoreFilter.installed,
      );
      expect(installed.map((e) => e.id), ['euro_coins']);

      final available = repo.filterEntries(
        entries: entries,
        installedIds: const {'euro_coins'},
        locale: const Locale('it'),
        filter: PluginStoreFilter.available,
      );
      expect(available, isEmpty);

      final comingSoon = repo.filterEntries(
        entries: entries,
        installedIds: const {'euro_coins'},
        locale: const Locale('it'),
        filter: PluginStoreFilter.comingSoon,
      );
      expect(comingSoon.length, 4);

      final searchBanknotes = repo.filterEntries(
        entries: entries,
        installedIds: const {},
        locale: const Locale('it'),
        searchQuery: 'seriale',
      );
      expect(searchBanknotes.map((e) => e.id), contains('world_banknotes'));
    });
  });
}
