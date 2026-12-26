import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/core_database.dart';
import '../core/database/module_db_factory.dart';
import '../core/diagnostics/permission_diagnostics_service.dart';
import '../core/domain/collection_item.dart';
import '../core/domain/collection_module.dart';
import '../core/domain/filter_spec.dart';
import '../core/domain/module_stats.dart';
import '../core/localization/locale_controller.dart';
import '../core/localization/module_localization.dart';
import '../core/preferences/app_preferences.dart';
import '../core/registry/module_registry.dart';
import '../core/storage/backup_file_service.dart';
import '../core/storage/photo_storage_service.dart';
import '../core/storage/preview_image_cache_service.dart';
import '../core/store/plugin_store_models.dart';
import '../core/store/plugin_store_repository.dart';
import '../core/theme/theme_controller.dart';
import '../core/theme/ui_style_controller.dart';

/// Overridden in `bootstrap.dart` (or in tests with in-memory instances).
final coreDatabaseProvider = Provider<CoreDatabase>(
  (ref) => throw UnimplementedError('coreDatabaseProvider must be overridden.'),
);

final moduleDbFactoryProvider = Provider<ModuleDbFactory>(
  (ref) => throw UnimplementedError('moduleDbFactoryProvider must be overridden.'),
);

final moduleRegistryProvider = Provider<ModuleRegistry>(
  (ref) => throw UnimplementedError('moduleRegistryProvider must be overridden.'),
);

final initialLocalePreferenceProvider = Provider<AppLocalePreference>(
  (ref) => AppLocalePreference.system,
);

final initialThemePreferenceProvider = Provider<AppThemePreference>(
  (ref) => AppThemePreference.system,
);

final initialUiStylePreferenceProvider = Provider<AppUiStylePreference>(
  (ref) => AppUiStylePreference.nativeDevice,
);

final initialDefaultCurrencyProvider = Provider<DefaultCurrencyPreference>(
  (ref) => DefaultCurrencyPreference.eur,
);

final initialPreviewDownloadPolicyProvider = Provider<PreviewDownloadPolicy>(
  (ref) => PreviewDownloadPolicy.wifiOnly,
);

final initialDefaultConditionProvider = Provider<DefaultConditionPreference>(
  (ref) => DefaultConditionPreference.circulated,
);

final photoStorageServiceProvider = Provider<PhotoStorageService>(
  (ref) => PhotoStorageService(),
);

final previewImageCacheServiceProvider = Provider<PreviewImageCacheService>(
  (ref) => PreviewImageCacheService(),
);

final backupFileServiceProvider = Provider<BackupFileService>(
  (ref) => LocalBackupFileService(),
);

final permissionDiagnosticsServiceProvider =
    Provider<PermissionDiagnosticsService>(
      (ref) => const DevicePermissionDiagnosticsService(),
    );

final pluginStoreRepositoryProvider = Provider<PluginStoreRepository>(
  (ref) => PluginStoreRepository(),
);

final federatedLocalizerProvider = Provider<FederatedLocalizer>(
  (ref) => const FederatedLocalizer(),
);

final localePreferenceProvider =
    NotifierProvider<LocalePreferenceNotifier, AppLocalePreference>(
      LocalePreferenceNotifier.new,
    );

class LocalePreferenceNotifier extends Notifier<AppLocalePreference> {
  @override
  AppLocalePreference build() => ref.read(initialLocalePreferenceProvider);

  Future<void> setPreference(AppLocalePreference preference) async {
    state = preference;
    await ref
        .read(coreDatabaseProvider)
        .setPreference(kLocalePreferenceKey, preference.storageValue);
  }
}

final themePreferenceProvider =
    NotifierProvider<ThemePreferenceNotifier, AppThemePreference>(
      ThemePreferenceNotifier.new,
    );

class ThemePreferenceNotifier extends Notifier<AppThemePreference> {
  @override
  AppThemePreference build() => ref.read(initialThemePreferenceProvider);

  Future<void> setPreference(AppThemePreference preference) async {
    state = preference;
    await ref
        .read(coreDatabaseProvider)
        .setPreference(kThemePreferenceKey, preference.storageValue);
  }
}

final uiStylePreferenceProvider =
    NotifierProvider<UiStylePreferenceNotifier, AppUiStylePreference>(
      UiStylePreferenceNotifier.new,
    );

class UiStylePreferenceNotifier extends Notifier<AppUiStylePreference> {
  @override
  AppUiStylePreference build() => ref.read(initialUiStylePreferenceProvider);

  Future<void> setPreference(AppUiStylePreference preference) async {
    state = preference;
    await ref
        .read(coreDatabaseProvider)
        .setPreference(kUiStylePreferenceKey, preference.storageValue);
  }
}

final defaultCurrencyProvider =
    NotifierProvider<DefaultCurrencyNotifier, DefaultCurrencyPreference>(
      DefaultCurrencyNotifier.new,
    );

class DefaultCurrencyNotifier extends Notifier<DefaultCurrencyPreference> {
  @override
  DefaultCurrencyPreference build() => ref.read(initialDefaultCurrencyProvider);

  Future<void> setPreference(DefaultCurrencyPreference preference) async {
    state = preference;
    await ref
        .read(coreDatabaseProvider)
        .setPreference(kDefaultCurrencyPreferenceKey, preference.code);
  }
}

final previewDownloadPolicyProvider =
    NotifierProvider<PreviewDownloadPolicyNotifier, PreviewDownloadPolicy>(
      PreviewDownloadPolicyNotifier.new,
    );

