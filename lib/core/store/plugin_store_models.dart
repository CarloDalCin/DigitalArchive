import 'dart:ui';

import 'package:flutter/foundation.dart';

enum PluginAvailability {
  available('available'),
  comingSoon('comingSoon');

  const PluginAvailability(this.jsonValue);
  final String jsonValue;

  static PluginAvailability fromJson(String? raw) {
    return PluginAvailability.values.firstWhere(
      (a) => a.jsonValue == raw,
      orElse: () => PluginAvailability.comingSoon,
    );
  }
}

enum PluginStoreFilter {
  all,
  installed,
  available,
  comingSoon,
}

@immutable
class PluginStoreEntry {
  const PluginStoreEntry({
    required this.id,
    required this.version,
    required this.author,
    required this.availability,
    required this.category,
    required this.iconName,
    required this.dbFileName,
    required this.supportedLocales,
    required this.names,
    required this.summaries,
    required this.descriptions,
    required this.schemaFields,
  });

  factory PluginStoreEntry.fromJson(Map<String, dynamic> json) {
    Map<String, String> readLocalizedMap(Object? value) {
      if (value is Map) {
        return value.map(
          (k, v) => MapEntry(k.toString().toLowerCase(), v.toString()),
        );
      }
      return const {};
    }

    return PluginStoreEntry(
      id: json['id'] as String,
      version: json['version'] as String,
      author: (json['author'] as String?) ?? 'Digital Archive',
      availability: PluginAvailability.fromJson(json['availability'] as String?),
      category: (json['category'] as String?) ?? 'general',
      iconName: (json['iconName'] as String?) ?? 'extension',
      dbFileName: (json['dbFileName'] as String?) ?? 'module_${json['id']}.sqlite',
      supportedLocales: ((json['supportedLocales'] as List?) ?? const [])
          .map((e) => e.toString().toLowerCase())
          .toList(growable: false),
      names: readLocalizedMap(json['name']),
      summaries: readLocalizedMap(json['summary']),
      descriptions: readLocalizedMap(json['description']),
      schemaFields: ((json['schemaFields'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(growable: false),
    );
  }

  final String id;
  final String version;
  final String author;
  final PluginAvailability availability;
  final String category;
  final String iconName;
  final String dbFileName;
  final List<String> supportedLocales;
  final Map<String, String> names;
  final Map<String, String> summaries;
  final Map<String, String> descriptions;
  final List<String> schemaFields;

  String localizedName(Locale locale) => _pick(names, locale, fallback: id);
  String localizedSummary(Locale locale) => _pick(summaries, locale, fallback: '');
  String localizedDescription(Locale locale) =>
      _pick(descriptions, locale, fallback: '');

  String _pick(
    Map<String, String> values,
    Locale locale, {
    required String fallback,
  }) {
    final full = locale.countryCode != null && locale.countryCode!.isNotEmpty
        ? '${locale.languageCode}_${locale.countryCode}'.toLowerCase()
        : locale.languageCode.toLowerCase();
    final lang = locale.languageCode.toLowerCase();

    return values[full] ??
        values[lang] ??
        values['en'] ??
        (values.isNotEmpty ? values.values.first : fallback);
  }
}
