import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/people/domain/person_kind.dart';

import '../../../helpers/database.dart';

void main() {
  late AppDatabase db;
  late DriftItemRepository repository;

  setUp(() {
    db = testDatabase();
    repository = DriftItemRepository(db, now: () => DateTime.utc(2026, 12, 6));
  });

  tearDown(() => db.close());

  test('saves and reads back every field', () async {
    await db
        .into(db.people)
        .insert(PeopleCompanion.insert(id: 'me', name: 'Me', kind: const Value(PersonKind.self)));
    final passport = Item(
      id: 'passport',
      title: 'Passport',
      category: ItemCategory.identity,
      docType: 'passport',
      personId: 'me',
      issuedOn: DateTime(2017, 4, 27),
      expiresOn: DateTime(2027, 4, 26),
      originalLocation: 'Bedroom drawer',
      notes: 'Renew at embassy',
      reminderOffsetsDays: [90, 30],
    );

    await repository.save(passport);

    expect(await repository.watch('passport').first, passport);
  });

  test('watchActive: soonest expiry first, undated last, hides archived and deleted', () async {
    await repository.save(const Item(id: 'receipt', title: 'Fridge receipt'));
    await repository.save(
      Item(id: 'passport', title: 'Passport', expiresOn: DateTime(2027, 4, 26)),
    );
    await repository.save(
      Item(id: 'insurance', title: 'Car insurance', expiresOn: DateTime(2026, 12, 4)),
    );
    await repository.save(
      Item(id: 'old', title: 'Old licence', expiresOn: DateTime(2020), status: ItemStatus.archived),
    );
    await repository.save(Item(id: 'gone', title: 'Gone', expiresOn: DateTime(2026, 12, 10)));
    await repository.delete('gone');

    final active = await repository.watchActive().first;

    expect(active.map((i) => i.id), ['insurance', 'passport', 'receipt']);
  });

  test('savedIds: every saved document whatever its status, without deleted ones', () async {
    await repository.save(const Item(id: 'passport', title: 'Passport'));
    await repository.save(
      const Item(id: 'old', title: 'Old warranty', status: ItemStatus.archived),
    );
    await repository.save(const Item(id: 'visa', title: 'Visa'));
    await repository.delete('visa');

    expect(await repository.savedIds(), {'passport', 'old'});
  });

  test('an item cannot point at a person that does not exist', () async {
    await expectLater(
      repository.save(const Item(id: 'x', title: 'Orphan', personId: 'nobody')),
      throwsA(isA<Exception>()),
    );
  });

  test('keeps a document type key it does not know, from a newer app', () async {
    await repository.save(const Item(id: 'n', title: 'Newer', docType: 'xx.from_a_newer_app'));
    expect((await repository.watch('n').first)!.docType, 'xx.from_a_newer_app');
  });

  test('refuses an empty or overlong document type key', () async {
    for (final key in ['', 'a' * 61]) {
      await expectLater(
        repository.save(Item(id: 'x', title: 'Typed', docType: key)),
        throwsA(
          isA<InvalidItemException>().having((e) => e.problems, 'problems', [
            ItemProblem.invalidDocType,
          ]),
        ),
      );
    }
  });

  test('refuses an issue date after the expiry date', () async {
    await expectLater(
      repository.save(
        Item(id: 'x', title: 'Backwards', issuedOn: DateTime(2027), expiresOn: DateTime(2026)),
      ),
      throwsA(isA<InvalidItemException>()),
    );
  });

  test('all lists every document that is not deleted, whatever its status (#74)', () async {
    await repository.save(const Item(id: 'a', title: 'Active'));
    await repository.save(const Item(id: 'r', title: 'Renewed', status: ItemStatus.renewed));
    await repository.save(const Item(id: 'd', title: 'Deleted'));
    await repository.delete('d');

    expect((await repository.all()).map((i) => i.id), unorderedEquals(['a', 'r']));
  });
}
