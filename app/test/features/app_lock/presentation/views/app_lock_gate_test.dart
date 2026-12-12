import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/services/device_auth.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/app_lock/data/app_lock_controller.dart';
import 'package:renewly/features/app_lock/presentation/views/app_lock_gate.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

import '../../../../helpers/device_auth.dart';
import '../../../../helpers/notifications.dart';

void main() {
  late FakeDeviceAuth auth;
  late ProviderContainer container;

  Future<void> pumpGate(WidgetTester tester, {bool enabled = true}) async {
    container = ProviderContainer(
      overrides: [
        deviceAuthProvider.overrideWithValue(auth),
        devicePreferencesProvider.overrideWithValue(
          InMemoryDevicePreferences({AppLockController.prefKey: enabled}),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => AppLockGate(child: child!),
          home: const Scaffold(body: Text('Passport')),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() => auth = FakeDeviceAuth());

  testWidgets('off: the app shows straight away', (tester) async {
    await pumpGate(tester, enabled: false);

    expect(find.byType(LockView), findsNothing);
    expect(auth.prompts, 0);
  });

  testWidgets('locked: asks by itself, and opens when the prompt passes', (tester) async {
    await pumpGate(tester);

    expect(auth.prompts, 1);
    expect(auth.reasons.single, 'Unlock Renewly');
    expect(find.byType(LockView), findsNothing);
    expect(find.text('Passport'), findsOneWidget);
  });

  testWidgets('a cancelled prompt keeps the lock screen, and Unlock asks again', (tester) async {
    auth.passes = false;
    await pumpGate(tester);

    expect(find.text('Renewly is locked'), findsOneWidget);
    expect(find.text('Passport').hitTestable(), findsNothing);
    expect(
      tester.getSize(find.widgetWithText(FilledButton, 'Unlock')).height,
      greaterThanOrEqualTo(48),
    );

    auth.passes = true;
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();

    expect(auth.prompts, 2);
    expect(find.byType(LockView), findsNothing);
  });

  testWidgets('out of the foreground, a cover hides the screen', (tester) async {
    await pumpGate(tester);

    container.read(appLockControllerProvider.notifier).obscured();
    await tester.pump();

    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.byType(LockView), findsNothing);

    container.read(appLockControllerProvider.notifier).returned();
    await tester.pump();
    expect(find.byIcon(Icons.lock_outline), findsNothing);
  });
}
