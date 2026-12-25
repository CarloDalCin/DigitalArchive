import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Factory responsible for opening and deleting isolated SQLite databases.
///
/// Each [CollectionModule] receives its own independent file/executor so modules
/// can be installed, exported, backed up, or uninstalled without affecting others.
abstract interface class ModuleDbFactory {
  Future<QueryExecutor> openExecutor(String dbFileName);
  Future<void> deleteDatabaseFile(String dbFileName);
  Future<bool> exists(String dbFileName);
}

/// Production filesystem implementation storing module DBs under `<appDocs>/modules/`.
class FileSystemModuleDbFactory implements ModuleDbFactory {
  FileSystemModuleDbFactory({this.baseDirectory});

  final Directory? baseDirectory;

  Future<Directory> _modulesDir() async {
    final root = baseDirectory ?? await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'modules'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> _resolveFile(String dbFileName) async {
    final dir = await _modulesDir();
    final safeName = p.basename(dbFileName);
    return File(p.join(dir.path, safeName));
  }

  /// Opens the central application database (`core_app.sqlite`).
  Future<QueryExecutor> openCoreExecutor({
    String fileName = 'core_app.sqlite',
  }) async {
    final root = baseDirectory ?? await getApplicationDocumentsDirectory();
    if (!await root.exists()) {
      await root.create(recursive: true);
    }
    final file = File(p.join(root.path, p.basename(fileName)));
    return NativeDatabase.createInBackground(file);
  }

  @override
  Future<QueryExecutor> openExecutor(String dbFileName) async {
    final file = await _resolveFile(dbFileName);
    return NativeDatabase.createInBackground(file);
  }

  @override
  Future<void> deleteDatabaseFile(String dbFileName) async {
    final file = await _resolveFile(dbFileName);
    for (final suffix in const ['', '-wal', '-shm']) {
      final target = File('${file.path}$suffix');
      if (await target.exists()) {
        await target.delete();
      }
    }
  }

  @override
  Future<bool> exists(String dbFileName) async {
    final file = await _resolveFile(dbFileName);
    return file.exists();
  }
}

/// In-memory implementation used for unit and widget tests.
class InMemoryModuleDbFactory implements ModuleDbFactory {
  final Set<String> createdFiles = {};
  final Set<String> deletedFiles = {};

  @override
  Future<QueryExecutor> openExecutor(String dbFileName) async {
    createdFiles.add(dbFileName);
    return NativeDatabase.memory();
  }

  @override
  Future<void> deleteDatabaseFile(String dbFileName) async {
    createdFiles.remove(dbFileName);
    deletedFiles.add(dbFileName);
  }

  @override
  Future<bool> exists(String dbFileName) async {
    return createdFiles.contains(dbFileName);
  }
}
