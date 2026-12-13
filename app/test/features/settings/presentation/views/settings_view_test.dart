import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/services/app_info.dart';
import 'package:renewly/core/services/backup_service.dart';
import 'package:renewly/core/services/device_auth.dart';
import 'package:renewly/core/services/file_sharer.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/auth/presentation/views/auth_view.dart';
import 'package:renewly/features/backup/data/backup_controller.dart';
import 'package:renewly/features/export/data/data_exporter.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';
import 'package:renewly/features/settings/data/drift_settings_repository.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';
import 'package:renewly/features/settings/presentation/views/delete_account_view.dart';

import '../../../../helpers/backups.dart';
import '../../../../helpers/database.dart';
import '../../../../helpers/device_auth.dart';
import '../../../../helpers/notifications.dart';
import '../../../../helpers/router_app.dart';

void main() {
  Future<AppDatabase> pumpSettings(
    WidgetTester tester, {
    AppDatabase? database,
    FakeNotificationPermission? permission,
  }) => pumpRouterApp(
    tester,
    location: AppRoutes.settings,
    database: database,
    notificationPermission: permission,
    overrides: [
      deviceCurrencyProvider.overrideWithValue('AED'),
      appVersionProvider.overrideWithValue(const AsyncData('1.0.0 (1)')),
    ],
  );

  Future<AppSettings> savedSettings(WidgetTester tester, AppDatabase db) async =>
      (await tester.runAsync(() => DriftSettingsRepository(db).watch().first))!;

  testWidgets('is the last tab and shows the defaults', (tester) async {
    await pumpSettings(tester);

    final tabs = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(tabs.destinations, hasLength(4));
    expect(tabs.selectedIndex, 3);
    expect(find.text('Reminder time'), findsOneWidget);
    expect(find.text('9:00 AM'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Default currency'), 100);
    expect(find.text('Default currency'), findsOneWidget);
    expect(find.textContaining('follows your region (AED)'), findsOneWidget);
  });

  testWidgets('rows that are not built yet are disabled and say so', (tester) async {
    await pumpSettings(tester);

    for (final title in ['Plan']) {
      await tester.scrollUntilVisible(find.text(title), 100);
      final tile = tester.widget<ListTile>(find.widgetWithText(ListTile, title));
      expect(tile.enabled, isFalse, reason: title);
    }
    expect(find.textContaining('Coming soon'), findsWidgets);
  });

  testWidgets('Family sharing asks a signed-out user to sign in (#93)', (tester) async {
    await pumpSettings(tester);

    await tester.scrollUntilVisible(find.text('Family sharing'), 100);
    final tile = tester.widget<ListTile>(find.widgetWithText(ListTile, 'Family sharing'));
    expect(tile.enabled, isTrue);
    expect(find.text('Sign in to share with your family'), findsOneWidget);
  });

  group('export (#74)', () {
    late _FakeSharer sharer;

    setUp(() => sharer = _FakeSharer());

    Future<void> pumpExport(WidgetTester tester, {bool failing = false}) async {
      await pumpRouterApp(
        tester,
        location: AppRoutes.settings,
        overrides: [
          deviceCurrencyProvider.overrideWithValue('AED'),
          appVersionProvider.overrideWithValue(const AsyncData('1.0.0 (1)')),
          fileSharerProvider.overrideWithValue(sharer),
          dataExporterProvider.overrideWithValue(_FakeExporter(failing: failing)),
        ],
      );
      await tester.scrollUntilVisible(find.text('Export data'), 100);
      await tester.ensureVisible(find.text('Export data'));
      await tester.pumpAndSettle();
    }

    testWidgets('Export data shares a zip of the CSV files', (tester) async {
      await pumpExport(tester);

      expect(find.text('Documents and subscriptions as spreadsheets (CSV)'), findsOneWidget);
      await tester.tap(find.text('Export data'));
      await tester.pumpAndSettle();

      expect(sharer.shared.single.$1.path, 'renewly-export.zip');
      expect(sharer.shared.single.$2, 'application/zip');
      expect(find.textContaining("Couldn't export"), findsNothing);
    });

    testWidgets('says so when the export fails', (tester) async {
      await pumpExport(tester, failing: true);

      await tester.tap(find.text('Export data'));
      await tester.pumpAndSettle();

      expect(find.text("Couldn't export your data. Try again."), findsOneWidget);
      expect(sharer.shared, isEmpty);
    });
  });

  testWidgets('App lock asks first, then turns on; without a device lock it says so (#76)', (
    tester,
  ) async {
    final auth = FakeDeviceAuth(available: false);
    await pumpRouterApp(
      tester,
      location: AppRoutes.settings,
      overrides: [
        deviceCurrencyProvider.overrideWithValue('AED'),
        appVersionProvider.overrideWithValue(const AsyncData('1.0.0 (1)')),
        deviceAuthProvider.overrideWithValue(auth),
      ],
    );
    final row = find.widgetWithText(SwitchListTile, 'App lock');
    await tester.scrollUntilVisible(row, 100);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.textContaining('Set up Face ID'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(row).value, isFalse);

    auth.available = true;
    await tester.tap(row);
    await tester.pumpAndSettle();

    expect(auth.reasons, ["Confirm it's you to turn on App lock"]);
    expect(tester.widget<SwitchListTile>(row).value, isTrue);
  });

  testWidgets('signed out, the account card offers Sign up', (tester) async {
    await pumpSettings(tester);

    expect(find.text('Using Renewly without an account'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign up'));
    await tester.pumpAndSettle();

    expect(find.byType(AuthView), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);
  });

  testWidgets('signed in, the account card shows the email, and Log out asks first', (
    tester,
  ) async {
    final auth = _FakeAuthRepository();
    await pumpRouterApp(
      tester,
      location: AppRoutes.settings,
      overrides: [
        deviceCurrencyProvider.overrideWithValue('AED'),
        appVersionProvider.overrideWithValue(const AsyncData('1.0.0 (1)')),
        authRepositoryProvider.overrideWithValue(auth),
      ],
    );

    expect(find.text('me@mail.org'), findsOneWidget);
    expect(find.text('Signed in as'), findsOneWidget);
    // The avatar shows the email's first letter.
    expect(find.text('M'), findsOneWidget);
    expect(find.byTooltip('Sync now'), findsOneWidget);
    await tester.tap(find.text('Log out'));
    // It syncs once more and counts unsynced changes (real drift queries) first.
    await settleDatabase(tester);
    expect(find.text('Log out?'), findsOneWidget);
    expect(find.textContaining('Everything is backed up'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
    await tester.pumpAndSettle();
    expect(auth.loggedOut, isTrue);
  });

  Future<_FakeAuthRepository> openDeleteAccount(WidgetTester tester) async {
    final auth = _FakeAuthRepository();
    await pumpRouterApp(
      tester,
      location: AppRoutes.settings,
      overrides: [
        deviceCurrencyProvider.overrideWithValue('AED'),
        appVersionProvider.overrideWithValue(const AsyncData('1.0.0 (1)')),
        authRepositoryProvider.overrideWithValue(auth),
      ],
    );
    final row = find.text('Delete account');
    await tester.scrollUntilVisible(row, 100);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await settleDatabase(tester);
    return auth;
  }

  /// Scrolls the Delete account screen (not the Settings list under it) to [finder].
  Future<void> showOnDeleteScreen(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      100,
      scrollable: find
          .descendant(of: find.byType(DeleteAccountView), matching: find.byType(Scrollable))
          .first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Delete account first shows what would be lost, and Keep my account goes back', (
    tester,
  ) async {
    final auth = await openDeleteAccount(tester);

    expect(find.text('Before you go'), findsOneWidget);
    expect(find.textContaining("can't be undone"), findsOneWidget);
    await showOnDeleteScreen(tester, find.text('Export your data first'));
    expect(find.text('Log out instead'), findsOneWidget);

    await showOnDeleteScreen(tester, find.text('Keep my account'));
    await tester.tap(find.text('Keep my account'));
    await tester.pumpAndSettle();
    expect(find.text('Before you go'), findsNothing);
    expect(auth.deleted, isFalse);
    expect(auth.loggedOut, isFalse);
  });

  testWidgets('"Log out instead" goes back to the usual log out', (tester) async {
    final auth = await openDeleteAccount(tester);

    await showOnDeleteScreen(tester, find.text('Log out instead'));
    await tester.tap(find.text('Log out instead'));
    await settleDatabase(tester);
    expect(find.text('Log out?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
    await tester.pumpAndSettle();

    expect(auth.loggedOut, isTrue);
    expect(auth.deleted, isFalse);
  });

  testWidgets('Continue to delete asks once more, then deletes and says so (#105)', (tester) async {
    final auth = await openDeleteAccount(tester);

    final proceed = find.text('Continue to delete');
    await showOnDeleteScreen(tester, proceed);
    await tester.tap(proceed);
    await tester.pumpAndSettle();

    expect(find.text('Delete your account?'), findsOneWidget);
    expect(find.textContaining('stay on this phone'), findsOneWidget);
    await tester.tap(find.text('Also erase everything on this phone'));
    await tester.pumpAndSettle();
    expect(find.textContaining('removed from this phone too'), findsOneWidget);

    // Cancel changes nothing.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(auth.deleted, isFalse);

    await tester.tap(proceed);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete account'));
    await settleDatabase(tester);

    expect(auth.deleted, isTrue);
    expect(find.text('Before you go'), findsNothing);
    expect(find.text('Your account was deleted.'), findsOneWidget);
  });

  testWidgets('signed out, there is no Delete account row', (tester) async {
    await pumpSettings(tester);

    await tester.scrollUntilVisible(find.text('Your documents stay on this device'), 100);
    expect(find.text('Delete account'), findsNothing);
  });

  testWidgets('About shows the version and that documents stay on the device', (tester) async {
    await pumpSettings(tester);

    await tester.scrollUntilVisible(find.text('Your documents stay on this device'), 100);
    expect(find.text('1.0.0 (1)'), findsOneWidget);
  });

  testWidgets('picking a currency saves it, and "Follow my region" clears it', (tester) async {
    final db = await pumpSettings(tester);

    await tester.scrollUntilVisible(find.text('Default currency'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Default currency'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, '€ EUR'));
    await settleDatabase(tester);

    expect((await savedSettings(tester, db)).currency, 'EUR');
    expect(find.text('For new subscriptions'), findsOneWidget);

    await tester.tap(find.text('Default currency'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Follow my region'));
    await settleDatabase(tester);

    expect((await savedSettings(tester, db)).currency, isNull);
  });

  testWidgets('reminder switches start on and turning one off saves it (#73)', (tester) async {
    final db = await pumpSettings(tester);

    final subscriptions = find.widgetWithText(SwitchListTile, 'Subscriptions');
    await tester.scrollUntilVisible(subscriptions, 100);
    expect(tester.widget<SwitchListTile>(subscriptions).value, isTrue);
    expect(
      tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Documents')).value,
      isTrue,
    );
    expect(find.text('Before renewals and trial ends'), findsOneWidget);

    await tester.ensureVisible(subscriptions);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: subscriptions, matching: find.byType(Switch)));
    await settleDatabase(tester);

    final saved = await savedSettings(tester, db);
    expect(saved.subscriptionReminders, isFalse);
    expect(saved.documentReminders, isTrue);
    expect(tester.widget<SwitchListTile>(subscriptions).value, isFalse);
  });

  testWidgets('picking a reminder time saves it', (tester) async {
    final db = await pumpSettings(tester);

    await tester.tap(find.text('Reminder time'));
    await tester.pumpAndSettle();
    // Switch the dial to text entry and type 7:30 PM.
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '7');
    await tester.enterText(find.byType(TextField).at(1), '30');
    await tester.tap(find.text('PM'));
    await tester.tap(find.text('OK'));
    await settleDatabase(tester);

    expect((await savedSettings(tester, db)).reminderTime, const ReminderTime(19, 30));
    expect(find.text('7:30 PM'), findsOneWidget);
  });

  testWidgets('starts from saved settings', (tester) async {
    final db = testDatabase();
    addTearDown(db.close);
    await tester.runAsync(() async {
      final repository = DriftSettingsRepository(db);
      await repository.setReminderTime(const ReminderTime(6, 45));
      await repository.setCurrency('GBP');
    });

    await pumpSettings(tester, database: db);

    expect(find.text('6:45 AM'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('£ GBP'), 100);
    expect(find.text('£ GBP'), findsOneWidget);
  });

  testWidgets('notifications on: the row says so and does nothing on tap', (tester) async {
    await pumpSettings(tester);

    final tile = tester.widget<ListTile>(find.widgetWithText(ListTile, 'Notifications'));
    expect(find.text('On'), findsOneWidget);
    expect(tile.onTap, isNull);
  });

  testWidgets('notifications off: tapping the row opens the system settings', (tester) async {
    final permission = FakeNotificationPermission(NotificationAccess.denied);
    await pumpSettings(tester, permission: permission);

    expect(find.text('Off'), findsOneWidget);
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();

    expect(permission.settingsOpened, 1);
  });

  testWidgets('never asked: tapping the row shows the system prompt', (tester) async {
    final permission = FakeNotificationPermission(NotificationAccess.notAsked);
    await pumpSettings(tester, permission: permission);

    await tester.tap(find.text('Notifications'));
    await settleDatabase(tester);

    expect(permission.requests, 1);
    expect(find.text('On'), findsOneWidget);
  });

  group('backup (#65)', () {
    late Directory temp;
    late FakeBackupService cloud;

    setUp(() async {
      temp = await Directory.systemTemp.createTemp('settings_backup_test');
      cloud = FakeBackupService();
    });

    tearDown(() => temp.delete(recursive: true));

    Future<void> pumpBackup(WidgetTester tester, {bool signedIn = true}) async {
      await pumpRouterApp(
        tester,
        location: AppRoutes.settings,
        overrides: [
          deviceCurrencyProvider.overrideWithValue('AED'),
          appVersionProvider.overrideWithValue(const AsyncData('1.0.0 (1)')),
          if (signedIn) authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          backupServiceProvider.overrideWithValue(cloud),
          backupFoldersProvider.overrideWithValue(
            BackupFolders(
              scans: () async => Directory('${temp.path}/scans'),
              work: () async => Directory('${temp.path}/work'),
            ),
          ),
        ],
      );
      await tester.scrollUntilVisible(find.text('Restore from backup'), 100);
    }

    /// Brings the row to the top of the list, clear of the tab bar, and taps it.
    Future<void> tapRow(WidgetTester tester, String title) async {
      await tester.ensureVisible(find.text(title));
      await tester.pumpAndSettle();
      await tester.tap(find.text(title));
    }

    /// Lets the backup's real file and database work finish. The spinner never settles
    /// while it runs, so this waits in real time until it is gone, then settles the UI.
    Future<void> finish(WidgetTester tester) async {
      for (var i = 0; i < 100; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 50));
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
      }
      await tester.pumpAndSettle();
    }

    testWidgets('signed out, it asks to sign in first', (tester) async {
      await pumpBackup(tester, signedIn: false);

      expect(find.text('Sign in to back up to your own cloud.'), findsOneWidget);
      final toggle = tester.widget<SwitchListTile>(backupSwitch());
      expect(toggle.onChanged, isNull);
      final restore = tester.widget<ListTile>(find.widgetWithText(ListTile, 'Restore from backup'));
      expect(restore.enabled, isFalse);
    });

    testWidgets('backs up now, then restores after asking', (tester) async {
      await pumpBackup(tester);
      expect(find.textContaining('Not backed up yet'), findsOneWidget);

      await tapRow(tester, 'Back up now');
      await finish(tester);

      expect(cloud.uploads, 1);
      expect(find.text('Backed up 0 documents and 0 subscriptions.'), findsOneWidget);
      expect(find.textContaining('Last backup'), findsOneWidget);

      await tapRow(tester, 'Restore from backup');
      await finish(tester);
      expect(find.text('Restore your backup?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
      await finish(tester);
      expect(find.text('Restored 0 documents and 0 subscriptions.'), findsOneWidget);
    });

    testWidgets('keeps the list where it was while backing up or toggling', (tester) async {
      await pumpBackup(tester);
      await tester.ensureVisible(find.text('Back up now'));
      await tester.pumpAndSettle();
      double offset() =>
          tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;
      final before = offset();
      expect(before, greaterThan(0));

      await tester.tap(find.text('Back up now'));
      for (var i = 0; i < 5; i++) {
        await tester.pump();
        expect(find.text('Back up now'), findsOneWidget);
      }
      await finish(tester);
      expect(offset(), before);

      await tester.tap(backupSwitch());
      await tester.pump();
      expect(backupSwitch(), findsOneWidget);
      await finish(tester);
      expect(offset(), before);
    });

    testWidgets('says when there is nothing to restore', (tester) async {
      await pumpBackup(tester);

      await tapRow(tester, 'Restore from backup');
      await finish(tester);

      expect(find.text("There's no backup to restore yet."), findsOneWidget);
      expect(find.text('Restore your backup?'), findsNothing);
    });

    testWidgets('says why a backup failed', (tester) async {
      cloud.problem = BackupProblem.offline;
      await pumpBackup(tester);

      await tapRow(tester, 'Back up now');
      await finish(tester);

      expect(find.text("No connection. Try again when you're online."), findsOneWidget);
    });
  });
}

class _FakeAuthRepository extends UnavailableAuthRepository {
  bool loggedOut = false;
  bool deleted = false;

  @override
  Future<void> deleteAccount() async => deleted = true;

  @override
  Stream<AuthUser?> watchUser() => Stream.value(const AuthUser(id: 'u1', email: 'me@mail.org'));

  @override
  Future<void> logOut() async => loggedOut = true;
}

class _FakeSharer implements FileSharer {
  final shared = <(File, String)>[];

  @override
  Future<void> share(File file, {required String mimeType, Rect? origin}) async =>
      shared.add((file, mimeType));

  @override
  Future<void> shareText(String text, {Rect? origin}) async {}
}

class _FakeExporter extends Fake implements DataExporter {
  new({required this.failing});

  final bool failing;

  @override
  Future<File> export({required DateTime today}) async {
    if (failing) throw const FileSystemException('disk full');
    return File('renewly-export.zip');
  }
}

/// The daily backup switch ("Back up to iCloud Drive" or "Back up to Google Drive").
Finder backupSwitch() =>
    find.ancestor(of: find.textContaining('Back up to '), matching: find.byType(SwitchListTile));
