import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_router.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/auth/presentation/views/auth_view.dart';
import 'package:renewly/features/onboarding/data/preferences_onboarding_repository.dart';
import 'package:renewly/features/onboarding/presentation/views/onboarding_view.dart';

import '../../../../helpers/notifications.dart';
import '../../../../helpers/router_app.dart';

void main() {
  late InMemoryDevicePreferences prefs;

  setUp(() => prefs = InMemoryDevicePreferences());

  Future<void> pumpOnboarding(WidgetTester tester) => pumpRouterApp(
    tester,
    location: AppRoutes.onboarding,
    overrides: [devicePreferencesProvider.overrideWithValue(prefs)],
  );

  testWidgets('shows the first slide, and swiping moves through the three', (tester) async {
    await pumpOnboarding(tester);

    expect(find.text('Never miss a renewal again'), findsOneWidget);
    expect(find.bySemanticsLabel('Slide 1 of 3'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Reminded in good time'), findsOneWidget);
    expect(find.bySemanticsLabel('Slide 2 of 3'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Private by default'), findsOneWidget);
  });

  testWidgets('Get started opens Home and is remembered', (tester) async {
    await pumpOnboarding(tester);

    await tester.tap(find.text('Get started'));
    await settleDatabase(tester);

    expect(find.byType(OnboardingView), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(prefs.values[PreferencesOnboardingRepository.key], isTrue);
  });

  testWidgets('I already have an account opens log in, and back returns', (tester) async {
    await pumpOnboarding(tester);

    await tester.tap(find.text('I already have an account'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthView), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(prefs.values[PreferencesOnboardingRepository.key], isNull);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingView), findsOneWidget);
  });

  group('the app opens on', () {
    GoRouter router(Map<String, bool> values) {
      final container = ProviderContainer.test(
        overrides: [devicePreferencesProvider.overrideWithValue(InMemoryDevicePreferences(values))],
      );
      return container.read(appRouterProvider);
    }

    test('onboarding on a new device', () {
      expect(router({}).routeInformationProvider.value.uri.path, AppRoutes.onboarding);
    });

    test('Home once onboarding is done', () {
      expect(
        router({PreferencesOnboardingRepository.key: true}).routeInformationProvider.value.uri.path,
        AppRoutes.home,
      );
    });
  });
}
