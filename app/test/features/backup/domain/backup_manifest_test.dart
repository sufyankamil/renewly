import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/backup/domain/backup_manifest.dart';

void main() {
  final manifest = BackupManifest(
    format: 1,
    schemaVersion: 2,
    createdAt: DateTime.utc(2026, 12, 6, 8, 12),
    items: 3,
    subscriptions: 2,
    pages: 4,
    appVersion: '1.0.0 (1)',
  );

  test('round-trips through JSON', () {
    final read = BackupManifest.fromJson(manifest.toJson());
    expect(read.toJson(), manifest.toJson());
    expect(read.createdAt.isUtc, isTrue);
  });

  test('rejects anything that is not a manifest', () {
    expect(() => BackupManifest.fromJson('nope'), throwsFormatException);
    expect(
      () => BackupManifest.fromJson({...manifest.toJson(), 'items': -1}),
      throwsFormatException,
    );
    expect(
      () => BackupManifest.fromJson({...manifest.toJson()}..remove('createdAt')),
      throwsFormatException,
    );
  });
}
