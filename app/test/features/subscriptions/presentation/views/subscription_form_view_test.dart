import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/features/home/presentation/views/home_view.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_detail_view.dart';

import '../../../../helpers/router_app.dart';

void main() {
  testWidgets('saving an empty custom form shows field errors', (tester) async {
    await pumpRouterApp(tester, location: AppRoutes.subscriptionForm(null));

    expect(find.textContaining('Enter a name'), findsNothing);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Enter a name'), findsOneWidget);
    expect(find.textContaining('Enter an amount'), findsOneWidget);
  });

  testWidgets('a card number in "Paid with" is refused', (tester) async {
    await pumpRouterApp(tester, location: AppRoutes.subscriptionForm('netflix'));

    await tester.enterText(find.widgetWithText(TextField, 'Amount'), '56');
    await tester.enterText(
      find.widgetWithText(TextField, 'Paid with (optional)'),
      '4111111111111111',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('looks like a card number'), findsOneWidget);
    expect(find.byType(HomeView), findsNothing);
  });

  testWidgets('a free trial asks for its end date', (tester) async {
    await pumpRouterApp(tester, location: AppRoutes.subscriptionForm('netflix'));

    expect(find.text('Trial ends'), findsNothing);
    await tester.tap(find.text('Free trial'));
    await tester.pumpAndSettle();
    expect(find.text('Trial ends'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Before the trial ends'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Before the trial ends'), findsOneWidget);
  });

  testWidgets('saving opens the new subscription, with the tab it came from behind it', (
    tester,
  ) async {
    await pumpRouterApp(tester);
    await tester.tap(find.byTooltip('Add item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add a subscription'));
    await settleDatabase(tester);
    await tester.tap(find.text('Netflix'));
    await settleDatabase(tester);

    expect(find.text('6 Jan 2027'), findsNothing); // en locale formats as "Jan 6, 2027"
    expect(find.text('Jan 6, 2027'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Amount'), '56');
    await tester.tap(find.text('Save'));
    await settleDatabase(tester);

    expect(find.byType(SubscriptionDetailView), findsOneWidget);
    expect(find.text('Netflix added'), findsOneWidget);
    expect(find.text('\u2068د.إ\u2069 56.00 / month'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await settleDatabase(tester);

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.text('Netflix'), findsNWidgets(2), reason: 'Next up and the list');
    expect(find.text('In 31 days'), findsNWidgets(2));
  });

  testWidgets('Save stays reachable above an open keyboard', (tester) async {
    await pumpRouterApp(tester, location: AppRoutes.subscriptionForm(null));
    // A tall keyboard, like the iOS number pad, which has no Done key.
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pumpAndSettle();

    final save = find.text('Save');
    expect(tester.getBottomLeft(save).dy, lessThan(800 - 900 / 3));
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter a name'), findsOneWidget);
  });
}
