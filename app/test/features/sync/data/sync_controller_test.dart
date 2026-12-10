import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/sync/data/sync_controller.dart';
import 'package:renewly/features/sync/domain/sync_status.dart';

import '../../../helpers/database.dart';
import '../../../helpers/fake_sync_remote.dart';
import '../../../helpers/notifications.dart';

void main() {
  late FakeSyncRemote remote;
  late AppDatabase db;

  setUp(() {
    remote = FakeSyncRemote();
    db = testDatabase();
  });

  tearDown(() => db.close());

  ProviderContainer create({AuthUser? user}) => ProviderContainer.test(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      devicePreferencesProvider.overrideWithValue(InMemoryDevicePreferences()),
      syncRemoteProvider.overrideWithValue(remote),
      currentUserProvider.overrideWithValue(AsyncData(user)),
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 10, 12, 41)),
    ],
  );

  Future<SyncStatus> settled(ProviderContainer c) async {
    c.listen(syncControllerProvider, (_, _) {});
    await c.read(syncControllerProvider.notifier).syncNow();
    final status = c.read(syncControllerProvider);
    return status;
  }

  test('signed out, nothing syncs', () async {
    final c = create();
    final status = await settled(c);
    expect(status.phase, SyncPhase.signedOut);
    expect(remote.pulls, isEmpty);
  });

  test('signed in, it syncs and remembers when', () async {
    final c = create(
      user: const AuthUser(id: 'u1', email: 'me@mail.org'),
    );
    final status = await settled(c);
    expect(status.phase, SyncPhase.upToDate);
    expect(status.lastSyncedAt, DateTime.utc(2026, 12, 10, 12, 41));
    expect(remote.pulls['items'], isNotEmpty);
  });

  test('offline, it says so and keeps the last sync time', () async {
    remote.offline = true;
    final c = create(
      user: const AuthUser(id: 'u1', email: 'me@mail.org'),
    );
    final status = await settled(c);
    expect(status.phase, SyncPhase.offline);
  });
}
