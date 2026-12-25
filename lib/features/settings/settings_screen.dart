import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/adaptive_ui/adaptive_ui.dart';
import '../../core/localization/locale_controller.dart';
import '../../l10n/app_localizations.dart';
import '../shared/icon_mapper.dart';

/// Settings screen with persisted language switcher (System/IT/EN) and
/// installed modules summary including supported languages per module.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final activeLocale = Localizations.localeOf(context);
    final currentPref = ref.watch(localePreferenceProvider);
    final installedModules = ref.watch(installedModulesProvider);
    final registry = ref.watch(moduleRegistryProvider);
    final localizer = ref.watch(federatedLocalizerProvider);

    return AdaptivePageScaffold(
      title: l10n.settingsTitle,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Text(
              l10n.settingsLanguageSection,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: adaptiveSecondaryTextColor(context),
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
              selected: currentPref,
              onChanged: (pref) =>
                  ref.read(localePreferenceProvider.notifier).setPreference(pref),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Text(
              l10n.settingsLanguageHint,
              style: TextStyle(
                fontSize: 12,
                color: adaptiveSecondaryTextColor(context),
              ),
            ),
          ),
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
                          l10n.settingsSupportedLocalesLabel(
                            module.localization.supportedLocales
                                .map((l) => l.languageCode.toUpperCase())
                                .toSet()
                                .join(', '),
                          ),
                        ),
                        additionalInfo: Text('v${module.metadata.version}'),
                        trailing: AdaptiveBadge(
                          label: registry.isEnabled(module.metadata.id)
                              ? l10n.settingsModuleStatusEnabled
                              : l10n.settingsModuleStatusDisabled,
                        ),
                        onTap: () =>
                            ref.read(rootTabIndexProvider.notifier).selectTab(1),
                      ),
                  ],
          ),
          AdaptiveListSection(
            header: l10n.settingsAppInfoSection,
            children: [
              AdaptiveListTile(
                title: Text(l10n.appTitle),
                subtitle: Text(l10n.settingsOfflineBadge),
                additionalInfo: const Text('1.0.0'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
