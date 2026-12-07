import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/router/app_router.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

import 'database.dart';
import 'due_items.dart';

/// Pumps the real route table at [location], backed by a fresh in-memory database.
/// Returns the database so tests can inspect what was saved.
Future<AppDatabase> pumpRouterApp(WidgetTester tester, {String location = '/'}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final db = testDatabase();
  addTearDown(db.close);
  final router = GoRouter(routes: appRoutes, initialLocation: location);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        todayProvider.overrideWithValue(testToday),
        defaultCurrencyProvider.overrideWithValue('AED'),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await settleDatabase(tester);
  return db;
}

/// Lets drift's real async work (queries, stream updates) finish, then settles the UI.
Future<void> settleDatabase(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  await tester.pumpAndSettle();
}
