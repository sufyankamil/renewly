import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_detail_view.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_form_view.dart';

import '../../../../helpers/database.dart';
import '../../../../helpers/router_app.dart';

void main() {
  // Today in tests is 6 Dec 2026.
  final netflix = Subscription(
    id: 'netflix-1',
    serviceKey: 'netflix',
    name: 'Netflix',
    amountMinor: 5600,
    currency: 'AED',
    nextRenewalOn: DateTime(2026, 12, 9),
    subscribedVia: SubscribedVia.appStore,
    paymentLabel: 'Visa ending 4821',
    startedOn: DateTime(2024, 3, 2),
  );

  Future<DriftSubscriptionRepository> pumpWith(
    WidgetTester tester,
    List<Subscription> subscriptions, {
    String location = AppRoutes.home,
  }) async {
    final db = testDatabase();
    addTearDown(db.close);
    final repository = DriftSubscriptionRepository(db);
    await tester.runAsync(() async {
      for (final subscription in subscriptions) {
        await repository.save(subscription);
      }
    });
    await pumpRouterApp(tester, database: db, location: location);
    await settleDatabase(tester);
    return repository;
  }

  testWidgets('Edit opens the form filled in, and saving returns to the updated detail', (
    tester,
  ) async {
    final repository = await pumpWith(tester, [netflix]);
    await tester.tap(find.text('Netflix').last);
    await settleDatabase(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Edit'));
    await settleDatabase(tester);

    expect(find.byType(SubscriptionFormView), findsOneWidget);
    expect(find.text('Edit subscription'), findsOneWidget);
    expect(find.widgetWithText(TextField, '56.00'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Visa ending 4821'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Amount'), '60');
    await tester.tap(find.text('Save'));
    await settleDatabase(tester);

    expect(find.byType(SubscriptionDetailView), findsOneWidget);
    expect(find.text('\u2068د.إ\u2069 60.00 / month'), findsOneWidget);
    expect(find.text('Netflix updated'), findsOneWidget);

    final saved = await tester.runAsync(() => repository.watch('netflix-1').first);
    // A row saved before #30 gets the billing day of its renewal date.
    expect(saved, netflix.copyWith(amountMinor: 6000, billingDay: 9));
  });

  testWidgets('Back from Edit leaves the subscription unchanged', (tester) async {
    await pumpWith(tester, [netflix], location: AppRoutes.subscriptionDetail('netflix-1'));
    await tester.tap(find.widgetWithText(TextButton, 'Edit'));
    await settleDatabase(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Amount'), '99');
    await tester.tap(find.byTooltip('Back'));
    await settleDatabase(tester);

    expect(find.byType(SubscriptionDetailView), findsOneWidget);
    expect(find.text('\u2068د.إ\u2069 56.00 / month'), findsOneWidget);
  });

  testWidgets('a cancelled subscription has no Edit button', (tester) async {
    await pumpWith(tester, [
      netflix.copyWith(status: SubscriptionStatus.cancelled),
    ], location: AppRoutes.subscriptionDetail('netflix-1'));

    expect(find.widgetWithText(TextButton, 'Edit'), findsNothing);
  });

  testWidgets('editing a subscription that no longer exists says so', (tester) async {
    await pumpWith(tester, [], location: AppRoutes.editSubscription('missing'));

    expect(find.text('This subscription no longer exists.'), findsOneWidget);
  });
}
