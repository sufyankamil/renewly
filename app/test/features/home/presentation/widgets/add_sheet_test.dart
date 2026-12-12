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
    // Every option fits on a small phone without scrolling, and all of them work.
    for (final option in [
      'Scan a document or receipt',
      'Add a subscription',
      'Add manually',
      'Import from photos',
    ]) {
      final tile = find.widgetWithText(ListTile, option);
      expect(tester.widget<ListTile>(tile).enabled, isTrue, reason: option);
      expect(tester.getRect(tile).bottom, lessThanOrEqualTo(800), reason: option);
    }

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
