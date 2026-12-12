import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/app.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/router/app_router.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/features/reminders/data/notification_access.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

import 'database.dart';
import 'due_items.dart';
import 'notifications.dart';

/// Pumps the real route table at [location], backed by a fresh in-memory database.
/// Pass [database] to start with saved data, and [notificationPermission] to control what
/// the notification permission reports (allowed by default). Returns the database so tests
/// can inspect what was saved. Pass [locale] to run in another language, such as Arabic.
Future<AppDatabase> pumpRouterApp(
  WidgetTester tester, {
  String location = '/',
  AppDatabase? database,
  NotificationPermission? notificationPermission,
  DevicePreferences? preferences,
  List<Override> overrides = const [],
  Locale? locale,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final db = database ?? testDatabase();
  if (database == null) addTearDown(db.close);
  final router = createAppRouter(initialLocation: location);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        todayProvider.overrideWithValue(testToday),
        defaultCurrencyProvider.overrideWithValue('AED'),
        devicePreferencesProvider.overrideWithValue(preferences ?? InMemoryDevicePreferences()),
        notificationPermissionProvider.overrideWithValue(
          notificationPermission ?? FakeNotificationPermission(),
        ),
        ...overrides,
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: appLocales,
        locale: locale,
      ),
    ),
  );
  await settleDatabase(tester);
  return db;
}

/// Lets drift's real async work (queries, stream updates) finish, then settles the UI.
///
/// Alternates real time with frames a few times, because one step can start the next: a save
/// finishes, the app navigates, and the new screen's query runs. Fails fast instead of hanging
/// if a spinner never stops.
Future<void> settleDatabase(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 10),
  );
}
