import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/app.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

import '../helpers/database.dart';
import '../helpers/items.dart';
import '../helpers/router_app.dart';

/// Arabic and right-to-left layout (#77).
void main() {
  Map<String, dynamic> arb(String locale) =>
      jsonDecode(File('lib/l10n/arb/app_$locale.arb').readAsStringSync()) as Map<String, dynamic>;
  Set<String> messages(Map<String, dynamic> file) =>
      file.keys.where((key) => !key.startsWith('@')).toSet();
  // Placeholder names, from {name} and the variable of {count, plural, ...}.
  Set<String> placeholders(String message) =>
      RegExp(r'\{(\w+)[},]').allMatches(message).map((m) => m.group(1)!).toSet();

  group('app_ar.arb', () {
    final en = arb('en');
    final ar = arb('ar');

    test('has every English string, and nothing else', () {
      expect(messages(ar).difference(messages(en)), isEmpty, reason: 'keys not in app_en.arb');
      expect(messages(en).difference(messages(ar)), isEmpty, reason: 'keys missing in app_ar.arb');
    });

    test('uses only placeholders the English string defines', () {
      for (final key in messages(en)) {
        final defined = ((en['@$key'] as Map<String, dynamic>?)?['placeholders'] as Map?)?.keys;
        final used = placeholders(ar[key] as String);
        // Plural forms such as =1{غدًا} look like placeholders; only real ones are defined.
        final unknown = used.where(
          (name) => RegExp(r'^[A-Za-z]\w*$').hasMatch(name) && !(defined?.contains(name) ?? false),
        );
        expect(unknown, isEmpty, reason: key);
      }
    });
  });

  group('Arabic plurals', () {
    final l10n = lookupAppLocalizations(const Locale('ar'));

    test('reminders use the right form for each number', () {
      expect(l10n.reminderRenewalBody(0), 'يتجدد اليوم');
      expect(l10n.reminderRenewalBody(1), 'يتجدد غدًا');
      expect(l10n.reminderRenewalBody(2), 'يتجدد بعد يومين');
      expect(l10n.reminderRenewalBody(3), 'يتجدد بعد 3 أيام');
      expect(l10n.reminderRenewalBody(11), 'يتجدد بعد 11 يومًا');
      expect(l10n.reminderExpiryBody(100), 'ينتهي بعد 100 يوم');
    });
  });

  test('a phone in a language Renewly lacks falls back to English, not Arabic', () {
    expect(basicLocaleListResolution([const Locale('fr')], appLocales), const Locale('en'));
    expect(basicLocaleListResolution([const Locale('ar', 'AE')], appLocales), const Locale('ar'));
  });

  group('key screens in Arabic', () {
    Future<void> pumpArabic(WidgetTester tester, String location) async {
      final db = testDatabase();
      addTearDown(db.close);
      await tester.runAsync(() async {
        await DriftItemRepository(db)
            .save(doc('جواز السفر', inDays: 5, originalLocation: 'درج غرفة النوم'));
        await DriftItemRepository(db).save(doc('Car insurance', inDays: -3));
        await DriftSubscriptionRepository(db).save(subscriptionDue('Netflix', inDays: 2));
      });
      await pumpRouterApp(tester, location: location, database: db, locale: const Locale('ar'));
    }

    final screens = {
      'Home': (AppRoutes.home, 'هذا الأسبوع'),
      'Vault': (AppRoutes.vault, 'الخزنة'),
      'Search': (AppRoutes.search, 'البحث في Renewly'),
      'Subscriptions': (AppRoutes.subscriptions, 'إنفاقك'),
      'Settings': (AppRoutes.settings, 'التذكيرات'),
      'Document': (AppRoutes.documentDetail('جواز-السفر'), 'مكان حفظ الأصل'),
      'Subscription': (AppRoutes.subscriptionDetail('netflix'), 'يتجدد في'),
      'New document': (AppRoutes.newDocument, 'مستند جديد'),
      'New subscription': (AppRoutes.subscriptionForm(null), 'اشتراك جديد'),
    };

    for (final MapEntry(key: name, value: (location, text)) in screens.entries) {
      testWidgets('$name reads right to left without overflowing', (tester) async {
        await pumpArabic(tester, location);

        // An overflow fails the test on its own; this checks the language and direction.
        expect(find.textContaining(text), findsWidgets);
        final body = tester.element(find.byType(Scaffold).first);
        expect(Directionality.of(body), TextDirection.rtl);
      });
    }

    testWidgets('names keep their own direction, so "Disney+" stays "Disney+"', (tester) async {
      await pumpArabic(tester, AppRoutes.subscriptions);

      expect(find.text('\u2068Netflix\u2069'), findsOneWidget);
    });
  });
}
