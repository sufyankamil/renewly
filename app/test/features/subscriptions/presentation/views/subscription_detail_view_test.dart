import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/services/link_opener.dart';
import 'package:renewly/features/home/presentation/views/home_view.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/cancel_guide.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_detail_view.dart';

import '../../../../helpers/database.dart';
import '../../../../helpers/router_app.dart';

class _FakeLinkOpener implements LinkOpener {
  final opened = <Uri>[];
  bool result = true;

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return result;
  }
}

void main() {
  late _FakeLinkOpener links;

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
    cancelUrl: 'https://www.netflix.com/cancelplan',
    startedOn: DateTime(2024, 3, 2),
  );

  setUp(() => links = _FakeLinkOpener());

  Future<void> pumpWith(WidgetTester tester, List<Subscription> subscriptions) async {
    final db = testDatabase();
    addTearDown(db.close);
    await tester.runAsync(() async {
      for (final subscription in subscriptions) {
        await DriftSubscriptionRepository(db).save(subscription);
      }
    });
    await pumpRouterApp(
      tester,
      database: db,
      overrides: [linkOpenerProvider.overrideWithValue(links)],
    );
  }

  Future<void> openNetflix(WidgetTester tester) async {
    await pumpWith(tester, [netflix]);
    await tester.tap(find.text('Netflix').last);
    await settleDatabase(tester);
  }

  testWidgets('tapping a subscription on Home opens it', (tester) async {
    await openNetflix(tester);

    expect(find.byType(SubscriptionDetailView), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('days left'), findsOneWidget);
    expect(find.text('\u2068د.إ\u2069 56.00 / month'), findsOneWidget);
    expect(find.text('\u2068د.إ\u2069 672.00 / year · renews Dec 9, 2026'), findsOneWidget);
    expect(find.text('App Store'), findsOneWidget);
    expect(find.text('Visa ending 4821'), findsOneWidget);
    expect(find.text('Mar 2024'), findsOneWidget);
    expect(find.text('3 days before'), findsOneWidget);
  });

  testWidgets('shows how to cancel and opens the store page outside the app', (tester) async {
    await openNetflix(tester);

    await tester.scrollUntilVisible(
      find.textContaining('Settings → your name → Subscriptions → Netflix'),
      100,
    );
    expect(find.textContaining('Settings → your name → Subscriptions → Netflix'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Open cancel page'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open cancel page'));
    await tester.pumpAndSettle();

    expect(links.opened, [CancelGuide.appStoreUrl]);
  });

  testWidgets('says so when the cancel page cannot be opened', (tester) async {
    links.result = false;
    await openNetflix(tester);

    await tester.scrollUntilVisible(find.text('Open cancel page'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open cancel page'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't open the page"), findsOneWidget);
  });

  testWidgets('mark as cancelled asks first, then leaves Home without it', (tester) async {
    await openNetflix(tester);

    await tester.tap(find.text('Mark as cancelled'));
    await tester.pumpAndSettle();
    expect(find.text('Mark Netflix as cancelled?'), findsOneWidget);

    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(find.byType(SubscriptionDetailView), findsOneWidget);

    await tester.tap(find.text('Mark as cancelled'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Mark as cancelled'));
    await settleDatabase(tester);

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.text('Netflix marked as cancelled'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Netflix'), findsNothing);
  });

  testWidgets('a subscription that no longer exists says so', (tester) async {
    await pumpRouterApp(tester, location: AppRoutes.subscriptionDetail('gone'));

    expect(find.text('This subscription no longer exists.'), findsOneWidget);
    expect(find.text('Mark as cancelled'), findsNothing);
  });
}
