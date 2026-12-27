import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/domain/collection_module.dart';
import '../../core/domain/module_settings.dart';
import '../../l10n/app_localizations.dart';

/// Renders declarative [CollectionModule.settingsSchema] controls alongside
/// per-module backup, import, and safe reset actions.
class ModuleSettingsScreen extends ConsumerStatefulWidget {
  const ModuleSettingsScreen({
    super.key,
    required this.moduleId,
  });

  final String moduleId;

  @override
  ConsumerState<ModuleSettingsScreen> createState() =>
      _ModuleSettingsScreenState();
}

class _ModuleSettingsScreenState extends ConsumerState<ModuleSettingsScreen> {
  bool _busy = false;
  int _photoBytes = 0;

  @override
  void initState() {
    super.initState();
    _loadPhotoBytes();
  }

  Future<void> _loadPhotoBytes() async {
    final bytes = await ref
        .read(photoStorageServiceProvider)
        .calculateModulePhotoBytes(widget.moduleId);
    if (mounted) setState(() => _photoBytes = bytes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeLocale = Localizations.localeOf(context);
    ref.watch(installedModuleRecordsProvider);
    final registry = ref.watch(moduleRegistryProvider);
    final module = registry.getModule(widget.moduleId);
    final localizer = ref.watch(federatedLocalizerProvider);

    if (module == null) {
      return AdaptivePageScaffold(
        title: l10n.settingsModuleSettingsTitle,
        body: Center(child: Text(l10n.errorGeneric)),
      );
    }

    final title = localizer.translate(
      module.localization,
      activeLocale,
      module.metadata.titleKey,
    );
    final isEnabled = registry.isEnabled(module.metadata.id);
    final settings = module.currentSettings;

    return AdaptivePageScaffold(
      title: title,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          AdaptiveListSection(
            children: [
              AdaptiveListTile(
                title: Text(l10n.pluginEnabled),
                trailing: AdaptiveSwitch(
                  value: isEnabled,
                  onChanged: _busy
                      ? null
                      : (v) async {
                          setState(() => _busy = true);
                          try {
                            await registry.setModuleEnabled(
                              module.metadata.id,
                              v,
                            );
                          } finally {
                            if (mounted) setState(() => _busy = false);
                          }
                        },
                ),
              ),
              AdaptiveListTile(
                title: Text(l10n.settingsVersionLabel),
                additionalInfo: Text('v${module.metadata.version}'),
              ),
              if (module.metadata.catalogVersion != null)
                AdaptiveListTile(
                  title: const Text('Catalog'),
                  additionalInfo: Text('v${module.metadata.catalogVersion}'),
                ),
              AdaptiveListTile(
                title: Text(l10n.pluginLanguages),
                additionalInfo: Text(
                  module.localization.supportedLocales
                      .map((l) => l.languageCode.toUpperCase())
                      .toSet()
                      .join(', '),
                ),
              ),
              AdaptiveListTile(
                title: Text(l10n.settingsPhotoStorage),
                additionalInfo: Text(_formatBytes(_photoBytes)),
              ),
            ],
          ),
          if (module.settingsSchema.isNotEmpty)
            AdaptiveListSection(
              header: l10n.settingsModulePreferences,
              children: [
                for (final def in module.settingsSchema)
                  _buildSettingTile(context, module, def, settings[def.key], activeLocale),
              ],
            ),
          AdaptiveListSection(
            header: l10n.settingsDataSection,
            children: [
              AdaptiveListTile(
                leading: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.share
                      : Icons.download_outlined,
                ),
                title: Text(l10n.pluginExportJson),
                onTap: _busy ? null : () => _exportModule(module, l10n),
              ),
              AdaptiveListTile(
                leading: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.cloud_download
                      : Icons.upload_file_outlined,
                ),
                title: Text(l10n.pluginImportJson),
                onTap: _busy ? null : () => _importModule(module, l10n),
              ),
              AdaptiveListTile(
                leading: Icon(
                  isCupertino(context)
                      ? CupertinoIcons.trash
                      : Icons.restart_alt_outlined,
                  color: adaptiveErrorColor(context),
                ),
                title: Text(
                  l10n.settingsResetAll,
                  style: TextStyle(color: adaptiveErrorColor(context)),
                ),
                onTap: _busy ? null : () => _resetModule(module, l10n),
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

  Widget _buildSettingTile(
    BuildContext context,
    CollectionModule module,
    ModuleSettingDefinition def,
    Object? currentValue,
    Locale activeLocale,
  ) {
    final localizer = ref.read(federatedLocalizerProvider);
    final label = localizer.translate(
      module.localization,
      activeLocale,
      def.labelKey,
    );
    final desc = def.descriptionKey != null
        ? localizer.translate(
            module.localization,
            activeLocale,
            def.descriptionKey!,
          )
        : null;

    if (def.type == ModuleSettingType.boolean) {
      final boolVal = currentValue is bool
          ? currentValue
          : (def.defaultValue is bool ? def.defaultValue as bool : false);
      return AdaptiveListTile(
        title: Text(label),
        subtitle: desc != null ? Text(desc) : null,
        trailing: AdaptiveSwitch(
          value: boolVal,
          onChanged: _busy
              ? null
              : (next) async {
                  setState(() => _busy = true);
                  try {
                    await ref
                        .read(moduleRegistryProvider)
                        .updateModuleSetting(module.metadata.id, def.key, next);
                  } finally {
                    if (mounted) setState(() => _busy = false);
                  }
                },
        ),
      );
    }

    final activeVal = (currentValue ?? def.defaultValue).toString();
    ModuleSettingOption? activeOption;
    for (final opt in def.options) {
      if (opt.value == activeVal) {
        activeOption = opt;
        break;
      }
    }
    final displayVal = activeOption != null
        ? localizer.translate(
            module.localization,
            activeLocale,
            activeOption.labelKey,
          )
        : activeVal;

    return AdaptiveListTile(
      title: Text(label),
      subtitle: desc != null ? Text(desc) : null,
      additionalInfo: Text(displayVal),
      onTap: _busy
          ? null
          : () async {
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
                          ),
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
                setState(() => _busy = true);
                try {
                  await ref
                      .read(moduleRegistryProvider)
                      .updateModuleSetting(module.metadata.id, def.key, picked);
                } finally {
                  if (mounted) setState(() => _busy = false);
                }
              }
            },
    );
  }

  Future<void> _exportModule(
    CollectionModule module,
    AppLocalizations l10n,
  ) async {
    setState(() => _busy = true);
    try {
      final data = await module.exportData();
      final backupService = ref.read(backupFileServiceProvider);
      final meta = await backupService.saveBackupJson(
        baseName: 'digital_archive_${module.metadata.id}',
        payload: data,
      );
      if (!mounted) return;
      final exportedList = data['ownerships'] ?? data['items'];
      final itemCount = exportedList is List ? exportedList.length : 0;
      await showAdaptiveModalSheet<void>(
        context: context,
        title: l10n.pluginExportTitle,
        builder: (sheetContext) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.pluginExportSummary(itemCount, meta.fileName)),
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
                onPressed: () async {
                  await backupService.shareBackupFile(
                    meta.filePath,
                    subject: meta.fileName,
                  );
                },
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

  Future<void> _importModule(
    CollectionModule module,
    AppLocalizations l10n,
  ) async {
    setState(() => _busy = true);
    try {
      final payload =
          await ref.read(backupFileServiceProvider).pickAndReadBackupJson();
      if (payload == null) return;
      final result = await module.importData(payload, merge: true);
      if (mounted) {
        showAdaptiveFeedbackBanner(
          context,
          l10n.pluginImportSummary(
            result.importedCount,
            result.updatedCount,
            result.skippedCount,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetModule(
    CollectionModule module,
    AppLocalizations l10n,
  ) async {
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
      await module.resetUserData();
      await ref
          .read(photoStorageServiceProvider)
          .deleteModulePhotos(module.metadata.id);
      await _loadPhotoBytes();
      if (mounted) {
        showAdaptiveFeedbackBanner(context, l10n.settingsResetDone);
      }
    } catch (e) {
      if (mounted) {
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