class PreviewDownloadPolicyNotifier extends Notifier<PreviewDownloadPolicy> {
  @override
  PreviewDownloadPolicy build() =>
      ref.read(initialPreviewDownloadPolicyProvider);

  Future<void> setPreference(PreviewDownloadPolicy preference) async {
    state = preference;
    await ref
        .read(coreDatabaseProvider)
        .setPreference(kPreviewDownloadPolicyKey, preference.storageValue);
  }
}

final defaultConditionProvider =
    NotifierProvider<DefaultConditionNotifier, DefaultConditionPreference>(
      DefaultConditionNotifier.new,
    );

class DefaultConditionNotifier extends Notifier<DefaultConditionPreference> {
  @override
  DefaultConditionPreference build() =>
      ref.read(initialDefaultConditionProvider);

  Future<void> setPreference(DefaultConditionPreference preference) async {
    state = preference;
    await ref
        .read(coreDatabaseProvider)
        .setPreference(kDefaultConditionPreferenceKey, preference.storageValue);
  }
}

/// Manages active root tab index (0 = Library, 1 = Store, 2 = Settings).
class RootTabController extends Notifier<int> {
  @override
  int build() => 0;

  void selectTab(int index) {
    state = index;
  }
}

final rootTabIndexProvider = NotifierProvider<RootTabController, int>(
  RootTabController.new,
);

/// Reactive stream of installed module records from [ModuleRegistry].
final installedModuleRecordsProvider = StreamProvider<List<InstalledModule>>((
  ref,
) async* {
  final registry = ref.watch(moduleRegistryProvider);
  yield registry.getInstalledRecords();
  yield* registry.changes;
});

/// Installed [CollectionModule] instances derived from registry changes.
final installedModulesProvider = Provider<List<CollectionModule>>((ref) {
  ref.watch(installedModuleRecordsProvider);
  return ref.watch(moduleRegistryProvider).getInstalledModules();
});

/// Enabled [CollectionModule] instances shown in the Library tab.
final enabledModulesProvider = Provider<List<CollectionModule>>((ref) {
  ref.watch(installedModuleRecordsProvider);
  return ref.watch(moduleRegistryProvider).getEnabledModules();
});

/// Live stats stream for a given module ID.
final moduleStatsProvider = StreamProvider.family<ModuleStats, String>((
  ref,
  moduleId,
) {
  ref.watch(installedModuleRecordsProvider);
  final module = ref.watch(moduleRegistryProvider).getModule(moduleId);
  if (module == null) {
    return Stream.value(ModuleStats.empty(moduleId));
  }
  return module.watchStats();
});

/// Stores per-module search/filter/sort query and list-vs-grid preference.
class CatalogViewState {
  const CatalogViewState({
    required this.query,
    this.isGrid = false,
  });

  final FilterQuery query;
  final bool isGrid;

  CatalogViewState copyWith({
    FilterQuery? query,
    bool? isGrid,
  }) {
    return CatalogViewState(
      query: query ?? this.query,
      isGrid: isGrid ?? this.isGrid,
    );
  }
}

class CatalogQueryNotifier extends Notifier<CatalogViewState> {
  CatalogQueryNotifier(this.moduleId);
  final String moduleId;

  @override
  CatalogViewState build() {
    final module = ref.read(moduleRegistryProvider).getModule(moduleId);
    final defaultSort = module != null && module.sortOptions.isNotEmpty
        ? module.sortOptions.first
        : null;
    return CatalogViewState(
      query: FilterQuery(
        sortBy: defaultSort?.fieldId,
        ascending: defaultSort?.defaultAscending ?? true,
      ),
    );
  }

  void setSearchText(String text) {
    state = state.copyWith(query: state.query.copyWith(searchText: text));
  }

  void setQuery(FilterQuery query) {
    state = state.copyWith(query: query);
  }

  void resetFilters() {
    final module = ref.read(moduleRegistryProvider).getModule(moduleId);
    final defaultSort = module != null && module.sortOptions.isNotEmpty
        ? module.sortOptions.first
        : null;
    state = state.copyWith(
      query: FilterQuery(
        searchText: state.query.searchText,
        sortBy: defaultSort?.fieldId,
        ascending: defaultSort?.defaultAscending ?? true,
      ),
    );
  }

  void toggleViewMode() {
    state = state.copyWith(isGrid: !state.isGrid);
  }
}

final catalogQueryProvider =
    NotifierProvider.family<CatalogQueryNotifier, CatalogViewState, String>(
      CatalogQueryNotifier.new,
    );

/// Reactive list of items matching the current [CatalogViewState.query] and locale.
final catalogItemsProvider = StreamProvider.family<
  List<CollectionItem>,
  ({String moduleId, String localeCode})
>((ref, args) {
  ref.watch(installedModuleRecordsProvider);
  final module = ref.watch(moduleRegistryProvider).getModule(args.moduleId);
  if (module == null) {
    return Stream.value(const []);
  }
  final viewState = ref.watch(catalogQueryProvider(args.moduleId));
  return module.watchItems(
    viewState.query.copyWith(locale: args.localeCode),
  );
});

/// Loads the Plugin Store catalog entries.
final pluginStoreEntriesProvider = FutureProvider<List<PluginStoreEntry>>((
  ref,
) {
  return ref.watch(pluginStoreRepositoryProvider).loadCatalog();
});
