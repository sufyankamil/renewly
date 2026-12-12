import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/database/sync_state.dart';
import 'package:renewly/core/services/backup_service.dart';
import 'package:renewly/features/backup/data/backup_archiver.dart';
import 'package:renewly/features/backup/domain/backup_manifest.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/settings/data/drift_settings_repository.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';

import '../../../helpers/database.dart';
import '../../../helpers/items.dart';

void main() {
  late Directory temp;
  late Directory scans;
  late AppDatabase db;
  late BackupArchiver archiver;
  late File backup;
  final now = DateTime.utc(2026, 12, 6, 8, 12);

  final passport = doc('Passport', inDays: 141, notes: 'Renew at the embassy');
  final warranty = doc('Fridge warranty', inDays: 400);

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('backup_test');
    scans = Directory('${temp.path}/scans');
    db = testDatabase();
    archiver = BackupArchiver(db, () async => scans);
    backup = File('${temp.path}/backup.zip');

    await DriftItemRepository(db).save(passport);
    await DriftItemRepository(db).save(warranty);
    await DriftSubscriptionRepository(db).save(subscriptionDue('Netflix', inDays: 3));
    await DriftSettingsRepository(db).setReminderTime(const ReminderTime(7, 30));
    await File('${scans.path}/${passport.id}/page-001.jpg').create(recursive: true);
    await File('${scans.path}/${passport.id}/page-001.jpg').writeAsBytes([1, 2, 3]);
    await File('${scans.path}/${passport.id}/text.txt').writeAsString('PASSPORT');
    // Not a scan file: left out of the backup.
    await File('${scans.path}/stray.tmp').writeAsString('x');
  });

  tearDown(() async {
    await db.close();
    await temp.delete(recursive: true);
  });

  Future<List<String>> titles() async =>
      [for (final row in await db.select(db.items).get()) row.title]..sort();

  test('a backup restores items, subscriptions, settings and scans', () async {
    final manifest = await archiver.write(backup, now: now, appVersion: '1.0.0 (1)');
    expect(manifest.items, 2);
    expect(manifest.subscriptions, 1);
    expect(manifest.pages, 1);
    expect(manifest.createdAt, now);

    // The phone changes after the backup.
    await DriftItemRepository(db).save(doc('Added later', inDays: 9));
    await DriftSettingsRepository(db).setReminderTime(const ReminderTime(20, 0));
    await scans.delete(recursive: true);
    await File('${scans.path}/other/page-001.jpg').create(recursive: true);

    final restored = await archiver.restore(backup);

    expect(restored.toJson(), manifest.toJson());
    expect(await titles(), ['Fridge warranty', 'Passport']);
    final item = await (db.select(db.items)..where((t) => t.id.equals(passport.id))).getSingle();
    expect(item.notes, 'Renew at the embassy');
    expect(item.expiresOn, passport.expiresOn);
    expect((await db.select(db.subscriptions).get()).single.name, 'Netflix');
    final settings = await DriftSettingsRepository(db).watch().first;
    expect(settings.reminderTime, const ReminderTime(7, 30));

    expect(await File('${scans.path}/${passport.id}/page-001.jpg').readAsBytes(), [1, 2, 3]);
    expect(await File('${scans.path}/${passport.id}/text.txt').readAsString(), 'PASSPORT');
    expect(Directory('${scans.path}/other').existsSync(), isFalse);
    expect(File('${scans.path}/stray.tmp').existsSync(), isFalse);
  });

  test('a backup leaves out what other family members shared', () async {
    await db
        .into(db.items)
        .insert(
          ItemsCompanion.insert(
            id: '0193f0a0-0000-7000-8000-0000000000f1',
            title: 'Sara licence',
            ownerId: const Value('sara'),
            sharedWithFamily: const Value(true),
          ),
        );

    final manifest = await archiver.write(backup, now: now);
    expect(manifest.items, 2);

    await archiver.restore(backup);
    expect(await titles(), ['Fridge warranty', 'Passport']);
  });

  test('restored rows are marked to sync', () async {
    await db.update(db.items).write(const ItemsCompanion(syncState: Value(SyncState.synced)));
    await archiver.write(backup, now: now);

    await archiver.restore(backup);

    final states = {for (final row in await db.select(db.items).get()) row.syncState};
    expect(states, {SyncState.pending});
  });

  test('reads the manifest without restoring', () async {
    await archiver.write(backup, now: now);
    await DriftItemRepository(db).save(doc('Added later', inDays: 9));

    final manifest = await archiver.readManifest(backup);

    expect(manifest.items, 2);
    expect(await titles(), hasLength(3));
  });

  group('refuses, and leaves the phone as it was,', () {
    Future<void> expectProblem(BackupProblem problem) async {
      await expectLater(
        archiver.restore(backup),
        throwsA(isA<BackupException>().having((e) => e.problem, 'problem', problem)),
      );
      expect(await titles(), ['Fridge warranty', 'Passport']);
      expect(File('${scans.path}/${passport.id}/page-001.jpg').existsSync(), isTrue);
    }

    Future<void> writeZip(Map<String, String> files) async {
      final encoder = ZipFileEncoder()..create(backup.path);
      for (final MapEntry(:key, :value) in files.entries) {
        encoder.addArchiveFile(ArchiveFile.string(key, value));
      }
      await encoder.close();
    }

    Map<String, Object?> manifestJson({int format = 1, int? schemaVersion}) => BackupManifest(
      format: format,
      schemaVersion: schemaVersion ?? db.schemaVersion,
      createdAt: now,
      items: 0,
      subscriptions: 0,
      pages: 0,
    ).toJson();

    test('a file that is not a zip', () async {
      await backup.writeAsString('not a zip');
      await expectProblem(BackupProblem.unreadable);
    });

    test('a zip without a manifest', () async {
      await writeZip({'data.json': '{}'});
      await expectProblem(BackupProblem.unreadable);
    });

    test('a backup from a newer app', () async {
      await writeZip({
        'manifest.json': jsonEncode(manifestJson(schemaVersion: db.schemaVersion + 1)),
        'data.json': '{}',
      });
      await expectProblem(BackupProblem.tooNew);

      await writeZip({'manifest.json': jsonEncode(manifestJson(format: 2)), 'data.json': '{}'});
      await expectProblem(BackupProblem.tooNew);
    });

    test('rows that the database rejects', () async {
      await writeZip({
        'manifest.json': jsonEncode(manifestJson()),
        'data.json': jsonEncode({
          'items': [
            {'id': 'x'}, // No title: NOT NULL fails.
          ],
        }),
      });
      await expectLater(archiver.restore(backup), throwsA(anything));
      expect(await titles(), ['Fridge warranty', 'Passport']);
    });
  });

  test('ignores unknown columns and files outside the scans folder', () async {
    final encoder = ZipFileEncoder()
      ..create(backup.path)
      ..addArchiveFile(
        ArchiveFile.string(
          'manifest.json',
          jsonEncode(
            BackupManifest(
              format: 1,
              schemaVersion: 1,
              createdAt: now,
              items: 1,
              subscriptions: 0,
              pages: 0,
            ).toJson(),
          ),
        ),
      )
      ..addArchiveFile(
        ArchiveFile.string(
          'data.json',
          jsonEncode({
            'items': [
              {
                'id': '0190-a',
                'title': 'From an older app',
                'created_at': '2026-01-01T00:00:00.000Z',
                'updated_at': '2026-01-01T00:00:00.000Z',
                'column_from_the_future': 'ignored',
              },
            ],
          }),
        ),
      )
      ..addArchiveFile(ArchiveFile.string('scans/../evil.txt', 'no'))
      ..addArchiveFile(ArchiveFile.string('evil.txt', 'no'));
    await encoder.close();

    await archiver.restore(backup);

    final item = (await db.select(db.items).get()).single;
    expect(item.title, 'From an older app');
    expect(item.reminderOffsetsDays, [60, 30, 7], reason: 'missing columns take defaults');
    expect(File('${temp.path}/evil.txt').existsSync(), isFalse);
  });
}
