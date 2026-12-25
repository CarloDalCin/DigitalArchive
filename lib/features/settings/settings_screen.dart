import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/diagnostics/permission_diagnostics_service.dart';
import '../../core/domain/filter_spec.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/storage/backup_file_service.dart';
import '../../core/theme/theme_controller.dart';
import '../../l10n/app_localizations.dart';
import '../shared/icon_mapper.dart';
import 'module_settings_screen.dart';

/// Structured Settings screen featuring Appearance & Language, Module Management,
/// Data & Native JSON File Backup, Local Photo Storage, and Info & Diagnostics.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;
  int _photoBytes = 0;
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
      loadBackups(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeLocale = Localizations.localeOf(context);
    final currentLocalePref = ref.watch(localePreferenceProvider);
    final currentThemePref = ref.watch(themePreferenceProvider);
    final installedModules = ref.watch(installedModulesProvider);
    final registry = ref.watch(moduleRegistryProvider);
    final localizer = ref.watch(federatedLocalizerProvider);
    final secondary = adaptiveSecondaryTextColor(context);

    return AdaptivePageScaffold(
      title: l10n.settingsTitle,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          // --- Appearance & Language ---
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
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Text(
              l10n.settingsLanguageHint,
              style: TextStyle(fontSize: 12, color: secondary),
            ),
          ),

          // --- Module Management ---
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
                          'v${module.metadata.version} · ${l10n.settingsSupportedLocalesLabel(module.localization.supportedLocales.map((l) => l.languageCode.toUpperCase()).toSet().join(', '))}',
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

          // --- Info & Diagnostics ---
          AdaptiveListSection(
            header: l10n.settingsDiagnosticsSection,
            children: [
              AdaptiveListTile(
                title: Text(l10n.appTitle),
                subtitle: Text(l10n.settingsOfflineBadge),
                additionalInfo: const Text('2.0.0'),
              ),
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
                  isCupertino(context)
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
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: AdaptiveProgressIndicator()),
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
    final confirmed = await showAdaptiveConfirmDialog(
      context: context,
      title: l10n.settingsResetTitle,
      message: l10n.settingsResetMessage,
      confirmLabel: l10n.settingsResetAll,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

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
        if (mod is Map && mod['items'] is List) {
          count += (mod['items'] as List).length;
        }
      }
    } else if (payload['items'] is List) {
      count += (payload['items'] as List).length;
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
