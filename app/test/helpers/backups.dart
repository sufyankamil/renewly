import 'dart:io';
import 'dart:typed_data';

import 'package:renewly/core/services/backup_service.dart';

/// A cloud kept in memory: one backup file's bytes, or none.
class FakeBackupService implements BackupService {
  Uint8List? bytes;
  DateTime modifiedAt = DateTime.utc(2026, 12, 6, 8, 12);

  /// Thrown by every call when set.
  BackupProblem? problem;
  int uploads = 0;

  void _check() {
    final failure = problem;
    if (failure != null) throw BackupException(failure);
  }

  @override
  Future<RemoteBackup?> latest() async {
    _check();
    final stored = bytes;
    return stored == null ? null : RemoteBackup(modifiedAt: modifiedAt, sizeBytes: stored.length);
  }

  @override
  Future<void> upload(File archive) async {
    _check();
    bytes = await archive.readAsBytes();
    uploads++;
  }

  @override
  Future<void> download(File destination) async {
    _check();
    final stored = bytes;
    if (stored == null) throw const BackupException(BackupProblem.noBackup);
    await destination.writeAsBytes(stored);
  }
}
