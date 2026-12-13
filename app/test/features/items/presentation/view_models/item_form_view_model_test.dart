import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/core/services/document_scanner.dart';
import 'package:renewly/core/services/ocr_service.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/data/local_scan_store.dart';
import 'package:renewly/features/items/data/supabase_extraction_service.dart';
import 'package:renewly/features/items/domain/document_type.dart';
import 'package:renewly/features/items/domain/extraction.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/domain/scan_reading.dart';
import 'package:renewly/features/items/presentation/view_models/item_form_state.dart';
import 'package:renewly/features/items/presentation/view_models/item_form_view_model.dart';
import 'package:renewly/features/settings/data/home_country.dart';

import '../../../../helpers/database.dart';
import '../../../../helpers/due_items.dart';
import '../../../../helpers/notifications.dart';
import '../../../../helpers/scans.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = testDatabase();
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        devicePreferencesProvider.overrideWithValue(InMemoryDevicePreferences()),
      ],
    );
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

  group('document type', () {
    final provider = itemFormViewModelProvider();

    ProviderContainer livingIn(HomeCountry country) => ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        devicePreferencesProvider.overrideWithValue(
          InMemoryDevicePreferences({HomeCountryPreference.prefKey: country.wire}),
        ),
      ],
    );

    test('starts with none, offering the types for where the user lives', () {
      final state = livingIn(HomeCountry.other).read(provider);
      expect(state.docType, isNull);
      expect(state.offeredTypes, DocumentType.offeredIn(HomeCountry.other));
    });

    test('picking a type sets the category and suggests reminders', () {
      final form = livingIn(HomeCountry.other);
      form.read(provider.notifier).setDocType(DocumentType.carInsurance);
      final state = form.read(provider);
      expect(state.docType, 'car_insurance');
      expect(state.knownDocType, DocumentType.carInsurance);
      expect(state.category, ItemCategory.insurance);
      expect(state.reminderOffsetsDays, [30, 14, 7]);
    });

    test('leaves reminders the user changed alone', () {
      final form = livingIn(HomeCountry.other);
      form.read(provider.notifier)
        ..toggleReminder(1)
        ..setDocType(DocumentType.passport);
      expect(form.read(provider).reminderOffsetsDays, [60, 30, 7, 1]);
      expect(form.read(provider).category, ItemCategory.identity);
    });

    test('No type clears it and keeps the category', () {
      final form = livingIn(HomeCountry.other);
      form.read(provider.notifier)
        ..setDocType(DocumentType.carRegistration)
        ..setDocType(null);
      expect(form.read(provider).docType, isNull);
      expect(form.read(provider).category, ItemCategory.vehicle);
    });

    test('is saved with the document', () async {
      final form = livingIn(HomeCountry.other);
      final vm = form.read(provider.notifier)
        ..setTitle('My passport')
        ..setDocType(DocumentType.passport);
      final id = await vm.save();
      expect((await saved(id!))!.docType, 'passport');
    });

    test('an edit keeps a type this version does not know', () async {
      const original = Item(id: 'n', title: 'Newer', docType: 'xx.from_a_newer_app');
      final edit = itemFormViewModelProvider(original: original);
      final form = livingIn(HomeCountry.other);
      final vm = form.read(edit.notifier)..setTitle('Newer (edited)');
      expect(form.read(edit).docType, 'xx.from_a_newer_app');
      expect(form.read(edit).knownDocType, isNull);
      await vm.save();
      expect((await saved('n'))!.docType, 'xx.from_a_newer_app');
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
          devicePreferencesProvider.overrideWithValue(InMemoryDevicePreferences()),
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

  group('AI reading (#64)', () {
    late FakeExtractionService ai;
    late FakeOcrService ocr;
    late InMemoryScanStore scans;
    String nameFor(DocumentKind kind) => 'Name for ${kind.name}';
    final provider = itemFormViewModelProvider(scanSource: ScanSource.camera);
    const passport = 'PASSPORT\nPassport No. N1234567\nDate of expiry\n26 APR 2027\n';
    const receipt = 'Thank you for shopping\nSamsung QLED TV';

    ProviderContainer container({bool signedIn = true, bool service = true}) {
      final created = ProviderContainer.test(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          devicePreferencesProvider.overrideWithValue(InMemoryDevicePreferences()),
          documentScannerProvider.overrideWithValue(FakeDocumentScanner(pages: ['/cache/1.jpg'])),
          scanStoreProvider.overrideWithValue(scans),
          ocrServiceProvider.overrideWithValue(ocr),
          todayProvider.overrideWithValue(testToday),
          extractionServiceProvider.overrideWithValue(service ? ai : null),
          currentUserProvider.overrideWithValue(
            AsyncData(signedIn ? const AuthUser(id: 'u1', email: 'a@example.test') : null),
          ),
        ],
      )..listen(provider, (_, _) {});
      return created;
    }

    setUp(() {
      ai = FakeExtractionService();
      ocr = FakeOcrService(text: receipt);
      scans = InMemoryScanStore();
    });

    test('is offered after the scan to a signed-in user, and sends nothing on its own', () async {
      final c = container();
      await c.read(provider.notifier).scan(nameFor: nameFor);

      expect(c.read(provider).ai, AiStatus.ready);
      expect(ai.sent, isEmpty);
    });

    test('is not offered signed out, without a service, or when nothing was read', () async {
      for (final (signedIn, service, text) in [
        (false, true, receipt),
        (true, false, receipt),
        (true, true, '   '),
      ]) {
        ocr.text = text;
        final c = container(signedIn: signedIn, service: service);
        await c.read(provider.notifier).scan(nameFor: nameFor);
        expect(c.read(provider).ai, AiStatus.off, reason: '$signedIn $service "$text"');
        await c.read(provider.notifier).readWithAi(nameFor: nameFor);
        expect(ai.sent, isEmpty);
      }
    });

    test('sends the redacted text and fills in what it found, marked AI', () async {
      ocr.text = passport;
      ai.reading = AiReading(
        kind: const ScanGuess(DocumentKind.passport, 0.95),
        name: const ScanGuess('UAE passport', 0.9),
        issuedOn: ScanGuess(DateTime(2017, 4, 27), 0.8),
        expiresOn: ScanGuess(DateTime(2027, 4, 26), 0.9),
      );
      final c = container();
      final vm = c.read(provider.notifier);
      await vm.scan(nameFor: nameFor);
      await vm.readWithAi(nameFor: nameFor);

      expect(ai.sent.single, contains('PASSPORT'));
      expect(ai.sent.single, isNot(contains('N1234567')), reason: 'document number removed');
      final state = c.read(provider);
      expect(state.ai, AiStatus.filled);
      expect(state.title, 'UAE passport');
      expect(state.category, ItemCategory.identity);
      expect(state.issuedOn, DateTime(2017, 4, 27));
      expect(state.expiresOn, DateTime(2027, 4, 26));
      expect(state.fromAi, {ScanField.type, ScanField.name, ScanField.issued, ScanField.expires});
      expect(state.fromScan, isEmpty, reason: 'AI marks replace the device marks');
      expect(state.notFound, isEmpty);
    });

    test('keeps what the device read when AI finds nothing for a field', () async {
      ocr.text = passport;
      ai.reading = const AiReading(name: ScanGuess('Passport', 0.9));
      final c = container();
      final vm = c.read(provider.notifier);
      await vm.scan(nameFor: nameFor);
      await vm.readWithAi(nameFor: nameFor);

      final state = c.read(provider);
      expect(state.expiresOn, DateTime(2027, 4, 26));
      expect(state.fromScan, contains(ScanField.expires));
      expect(state.fromAi, {ScanField.name});
      expect(state.notFound, contains(ScanField.issued), reason: 'still empty, still highlighted');
    });

    test('names the document by its kind when AI found the kind but no name', () async {
      ai.reading = const AiReading(kind: ScanGuess(DocumentKind.warranty, 0.9));
      final c = container();
      final vm = c.read(provider.notifier);
      await vm.scan(nameFor: nameFor);
      await vm.readWithAi(nameFor: nameFor);

      final state = c.read(provider);
      expect(state.category, ItemCategory.warranty);
      expect(state.title, 'Name for warranty');
      expect(state.fromAi, {ScanField.type, ScanField.name});
    });

    test("doesn't block the form, and leaves fields changed while it waited", () async {
      ai
        ..gate = Completer<void>()
        ..reading = AiReading(
          name: const ScanGuess('Samsung TV warranty', 0.9),
          expiresOn: ScanGuess(DateTime(2028, 1, 31), 0.9),
        );
      final c = container();
      final vm = c.read(provider.notifier);
      await vm.scan(nameFor: nameFor);

      final reading = vm.readWithAi(nameFor: nameFor);
      expect(c.read(provider).ai, AiStatus.reading);
      vm.setTitle('My TV');
      ai.gate!.complete();
      await reading;

      final state = c.read(provider);
      expect(state.title, 'My TV');
      expect(state.expiresOn, DateTime(2028, 1, 31));
      expect(state.fromAi, {ScanField.expires});
    });

    test('changing an AI field takes its mark away', () async {
      ai.reading = const AiReading(name: ScanGuess('TV warranty', 0.9));
      final c = container();
      final vm = c.read(provider.notifier);
      await vm.scan(nameFor: nameFor);
      await vm.readWithAi(nameFor: nameFor);
      vm.setTitle('TV');

      expect(c.read(provider).fromAi, isEmpty);
    });

    test('says when it found nothing new', () async {
      final c = container();
      final vm = c.read(provider.notifier);
      await vm.scan(nameFor: nameFor);
      await vm.readWithAi(nameFor: nameFor);

      expect(c.read(provider).ai, AiStatus.nothingNew);
      expect(c.read(provider).ai.canAsk, isFalse);
    });

    test('offline or failed keeps the device guesses and can be tried again', () async {
      for (final (problem, status) in [
        (ExtractionProblem.offline, AiStatus.offline),
        (ExtractionProblem.failed, AiStatus.failed),
        (ExtractionProblem.notSignedIn, AiStatus.failed),
      ]) {
        ocr.text = passport;
        ai = FakeExtractionService(problem: problem);
        final c = container();
        final vm = c.read(provider.notifier);
        await vm.scan(nameFor: nameFor);
        await vm.readWithAi(nameFor: nameFor);

        final state = c.read(provider);
        expect(state.ai, status, reason: '$problem');
        expect(state.ai.canAsk, isTrue);
        expect(state.expiresOn, DateTime(2027, 4, 26), reason: 'device guesses kept');
        expect(state.fromAi, isEmpty);

        ai
          ..problem = null
          ..reading = const AiReading(name: ScanGuess('Passport', 0.9));
        await vm.readWithAi(nameFor: nameFor);
        expect(c.read(provider).ai, AiStatus.filled);
      }
    });

    test('rate-limited is not offered again', () async {
      ai.problem = ExtractionProblem.limited;
      final c = container();
      final vm = c.read(provider.notifier);
      await vm.scan(nameFor: nameFor);
      await vm.readWithAi(nameFor: nameFor);
      await vm.readWithAi(nameFor: nameFor);

      expect(c.read(provider).ai, AiStatus.limited);
      expect(ai.sent, hasLength(1));
    });

    test('Skip scan drops what AI filled in and stops offering it', () async {
      ai.reading = AiReading(
        name: const ScanGuess('TV warranty', 0.9),
        expiresOn: ScanGuess(DateTime(2028), 0.9),
      );
      final c = container();
      final vm = c.read(provider.notifier);
      await vm.scan(nameFor: nameFor);
      await vm.readWithAi(nameFor: nameFor);
      vm.skipScan();

      final state = c.read(provider);
      expect(state.title, isEmpty);
      expect(state.expiresOn, isNull);
      expect(state.ai, AiStatus.off);
      expect(state.fromAi, isEmpty);
    });
  });

  group('Share with family (#94)', () {
    final family = Family(
      id: 'f1',
      name: 'Home',
      members: [
        FamilyMember(
          userId: 'me',
          displayName: 'Me',
          isOwner: true,
          joinedAt: DateTime.utc(2026, 12),
          sharedCount: 0,
          isYou: true,
        ),
      ],
      sharedByYou: 0,
      sharedByOthers: 0,
    );

    test('offered only in a family, off to start, and saved with the document', () async {
      final provider = itemFormViewModelProvider();
      expect(container.read(provider).inFamily, isFalse);

      final inFamily = ProviderContainer.test(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          devicePreferencesProvider.overrideWithValue(InMemoryDevicePreferences()),
          familyNowProvider.overrideWithValue(family),
        ],
      );
      final state = inFamily.read(provider);
      expect(state.inFamily, isTrue);
      expect(state.sharedWithFamily, isFalse);

      final vm = inFamily.read(provider.notifier)
        ..setTitle('Passport')
        ..setSharedWithFamily(on: true);
      final id = await vm.save();
      expect((await saved(id!))!.sharedWithFamily, isTrue);
    });

    test('an edit starts from the saved choice and keeps it', () async {
      const original = Item(id: 'p', title: 'Passport', sharedWithFamily: true);
      final provider = itemFormViewModelProvider(original: original);
      expect(container.read(provider).sharedWithFamily, isTrue);
      await container.read(provider.notifier).save();
      expect((await saved('p'))!.sharedWithFamily, isTrue);
    });
  });
}
