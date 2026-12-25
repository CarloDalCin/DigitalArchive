import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Manages local user-captured item photos strictly isolated per module under
/// `<appDocs>/photos/<moduleId>/`.
class PhotoStorageService {
  PhotoStorageService({this.baseDirectory});

  final Directory? baseDirectory;

  Future<Directory> _photosRootDir() async {
    final root = baseDirectory ?? await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'photos'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Directory> _modulePhotosDir(String moduleId) async {
    final root = await _photosRootDir();
    final dir = Directory(p.join(root.path, _sanitizeSegment(moduleId)));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Copies a captured/picked photo into app-managed module storage and returns
  /// the persistent absolute path.
  Future<String> saveUserPhoto({
    required String moduleId,
    required String itemId,
    required String side,
    required String sourcePath,
  }) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('Source photo does not exist', sourcePath);
    }
    final dir = await _modulePhotosDir(moduleId);
    final rawExt = p.extension(sourcePath).toLowerCase();
    final ext = (rawExt == '.png' || rawExt == '.webp' || rawExt == '.jpeg')
        ? rawExt
        : '.jpg';
    final safeItem = _sanitizeSegment(itemId);
    final safeSide = _sanitizeSegment(side);
    final stamp = DateTime.now().toUtc().microsecondsSinceEpoch;
    final dest = File(p.join(dir.path, '${safeItem}_${safeSide}_$stamp$ext'));

    final copied = await source.copy(dest.path);
    return copied.path;
  }

  Future<void> deletePhoto(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> deleteModulePhotos(String moduleId) async {
    final root = await _photosRootDir();
    final dir = Directory(p.join(root.path, _sanitizeSegment(moduleId)));
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  Future<int> calculateTotalPhotoBytes() async {
    final root = await _photosRootDir();
    return _directoryBytes(root);
  }

  Future<int> calculateModulePhotoBytes(String moduleId) async {
    final root = await _photosRootDir();
    final dir = Directory(p.join(root.path, _sanitizeSegment(moduleId)));
    return _directoryBytes(dir);
  }

  /// Deletes files inside the managed `photos/` directory that are not present
  /// in [referencedPaths], returning the number of deleted files.
  Future<int> cleanupOrphanedPhotos(Set<String> referencedPaths) async {
    final root = await _photosRootDir();
    if (!await root.exists()) return 0;

    final normalizedRefs = referencedPaths.map(p.normalize).toSet();
    var removed = 0;

    await for (final entity in root.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        final norm = p.normalize(entity.path);
        if (!normalizedRefs.contains(norm)) {
          await entity.delete();
          removed++;
        }
      }
    }
    return removed;
  }

  Future<int> _directoryBytes(Directory dir) async {
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  String _sanitizeSegment(String input) {
    return input.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  }
}
