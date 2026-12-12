import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_status.freezed.dart';

/// What the backup is doing right now.
enum BackupPhase { idle, backingUp, restoring }

/// Backup as Settings shows it (issue #65).
@freezed
abstract class BackupStatus with _$BackupStatus {
  const factory({
    /// Someone is signed in and this platform has a cloud to back up to.
    @Default(false) bool available,
    @Default(BackupPhase.idle) BackupPhase phase,

    /// Back up by itself about once a day.
    @Default(false) bool autoBackup,

    /// When this device last finished a backup, in UTC.
    DateTime? lastBackupAt,
  }) = _BackupStatus;

  const new _();

  bool get busy => phase != BackupPhase.idle;
}
