import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/diagnostics/permission_diagnostics_service.dart';
import '../../core/domain/collection_module.dart';
import '../../core/domain/filter_spec.dart';
import '../../core/domain/module_settings.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/preferences/app_preferences.dart';
import '../../core/storage/backup_file_service.dart';
import '../../core/theme/theme_controller.dart';
import '../../l10n/app_localizations.dart';
import '../shared/icon_mapper.dart';
import 'module_settings_screen.dart';

/// Collector-focused Settings screen featuring Appearance & Preferences (with
/// selectable Native / Material 3 / Liquid Glass / Fusion UI style and default
/// currency), Collection & Images (preview cache policy, default condition,
/// dynamic module collection mode, cache clear), Modules, Data & Backup
/// (double-confirm reset), and Info with secondary Diagnostics sheet.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;
  int _photoBytes = 0;
  int _previewCacheBytes = 0;
  List<BackupFileMetadata> _localBackups = const [];
  PermissionDiagnosticsSnapshot? _permissions;

  @override
  void initState() {
    super.initState();
    _refreshDiagnosticsAndStorage();
  }

  Future<void> _refreshDiagnosticsAndStorage() async {
    Future<void> loadPermissions() async {
      try {
        final permissions = await ref
            .read(permissionDiagnosticsServiceProvider)
            .checkPermissions();
        if (mounted) setState(() => _permissions = permissions);
      } catch (_) {}
    }

    Future<void> loadPhotoBytes() async {
      try {
        final bytes = await ref
            .read(photoStorageServiceProvider)
            .calculateTotalPhotoBytes();
        if (mounted) setState(() => _photoBytes = bytes);
      } catch (_) {}
    }

    Future<void> loadPreviewCacheBytes() async {
      try {
        final bytes = await ref
            .read(previewImageCacheServiceProvider)
            .calculateCacheBytes();
        if (mounted) setState(() => _previewCacheBytes = bytes);
      } catch (_) {}
    }

    Future<void> loadBackups() async {
      try {
        final backups =
            await ref.read(backupFileServiceProvider).listLocalBackups();
        if (mounted) setState(() => _localBackups = backups);
      } catch (_) {
        if (mounted) setState(() => _localBackups = const []);
      }
    }

    await Future.wait([
      loadPermissions(),
      loadPhotoBytes(),
      loadPreviewCacheBytes(),
      loadBackups(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeLocale = Localizations.localeOf(context);
    final currentLocalePref = ref.watch(localePreferenceProvider);
    final currentThemePref = ref.watch(themePreferenceProvider);
    final currentUiStyle = ref.watch(uiStylePreferenceProvider);
    final defaultCurrency = ref.watch(defaultCurrencyProvider);
    final previewPolicy = ref.watch(previewDownloadPolicyProvider);
    final defaultCondition = ref.watch(defaultConditionProvider);
    final installedModules = ref.watch(installedModulesProvider);
    final registry = ref.watch(moduleRegistryProvider);
    final localizer = ref.watch(federatedLocalizerProvider);
    final secondary = adaptiveSecondaryTextColor(context);

    final collectionModeEntries =
        <({CollectionModule module, ModuleSettingDefinition def})>[];
    for (final module in installedModules) {
      for (final def in module.settingsSchema) {
        if (def.key == 'collection_mode') {
          collectionModeEntries.add((module: module, def: def));
        }
      }
    }

    return AdaptivePageScaffold(
      title: l10n.settingsTitle,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          // --- Appearance & Preferences ---
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Text(
              l10n.settingsAppearanceSection,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: secondary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AdaptiveSegmentedControl<AppLocalePreference>(
              segments: {
                AppLocalePreference.system: l10n.settingsLanguageSystem,
                AppLocalePreference.italian: l10n.settingsLanguageItalian,
                AppLocalePreference.english: l10n.settingsLanguageEnglish,
              },
              selected: currentLocalePref,
              onChanged: (pref) => ref
                  .read(localePreferenceProvider.notifier)
                  .setPreference(pref),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AdaptiveSegmentedControl<AppThemePreference>(
              segments: {
                AppThemePreference.system: l10n.settingsThemeSystem,
                AppThemePreference.light: l10n.settingsThemeLight,
                AppThemePreference.dark: l10n.settingsThemeDark,
              },
              selected: currentThemePref,
              onChanged: (pref) => ref
                  .read(themePreferenceProvider.notifier)
                  .setPreference(pref),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Text(
              l10n.settingsLanguageHint,
              style: TextStyle(fontSize: 12, color: secondary),
            ),
          ),
          AdaptiveListSection(
            children: [
              AdaptiveListTile(
                leading: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.paintbrush
                      : Icons.auto_awesome_outlined,
                  color: adaptivePrimaryColor(context),
                ),
                title: Text(l10n.settingsUiStyle),
                additionalInfo: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: Text(
                    _uiStyleLabel(currentUiStyle, l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ),
                trailing: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.chevron_forward
                      : Icons.chevron_right,
                  size: 18,
                ),
                onTap: () => _pickUiStyle(context, currentUiStyle, l10n),
              ),
              AdaptiveListTile(
                leading: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.money_euro_circle
                      : Icons.currency_exchange_outlined,
                ),
                title: Text(l10n.settingsDefaultCurrency),
                additionalInfo: Text(defaultCurrency.displayLabel),
                onTap: () =>
                    _pickDefaultCurrency(context, defaultCurrency, l10n),
              ),
            ],
          ),

          // --- Collection & Images ---
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Text(
              l10n.settingsCollectionSection,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: secondary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
            child: Text(
              l10n.settingsPreviewDownload,
              style: TextStyle(fontSize: 12, color: secondary),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AdaptiveSegmentedControl<PreviewDownloadPolicy>(
              segments: {
                PreviewDownloadPolicy.always: l10n.previewPolicyAlways,
                PreviewDownloadPolicy.wifiOnly: l10n.previewPolicyWifi,
                PreviewDownloadPolicy.disabled: l10n.previewPolicyDisabled,
              },
              selected: previewPolicy,
              onChanged: (pref) => ref
                  .read(previewDownloadPolicyProvider.notifier)
                  .setPreference(pref),
            ),
          ),
          AdaptiveListSection(
            children: [
              AdaptiveListTile(
                leading: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.star
                      : Icons.workspace_premium_outlined,
                ),
                title: Text(l10n.settingsDefaultCondition),
                additionalInfo: Text(
                  _defaultConditionLabel(defaultCondition, l10n),
                ),
                onTap: () =>
                    _pickDefaultCondition(context, defaultCondition, l10n),
              ),
              for (final entry in collectionModeEntries)
                AdaptiveListTile(
                  leading: Icon(
                    resolveModuleIcon(context, entry.module.metadata.iconName),
                  ),
                  title: Text(l10n.settingsCollectionMode),
                  subtitle: Text(
                    localizer.translate(
                      entry.module.localization,
                      activeLocale,
                      entry.module.metadata.titleKey,
                    ),
                  ),
                  additionalInfo: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: Text(
                      _activeSettingOptionLabel(
                        entry.module,
                        entry.def,
                        localizer,
                        activeLocale,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                  onTap: () => _pickModuleCollectionMode(
                    context,
                    entry.module,
                    entry.def,
                    localizer,
                    activeLocale,
                  ),
                ),
              AdaptiveListTile(
                leading: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.photo_fill_on_rectangle_fill
                      : Icons.cleaning_services_outlined,
                ),
                title: Text(l10n.settingsClearPreviewCache),
                additionalInfo: Text(_formatBytes(_previewCacheBytes)),
                onTap: _busy ? null : () => _clearPreviewCache(l10n),
              ),
            ],
          ),

          // --- Modules ---
          AdaptiveListSection(
            header: l10n.settingsModulesSection,
            children: installedModules.isEmpty
                ? [
                    AdaptiveListTile(
                      title: Text(l10n.settingsNoModules),
                      trailing: AdaptiveButton(
                        label: l10n.openPluginStore,
                        variant: AdaptiveButtonVariant.text,
                        onPressed: () =>
                            ref.read(rootTabIndexProvider.notifier).selectTab(1),
                      ),
                    ),
                  ]
                : [
                    for (final module in installedModules)
                      AdaptiveListTile(
                        leading: Icon(
                          resolveModuleIcon(context, module.metadata.iconName),
                          color: adaptivePrimaryColor(context),
                        ),
                        title: Text(
                          localizer.translate(
                            module.localization,
                            activeLocale,
                            module.metadata.titleKey,
                          ),
                        ),
                        subtitle: Text(
                          [
                            'v${module.metadata.version}',
                            if (module.metadata.catalogVersion != null)
                              'cat. v${module.metadata.catalogVersion}',
                            l10n.settingsSupportedLocalesLabel(
                              module.localization.supportedLocales
                                  .map((l) => l.languageCode.toUpperCase())
                                  .toSet()
                                  .join(', '),
                            ),
                          ].join(' · '),
                        ),
                        trailing: AdaptiveSwitch(
                          value: registry.isEnabled(module.metadata.id),
                          onChanged: _busy
                              ? null
                              : (enabled) => registry.setModuleEnabled(
                                  module.metadata.id,
                                  enabled,
                                ),
                        ),
                        onTap: () => pushAdaptivePage(
                          context,
                          (_) => ModuleSettingsScreen(
                            moduleId: module.metadata.id,
                          ),
                        ).then((_) => _refreshDiagnosticsAndStorage()),
                      ),
                  ],
          ),

          // --- Data & Backup ---
          AdaptiveListSection(
            header: l10n.settingsDataSection,
            children: [
              AdaptiveListTile(
                leading: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.share
                      : Icons.save_alt_outlined,
                ),
                title: Text(l10n.settingsExportAll),
                onTap: _busy ? null : () => _exportAll(l10n),
              ),
              AdaptiveListTile(
                leading: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.cloud_download
                      : Icons.upload_file_outlined,
                ),
                title: Text(l10n.settingsImportFile),
                onTap: _busy ? null : () => _importFromPicker(l10n),
              ),
              AdaptiveListTile(
                leading: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.folder
                      : Icons.folder_outlined,
                ),
                title: Text(l10n.settingsLocalBackups),
                additionalInfo: Text('${_localBackups.length}'),
                onTap: _busy ? null : () => _showLocalBackupsSheet(l10n),
              ),
              AdaptiveListTile(
                leading: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.photo_on_rectangle
                      : Icons.photo_library_outlined,
                ),
                title: Text(l10n.settingsPhotoStorage),
                additionalInfo: Text(_formatBytes(_photoBytes)),
                onTap: _busy ? null : () => _cleanupOrphanPhotos(l10n),
              ),
              AdaptiveListTile(
                leading: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.trash
                      : Icons.restart_alt_outlined,
                  color: const Color(0xFFDC2626),
                ),
                title: Text(
                  l10n.settingsResetAll,
                  style: const TextStyle(color: Color(0xFFDC2626)),
                ),
                onTap: _busy ? null : () => _resetAll(l10n),
              ),
            ],
          ),

          // --- Info ---
          AdaptiveListSection(
            header: l10n.settingsInfoSection,
            children: [
              AdaptiveListTile(
                title: Text(l10n.appTitle),
                subtitle: Text(l10n.settingsOfflineBadge),
                additionalInfo: const Text('2.1.0'),
              ),
              AdaptiveListTile(
                leading: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.wrench
                      : Icons.build_outlined,
                ),
                title: Text(l10n.settingsDiagnosticsRow),
                trailing: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.chevron_forward
                      : Icons.chevron_right,
                  size: 18,
                ),
                onTap: () => _showDiagnosticsSheet(context, l10n),
              ),
            ],
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: AdaptiveProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Future<void> _pickUiStyle(
    BuildContext context,
    AppUiStylePreference current,
    AppLocalizations l10n,
  ) async {
    final picked = await showAdaptiveModalSheet<AppUiStylePreference>(
      context: context,
      title: l10n.settingsUiStyle,
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        children: [
          for (final style in AppUiStylePreference.values)
            AdaptiveListTile(
              leading: Icon(
                _uiStyleIcon(sheetContext, style),
                color: style == current
                    ? adaptivePrimaryColor(sheetContext)
                    : null,
              ),
              title: Text(
                _uiStyleLabel(style, l10n),
                style: TextStyle(
                  fontWeight: style == current
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
              subtitle: Text(_uiStyleDescription(style, l10n)),
              trailing: style == current
                  ? Icon(
                      isCupertino(sheetContext)
                          ? CupertinoIcons.check_mark
                          : Icons.check,
                      color: adaptivePrimaryColor(sheetContext),
                    )
                  : null,
              onTap: () => Navigator.of(sheetContext).pop(style),
            ),
        ],
      ),
    );
    if (picked != null && mounted) {
      await ref.read(uiStylePreferenceProvider.notifier).setPreference(picked);
    }
  }

  IconData _uiStyleIcon(BuildContext context, AppUiStylePreference style) {
    final cupertino = isCupertino(context);
    return switch (style) {
      AppUiStylePreference.nativeDevice =>
        cupertino ? CupertinoIcons.device_phone_portrait : Icons.phone_android,
      AppUiStylePreference.material3 =>
        cupertino ? CupertinoIcons.square_grid_2x2 : Icons.layers_outlined,
      AppUiStylePreference.liquidGlass =>
        cupertino ? CupertinoIcons.drop_fill : Icons.water_drop_outlined,
      AppUiStylePreference.materialLiquidFusion =>
        cupertino ? CupertinoIcons.sparkles : Icons.auto_awesome,
    };
  }

  String _uiStyleLabel(AppUiStylePreference style, AppLocalizations l10n) {
    return switch (style) {
      AppUiStylePreference.nativeDevice => l10n.uiStyleNative,
      AppUiStylePreference.material3 => l10n.uiStyleMaterial3,
      AppUiStylePreference.liquidGlass => l10n.uiStyleLiquidGlass,
      AppUiStylePreference.materialLiquidFusion => l10n.uiStyleFusion,
    };
  }

  String _uiStyleDescription(
    AppUiStylePreference style,
    AppLocalizations l10n,
  ) {
    return switch (style) {
      AppUiStylePreference.nativeDevice => l10n.uiStyleNativeDesc,
      AppUiStylePreference.material3 => l10n.uiStyleMaterial3Desc,
      AppUiStylePreference.liquidGlass => l10n.uiStyleLiquidGlassDesc,
      AppUiStylePreference.materialLiquidFusion => l10n.uiStyleFusionDesc,
    };
  }

  Future<void> _pickDefaultCurrency(
    BuildContext context,
    DefaultCurrencyPreference current,
    AppLocalizations l10n,
  ) async {
    final picked = await showAdaptiveModalSheet<DefaultCurrencyPreference>(
      context: context,
      title: l10n.settingsDefaultCurrency,
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        children: [
          for (final currency in DefaultCurrencyPreference.values)
            AdaptiveListTile(
              title: Text(currency.displayLabel),
              trailing: currency == current
                  ? Icon(
                      isCupertino(sheetContext)
                          ? CupertinoIcons.check_mark
                          : Icons.check,
                      color: adaptivePrimaryColor(sheetContext),
                    )
                  : null,
              onTap: () => Navigator.of(sheetContext).pop(currency),
            ),
        ],
      ),
    );
    if (picked != null && mounted) {
      await ref.read(defaultCurrencyProvider.notifier).setPreference(picked);
    }
  }

  Future<void> _pickDefaultCondition(
    BuildContext context,
    DefaultConditionPreference current,
    AppLocalizations l10n,
  ) async {
    final picked = await showAdaptiveModalSheet<DefaultConditionPreference>(
      context: context,
      title: l10n.settingsDefaultCondition,
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        children: [
          for (final pref in DefaultConditionPreference.values)
            AdaptiveListTile(
              title: Text(_defaultConditionLabel(pref, l10n)),
              trailing: pref == current
                  ? Icon(
                      isCupertino(sheetContext)
                          ? CupertinoIcons.check_mark
                          : Icons.check,
                      color: adaptivePrimaryColor(sheetContext),
                    )
                  : null,
              onTap: () => Navigator.of(sheetContext).pop(pref),
            ),
        ],
      ),
    );
    if (picked != null && mounted) {
      await ref.read(defaultConditionProvider.notifier).setPreference(picked);
    }
  }

  String _defaultConditionLabel(
    DefaultConditionPreference pref,
    AppLocalizations l10n,
  ) {
    return switch (pref) {
      DefaultConditionPreference.none => l10n.gradeUnspecified,
      DefaultConditionPreference.circulated => l10n.gradeCirculated,
      DefaultConditionPreference.unc => l10n.gradeUnc,
      DefaultConditionPreference.au => l10n.gradeAu,
      DefaultConditionPreference.vf => l10n.gradeVf,
    };
  }

  String _activeSettingOptionLabel(
    CollectionModule module,
    ModuleSettingDefinition def,
    dynamic localizer,
    Locale activeLocale,
  ) {
    final activeVal =
        (module.currentSettings[def.key] ?? def.defaultValue).toString();
    for (final opt in def.options) {
      if (opt.value == activeVal) {
        return localizer.translate(
              module.localization,
              activeLocale,
              opt.labelKey,
            )
            as String;
      }
    }
    return activeVal;
  }

  Future<void> _pickModuleCollectionMode(
    BuildContext context,
    CollectionModule module,
    ModuleSettingDefinition def,
    dynamic localizer,
    Locale activeLocale,
  ) async {
    final activeVal =
        (module.currentSettings[def.key] ?? def.defaultValue).toString();
    final label =
        localizer.translate(module.localization, activeLocale, def.labelKey)
            as String;
    final picked = await showAdaptiveModalSheet<String>(
      context: context,
      title: label,
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        children: [
          for (final opt in def.options)
            AdaptiveListTile(
              title: Text(
                localizer.translate(
                      module.localization,
                      activeLocale,
                      opt.labelKey,
                    )
                    as String,
              ),
              trailing: opt.value == activeVal
                  ? Icon(
                      isCupertino(sheetContext)
                          ? CupertinoIcons.check_mark
                          : Icons.check,
                      color: adaptivePrimaryColor(sheetContext),
                    )
                  : null,
              onTap: () => Navigator.of(sheetContext).pop(opt.value),
            ),
        ],
      ),
    );
    if (picked != null && mounted) {
      await ref
          .read(moduleRegistryProvider)
          .updateModuleSetting(module.metadata.id, def.key, picked);
      if (mounted) setState(() {});
    }
  }

  Future<void> _clearPreviewCache(AppLocalizations l10n) async {
    setState(() => _busy = true);
    try {
      await ref.read(previewImageCacheServiceProvider).clearCache();
      await _refreshDiagnosticsAndStorage();
      if (mounted) {
        showAdaptiveFeedbackBanner(context, l10n.settingsPreviewCacheCleared);
      }
    } catch (e) {
      if (mounted) {
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showDiagnosticsSheet(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    await showAdaptiveModalSheet<void>(
      context: context,
      title: l10n.settingsDiagnosticsRow,
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        children: [
          AdaptiveListTile(
            title: Text(l10n.settingsCameraPermission),
            additionalInfo: Text(
              _permissionLabel(_permissions?.camera, l10n),
            ),
            onTap: () => ref
                .read(permissionDiagnosticsServiceProvider)
                .requestCameraPermission()
                .then((_) => _refreshDiagnosticsAndStorage()),
          ),
          AdaptiveListTile(
            title: Text(l10n.settingsPhotosPermission),
            additionalInfo: Text(
              _permissionLabel(_permissions?.photos, l10n),
            ),
          ),
          AdaptiveListTile(
            title: Text(l10n.settingsOpenSystemSettings),
            trailing: Icon(
              isCupertino(sheetContext)
                  ? CupertinoIcons.chevron_forward
                  : Icons.open_in_new_outlined,
              size: 18,
            ),
            onTap: () => ref
                .read(permissionDiagnosticsServiceProvider)
                .openSystemSettings(),
          ),
        ],
      ),
    );
  }

  Future<void> _exportAll(AppLocalizations l10n) async {
    setState(() => _busy = true);
    try {
      final registry = ref.read(moduleRegistryProvider);
      final backupService = ref.read(backupFileServiceProvider);
      final payload = await registry.exportAllData();
      final meta = await backupService.saveBackupJson(
        baseName: 'digital_archive_full',
        payload: payload,
      );
      await _refreshDiagnosticsAndStorage();
      if (!mounted) return;
      final totalItems = _countExportedItems(payload);
      await showAdaptiveModalSheet<void>(
        context: context,
        title: l10n.pluginExportTitle,
        builder: (sheetContext) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.pluginExportSummary(totalItems, meta.fileName)),
              const SizedBox(height: 6),
              Text(
                _formatBytes(meta.sizeBytes),
                style: TextStyle(
                  fontSize: 12,
                  color: adaptiveSecondaryTextColor(sheetContext),
                ),
              ),
              const SizedBox(height: 14),
              AdaptiveButton(
                label: l10n.shareFile,
                icon: Icons.share_outlined,
                cupertinoIcon: CupertinoIcons.share,
                onPressed: () => backupService.shareBackupFile(
                  meta.filePath,
                  subject: meta.fileName,
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importFromPicker(AppLocalizations l10n) async {
    setState(() => _busy = true);
    try {
      final payload =
          await ref.read(backupFileServiceProvider).pickAndReadBackupJson();
      if (payload == null) return;
      await _applyImportPayload(payload, l10n);
    } catch (e) {
      if (mounted) {
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showLocalBackupsSheet(AppLocalizations l10n) async {
    final backupService = ref.read(backupFileServiceProvider);
    await showAdaptiveModalSheet<void>(
      context: context,
      title: l10n.settingsLocalBackups,
      builder: (sheetContext) => _localBackups.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.settingsNoLocalBackups),
            )
          : ListView.builder(
              shrinkWrap: true,
              itemCount: _localBackups.length,
              itemBuilder: (ctx, index) {
                final meta = _localBackups[index];
                return AdaptiveListTile(
                  title: Text(
                    meta.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(_formatBytes(meta.sizeBytes)),
                  trailing: AdaptiveIconButton(
                    icon: Icons.share_outlined,
                    cupertinoIcon: CupertinoIcons.share,
                    onPressed: () => backupService.shareBackupFile(
                      meta.filePath,
                      subject: meta.fileName,
                    ),
                  ),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    setState(() => _busy = true);
                    try {
                      final payload = await backupService.readBackupJson(
                        meta.filePath,
                      );
                      await _applyImportPayload(payload, l10n);
                    } catch (e) {
                      if (mounted) {
                        showAdaptiveFeedbackBanner(
                          context,
                          l10n.pluginActionError('$e'),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _busy = false);
                    }
                  },
                );
              },
            ),
    );
  }

  Future<void> _applyImportPayload(
    Map<String, dynamic> payload,
    AppLocalizations l10n,
  ) async {
    final results =
        await ref.read(moduleRegistryProvider).importAllData(payload);
    var imported = 0;
    var updated = 0;
    var skipped = 0;
    for (final r in results.values) {
      imported += r.importedCount;
      updated += r.updatedCount;
      skipped += r.skippedCount;
    }
    if (mounted) {
      showAdaptiveFeedbackBanner(
        context,
        l10n.pluginImportSummary(imported, updated, skipped),
      );
    }
  }

  Future<void> _cleanupOrphanPhotos(AppLocalizations l10n) async {
    setState(() => _busy = true);
    try {
      final referenced = <String>{};
      for (final module in ref.read(installedModulesProvider)) {
        final items = await module.queryItems(const FilterQuery());
        for (final item in items) {
          if (item.ownership.userPhotoObversePath != null) {
            referenced.add(item.ownership.userPhotoObversePath!);
          }
          if (item.ownership.userPhotoReversePath != null) {
            referenced.add(item.ownership.userPhotoReversePath!);
          }
        }
      }
      final removed = await ref
          .read(photoStorageServiceProvider)
          .cleanupOrphanedPhotos(referenced);
      await _refreshDiagnosticsAndStorage();
      if (mounted) {
        showAdaptiveFeedbackBanner(context, l10n.settingsCleanupResult(removed));
      }
    } catch (e) {
      if (mounted) {
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetAll(AppLocalizations l10n) async {
    final step1 = await showAdaptiveConfirmDialog(
      context: context,
      title: l10n.settingsResetTitle,
      message: l10n.settingsResetMessage,
      confirmLabel: l10n.confirm,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (!step1 || !mounted) return;

    final step2 = await showAdaptiveConfirmDialog(
      context: context,
      title: l10n.settingsResetConfirmStep2Title,
      message: l10n.settingsResetConfirmStep2Message,
      confirmLabel: l10n.settingsResetAll,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (!step2 || !mounted) return;

    setState(() => _busy = true);
    try {
      final photoStorage = ref.read(photoStorageServiceProvider);
      for (final module in ref.read(installedModulesProvider)) {
        await module.resetUserData();
        await photoStorage.deleteModulePhotos(module.metadata.id);
      }
      await _refreshDiagnosticsAndStorage();
      if (mounted) {
        showAdaptiveFeedbackBanner(context, l10n.settingsResetDone);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _permissionLabel(
    DiagnosticPermissionState? state,
    AppLocalizations l10n,
  ) {
    return switch (state) {
      DiagnosticPermissionState.granted => l10n.permGranted,
      DiagnosticPermissionState.denied => l10n.permDenied,
      DiagnosticPermissionState.permanentlyDenied => l10n.permPermanentlyDenied,
      DiagnosticPermissionState.restricted => l10n.permRestricted,
      DiagnosticPermissionState.limited => l10n.permLimited,
      DiagnosticPermissionState.unavailable || null => l10n.permUnavailable,
    };
  }

  int _countExportedItems(Map<String, dynamic> payload) {
    var count = 0;
    final modules = payload['modules'];
    if (modules is Map) {
      for (final mod in modules.values) {
        if (mod is Map) {
          final entries = mod['ownerships'] ?? mod['items'];
          if (entries is List) count += entries.length;
        }
      }
    } else {
      final entries = payload['ownerships'] ?? payload['items'];
      if (entries is List) count += entries.length;
    }
    return count;
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
