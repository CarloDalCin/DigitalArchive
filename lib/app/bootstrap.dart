import 'package:flutter_riverpod/misc.dart';

import '../core/database/core_database.dart';
import '../core/database/module_db_factory.dart';
import '../core/diagnostics/permission_diagnostics_service.dart';
import '../core/localization/locale_controller.dart';
import '../core/preferences/app_preferences.dart';
import '../core/registry/module_registry.dart';
import '../core/storage/backup_file_service.dart';
import '../core/storage/photo_storage_service.dart';
import '../core/storage/preview_image_cache_service.dart';
import '../core/theme/theme_controller.dart';
import '../core/theme/ui_style_controller.dart';
import '../modules/euro_coins/euro_coins_module.dart';
import 'providers.dart';

/// Holds initialized runtime services injected into `ProviderScope`.
class AppBootstrap {
  const AppBootstrap({
    required this.coreDatabase,
    required this.dbFactory,
    required this.moduleRegistry,
    required this.photoStorageService,
    required this.previewImageCacheService,
    required this.backupFileService,
    required this.permissionDiagnosticsService,
    required this.initialLocalePreference,
    required this.initialThemePreference,
    required this.initialUiStylePreference,
    required this.initialDefaultCurrency,
    required this.initialPreviewDownloadPolicy,
    required this.initialDefaultCondition,
  });

  final CoreDatabase coreDatabase;
  final ModuleDbFactory dbFactory;
  final ModuleRegistry moduleRegistry;
  final PhotoStorageService photoStorageService;
  final PreviewImageCacheService previewImageCacheService;
  final BackupFileService backupFileService;
  final PermissionDiagnosticsService permissionDiagnosticsService;
  final AppLocalePreference initialLocalePreference;
  final AppThemePreference initialThemePreference;
  final AppUiStylePreference initialUiStylePreference;
  final DefaultCurrencyPreference initialDefaultCurrency;
  final PreviewDownloadPolicy initialPreviewDownloadPolicy;
  final DefaultConditionPreference initialDefaultCondition;

  List<Override> get overrides => [
    coreDatabaseProvider.overrideWithValue(coreDatabase),
    moduleDbFactoryProvider.overrideWithValue(dbFactory),
    moduleRegistryProvider.overrideWithValue(moduleRegistry),
    photoStorageServiceProvider.overrideWithValue(photoStorageService),
    previewImageCacheServiceProvider.overrideWithValue(
      previewImageCacheService,
    ),
    backupFileServiceProvider.overrideWithValue(backupFileService),
    permissionDiagnosticsServiceProvider.overrideWithValue(
      permissionDiagnosticsService,
    ),
    initialLocalePreferenceProvider.overrideWithValue(initialLocalePreference),
    initialThemePreferenceProvider.overrideWithValue(initialThemePreference),
    initialUiStylePreferenceProvider.overrideWithValue(
      initialUiStylePreference,
    ),
    initialDefaultCurrencyProvider.overrideWithValue(initialDefaultCurrency),
    initialPreviewDownloadPolicyProvider.overrideWithValue(
      initialPreviewDownloadPolicy,
    ),
    initialDefaultConditionProvider.overrideWithValue(initialDefaultCondition),
  ];
}

/// Initializes the central SQLite DB, storage services, registers module
/// factories, and bootstraps `euro_coins` on first launch only.
Future<AppBootstrap> bootstrapApp({
  CoreDatabase? coreDatabaseOverride,
  ModuleDbFactory? dbFactoryOverride,
  PhotoStorageService? photoStorageOverride,
  PreviewImageCacheService? previewImageCacheOverride,
  BackupFileService? backupFileOverride,
  PermissionDiagnosticsService? permissionDiagnosticsOverride,
  bool seedDefaultModules = true,
}) async {
  final FileSystemModuleDbFactory? fsFactory = dbFactoryOverride == null
      ? FileSystemModuleDbFactory()
      : null;
  final dbFactory = dbFactoryOverride ?? fsFactory!;
  final coreDb = coreDatabaseOverride ??
      CoreDatabase(await fsFactory!.openCoreExecutor());
  final photoStorage = photoStorageOverride ?? PhotoStorageService();
  final previewCache =
      previewImageCacheOverride ?? PreviewImageCacheService();
  final backupFiles = backupFileOverride ?? LocalBackupFileService();
  final diagnostics =
      permissionDiagnosticsOverride ?? const DevicePermissionDiagnosticsService();

  final registry = ModuleRegistry(
    coreDatabase: coreDb,
    dbFactory: dbFactory,
    photoStorageService: photoStorage,
  );

  registry.registerFactory('euro_coins', EuroCoinsModule.new);

  await registry.bootstrap(
    defaultModuleIds: seedDefaultModules ? const ['euro_coins'] : const [],
  );

  final savedLocaleRaw = await coreDb.getPreference(kLocalePreferenceKey);
  final initialLocale = AppLocalePreference.fromStorageValue(savedLocaleRaw);

  final savedThemeRaw = await coreDb.getPreference(kThemePreferenceKey);
  final initialTheme = AppThemePreference.fromStorageValue(savedThemeRaw);

  final savedUiStyleRaw = await coreDb.getPreference(kUiStylePreferenceKey);
  final initialUiStyle = AppUiStylePreference.fromStorageValue(savedUiStyleRaw);

  final savedCurrencyRaw =
      await coreDb.getPreference(kDefaultCurrencyPreferenceKey);
  final initialCurrency =
      DefaultCurrencyPreference.fromStorageValue(savedCurrencyRaw);

  final savedPreviewPolicyRaw =
      await coreDb.getPreference(kPreviewDownloadPolicyKey);
  final initialPreviewPolicy =
      PreviewDownloadPolicy.fromStorageValue(savedPreviewPolicyRaw);

  final savedDefaultConditionRaw =
      await coreDb.getPreference(kDefaultConditionPreferenceKey);
  final initialDefaultCondition =
      DefaultConditionPreference.fromStorageValue(savedDefaultConditionRaw);

  return AppBootstrap(
    coreDatabase: coreDb,
    dbFactory: dbFactory,
    moduleRegistry: registry,
    photoStorageService: photoStorage,
    previewImageCacheService: previewCache,
    backupFileService: backupFiles,
    permissionDiagnosticsService: diagnostics,
    initialLocalePreference: initialLocale,
    initialThemePreference: initialTheme,
    initialUiStylePreference: initialUiStyle,
    initialDefaultCurrency: initialCurrency,
    initialPreviewDownloadPolicy: initialPreviewPolicy,
    initialDefaultCondition: initialDefaultCondition,
  );
}
