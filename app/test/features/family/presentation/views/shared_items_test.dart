import 'package:drift/drift.dart' show Variable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/services/app_info.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

import '../../../../helpers/database.dart';
import '../../../../helpers/items.dart';
import '../../../../helpers/notifications.dart';
import '../../../../helpers/router_app.dart';

FamilyMember _member(String name, {bool you = false, bool owner = false}) => FamilyMember(
  userId: name.toLowerCase(),
  displayName: name,
  isOwner: owner,
  joinedAt: DateTime.utc(2026, 12, 3),
  sharedCount: 0,
  isYou: you,
);

final _family = Family(
  id: 'f1',
  name: 'Home',
  members: [_member('Me', you: true, owner: true), _member('Sara')],
  sharedByYou: 0,
  sharedByOthers: 1,
);

// Today in tests is 6 Dec 2026.
final _netflix = Subscription(
  id: 'netflix-1',
  serviceKey: 'netflix',
  name: 'Netflix',
  amountMinor: 5600,
  currency: 'AED',
  nextRenewalOn: DateTime(2026, 12, 9),
);

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  /// Saves the rows as the user's own, then hands [sharedBy]'s to that member, as a pull does.
  Future<void> seed(
    WidgetTester tester, {
    List<Subscription> subscriptions = const [],
    List<String> itemTitles = const [],
    String? sharedBy,
  }) => tester.runAsync(() async {
    for (final s in subscriptions) {
      await DriftSubscriptionRepository(db).save(s);
    }
    for (final title in itemTitles) {
      await DriftItemRepository(db).save(doc(title, inDays: 30));
    }
    if (sharedBy != null) {
      for (final table in ['subscriptions', 'items']) {
        await db.customStatement('UPDATE $table SET owner_id = ?, shared_with_family = 1', [
          sharedBy,
        ]);
      }
    }
  });

  Future<void> pump(WidgetTester tester, String location, {Family? family}) async {
    await pumpRouterApp(
      tester,
      location: location,
      database: db,
      overrides: [
        currentFamilyProvider.overrideWith((ref) => Stream.value(family)),
        deviceCurrencyProvider.overrideWithValue('AED'),
        appVersionProvider.overrideWithValue(const AsyncData('1.0.0 (1)')),
      ],
    );
    await settleDatabase(tester);
  }

  Future<bool?> sharedFlag(WidgetTester tester, String table, String id) => tester.runAsync(
    () async =>
        (await db
                .customSelect(
                  'SELECT shared_with_family AS s FROM $table WHERE id = ?',
                  variables: [Variable(id)],
                )
                .getSingle())
            .read<bool>('s'),
  );

  group('a subscription Sara shares', () {
    testWidgets('says who shared it and has no Edit or Mark as cancelled', (tester) async {
      await seed(tester, subscriptions: [_netflix], sharedBy: 'sara');
      await pump(tester, AppRoutes.subscriptionDetail(_netflix.id), family: _family);

      expect(find.text('Shared by Sara'), findsOneWidget);
      expect(find.text('Only Sara can change this.'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Mark as cancelled'), findsNothing);
      expect(find.text('Share with family'), findsNothing);
    });

    testWidgets('is marked on the list but left out of what you spend', (tester) async {
      await seed(tester, subscriptions: [_netflix], sharedBy: 'sara');
      await pump(tester, AppRoutes.subscriptions, family: _family);

      expect(find.text('Netflix'), findsOneWidget);
      expect(find.byIcon(Icons.family_restroom), findsOneWidget);
      expect(find.textContaining('672'), findsNothing);
    });
  });

  testWidgets('the owner turns Share with family on from the subscription detail', (tester) async {
    await seed(tester, subscriptions: [_netflix]);
    await pump(tester, AppRoutes.subscriptionDetail(_netflix.id), family: _family);

    expect(find.text('Shared by Sara'), findsNothing);
    expect(find.text('Edit'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Share with family'), 100);
    await tester.tap(find.text('Share with family'));
    await settleDatabase(tester);

    expect(await sharedFlag(tester, 'subscriptions', _netflix.id), isTrue);
  });

  testWidgets('outside a family there is no share switch', (tester) async {
    await seed(tester, subscriptions: [_netflix]);
    await pump(tester, AppRoutes.subscriptionDetail(_netflix.id));

    expect(find.text('Share with family'), findsNothing);
  });

  testWidgets('a document Sara shares is read-only and its scan is on her phone', (tester) async {
    await seed(tester, itemTitles: ['Passport'], sharedBy: 'sara');
    await pump(tester, AppRoutes.documentDetail('passport'), family: _family);

    expect(find.text('Shared by Sara'), findsOneWidget);
    expect(find.text("Scan on Sara's phone · Only Sara can change this."), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Mark as renewed'), findsNothing);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('a document from someone who has left still opens, read-only', (tester) async {
    await seed(tester, itemTitles: ['Passport'], sharedBy: 'adam');
    await pump(tester, AppRoutes.documentDetail('passport'), family: _family);

    expect(find.text('Shared by a family member'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
  });

  testWidgets('the owner turns Share with family on from the document detail', (tester) async {
    await seed(tester, itemTitles: ['Passport']);
    await pump(tester, AppRoutes.documentDetail('passport'), family: _family);

    await tester.scrollUntilVisible(find.text('Share with family'), 100);
    expect(
      find.text(
        'Your family will see this document and get its reminders. '
        'The scan stays on this phone.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Share with family'));
    await settleDatabase(tester);

    expect(await sharedFlag(tester, 'items', 'passport'), isTrue);
  });

  group('Settings → Reminders → Shared by family', () {
    testWidgets('shows in a family, on to start, and is kept on this phone', (tester) async {
      final preferences = InMemoryDevicePreferences();
      await pumpRouterApp(
        tester,
        location: AppRoutes.settings,
        database: db,
        preferences: preferences,
        overrides: [
          currentFamilyProvider.overrideWith((ref) => Stream.value(_family)),
          deviceCurrencyProvider.overrideWithValue('AED'),
          appVersionProvider.overrideWithValue(const AsyncData('1.0.0 (1)')),
        ],
      );
      await settleDatabase(tester);

      final tile = find.widgetWithText(SwitchListTile, 'Shared by family');
      await tester.scrollUntilVisible(tile, 100);
      expect(tester.widget<SwitchListTile>(tile).value, isTrue);

      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: tile, matching: find.byType(Switch)));
      await settleDatabase(tester);
      expect(tester.widget<SwitchListTile>(tile).value, isFalse);
      expect(preferences.getBool('reminders.shared'), isFalse);
    });

    testWidgets('is hidden outside a family', (tester) async {
      await pump(tester, AppRoutes.settings);

      expect(find.text('Shared by family'), findsNothing);
    });
  });
}
