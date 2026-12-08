import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/features/home/presentation/views/home_view.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_detail_view.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_pick_view.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscriptions_view.dart';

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
  );
  final googleOne = Subscription(
    id: 'google-one-1',
    name: 'Google One',
    amountMinor: 1300000,
    currency: 'INR',
    billingCycle: BillingCycle.yearly,
    nextRenewalOn: DateTime(2027),
    subscribedVia: SubscribedVia.playStore,
  );
  final chatGpt = Subscription(
    id: 'chatgpt-1',
    name: 'ChatGPT Plus',
    amountMinor: 7300,
    currency: 'AED',
    nextRenewalOn: DateTime(2027, 1, 21),
    subscribedVia: SubscribedVia.website,
    isTrial: true,
    trialEndsOn: DateTime(2026, 12, 21),
  );
  final oldGym = Subscription(
    id: 'gym-1',
    name: 'Old gym',
    amountMinor: 25000,
    currency: 'AED',
    nextRenewalOn: DateTime(2026, 12, 15),
    status: SubscriptionStatus.cancelled,
  );

  Future<void> pumpWith(
    WidgetTester tester,
    List<Subscription> subscriptions, {
    String location = AppRoutes.subscriptions,
  }) async {
    final db = testDatabase();
    addTearDown(db.close);
    await tester.runAsync(() async {
      for (final subscription in subscriptions) {
        await DriftSubscriptionRepository(db).save(subscription);
      }
    });
    await pumpRouterApp(tester, database: db, location: location);
  }

  testWidgets('no subscriptions shows how to start', (tester) async {
    await pumpWith(tester, []);

    expect(find.text('No subscriptions yet'), findsOneWidget);
  });

  testWidgets('lists subscriptions with totals per currency and an archive', (tester) async {
    await pumpWith(tester, [netflix, googleOne, chatGpt, oldGym]);

    expect(find.text('You spend'), findsOneWidget);
    expect(find.text('AED 56.00 / month'), findsOneWidget);
    expect(find.text('AED 672.00 / year'), findsOneWidget);
    expect(find.text('INR 1,083.33 / month'), findsOneWidget);
    expect(find.text('INR 13,000.00 / year'), findsOneWidget);
    expect(find.text("Free trials aren't counted until they end."), findsOneWidget);

    expect(find.text('App Store · Visa ending 4821'), findsOneWidget);
    expect(find.text('In 3 days'), findsOneWidget);
    expect(find.text('Website · Free trial'), findsOneWidget);
    expect(find.text('Trial ends Dec 21'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Old gym'), 200);
    expect(find.text('Archived'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
  });

  testWidgets('sorts by next renewal, cost or name', (tester) async {
    await pumpWith(tester, [netflix, chatGpt]);
    // The wide test font makes rows tall: a tall screen keeps both rows built.
    tester.view.physicalSize = const Size(1080, 7200);
    await tester.pumpAndSettle();
    double top(String name) => tester.getTopLeft(find.text(name)).dy;

    expect(top('Netflix'), lessThan(top('ChatGPT Plus')));

    await tester.tap(find.text('Cost'));
    await tester.pumpAndSettle();
    expect(top('ChatGPT Plus'), lessThan(top('Netflix')));

    await tester.tap(find.text('Name'));
    await tester.pumpAndSettle();
    expect(top('ChatGPT Plus'), lessThan(top('Netflix')));

    await tester.tap(find.text('Next renewal'));
    await tester.pumpAndSettle();
    expect(top('Netflix'), lessThan(top('ChatGPT Plus')));
  });

  testWidgets('a row opens the subscription, and Back returns to the tab', (tester) async {
    await pumpWith(tester, [netflix]);

    await tester.tap(find.text('Netflix'));
    await settleDatabase(tester);
    expect(find.byType(SubscriptionDetailView), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.byTooltip('Back'));
    await settleDatabase(tester);
    expect(find.byType(SubscriptionsView), findsOneWidget);
  });

  testWidgets('+ opens the service picker', (tester) async {
    await pumpWith(tester, []);

    await tester.tap(find.byTooltip('Add subscription'));
    await settleDatabase(tester);

    expect(find.byType(SubscriptionPickView), findsOneWidget);
  });

  testWidgets('the tabs switch between Home and Subscriptions', (tester) async {
    await pumpWith(tester, [netflix], location: AppRoutes.home);
    expect(find.byType(HomeView), findsOneWidget);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Subscriptions'));
    await settleDatabase(tester);
    expect(find.byType(SubscriptionsView), findsOneWidget);
    expect(find.text('AED 56.00 / month'), findsOneWidget);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Home'));
    await settleDatabase(tester);
    expect(find.byType(HomeView), findsOneWidget);
  });
}
