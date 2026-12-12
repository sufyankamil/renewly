import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';

import '../../../../helpers/database.dart';
import '../../../../helpers/items.dart';
import '../../../../helpers/router_app.dart';

void main() {
  Future<void> pumpSearch(WidgetTester tester) async {
    final db = testDatabase();
    addTearDown(db.close);
    await tester.runAsync(() => DriftItemRepository(db).save(doc('Passport', inDays: 40)));
    await pumpRouterApp(tester, database: db, location: AppRoutes.search);
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await settleDatabase(tester);
  }

  Future<void> chip(WidgetTester tester, String label) async {
    final finder = find.widgetWithText(ChoiceChip, label);
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settleDatabase(tester);
  }

  testWidgets('before anything is typed it invites a search', (tester) async {
    await pumpSearch(tester);

    expect(find.text('Search Renewly'), findsOneWidget);
    expect(
      find.text('Search everything you keep in Renewly. It all stays on this phone.'),
      findsOneWidget,
    );
  });

  testWidgets('no match says what was searched and what to try', (tester) async {
    await pumpSearch(tester);

    await type(tester, 'passs');

    expect(find.text('No matches for “passs”'), findsOneWidget);
    expect(find.text('Check the spelling, or try a name, a note or a category.'), findsOneWidget);
    expect(find.text('Search everything'), findsNothing);
  });

  testWidgets('a long query is cut short in the title', (tester) async {
    await pumpSearch(tester);

    await type(tester, 'x' * 60);

    expect(find.text('No matches for “${'x' * 40}…”'), findsOneWidget);
  });

  testWidgets('no match under a chip offers to search everything', (tester) async {
    await pumpSearch(tester);
    await chip(tester, 'Subscriptions');

    await type(tester, 'pass');

    expect(find.text('No matches for “pass”'), findsOneWidget);
    expect(find.text('Searching “Subscriptions” only. It may be somewhere else.'), findsOneWidget);

    await tester.tap(find.text('Search everything'));
    await settleDatabase(tester);

    expect(find.text('1 result'), findsOneWidget);
    expect(find.text('Passport'), findsOneWidget);
  });

  testWidgets('a chip with nothing in it says so', (tester) async {
    await pumpSearch(tester);

    await chip(tester, 'Expired');
    expect(find.text('Nothing has expired'), findsOneWidget);

    await chip(tester, 'Subscriptions');
    expect(find.text('No subscriptions yet'), findsOneWidget);
  });
}
