import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../preferences/app_preferences.dart';

/// Descriptive User-Agent sent to Wikimedia Commons / remote hosts to avoid 403/429.
const String kWikimediaUserAgent =
    'DigitalArchiveApp/2.1 (https://github.com/CarloDalCin/DigitalArchive; Flutter offline-first collector)';

typedef WifiCheckCallback = Future<bool> Function();
typedef PreviewHttpFetcher = Future<Uint8List?> Function(
  Uri uri,
  Map<String, String> headers,
);

/// Lightweight disk cache for official reference preview thumbnails.
///
/// Stored under `getApplicationSupportDirectory()/preview_cache/<moduleId>/`
/// (excluded from user document / iCloud backups and strictly separated from
/// `<appDocs>/photos/` user-captured photos).
class PreviewImageCacheService {
  PreviewImageCacheService({
    this.baseDirectory,
    this.isOnWifiOverride,
    this.httpFetcherOverride,
  });

  final Directory? baseDirectory;
  final WifiCheckCallback? isOnWifiOverride;
  final PreviewHttpFetcher? httpFetcherOverride;

  final Map<String, Future<File?>> _inFlight = {};

  Future<Directory> _cacheRootDir() async {
    final root = baseDirectory ?? await getApplicationSupportDirectory();
    final dir = Directory(p.join(root.path, 'preview_cache'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Directory> _moduleCacheDir(String moduleId) async {
    final root = await _cacheRootDir();
    final safeModule = moduleId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final dir = Directory(p.join(root.path, safeModule));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _cacheFileName(String url) {
    final bytes = utf8.encode(url);
    var h1 = 0x811c9dc5;
    var h2 = 0x050c5d1f;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xFFFFFFFF;
      h2 ^= (b + 17) & 0xFF;
      h2 = (h2 * 0x85ebca6b) & 0xFFFFFFFF;
    }
    final hex1 = h1.toRadixString(16).padLeft(8, '0');
    final hex2 = h2.toRadixString(16).padLeft(8, '0');
    return '$hex1${hex2}_${bytes.length}.img';
  }

  /// Returns an already cached local preview file if present, without network access.
  Future<File?> getCachedFile({
    required String moduleId,
    required String url,
  }) async {
    final dir = await _moduleCacheDir(moduleId);
    final file = File(p.join(dir.path, _cacheFileName(url)));
    if (await file.exists() && await file.length() > 0) {
      return file;
    }
    return null;
  }

  /// Returns a cached preview file if available; otherwise downloads it only
  /// when allowed by [policy] (`always` or `wifiOnly`), persisting atomically.
  Future<File?> getOrFetchPreview({
    required String moduleId,
    required String url,
    required PreviewDownloadPolicy policy,
  }) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return null;

    final existing = await getCachedFile(moduleId: moduleId, url: trimmed);
    if (existing != null) return existing;

    if (policy == PreviewDownloadPolicy.disabled) {
      return null;
    }

    if (policy == PreviewDownloadPolicy.wifiOnly) {
      final onWifi = await _isOnWifi();
      if (!onWifi) return null;
    }

    final flightKey = '$moduleId|$trimmed';
    final ongoing = _inFlight[flightKey];
    if (ongoing != null) return ongoing;

    final future = _downloadAndPersist(moduleId, trimmed);
    _inFlight[flightKey] = future;
    try {
      return await future;
    } finally {
      _inFlight.remove(flightKey);
    }
  }

  Future<File?> _downloadAndPersist(String moduleId, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }

    final headers = const <String, String>{
      'User-Agent': kWikimediaUserAgent,
      'Accept': 'image/webp,image/png,image/jpeg,image/*,*/*;q=0.8',
    };

    try {
      final bytes = httpFetcherOverride != null
          ? await httpFetcherOverride!(uri, headers)
          : await _defaultFetch(uri, headers);
      if (bytes == null || bytes.isEmpty) return null;

      final dir = await _moduleCacheDir(moduleId);
      final target = File(p.join(dir.path, _cacheFileName(url)));
      final tmp = File('${target.path}.tmp');
      await tmp.writeAsBytes(bytes, flush: true);
      if (await target.exists()) {
        await target.delete();
      }
      return await tmp.rename(target.path);
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List?> _defaultFetch(
    Uri uri,
    Map<String, String> headers,
  ) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10)
      ..userAgent = kWikimediaUserAgent;
    try {
      final request = await client.getUrl(uri);
      headers.forEach(request.headers.set);
      request.followRedirects = true;
      final response = await request.close().timeout(
        const Duration(seconds: 12),
      );
      if (response.statusCode != HttpStatus.ok) {
        return null;
      }
      final builder = BytesBuilder(copy: false);
      await for (final chunk in response) {
        builder.add(chunk);
      }
      return builder.takeBytes();
    } finally {
      client.close(force: true);
    }
  }

  Future<bool> _isOnWifi() async {
    if (isOnWifiOverride != null) {
      return isOnWifiOverride!();
    }
    try {
      final results = await Connectivity().checkConnectivity();
      return results.contains(ConnectivityResult.wifi) ||
          results.contains(ConnectivityResult.ethernet);
    } on MissingPluginException {
      return false;
    } on UnsupportedError {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Calculates total bytes used strictly inside `preview_cache/`.
  Future<int> calculateCacheBytes() async {
    final root = await _cacheRootDir();
    if (!await root.exists()) return 0;
    var total = 0;
    await for (final entity in root.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  /// Deletes ONLY `preview_cache/`, never touching user-captured photos.
  Future<void> clearCache() async {
    final root = await _cacheRootDir();
    if (await root.exists()) {
      await root.delete(recursive: true);
    }
  }
}
