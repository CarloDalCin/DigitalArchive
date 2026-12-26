import 'dart:io';
import 'dart:typed_data';

import 'package:digital_archive/core/preferences/app_preferences.dart';
import 'package:digital_archive/core/storage/preview_image_cache_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('preview_cache_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('respects disabled, wifiOnly, always policies, User-Agent, and offline hits', () async {
    var fetchCount = 0;
    Map<String, String>? lastHeaders;
    var onWifi = false;

    final service = PreviewImageCacheService(
      baseDirectory: tempDir,
      isOnWifiOverride: () async => onWifi,
      httpFetcherOverride: (uri, headers) async {
        fetchCount++;
        lastHeaders = headers;
        return Uint8List.fromList(const [137, 80, 78, 71, 1, 2, 3, 4]);
      },
    );

    const url = 'https://upload.wikimedia.org/sample_coin.png';

    // Disabled policy never fetches.
    expect(
      await service.getOrFetchPreview(
        moduleId: 'euro_coins',
        url: url,
        policy: PreviewDownloadPolicy.disabled,
      ),
      isNull,
    );
    expect(fetchCount, 0);

    // wifiOnly skips when offline/cellular.
    expect(
      await service.getOrFetchPreview(
        moduleId: 'euro_coins',
        url: url,
        policy: PreviewDownloadPolicy.wifiOnly,
      ),
      isNull,
    );
    expect(fetchCount, 0);

    // wifiOnly fetches when on Wi-Fi and sends descriptive User-Agent.
    onWifi = true;
    final fetched = await service.getOrFetchPreview(
      moduleId: 'euro_coins',
      url: url,
      policy: PreviewDownloadPolicy.wifiOnly,
    );
    expect(fetched, isNotNull);
    expect(await fetched!.exists(), isTrue);
    expect(fetchCount, 1);
    expect(lastHeaders?['User-Agent'], kWikimediaUserAgent);

    // Already cached file is returned even when policy is disabled.
    final offlineHit = await service.getOrFetchPreview(
      moduleId: 'euro_coins',
      url: url,
      policy: PreviewDownloadPolicy.disabled,
    );
    expect(offlineHit?.path, fetched.path);
    expect(fetchCount, 1);

    // Another URL under always policy fetches regardless of Wi-Fi status.
    onWifi = false;
    final second = await service.getOrFetchPreview(
      moduleId: 'euro_coins',
      url: 'https://upload.wikimedia.org/sample_coin_2.png',
      policy: PreviewDownloadPolicy.always,
    );
    expect(second, isNotNull);
    expect(fetchCount, 2);
  });

  test('calculateCacheBytes and clearCache isolate preview_cache from user photos', () async {
    final photosDir = Directory('${tempDir.path}/photos/euro_coins');
    await photosDir.create(recursive: true);
    final userPhoto = File('${photosDir.path}/user_front.jpg');
    await userPhoto.writeAsBytes(List.filled(64, 9));

    final service = PreviewImageCacheService(
      baseDirectory: tempDir,
      httpFetcherOverride: (_, _) async => Uint8List.fromList(List.filled(10, 5)),
    );
    await service.getOrFetchPreview(
      moduleId: 'euro_coins',
      url: 'https://upload.wikimedia.org/cached.png',
      policy: PreviewDownloadPolicy.always,
    );

    expect(await service.calculateCacheBytes(), 10);
    await service.clearCache();
    expect(await service.calculateCacheBytes(), 0);
    expect(await userPhoto.exists(), isTrue);
  });
}
