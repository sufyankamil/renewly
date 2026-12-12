import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/services/app_info.dart';
import 'package:renewly/core/services/backup_service.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/backup/data/backup_archiver.dart';
import 'package:renewly/features/backup/domain/backup_manifest.dart';
import 'package:renewly/features/backup/domain/backup_status.dart';
import 'package:renewly/features/sync/data/sync_controller.dart';
import 'package:renewly/features/sync/data/sync_engine.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'backup_controller.g.dart';

/// Folders the backup works in.
final class BackupFolders {
  const new({required this.scans, required this.work});

  /// Where scanned pages are kept (`LocalScanStore`).
  final Future<Directory> Function() scans;

  /// Scratch space for the backup file while it is written or downloaded.
  final Future<Directory> Function() work;
}

@Riverpod(keepAlive: true)
BackupFolders backupFolders(Ref ref) => BackupFolders(
  scans: () async {
    final documents = await getApplicationDocumentsDirectory();
    return Directory('${documents.path}${Platform.pathSeparator}scans');
  },
  work: getTemporaryDirectory,
);

/// Backs up to and restores from the user's own cloud (issue #65): on request from Settings,
/// and about once a day by itself when the user turned that on. Backup needs an account
/// (AGENTS.md §1), so it is available only while someone is signed in.
///
/// Every action throws [BackupException]; Settings says what went wrong. Nothing is logged.
@Riverpod(keepAlive: true)
class BackupController extends _$BackupController {
  /// An automatic backup runs when the last one is at least this old.
  static const autoInterval = Duration(hours: 24);

  static const autoKey = 'backup.auto';
  static const lastKey = 'backup.lastAt';

  @override
  BackupStatus build() {
    final user = ref.watch(currentUserProvider).value;
    final service = ref.watch(backupServiceProvider);
    final prefs = ref.watch(devicePreferencesProvider);
    return BackupStatus(
      available: user != null && service != null,
      autoBackup: prefs.getBool(autoKey) ?? false,
      lastBackupAt: DateTime.tryParse(prefs.getString(lastKey) ?? '')?.toUtc(),
    );
  }

  /// Backs up now, replacing the backup in the cloud.
  Future<BackupManifest> backUpNow() => _run(BackupPhase.backingUp, (service, archiver) async {
    final file = await _workFile('upload');
    try {
      final now = ref.read(clockProvider)().toUtc();
      final version = await ref.read(appVersionProvider.future).catchError((Object _) => '');
      final manifest = await archiver.write(
        file,
        now: now,
        appVersion: version.isEmpty ? null : version,
      );
      await service.upload(file);
      await ref.read(devicePreferencesProvider).setString(lastKey, now.toIso8601String());
      if (ref.mounted) state = state.copyWith(lastBackupAt: now);
      return manifest;
    } finally {
      await _delete(file);
    }
  });

  /// The backup in the cloud, or null if there is none, to show before restoring.
  Future<RemoteBackup?> latest() => _service().latest();

  /// Replaces this device's data and scans with the backup in the cloud. Reminders follow by
  /// themselves (`ReminderSync` watches the data), and the next sync reconciles with the
  /// server, which keeps the newer copy of each row.
  Future<BackupManifest> restore() => _run(BackupPhase.restoring, (service, archiver) async {
    final file = await _workFile('download');
    try {
      await service.download(file);
      final manifest = await archiver.restore(file);
      final user = ref.read(currentUserProvider).value;
      if (user != null) {
        await SyncEngine.restartPull(ref.read(devicePreferencesProvider), user.id);
        unawaited(ref.read(syncControllerProvider.notifier).syncNow());
      }
      return manifest;
    } finally {
      await _delete(file);
    }
  });

  /// Turns the daily automatic backup on or off. Turning it on backs up straight away if
  /// it is due.
  Future<void> setAutoBackup({required bool on}) async {
    await ref.read(devicePreferencesProvider).setBool(autoKey, value: on);
    state = state.copyWith(autoBackup: on);
    if (on) await backUpIfDue();
  }

  /// The automatic backup: runs if it is on, available, idle and due. Never throws; a
  /// failure is tried again next time (app start or return to the foreground).
  Future<void> backUpIfDue() async {
    final status = state;
    if (!status.autoBackup || !status.available || status.busy) return;
    final last = status.lastBackupAt;
    final now = ref.read(clockProvider)().toUtc();
    if (last != null && now.difference(last) < autoInterval) return;
    try {
      await backUpNow();
    } on Object {
      // Settings shows the last successful backup; nothing to log (AGENTS.md §6).
    }
  }

  Future<T> _run<T>(
    BackupPhase phase,
    Future<T> Function(BackupService service, BackupArchiver archiver) action,
  ) async {
    if (state.busy) throw const BackupException(BackupProblem.failed);
    final service = _service();
    final archiver = BackupArchiver(
      ref.read(appDatabaseProvider),
      ref.read(backupFoldersProvider).scans,
    );
    state = state.copyWith(phase: phase);
    try {
      return await action(service, archiver);
    } on BackupException {
      rethrow;
    } on FileSystemException {
      throw const BackupException(BackupProblem.failed);
    } finally {
      if (ref.mounted) state = state.copyWith(phase: BackupPhase.idle);
    }
  }

  BackupService _service() {
    if (ref.read(currentUserProvider).value == null) {
      throw const BackupException(BackupProblem.notSignedIn);
    }
    final service = ref.read(backupServiceProvider);
    if (service == null) throw const BackupException(BackupProblem.cloudUnavailable);
    return service;
  }

  Future<File> _workFile(String name) async {
    final folder = await ref.read(backupFoldersProvider).work();
    await folder.create(recursive: true);
    return File('${folder.path}${Platform.pathSeparator}renewly-backup-$name.zip');
  }

  static Future<void> _delete(File file) async {
    try {
      if (file.existsSync()) await file.delete();
    } on FileSystemException {
      // The system clears its temporary folder.
    }
  }
}
