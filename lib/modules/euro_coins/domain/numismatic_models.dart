import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Represents a currency system (e.g. Euro, historical Lira, Roman Denarius).
@immutable
class CurrencySystem {
  const CurrencySystem({
    required this.id,
    required this.code,
    required this.nameKey,
    required this.symbol,
    required this.minorUnitFactor,
    this.era = 'modern',
  });

  final String id;
  final String code;
  final String nameKey;
  final String symbol;
  final int minorUnitFactor;
  final String era;

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'nameKey': nameKey,
    'symbol': symbol,
    'minorUnitFactor': minorUnitFactor,
    'era': era,
  };

  factory CurrencySystem.fromJson(Map<String, dynamic> json) {
    return CurrencySystem(
      id: json['id'] as String,
      code: json['code'] as String,
      nameKey: json['nameKey'] as String,
      symbol: json['symbol'] as String,
      minorUnitFactor: (json['minorUnitFactor'] as num).toInt(),
      era: (json['era'] as String?) ?? 'modern',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CurrencySystem &&
        other.id == id &&
        other.code == code &&
        other.nameKey == nameKey &&
        other.symbol == symbol &&
        other.minorUnitFactor == minorUnitFactor &&
        other.era == era;
  }

  @override
  int get hashCode =>
      Object.hash(id, code, nameKey, symbol, minorUnitFactor, era);
}

/// Represents an issuing state, microstate, or historical authority.
@immutable
class Issuer {
  const Issuer({
    required this.id,
    this.isoCode,
    required this.nameKey,
    required this.currencySystemId,
    this.authorityKey,
  });

  final String id;
  final String? isoCode;
  final String nameKey;
  final String currencySystemId;
  final String? authorityKey;

  Map<String, dynamic> toJson() => {
    'id': id,
    'isoCode': isoCode,
    'nameKey': nameKey,
    'currencySystemId': currencySystemId,
    'authorityKey': authorityKey,
  };

  factory Issuer.fromJson(Map<String, dynamic> json) {
    return Issuer(
      id: json['id'] as String,
      isoCode: json['isoCode'] as String?,
      nameKey: json['nameKey'] as String,
      currencySystemId: json['currencySystemId'] as String,
      authorityKey: json['authorityKey'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Issuer &&
        other.id == id &&
        other.isoCode == isoCode &&
        other.nameKey == nameKey &&
        other.currencySystemId == currencySystemId &&
        other.authorityKey == authorityKey;
  }

  @override
  int get hashCode =>
      Object.hash(id, isoCode, nameKey, currencySystemId, authorityKey);
}

/// Discriminator for numismatic item categories supported by the schema.
enum CoinItemKind {
  coin('coin'),
  ancientCoin('ancient_coin'),
  banknote('banknote');

  const CoinItemKind(this.storageKey);

  final String storageKey;

  static CoinItemKind fromStorageKey(String? raw) {
    for (final kind in CoinItemKind.values) {
      if (kind.storageKey == raw) return kind;
    }
    return CoinItemKind.coin;
  }
}

/// Euro coin issue classification.
enum EuroIssueType {
  circulation('circulation'),
  commemorative2Eur('commemorative_2eur');

  const EuroIssueType(this.storageKey);

  final String storageKey;

  static EuroIssueType fromStorageKey(String? raw) {
    for (final type in EuroIssueType.values) {
      if (type.storageKey == raw) return type;
    }
    return EuroIssueType.circulation;
  }
}

/// Controls which circulation variants count toward Euro catalog views & stats.
enum EuroCollectionMode {
  byTypeCountry('by_type_country'),
  byYearSeries('by_year_series'),
  withGermanMints('with_german_mints');

  const EuroCollectionMode(this.storageKey);

  final String storageKey;

  static EuroCollectionMode fromStorageKey(String? raw) {
    for (final mode in EuroCollectionMode.values) {
      if (mode.storageKey == raw) return mode;
    }
    return EuroCollectionMode.byTypeCountry;
  }
}

/// Sealed extension payload stored in `catalog_items.extra_attributes_json`.
///
/// Enables future ancient coin, world coin, and banknote modules to enrich
/// catalog entries without altering the core schema.
@immutable
sealed class NumismaticExtension {
  const NumismaticExtension();

  String get extensionType;

  Map<String, dynamic> toJson();

  String toJsonString() => jsonEncode(toJson());

  static NumismaticExtension? fromJson(Map<String, dynamic> json) {
    return switch (json['extensionType']) {
      AncientCoinExtension.typeKey => AncientCoinExtension.fromJson(json),
      WorldCoinExtension.typeKey => WorldCoinExtension.fromJson(json),
      BanknoteExtension.typeKey => BanknoteExtension.fromJson(json),
      _ => null,
    };
  }

  static NumismaticExtension? tryFromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw.trim() == '{}') {
      return null;
    }
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return fromJson(decoded);
    }
    return null;
  }
}

