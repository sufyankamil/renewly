import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/services/app_info.dart';
import 'package:renewly/core/services/backup_service.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/backup/data/backup_controller.dart';
import 'package:renewly/features/backup/domain/backup_status.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/sync/data/sync_controller.dart';
import 'package:renewly/features/sync/data/sync_engine.dart';

import '../../../helpers/backups.dart';
import '../../../helpers/database.dart';
import '../../../helpers/items.dart';
import '../../../helpers/notifications.dart';

void main() {
  const user = AuthUser(id: 'u1', email: 'me@mail.org');
  late Directory temp;
  late AppDatabase db;
  late FakeBackupService cloud;
  late InMemoryDevicePreferences prefs;
  late DateTime now;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('backup_controller_test');
    db = testDatabase();
    cloud = FakeBackupService();
    prefs = InMemoryDevicePreferences();
    now = DateTime.utc(2026, 12, 6, 8, 12);
    await DriftItemRepository(db).save(doc('Passport', inDays: 141));
  });

  tearDown(() async {
    await db.close();
    await temp.delete(recursive: true);
  });

  ProviderContainer create({AuthUser? signedIn = user, BackupService? service}) {
    final c = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        devicePreferencesProvider.overrideWithValue(prefs),
        currentUserProvider.overrideWithValue(AsyncData(signedIn)),
        backupServiceProvider.overrideWithValue(service ?? cloud),
        backupFoldersProvider.overrideWithValue(
          BackupFolders(
            scans: () async => Directory('${temp.path}/scans'),
            work: () async => Directory('${temp.path}/work'),
          ),
        ),
        clockProvider.overrideWithValue(() => now),
        appVersionProvider.overrideWithValue(const AsyncData('1.0.0 (1)')),
        syncRemoteProvider.overrideWithValue(null),
      ],
    )..listen(backupControllerProvider, (_, _) {});
    return c;
  }

  Matcher problem(BackupProblem problem) =>
      throwsA(isA<BackupException>().having((e) => e.problem, 'problem', problem));

  test('signed out, backup is not available', () async {
    final c = create(signedIn: null);

    expect(c.read(backupControllerProvider).available, isFalse);
    await expectLater(
      c.read(backupControllerProvider.notifier).backUpNow(),
      problem(BackupProblem.notSignedIn),
    );
    expect(cloud.uploads, 0);
  });

  test('backs up, remembers when, and cleans up its work file', () async {
    final c = create();

    final manifest = await c.read(backupControllerProvider.notifier).backUpNow();

    expect(manifest.items, 1);
    expect(manifest.appVersion, '1.0.0 (1)');
    expect(cloud.uploads, 1);
    final status = c.read(backupControllerProvider);
    expect(status.lastBackupAt, now);
    expect(status.phase, BackupPhase.idle);
    expect(prefs.getString(BackupController.lastKey), now.toIso8601String());
    expect(Directory('${temp.path}/work').listSync(), isEmpty);
  });

  test('a failed upload says why and keeps the last backup time', () async {
    final c = create();
    cloud.problem = BackupProblem.cloudUnavailable;

    await expectLater(
      c.read(backupControllerProvider.notifier).backUpNow(),
      problem(BackupProblem.cloudUnavailable),
    );
    expect(c.read(backupControllerProvider).lastBackupAt, isNull);
    expect(c.read(backupControllerProvider).phase, BackupPhase.idle);
  });

  test('restores the backup and makes the next sync pull everything', () async {
    final c = create();
    final controller = c.read(backupControllerProvider.notifier);
    await controller.backUpNow();
    await DriftItemRepository(db).save(doc('Added later', inDays: 9));
    await prefs.setString(SyncEngine.cursorKey(user.id, 'items'), '2026-12-01T00:00:00Z');

    expect((await controller.latest())?.modifiedAt, cloud.modifiedAt);
    final manifest = await controller.restore();

    expect(manifest.items, 1);
    final titles = [for (final row in await db.select(db.items).get()) row.title];
    expect(titles, ['Passport']);
    expect(prefs.getString(SyncEngine.cursorKey(user.id, 'items')), '');
  });

  test('nothing to restore', () async {
    final c = create();
    await expectLater(
      c.read(backupControllerProvider.notifier).restore(),
      problem(BackupProblem.noBackup),
    );
    expect(await db.select(db.items).get(), hasLength(1));
  });

  group('the automatic backup', () {
    test('does nothing while it is off', () async {
      final c = create();
      await c.read(backupControllerProvider.notifier).backUpIfDue();
      expect(cloud.uploads, 0);
    });

    test('backs up when turned on, then once a day', () async {
      final c = create();
      final controller = c.read(backupControllerProvider.notifier);

      await controller.setAutoBackup(on: true);
      expect(cloud.uploads, 1);
      expect(prefs.getBool(BackupController.autoKey), isTrue);

      now = now.add(const Duration(hours: 23));
      await controller.backUpIfDue();
      expect(cloud.uploads, 1, reason: 'not due yet');

      now = now.add(const Duration(hours: 1));
      await controller.backUpIfDue();
      expect(cloud.uploads, 2);
    });

    test('never throws, and tries again next time', () async {
      final c = create();
      cloud.problem = BackupProblem.offline;
      final controller = c.read(backupControllerProvider.notifier);

      await controller.setAutoBackup(on: true);
      expect(c.read(backupControllerProvider).lastBackupAt, isNull);

      cloud.problem = null;
      await controller.backUpIfDue();
      expect(cloud.uploads, 1);
    });
  });
}
