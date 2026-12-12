import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/document_scanner.dart';
import 'package:renewly/core/services/ocr_service.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/data/local_scan_store.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/domain/scan_reading.dart';
import 'package:renewly/features/items/presentation/view_models/item_form_state.dart';
import 'package:renewly/features/items/presentation/view_models/item_form_view_model.dart';

import '../../../../helpers/database.dart';
import '../../../../helpers/due_items.dart';
import '../../../../helpers/scans.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = testDatabase();
    container = ProviderContainer.test(overrides: [appDatabaseProvider.overrideWithValue(db)]);
  });

  tearDown(() => db.close());

  Future<Item?> saved(String id) => DriftItemRepository(db).watch(id).first;

  group('new document', () {
    final provider = itemFormViewModelProvider();

    test('starts empty with the default reminders', () {
      final state = container.read(provider);
      expect(state.title, isEmpty);
      expect(state.category, ItemCategory.identity);
      expect(state.expiresOn, isNull);
      expect(state.reminderOffsetsDays, [60, 30, 7]);
      expect(state.isEditing, isFalse);
      expect(state.visibleErrors, isEmpty);
    });

    test('needs a name, and shows the error only after trying to save', () async {
      final vm = container.read(provider.notifier);
      expect(await vm.save(), isNull);
      expect(container.read(provider).visibleErrors, {ItemFormError.titleRequired});
    });

    test('rejects an issue date after the expiry date', () async {
      final vm = container.read(provider.notifier)
        ..setTitle('Passport')
        ..setIssued(DateTime(2027))
        ..setExpires(DateTime(2026));
      expect(await vm.save(), isNull);
      expect(container.read(provider).visibleErrors, {ItemFormError.issuedAfterExpiry});
    });

    test('toggles reminders, keeping them largest first', () {
      container.read(provider.notifier)
        ..toggleReminder(30)
        ..toggleReminder(90)
        ..toggleReminder(1);
      expect(container.read(provider).reminderOffsetsDays, [90, 60, 7, 1]);
    });

    test('saves a trimmed document and returns its id', () async {
      final vm = container.read(provider.notifier)
        ..setTitle('  Passport ')
        ..setCategory(ItemCategory.identity)
        ..setIssued(DateTime(2017, 4, 27))
        ..setExpires(DateTime(2027, 4, 26))
        ..setOriginalLocation(' Bedroom drawer ')
        ..setNotes('   ');
      final id = await vm.save();

      expect(id, isNotNull);
      final item = await saved(id!);
      expect(item!.title, 'Passport');
      expect(item.originalLocation, 'Bedroom drawer');
      expect(item.notes, isNull);
      expect(item.expiresOn, DateTime(2027, 4, 26));
      expect(item.reminderOffsetsDays, [60, 30, 7]);
    });
  });

  group('editing', () {
    final original = Item(
      id: 'p',
      title: 'Passport',
      expiresOn: testToday,
      notes: 'Renew early',
      reminderOffsetsDays: const [30],
    );
    final provider = itemFormViewModelProvider(original: original);

    test('starts from the saved values', () {
      final state = container.read(provider);
      expect(state.isEditing, isTrue);
      expect(state.title, 'Passport');
      expect(state.notes, 'Renew early');
      expect(state.reminderOffsetsDays, [30]);
    });

    test('keeps the id on save', () async {
      final vm = container.read(provider.notifier)..setTitle('Passport (new)');
      expect(await vm.save(), 'p');
      expect((await saved('p'))!.title, 'Passport (new)');
    });
  });

  group('new document from a scan', () {
    late FakeDocumentScanner scanner;
    late InMemoryScanStore scans;
    late FakeOcrService ocr;
    late ProviderContainer scanning;
    String nameFor(DocumentKind kind) => 'Name for ${kind.name}';
    final provider = itemFormViewModelProvider(scanSource: ScanSource.camera);
    const captured = ['/cache/DOCUMENT_SCAN_1.jpg', '/cache/DOCUMENT_SCAN_2.jpg'];

    setUp(() {
      scanner = FakeDocumentScanner(pages: captured);
      scans = InMemoryScanStore();
      ocr = FakeOcrService();
      scanning = ProviderContainer.test(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          documentScannerProvider.overrideWithValue(scanner),
          scanStoreProvider.overrideWithValue(scans),
          ocrServiceProvider.overrideWithValue(ocr),
          todayProvider.overrideWithValue(testToday),
        ],
      );
    });

    /// Lets an auto-dispose provider with no listeners go.
    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('keeps the scanned pages with the saved document', () async {
      scanning.listen(provider, (_, _) {});
      final vm = scanning.read(provider.notifier);

      expect(await vm.scan(nameFor: nameFor), ScanOutcome.scanned);
      expect(scanner.sources, [ScanSource.camera]);
      final state = scanning.read(provider);
      expect(state.hasScan, isTrue);
      expect(state.pages, captured);
      expect(state.scanning, isFalse);

      vm.setTitle('Passport');
      final id = await vm.save();
      expect(id, isNotNull);
      expect((await saved(id!))!.title, 'Passport');
      expect(scans.byItem[id], captured, reason: 'pages are stored under the document id');

      scanning.dispose();
      await settle();
      expect(scans.byItem[id], captured, reason: 'leaving after saving keeps the scan');
    });

    test('photos open the same flow from the photo library', () async {
      final photos = itemFormViewModelProvider(scanSource: ScanSource.photos);
      scanning.listen(photos, (_, _) {});
      expect(await scanning.read(photos.notifier).scan(nameFor: nameFor), ScanOutcome.scanned);
      expect(scanner.sources, [ScanSource.photos]);
    });

    test('closing the scanner without a page is a cancel', () async {
      scanner.pages = null;
      scanning.listen(provider, (_, _) {});
      expect(await scanning.read(provider.notifier).scan(nameFor: nameFor), ScanOutcome.cancelled);
      expect(scanning.read(provider).hasScan, isFalse);
      expect(scans.byItem, isEmpty);
    });

    test('a scanner failure leaves the form to fill in by hand', () async {
      scanner.error = const ScanFailedException();
      scanning.listen(provider, (_, _) {});
      expect(await scanning.read(provider.notifier).scan(nameFor: nameFor), ScanOutcome.failed);
      expect(scanning.read(provider).hasScan, isFalse);
      expect(scanning.read(provider).scanning, isFalse);
    });

    test('refused camera access is told apart', () async {
      scanner.error = const ScanFailedException(permissionDenied: true);
      scanning.listen(provider, (_, _) {});
      expect(
        await scanning.read(provider.notifier).scan(nameFor: nameFor),
        ScanOutcome.permissionDenied,
      );
    });

    test('leaving without saving deletes the scan', () async {
      final subscription = scanning.listen(provider, (_, _) {});
      await scanning.read(provider.notifier).scan(nameFor: nameFor);
      expect(scans.byItem, hasLength(1));

      subscription.close();
      await settle();

      expect(scans.byItem, isEmpty);
    });

    test('Skip scan drops the pages and saves a document without them', () async {
      scanning.listen(provider, (_, _) {});
      final vm = scanning.read(provider.notifier);
      await vm.scan(nameFor: nameFor);

      vm.skipScan();
      await settle();
      expect(scanning.read(provider).hasScan, isFalse);
      expect(scans.byItem, isEmpty);

      vm.setTitle('Passport');
      final id = await vm.save();
      expect(await scans.pages(id!), isEmpty);
    });

    test('a form filled in by hand never opens the scanner', () async {
      final manual = itemFormViewModelProvider();
      scanning.listen(manual, (_, _) {});
      expect(await scanning.read(manual.notifier).scan(nameFor: nameFor), ScanOutcome.cancelled);
      expect(scanner.sources, isEmpty);
    });

    group('reading the scan (#62)', () {
      const passport = '''
PASSPORT
Passport No. N1234567
Date of issue
27 APR 2017
Date of expiry
26 APR 2027
''';

      test('fills in what it reads and marks those fields', () async {
        ocr.text = passport;
        scanning.listen(provider, (_, _) {});

        await scanning.read(provider.notifier).scan(nameFor: nameFor);

        final state = scanning.read(provider);
        expect(ocr.calls, [captured], reason: 'reads every scanned page');
        expect(state.reading, isFalse);
        expect(state.category, ItemCategory.identity);
        expect(state.title, 'Name for passport');
        expect(state.issuedOn, DateTime(2017, 4, 27));
        expect(state.expiresOn, DateTime(2027, 4, 26));
        expect(state.fromScan, {
          ScanField.type,
          ScanField.name,
          ScanField.issued,
          ScanField.expires,
        });
        expect(state.notFound, isEmpty);
      });

      test('keeps the text without the document number', () async {
        ocr.text = passport;
        scanning.listen(provider, (_, _) {});
        final vm = scanning.read(provider.notifier);
        await vm.scan(nameFor: nameFor);
        final id = await vm.save();

        final kept = scans.texts[id]!;
        expect(kept, contains('Date of expiry'));
        expect(kept, isNot(contains('N1234567')));
      });

      test('the name never copies text from the scan', () async {
        ocr.text = passport;
        scanning.listen(provider, (_, _) {});
        await scanning.read(provider.notifier).scan(nameFor: nameFor);
        expect(scanning.read(provider).title, isNot(contains('1234567')));
      });

      test('highlights what it could not read', () async {
        ocr.text = 'RECEIPT\nTOTAL AED 89.00';
        scanning.listen(provider, (_, _) {});

        await scanning.read(provider.notifier).scan(nameFor: nameFor);

        final state = scanning.read(provider);
        expect(state.fromScan, {ScanField.type, ScanField.name});
        expect(state.notFound, {ScanField.issued, ScanField.expires});
      });

      test('nothing readable leaves the form to fill in', () async {
        ocr.error = Exception('ML Kit failed');
        scanning.listen(provider, (_, _) {});

        expect(await scanning.read(provider.notifier).scan(nameFor: nameFor), ScanOutcome.scanned);

        final state = scanning.read(provider);
        expect(state.hasScan, isTrue);
        expect(state.fromScan, isEmpty);
        expect(state.notFound, {ScanField.name, ScanField.issued, ScanField.expires});
        expect(scans.texts, isEmpty);
      });

      test('changing a field takes away its mark', () async {
        ocr.text = passport;
        scanning.listen(provider, (_, _) {});
        final vm = scanning.read(provider.notifier);
        await vm.scan(nameFor: nameFor);

        vm
          ..setTitle('My passport')
          ..setExpires(DateTime(2027, 5));

        final state = scanning.read(provider);
        expect(state.fromScan, {ScanField.type, ScanField.issued});
        expect(state.title, 'My passport');
      });

      test('Skip scan clears what the scan filled in, not what the user typed', () async {
        ocr.text = passport;
        scanning.listen(provider, (_, _) {});
        final vm = scanning.read(provider.notifier);
        await vm.scan(nameFor: nameFor);
        vm
          ..setTitle('My passport')
          ..skipScan();

        final state = scanning.read(provider);
        expect(state.title, 'My passport');
        expect(state.expiresOn, isNull);
        expect(state.issuedOn, isNull);
        expect(state.fromScan, isEmpty);
        expect(state.notFound, isEmpty);
      });
    });
  });
}
