import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/features/home/data/drift_due_item_repository.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/home/presentation/views/home_view.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

import '../../../../helpers/database.dart';
import '../../../../helpers/due_items.dart';

void main() {
  Future<void> pumpHome(WidgetTester tester, List<DueItem> items) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dueItemRepositoryProvider.overrideWithValue(FakeDueItemRepository(items)),
          todayProvider.overrideWithValue(testToday),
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
    expect(find.text('In 3 days'), findsOneWidget);
    expect(find.text('Nothing to renew yet'), findsNothing);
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

    expect(find.text('Netflix'), findsOneWidget);
    expect(find.text('In 3 days'), findsOneWidget);
  });
}
