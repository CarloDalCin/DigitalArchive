import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Metadata describing a locally persisted JSON backup file.
@immutable
class BackupFileMetadata {
  const BackupFileMetadata({
    required this.fileName,
    required this.filePath,
    required this.modifiedAt,
    required this.sizeBytes,
  });

  final String fileName;
  final String filePath;
  final DateTime modifiedAt;
  final int sizeBytes;
}

/// Manages real `.json` backup files plus native OS share/file-picker flows.
abstract interface class BackupFileService {
  Future<BackupFileMetadata> saveBackupJson({
    required String baseName,
    required Map<String, dynamic> payload,
  });

  Future<List<BackupFileMetadata>> listLocalBackups();

  Future<Map<String, dynamic>> readBackupJson(String filePath);

  Future<void> shareBackupFile(String filePath, {String? subject});

  /// Returns the selected JSON payload via native file picker, or `null` if cancelled.
  Future<Map<String, dynamic>?> pickAndReadBackupJson();

  Future<void> deleteBackupFile(String filePath);
}

class LocalBackupFileService implements BackupFileService {
  LocalBackupFileService({this.baseDirectory});

  final Directory? baseDirectory;

  Future<Directory> _backupsDir() async {
    final root = baseDirectory ?? await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'backups'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  @override
  Future<BackupFileMetadata> saveBackupJson({
    required String baseName,
    required Map<String, dynamic> payload,
  }) async {
    final dir = await _backupsDir();
    final now = DateTime.now().toUtc();
    final stamp =
        '${now.year}${_two(now.month)}${_two(now.day)}_${_two(now.hour)}${_two(now.minute)}${_two(now.second)}';
    final safeBase = baseName.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final fileName = '${safeBase}_$stamp.json';
    final file = File(p.join(dir.path, fileName));

    final encoded = const JsonEncoder.withIndent('  ').convert(payload);
    await file.writeAsString(encoded);

    final stat = await file.stat();
    return BackupFileMetadata(
      fileName: fileName,
      filePath: file.path,
      modifiedAt: stat.modified.toUtc(),
      sizeBytes: stat.size,
    );
  }

  @override
  Future<List<BackupFileMetadata>> listLocalBackups() async {
    final dir = await _backupsDir();
    if (!await dir.exists()) return const [];

    final entries = <BackupFileMetadata>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is File && p.extension(entity.path).toLowerCase() == '.json') {
        final stat = await entity.stat();
        entries.add(
          BackupFileMetadata(
            fileName: p.basename(entity.path),
            filePath: entity.path,
            modifiedAt: stat.modified.toUtc(),
            sizeBytes: stat.size,
          ),
        );
      }
    }

    entries.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    return entries;
  }

  @override
  Future<Map<String, dynamic>> readBackupJson(String filePath) async {
    final file = File(filePath);
    final raw = await file.readAsString();
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('Backup file root must be a JSON object.');
    }
    return decoded.map((k, v) => MapEntry(k.toString(), v));
  }

  @override
  Future<void> shareBackupFile(String filePath, {String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath, mimeType: 'application/json')],
        subject: subject,
      ),
    );
  }

  @override
  Future<Map<String, dynamic>?> pickAndReadBackupJson() async {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (picked.isEmpty) return null;

    final file = picked.first;
    final path = file.path;
    if (path != null && path.isNotEmpty) {
      return readBackupJson(path);
    }

    final bytes = file.bytes;
    if (bytes == null) return null;
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! Map) {
      throw const FormatException('Backup file root must be a JSON object.');
    }
    return decoded.map((k, v) => MapEntry(k.toString(), v));
  }

  @override
  Future<void> deleteBackupFile(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
}
