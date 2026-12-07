import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';

import '../../../../helpers/router_app.dart';

void main() {
  testWidgets('lists popular services and filters by search', (tester) async {
    await pumpRouterApp(tester, location: AppRoutes.newSubscription);

    expect(find.text('Popular'), findsOneWidget);
    expect(find.text('Netflix'), findsOneWidget);
    expect(find.text('Spotify'), findsOneWidget);

    await tester.enterText(find.byType(SearchBar), 'spot');
    await tester.pumpAndSettle();

    expect(find.text('Spotify'), findsOneWidget);
    expect(find.text('Netflix'), findsNothing);
    expect(find.text('Popular'), findsNothing);

    await tester.enterText(find.byType(SearchBar), 'zzz');
    await tester.pumpAndSettle();
    expect(find.textContaining('No matching service'), findsOneWidget);
  });

  testWidgets('a service opens its form; custom opens an empty one', (tester) async {
    await pumpRouterApp(tester, location: AppRoutes.newSubscription);

    await tester.tap(find.text('Netflix'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Netflix'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom subscription'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'New subscription'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Name'), findsOneWidget);
  });
}
