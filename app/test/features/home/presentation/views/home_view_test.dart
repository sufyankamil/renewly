import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/features/home/data/drift_due_item_repository.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/home/presentation/views/home_view.dart';
import 'package:renewly/features/reminders/data/notification_access.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

import '../../../../helpers/database.dart';
import '../../../../helpers/due_items.dart';
import '../../../../helpers/notifications.dart';

void main() {
  Future<void> pumpHome(
    WidgetTester tester,
    List<DueItem> items, {
    FakeNotificationPermission? permission,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dueItemRepositoryProvider.overrideWithValue(FakeDueItemRepository(items)),
          todayProvider.overrideWithValue(testToday),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 9, 8)),
          notificationPermissionProvider.overrideWithValue(
            permission ?? FakeNotificationPermission(),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the empty state when there is nothing due', (tester) async {
    await pumpHome(tester, []);

    expect(find.text('Nothing to renew yet'), findsOneWidget);
  });

  testWidgets('shows timeline sections with countdowns', (tester) async {
    await pumpHome(tester, [
      dueItem('Car insurance', inDays: -2),
      dueItem('Netflix', inDays: 3, kind: DueItemKind.subscription),
      dueItem('Passport', inDays: 142),
    ]);

    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('This month'), findsNothing);
    expect(find.text('Later'), findsOneWidget);
    expect(find.text('2 days ago'), findsOneWidget);
    expect(find.text('In 3 days'), findsNWidgets(2)); // banner and list
    expect(find.text('Nothing to renew yet'), findsNothing);
  });

  testWidgets('greets and sums up what needs attention', (tester) async {
    await pumpHome(tester, [
      dueItem('Car insurance', inDays: -2),
      dueItem('Netflix', inDays: 3, kind: DueItemKind.subscription),
      dueItem('Passport', inDays: 142),
    ]);

    expect(find.text('Good morning'), findsOneWidget);
    expect(find.text('2 things need attention'), findsOneWidget);
    expect(find.text('Next up'), findsOneWidget);
    expect(find.text('1 overdue · 3 tracked'), findsOneWidget);
  });

  testWidgets('Next up opens the next item (#82)', (tester) async {
    await pumpHome(tester, [
      dueItem('Netflix', inDays: 3, kind: DueItemKind.subscription),
      dueItem('Passport', inDays: 142),
    ]);

    final nextUp = find.ancestor(of: find.text('Next up'), matching: find.byType(InkWell));
    expect(find.descendant(of: nextUp, matching: find.text('Netflix')), findsOneWidget);
    expect(find.descendant(of: nextUp, matching: find.text('In 3 days')), findsOneWidget);
    expect(tester.getSize(nextUp).height, greaterThanOrEqualTo(48));
    expect(find.text('2 tracked'), findsOneWidget, reason: 'no overdue count when none');
  });

  testWidgets('tapping Next up opens that item (#82)', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const HomeView()),
        GoRoute(
          path: '/subscriptions/:id',
          builder: (_, state) => Text('Opened ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dueItemRepositoryProvider.overrideWithValue(
            FakeDueItemRepository([dueItem('Netflix', inDays: 3, kind: DueItemKind.subscription)]),
          ),
          todayProvider.overrideWithValue(testToday),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 9, 8)),
          notificationPermissionProvider.overrideWithValue(FakeNotificationPermission()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next up'));
    await tester.pumpAndSettle();

    expect(find.text('Opened Netflix'), findsOneWidget);
  });

  testWidgets('all caught up with nothing coming has no Next up row (#82)', (tester) async {
    await pumpHome(tester, [dueItem('Old visa', inDays: -40)]);

    expect(find.text('Next up'), findsNothing);
  });

  testWidgets('all caught up when nothing is due soon', (tester) async {
    await pumpHome(tester, [dueItem('Passport', inDays: 142)]);

    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('filter chips narrow the timeline', (tester) async {
    await pumpHome(tester, [
      dueItem('Car insurance', inDays: -2),
      dueItem('Netflix', inDays: 3, kind: DueItemKind.subscription),
    ]);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Subscriptions'));
    await tester.pumpAndSettle();
    expect(find.text('Netflix'), findsWidgets);
    expect(find.text('Car insurance'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Documents'));
    await tester.pumpAndSettle();
    expect(find.text('Car insurance'), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('This week'), findsNothing);
  });

  testWidgets('reads the timeline from the drift database', (tester) async {
    final db = testDatabase();
    addTearDown(db.close);
    await tester.runAsync(
      () => DriftSubscriptionRepository(db).save(
        Subscription(
          id: 'netflix',
          name: 'Netflix',
          amountMinor: 5600,
          currency: 'AED',
          nextRenewalOn: testToday.add(const Duration(days: 3)),
        ),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          todayProvider.overrideWithValue(testToday),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeView(),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.text('Netflix'), findsNWidgets(2));
    expect(find.text('In 3 days'), findsNWidgets(2));
  });

  testWidgets('says reminders are off when notifications were denied, and Turn on opens '
      'the system settings', (tester) async {
    final permission = FakeNotificationPermission(NotificationAccess.denied);
    await pumpHome(tester, [dueItem('Netflix', inDays: 3)], permission: permission);

    expect(find.text('Reminders are off'), findsOneWidget);
    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();

    expect(permission.settingsOpened, 1);
  });

  testWidgets('no card while notifications are allowed', (tester) async {
    await pumpHome(tester, [dueItem('Netflix', inDays: 3)]);

    expect(find.text('Reminders are off'), findsNothing);
  });

  group('#98', () {
    testWidgets('the header shows the date and greeting, not the app name, and search', (
      tester,
    ) async {
      await pumpHome(tester, [dueItem('Passport', inDays: 6)]);

      expect(find.text('Sunday, December 6'), findsOneWidget);
      expect(find.text('Good morning'), findsOneWidget);
      expect(find.text('Renewly'), findsNothing);
      expect(find.byTooltip('Search'), findsOneWidget);
    });

    testWidgets('tapping a day in the week strip lists only what is due that day', (tester) async {
      await pumpHome(tester, [
        dueItem('Netflix', inDays: 3, kind: DueItemKind.subscription),
        dueItem('Passport', inDays: 5),
      ]);

      expect(find.bySemanticsLabel('Wednesday, December 9: 1 thing due'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Wednesday, December 9: 1 thing due'));
      await tester.pumpAndSettle();

      expect(find.text('Wednesday, December 9'), findsOneWidget);
      expect(find.text('Netflix'), findsWidgets);
      expect(find.text('Passport'), findsNothing);

      await tester.tap(find.text('Show all'));
      await tester.pumpAndSettle();
      expect(find.text('Passport'), findsOneWidget);
    });

    testWidgets('a day with nothing due says so', (tester) async {
      await pumpHome(tester, [dueItem('Passport', inDays: 5)]);

      await tester.tap(find.bySemanticsLabel('Monday, December 7: nothing due'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing due that day.'), findsOneWidget);
    });

    testWidgets('rows show a subscription price and where a document is kept', (tester) async {
      await pumpHome(tester, [
        dueItem(
          'Netflix',
          inDays: 3,
          kind: DueItemKind.subscription,
        ).copyWith(amountMinor: 5600, currency: 'USD'),
        dueItem('Passport', inDays: 5).copyWith(location: 'Bedroom drawer'),
      ]);

      expect(find.text(r'$56.00'), findsOneWidget);
      expect(find.text('Bedroom drawer'), findsOneWidget);
    });
  });
}
