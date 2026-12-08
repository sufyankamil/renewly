import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/presentation/view_models/item_form_state.dart';
import 'package:renewly/features/items/presentation/view_models/item_form_view_model.dart';

import '../../../../helpers/database.dart';
import '../../../../helpers/due_items.dart';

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
}
