import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';

import '../../../../helpers/router_app.dart';

void main() {
  testWidgets('Create account shows the form and switches to Log in', (tester) async {
    await pumpRouterApp(tester, location: AppRoutes.signUp);

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);

    await tester.ensureVisible(find.widgetWithText(TextButton, 'Log in'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Log in'), findsOneWidget);
  });

  testWidgets('shows field errors for a bad email and a short password', (tester) async {
    await pumpRouterApp(tester, location: AppRoutes.signUp);

    await tester.enterText(find.widgetWithText(TextField, 'Email'), 'not-an-email');
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'short');
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Use at least 8 characters'), findsOneWidget);
  });

  testWidgets('a valid form says accounts are coming soon', (tester) async {
    await pumpRouterApp(tester, location: AppRoutes.logIn);

    await tester.enterText(find.widgetWithText(TextField, 'Email'), 'me@mail.org');
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'secret-pass');
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Log in'));
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Accounts are coming soon'), findsOneWidget);
  });

  testWidgets('the password can be shown and hidden', (tester) async {
    await pumpRouterApp(tester, location: AppRoutes.logIn);

    bool obscured() => tester
        .widget<EditableText>(
          find.descendant(
            of: find.widgetWithText(TextField, 'Password'),
            matching: find.byType(EditableText),
          ),
        )
        .obscureText;

    expect(obscured(), isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(obscured(), isFalse);
  });
}
