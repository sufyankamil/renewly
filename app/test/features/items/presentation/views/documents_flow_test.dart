import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/services/document_scanner.dart';
import 'package:renewly/core/services/ocr_service.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/data/local_scan_store.dart';
import 'package:renewly/features/items/data/supabase_extraction_service.dart';
import 'package:renewly/features/items/domain/extraction.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/domain/scan_reading.dart';
import 'package:renewly/features/items/presentation/views/item_detail_view.dart';
import 'package:renewly/features/items/presentation/views/item_form_view.dart';
import 'package:renewly/features/items/presentation/views/scan_pages_view.dart';
import 'package:renewly/features/items/presentation/views/vault_view.dart';
import 'package:renewly/features/search/presentation/views/search_view.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_detail_view.dart';

import '../../../../helpers/database.dart';
import '../../../../helpers/items.dart';
import '../../../../helpers/router_app.dart';
import '../../../../helpers/scans.dart';

void main() {
  // Today in tests is 6 Dec 2026.
  Future<AppDatabase> pumpWith(
    WidgetTester tester, {
    List<Item> items = const [],
    String location = AppRoutes.home,
    DocumentScanner? scanner,
    InMemoryScanStore? scans,
    FakeOcrService? ocr,
    ExtractionService? ai,
    bool signedIn = false,
  }) async {
    final db = testDatabase();
    addTearDown(db.close);
    await tester.runAsync(() async {
      for (final item in items) {
        await DriftItemRepository(db).save(item);
      }
    });
    await pumpRouterApp(
      tester,
      database: db,
      location: location,
      overrides: [
        documentScannerProvider.overrideWithValue(scanner ?? FakeDocumentScanner()),
        scanStoreProvider.overrideWithValue(scans ?? InMemoryScanStore()),
        ocrServiceProvider.overrideWithValue(ocr ?? FakeOcrService()),
        extractionServiceProvider.overrideWithValue(ai),
        currentUserProvider.overrideWithValue(
          AsyncData(signedIn ? const AuthUser(id: 'u1', email: 'a@example.test') : null),
        ),
      ],
    );
    return db;
  }

  Future<Item?> stored(WidgetTester tester, AppDatabase db, String id) =>
      tester.runAsync<Item?>(() => DriftItemRepository(db).watch(id).first);

  final passport = doc(
    'Passport',
    inDays: 141,
    issuedOn: DateTime(2017, 4, 27),
    originalLocation: 'Bedroom drawer',
    notes: 'Renew at the embassy',
  );

  testWidgets('adding a document by hand opens it, with Home behind it', (tester) async {
    final db = await pumpWith(tester);

    await tester.tap(find.byTooltip('Add item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add manually'));
    await tester.pumpAndSettle();

    // Saving without a name shows the error and stays.
    await tester.tap(find.text('Save'));
    await settleDatabase(tester);
    expect(find.text('Enter a name (up to 120 characters).'), findsOneWidget);
    expect(find.text('Add an expiry date to get reminders.'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Driving licence');
    await tester.enterText(find.widgetWithText(TextField, 'Original kept in'), 'Wallet');
    await tester.tap(find.text('Save'));
    await settleDatabase(tester);

    expect(find.byType(ItemDetailView), findsOneWidget);
    expect(find.text('Driving licence saved'), findsOneWidget);
    expect(find.text('No expiry date'), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);
    final all = await tester.runAsync(() => DriftItemRepository(db).watchActive().first);
    expect(all!.single.title, 'Driving licence');

    await tester.tap(find.byTooltip('Back'));
    await settleDatabase(tester);
    expect(find.byType(ItemFormView), findsNothing);
    expect(find.byTooltip('Add item'), findsOneWidget);
  });

  testWidgets('picking a document type sets the category and shows on the details', (tester) async {
    final db = await pumpWith(tester);

    await tester.tap(find.byTooltip('Add item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add manually'));
    await tester.pumpAndSettle();

    expect(find.text('Optional. Helps remind you in time'), findsOneWidget);
    await tester.tap(find.text('Document type'));
    await tester.pumpAndSettle();
    expect(find.text('No type'), findsOneWidget);
    expect(find.text('Renewal usually takes about 14 days'), findsWidgets);

    // The search narrows the list.
    await tester.enterText(find.widgetWithText(TextField, 'Search types'), 'insur');
    await tester.pumpAndSettle();
    expect(find.text('Passport'), findsNothing);
    await tester.tap(find.text('Car insurance'));
    await tester.pumpAndSettle();

    expect(find.text('Car insurance'), findsOneWidget);
    expect(find.text('Insurance'), findsOneWidget, reason: 'the category follows the type');

    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'My car');
    await tester.tap(find.text('Save'));
    await settleDatabase(tester);

    expect(find.byType(ItemDetailView), findsOneWidget);
    expect(find.text('Document type'), findsOneWidget);
    expect(find.text('Car insurance'), findsOneWidget);
    final all = await tester.runAsync(() => DriftItemRepository(db).watchActive().first);
    expect(all!.single.docType, 'car_insurance');
    expect(all.single.category, ItemCategory.insurance);
  });

  testWidgets('the category opens a sheet that leaves the field in view', (tester) async {
    final db = await pumpWith(tester);

    await tester.tap(find.byTooltip('Add item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add manually'));
    await tester.pumpAndSettle();

    final field = tester.getRect(find.text('Category'));
    await tester.tap(find.text('Identity'));
    await tester.pumpAndSettle();

    // The sheet opens from the bottom, below the field, with the current choice ticked.
    expect(find.byType(BottomSheet), findsOneWidget);
    final sheet = tester.getRect(find.byType(BottomSheet));
    expect(sheet.top, greaterThan(field.bottom));
    expect(find.text('Warranties & receipts'), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Identity'),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Health'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Health'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Health card');
    await tester.tap(find.text('Save'));
    await settleDatabase(tester);
    final all = await tester.runAsync(() => DriftItemRepository(db).watchActive().first);
    expect(all!.single.category, ItemCategory.health);
  });

  testWidgets('a document on Home opens its details', (tester) async {
    await pumpWith(tester, items: [passport]);

    await tester.tap(find.text('Passport').last);
    await settleDatabase(tester);

    expect(find.byType(ItemDetailView), findsOneWidget);
    expect(find.text('Expires Apr 26, 2027'), findsOneWidget);
    expect(find.text('In 141 days'), findsOneWidget);
    expect(find.text('Identity'), findsOneWidget);
    expect(find.text('Apr 27, 2017'), findsOneWidget);
    expect(find.text('Bedroom drawer'), findsOneWidget);
    expect(find.text('60, 30, 7 days before'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Renew at the embassy'), 100);
    expect(find.text('Renew at the embassy'), findsOneWidget);
  });

  testWidgets('edit changes the document and returns to it', (tester) async {
    final db = await pumpWith(tester, items: [passport], location: '/vault/passport');

    await tester.tap(find.text('Edit'));
    await settleDatabase(tester);
    expect(find.text('Edit document'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Passport (UK)');
    await tester.ensureVisible(find.text('30 days before'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('30 days before'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await settleDatabase(tester);

    expect(find.byType(ItemDetailView), findsOneWidget);
    expect(find.text('Passport (UK) updated'), findsOneWidget);
    expect(find.text('60, 7 days before'), findsOneWidget);
    expect((await stored(tester, db, 'passport'))!.title, 'Passport (UK)');
  });

  testWidgets('mark as renewed asks for the new expiry date', (tester) async {
    final db = await pumpWith(tester, items: [passport], location: '/vault/passport');

    await tester.tap(find.text('Mark as renewed'));
    await tester.pumpAndSettle();
    expect(find.text('New expiry date'), findsOneWidget);
    // Suggests a year after the current expiry date.
    await tester.tap(find.text('OK'));
    await settleDatabase(tester);

    expect((await stored(tester, db, 'passport'))!.expiresOn, DateTime(2028, 4, 26));
    expect(find.text('Expires Apr 26, 2028'), findsOneWidget);
  });

  testWidgets('delete asks first, then removes the document', (tester) async {
    final db = await pumpWith(tester, items: [passport]);
    await tester.tap(find.text('Passport').last);
    await settleDatabase(tester);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await stored(tester, db, 'passport'), isNotNull);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await settleDatabase(tester);

    expect(await stored(tester, db, 'passport'), isNull);
    expect(find.byType(ItemDetailView), findsNothing);
    expect(find.text('Passport deleted'), findsOneWidget);
  });

  testWidgets('the Vault groups documents by category', (tester) async {
    await pumpWith(
      tester,
      items: [
        passport,
        doc('Car insurance', inDays: 20, category: ItemCategory.insurance),
        doc('Old visa', inDays: -5),
      ],
    );

    await tester.tap(find.widgetWithText(NavigationDestination, 'Vault'));
    await settleDatabase(tester);

    expect(find.byType(VaultView), findsOneWidget);
    expect(find.text('Identity'), findsOneWidget);
    expect(find.text('2 documents'), findsOneWidget);
    expect(find.text('Insurance'), findsOneWidget);
    expect(find.text('1 document'), findsOneWidget);
    expect(find.text('Expired'), findsOneWidget);

    await tester.tap(find.text('Car insurance'));
    await settleDatabase(tester);
    expect(find.byType(ItemDetailView), findsOneWidget);
  });

  testWidgets('the Vault starts empty and adds a document', (tester) async {
    await pumpWith(tester, location: AppRoutes.vault);

    expect(find.text('Your vault is empty'), findsOneWidget);
    await tester.tap(find.byTooltip('Add document'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemFormView), findsOneWidget);
  });

  testWidgets('search finds documents and subscriptions', (tester) async {
    final db = await pumpWith(tester, items: [passport], location: AppRoutes.vault);
    await tester.runAsync(
      () => DriftSubscriptionRepository(db).save(subscriptionDue('Netflix', inDays: 3)),
    );

    await tester.tap(find.byTooltip('Search'));
    await settleDatabase(tester);
    expect(find.byType(SearchView), findsOneWidget);
    expect(
      find.text('Search everything you keep in Renewly. It all stays on this phone.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'embassy');
    await settleDatabase(tester);
    expect(find.text('1 result'), findsOneWidget);
    expect(find.text('Passport'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    // The chips scroll sideways; the wide test font pushes this one off screen.
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Subscriptions'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Subscriptions'));
    await settleDatabase(tester);
    expect(find.text('Netflix'), findsOneWidget);
    expect(find.text('Passport'), findsNothing);

    await tester.tap(find.text('Netflix'));
    await settleDatabase(tester);
    expect(find.byType(SubscriptionDetailView), findsOneWidget);
  });

  group('scanning (#61)', () {
    const captured = ['/cache/DOCUMENT_SCAN_1.jpg', '/cache/DOCUMENT_SCAN_2.jpg'];

    Future<void> openFromAddSheet(WidgetTester tester, String option) async {
      await tester.tap(find.byTooltip('Add item'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option));
      await settleDatabase(tester);
    }

    testWidgets('a scanned document keeps its pages and opens them full screen', (tester) async {
      final scans = InMemoryScanStore();
      final db = await pumpWith(
        tester,
        scanner: FakeDocumentScanner(pages: captured),
        scans: scans,
      );

      await openFromAddSheet(tester, 'Scan a document or receipt');

      expect(find.text('Check details'), findsOneWidget);
      expect(find.text('Skip scan'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Page 1 of 2')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Page 2 of 2')), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Passport');
      await tester.tap(find.text('Save'));
      await settleDatabase(tester);

      expect(find.byType(ItemDetailView), findsOneWidget);
      final saved = await tester.runAsync(() => DriftItemRepository(db).watchActive().first);
      expect(scans.byItem[saved!.single.id], captured);
      expect(find.text('2 pages'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(RegExp('Document image, 2 pages')));
      await settleDatabase(tester);

      expect(find.byType(ScanPagesView), findsOneWidget);
      expect(find.text('Page 1 of 2'), findsOneWidget);
    });

    testWidgets('closing the scanner without scanning goes back', (tester) async {
      await pumpWith(tester, scanner: FakeDocumentScanner());

      await openFromAddSheet(tester, 'Scan a document or receipt');

      expect(find.byType(ItemFormView), findsNothing);
      expect(find.byTooltip('Add item'), findsOneWidget);
    });

    testWidgets('a scanner that fails leaves the form to fill in by hand', (tester) async {
      await pumpWith(tester, scanner: FakeDocumentScanner(error: const ScanFailedException()));

      await openFromAddSheet(tester, 'Scan a document or receipt');

      expect(find.byType(ItemFormView), findsOneWidget);
      expect(find.text('New document'), findsOneWidget);
      expect(
        find.text("Couldn't open the scanner. You can fill in the details by hand."),
        findsOneWidget,
      );
    });

    testWidgets('importing uses existing photos, and Skip scan drops them', (tester) async {
      final scanner = FakeDocumentScanner(pages: captured);
      final scans = InMemoryScanStore();
      await pumpWith(tester, scanner: scanner, scans: scans);

      await openFromAddSheet(tester, 'Import from photos');
      expect(scanner.sources, [ScanSource.photos]);
      expect(find.text('Check details'), findsOneWidget);

      await tester.tap(find.text('Skip scan'));
      await settleDatabase(tester);

      expect(find.text('New document'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Page 1 of 2')), findsNothing);
      expect(scans.byItem, isEmpty);
    });

    testWidgets('a document without a scan shows its category icon', (tester) async {
      await pumpWith(tester, items: [passport]);
      await tester.tap(find.text('Passport').last);
      await settleDatabase(tester);

      expect(find.bySemanticsLabel(RegExp('Document image')), findsNothing);
    });
  });

  group('reading the scan (#62)', () {
    const captured = ['/cache/DOCUMENT_SCAN_1.jpg'];

    Future<void> scan(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Add item'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Scan a document or receipt'));
      await settleDatabase(tester);
    }

    testWidgets('fills in what it read, marks it, and saves it', (tester) async {
      final db = await pumpWith(
        tester,
        scanner: FakeDocumentScanner(pages: captured),
        ocr: FakeOcrService(
          text:
              'PASSPORT\nPassport No. N1234567\nDate of issue 27 APR 2017\n'
              'Date of expiry 26 APR 2027',
        ),
      );

      await scan(tester);

      expect(find.text('We read these from your scan'), findsOneWidget);
      expect(
        find.text('Please check them before saving. Your scan stays on this phone.'),
        findsOneWidget,
      );
      expect(find.text('From your scan'), findsNWidgets(4));
      expect(find.text('Not found on the scan'), findsNothing);
      expect(find.widgetWithText(TextField, 'Passport'), findsOneWidget);
      expect(find.text('Identity'), findsOneWidget);
      expect(find.text('Apr 26, 2027'), findsOneWidget);
      expect(find.textContaining('N1234567'), findsNothing);

      // Changing the name takes its mark away.
      await tester.enterText(find.widgetWithText(TextField, 'Passport'), 'My passport');
      await tester.pump();
      expect(find.text('From your scan'), findsNWidgets(3));

      await tester.tap(find.text('Save'));
      await settleDatabase(tester);

      final saved = (await tester.runAsync(() => DriftItemRepository(db).watchActive().first))!;
      expect(saved.single.title, 'My passport');
      expect(saved.single.category, ItemCategory.identity);
      expect(saved.single.issuedOn, DateTime(2017, 4, 27));
      expect(saved.single.expiresOn, DateTime(2027, 4, 26));
    });

    testWidgets('highlights the fields it could not read', (tester) async {
      await pumpWith(
        tester,
        scanner: FakeDocumentScanner(pages: captured),
        ocr: FakeOcrService(text: 'blurry'),
      );

      await scan(tester);

      expect(find.text("We couldn't read the details"), findsOneWidget);
      expect(find.text('From your scan'), findsNothing);
      expect(find.text('Not found on the scan'), findsNWidgets(3));

      await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Gym card');
      await tester.pump();
      expect(find.text('Not found on the scan'), findsNWidgets(2));
    });
  });

  group('AI reading (#64)', () {
    const captured = ['/cache/DOCUMENT_SCAN_1.jpg'];
    const note =
        "Sends the scan's text, without document numbers, to an AI service. The image stays "
        'on this phone. The service may use the text to improve its products.';

    Future<void> scan(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Add item'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Scan a document or receipt'));
      await settleDatabase(tester);
    }

    testWidgets('signed in: says what is sent, then fills in fields marked AI', (tester) async {
      final ai = FakeExtractionService(
        reading: AiReading(
          kind: const ScanGuess(DocumentKind.warranty, 0.9),
          name: const ScanGuess('Samsung TV warranty', 0.9),
          expiresOn: ScanGuess(DateTime(2028, 1, 31), 0.9),
        ),
      );
      await pumpWith(
        tester,
        scanner: FakeDocumentScanner(pages: captured),
        ocr: FakeOcrService(text: 'Samsung QLED TV\nThank you'),
        ai: ai,
        signedIn: true,
      );

      await scan(tester);
      expect(find.text(note), findsOneWidget);
      expect(ai.sent, isEmpty, reason: 'nothing is sent until the user asks');

      await tester.ensureVisible(find.text('Improve with AI'));
      await tester.tap(find.text('Improve with AI'));
      await settleDatabase(tester);

      expect(ai.sent, hasLength(1));
      expect(find.text('AI filled in what it found. Please check before saving.'), findsOneWidget);
      expect(find.text('Improve with AI'), findsNothing);
      expect(find.widgetWithText(TextField, 'Samsung TV warranty'), findsOneWidget);
      expect(find.text('Filled in by AI'), findsNWidgets(3));
      expect(find.text('Jan 31, 2028'), findsOneWidget);
    });

    testWidgets('signed out: not offered', (tester) async {
      await pumpWith(
        tester,
        scanner: FakeDocumentScanner(pages: captured),
        ocr: FakeOcrService(text: 'Samsung QLED TV'),
        ai: FakeExtractionService(),
      );

      await scan(tester);
      expect(find.text('Improve with AI'), findsNothing);
      expect(find.text(note), findsNothing);
    });

    testWidgets('offline: says so and offers it again', (tester) async {
      await pumpWith(
        tester,
        scanner: FakeDocumentScanner(pages: captured),
        ocr: FakeOcrService(text: 'Samsung QLED TV'),
        ai: FakeExtractionService(problem: ExtractionProblem.offline),
        signedIn: true,
      );

      await scan(tester);
      await tester.ensureVisible(find.text('Improve with AI'));
      await tester.tap(find.text('Improve with AI'));
      await settleDatabase(tester);

      expect(find.text("No connection. Try again when you're online."), findsOneWidget);
      expect(find.text('Improve with AI'), findsOneWidget);
    });
  });
}
