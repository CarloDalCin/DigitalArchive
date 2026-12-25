import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/store/plugin_store_models.dart';
import '../../l10n/app_localizations.dart';
import '../shared/icon_mapper.dart';

/// Detail page for a [PluginStoreEntry] supporting install, enable/disable,
/// JSON backup export, uninstall, and schema preview for upcoming modules.
class PluginDetailScreen extends ConsumerStatefulWidget {
  const PluginDetailScreen({
    super.key,
    required this.entry,
  });

  final PluginStoreEntry entry;

  @override
  ConsumerState<PluginDetailScreen> createState() => _PluginDetailScreenState();
}

class _PluginDetailScreenState extends ConsumerState<PluginDetailScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeLocale = Localizations.localeOf(context);
    ref.watch(installedModuleRecordsProvider);
    final registry = ref.watch(moduleRegistryProvider);

    final entry = widget.entry;
    final isInstalled = registry.isInstalled(entry.id);
    final isEnabled = registry.isEnabled(entry.id);
    final hasFactory = registry.hasFactory(entry.id);
    final primary = adaptivePrimaryColor(context);
    final secondary = adaptiveSecondaryTextColor(context);

    return AdaptivePageScaffold(
      title: entry.localizedName(activeLocale),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          AdaptiveCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        resolveModuleIcon(context, entry.iconName),
                        size: 28,
                        color: primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.localizedName(activeLocale),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.pluginVersion(entry.version),
                            style: TextStyle(fontSize: 13, color: secondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  entry.localizedDescription(activeLocale),
                  style: const TextStyle(fontSize: 15, height: 1.4),
                ),
                const SizedBox(height: 16),
                if (_busy)
                  const Center(child: AdaptiveProgressIndicator())
                else if (isInstalled) ...[
                  SizedBox(
                    width: double.infinity,
                    child: AdaptiveButton(
                      label: l10n.pluginExportJson,
                      variant: AdaptiveButtonVariant.secondary,
                      icon: Icons.download_outlined,
                      cupertinoIcon: CupertinoIcons.share,
                      onPressed: () => _exportJson(context, l10n),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: AdaptiveButton(
                      label: l10n.pluginUninstall,
                      variant: AdaptiveButtonVariant.destructive,
                      icon: Icons.delete_outline,
                      cupertinoIcon: CupertinoIcons.delete,
                      onPressed: () =>
                          _confirmUninstall(context, l10n, activeLocale),
                    ),
                  ),
                ] else if (entry.availability == PluginAvailability.available &&
                    hasFactory) ...[
                  SizedBox(
                    width: double.infinity,
                    child: AdaptiveButton(
                      label: l10n.pluginInstall,
                      icon: Icons.add_circle_outline,
                      cupertinoIcon: CupertinoIcons.cloud_download,
                      onPressed: () => _install(context, l10n),
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: adaptiveGroupedBackgroundColor(context),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: adaptiveSeparatorColor(context),
                        width: 0.5,
                      ),
                    ),
                    child: Text(
                      l10n.pluginComingSoonNotice,
                      style: TextStyle(fontSize: 13, color: secondary),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isInstalled)
            AdaptiveListSection(
              children: [
                AdaptiveListTile(
                  title: Text(l10n.pluginEnabled),
                  trailing: AdaptiveSwitch(
                    value: isEnabled,
                    onChanged: _busy
                        ? null
                        : (enabled) => _toggleEnabled(context, l10n, enabled),
                  ),
                ),
              ],
            ),
          AdaptiveListSection(
            header: l10n.detailAttributes,
            children: [
              AdaptiveListTile(
                title: Text(l10n.pluginAuthor),
                additionalInfo: Text(entry.author),
              ),
              AdaptiveListTile(
                title: Text(l10n.pluginCategory),
                additionalInfo: Text(entry.category),
              ),
              AdaptiveListTile(
                title: Text(l10n.pluginDatabase),
                additionalInfo: Text(
                  entry.dbFileName,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              AdaptiveListTile(
                title: Text(l10n.pluginLanguages),
                additionalInfo: Text(
                  entry.supportedLocales
                      .map((l) => l.toUpperCase())
                      .join(', '),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Text(
              l10n.pluginSchemaPreview,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: secondary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final field in entry.schemaFields)
                  AdaptiveBadge(
                    label: field,
                    color: secondary.withValues(alpha: 0.12),
                    textColor: secondary,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _install(BuildContext context, AppLocalizations l10n) async {
    setState(() => _busy = true);
    try {
      await ref.read(moduleRegistryProvider).installModule(widget.entry.id);
      if (context.mounted) {
        showAdaptiveFeedbackBanner(context, l10n.storeBadgeInstalled);
      }
    } catch (e) {
      if (context.mounted) {
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleEnabled(
    BuildContext context,
    AppLocalizations l10n,
    bool enabled,
  ) async {
    setState(() => _busy = true);
    try {
      await ref
          .read(moduleRegistryProvider)
          .setModuleEnabled(widget.entry.id, enabled);
    } catch (e) {
      if (context.mounted) {
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmUninstall(
    BuildContext context,
    AppLocalizations l10n,
    Locale activeLocale,
  ) async {
    final confirmed = await showAdaptiveConfirmDialog(
      context: context,
      title: l10n.pluginUninstallTitle,
      message: l10n.pluginUninstallMessage(
        widget.entry.localizedName(activeLocale),
      ),
      confirmLabel: l10n.pluginUninstall,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(moduleRegistryProvider).uninstallModule(widget.entry.id);
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (context.mounted) {
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportJson(BuildContext context, AppLocalizations l10n) async {
    final module = ref.read(moduleRegistryProvider).getModule(widget.entry.id);
    if (module == null) return;

    setState(() => _busy = true);
    try {
      final data = await module.exportData();
      final pretty = const JsonEncoder.withIndent('  ').convert(data);
      final itemCount = (data['items'] is List)
          ? (data['items'] as List).length
          : 0;

      if (!context.mounted) return;
      await showAdaptiveModalSheet<void>(
        context: context,
        title: l10n.pluginExportTitle,
        builder: (sheetContext) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.pluginExportSummary(itemCount),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: adaptiveGroupedBackgroundColor(sheetContext),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      pretty.length > 2500
                          ? '${pretty.substring(0, 2500)}\n...'
                          : pretty,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AdaptiveButton(
                label: l10n.copyJson,
                icon: Icons.copy_outlined,
                cupertinoIcon: CupertinoIcons.doc_on_clipboard,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: pretty));
                  if (sheetContext.mounted) {
                    showAdaptiveFeedbackBanner(
                      sheetContext,
                      l10n.copiedToClipboard,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        showAdaptiveFeedbackBanner(context, l10n.pluginActionError('$e'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