/// Metadata extension for ancient and medieval hammered/cast coins.
@immutable
final class AncientCoinExtension extends NumismaticExtension {
  const AncientCoinExtension({
    required this.historicalPeriod,
    required this.mintCity,
    required this.issuingAuthority,
    required this.metal,
    required this.weightGrams,
    required this.diameterMm,
  });

  static const String typeKey = 'ancient_coin';

  final String historicalPeriod;
  final String mintCity;
  final String issuingAuthority;
  final String metal;
  final double weightGrams;
  final double diameterMm;

  @override
  String get extensionType => typeKey;

  @override
  Map<String, dynamic> toJson() => {
    'extensionType': typeKey,
    'historicalPeriod': historicalPeriod,
    'mintCity': mintCity,
    'issuingAuthority': issuingAuthority,
    'metal': metal,
    'weightGrams': weightGrams,
    'diameterMm': diameterMm,
  };

  factory AncientCoinExtension.fromJson(Map<String, dynamic> json) {
    return AncientCoinExtension(
      historicalPeriod: json['historicalPeriod'] as String,
      mintCity: json['mintCity'] as String,
      issuingAuthority: json['issuingAuthority'] as String,
      metal: json['metal'] as String,
      weightGrams: (json['weightGrams'] as num).toDouble(),
      diameterMm: (json['diameterMm'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AncientCoinExtension &&
        other.historicalPeriod == historicalPeriod &&
        other.mintCity == mintCity &&
        other.issuingAuthority == issuingAuthority &&
        other.metal == metal &&
        other.weightGrams == weightGrams &&
        other.diameterMm == diameterMm;
  }

  @override
  int get hashCode => Object.hash(
    historicalPeriod,
    mintCity,
    issuingAuthority,
    metal,
    weightGrams,
    diameterMm,
  );
}

/// Metadata extension for non-Euro world circulation and bullion coins.
@immutable
final class WorldCoinExtension extends NumismaticExtension {
  const WorldCoinExtension({
    required this.currencyCode,
    required this.alloy,
    required this.edgeType,
  });

  static const String typeKey = 'world_coin';

  final String currencyCode;
  final String alloy;
  final String edgeType;

  @override
  String get extensionType => typeKey;

  @override
  Map<String, dynamic> toJson() => {
    'extensionType': typeKey,
    'currencyCode': currencyCode,
    'alloy': alloy,
    'edgeType': edgeType,
  };

  factory WorldCoinExtension.fromJson(Map<String, dynamic> json) {
    return WorldCoinExtension(
      currencyCode: json['currencyCode'] as String,
      alloy: json['alloy'] as String,
      edgeType: json['edgeType'] as String,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WorldCoinExtension &&
        other.currencyCode == currencyCode &&
        other.alloy == alloy &&
        other.edgeType == edgeType;
  }

  @override
  int get hashCode => Object.hash(currencyCode, alloy, edgeType);
}

/// Metadata extension for paper and polymer banknotes.
@immutable
final class BanknoteExtension extends NumismaticExtension {
  const BanknoteExtension({
    required this.serialPrefix,
    required this.serialNumber,
    required this.signature,
    required this.printerCode,
    required this.paperType,
  });

  static const String typeKey = 'banknote';

  final String serialPrefix;
  final String serialNumber;
  final String signature;
  final String printerCode;
  final String paperType;

  @override
  String get extensionType => typeKey;

  @override
  Map<String, dynamic> toJson() => {
    'extensionType': typeKey,
    'serialPrefix': serialPrefix,
    'serialNumber': serialNumber,
    'signature': signature,
    'printerCode': printerCode,
    'paperType': paperType,
  };

  factory BanknoteExtension.fromJson(Map<String, dynamic> json) {
    return BanknoteExtension(
      serialPrefix: json['serialPrefix'] as String,
      serialNumber: json['serialNumber'] as String,
      signature: json['signature'] as String,
      printerCode: json['printerCode'] as String,
      paperType: json['paperType'] as String,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BanknoteExtension &&
        other.serialPrefix == serialPrefix &&
        other.serialNumber == serialNumber &&
        other.signature == signature &&
        other.printerCode == printerCode &&
        other.paperType == paperType;
  }

  @override
  int get hashCode => Object.hash(
    serialPrefix,
    serialNumber,
    signature,
    printerCode,
    paperType,
  );
}
