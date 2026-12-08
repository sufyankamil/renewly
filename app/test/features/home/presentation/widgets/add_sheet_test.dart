import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/features/items/presentation/views/item_form_view.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_pick_view.dart';

import '../../../../helpers/router_app.dart';

void main() {
  testWidgets('+ opens the add sheet, which leads to the service picker', (tester) async {
    await pumpRouterApp(tester);

    await tester.tap(find.byTooltip('Add item'));
    await tester.pumpAndSettle();

    expect(find.text('Add to Renewly'), findsOneWidget);
    // Not built yet: shown but disabled.
    final scan = tester.widget<ListTile>(
      find.widgetWithText(ListTile, 'Scan a document or receipt'),
    );
    expect(scan.enabled, isFalse);

    await tester.tap(find.text('Add a subscription'));
    await tester.pumpAndSettle();

    expect(find.byType(SubscriptionPickView), findsOneWidget);
    expect(find.text('Add to Renewly'), findsNothing);
  });

  testWidgets('Add manually opens an empty document form', (tester) async {
    await pumpRouterApp(tester);

    await tester.tap(find.byTooltip('Add item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add manually'));
    await tester.pumpAndSettle();

    expect(find.byType(ItemFormView), findsOneWidget);
    expect(find.text('New document'), findsOneWidget);
  });
}
