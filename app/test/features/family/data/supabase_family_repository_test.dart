import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/family/domain/family.dart';

import '../../../helpers/database.dart';

void main() {
  late AppDatabase db;
  late SupabaseFamilyRepository repository;

  setUp(() {
    db = testDatabase();
    repository = SupabaseFamilyRepository(null, db);
  });

  tearDown(() => db.close());

  Future<void> addMember(String id, String role, DateTime joined) => db
      .into(db.familyMembers)
      .insert(
        FamilyMembersCompanion.insert(
          userId: id,
          familyId: 'f1',
          displayName: id,
          role: role,
          joinedAt: joined,
        ),
      );

  var n = 0;
  Future<void> addItem({String? owner, bool shared = true, bool deleted = false}) => db
      .into(db.items)
      .insert(
        ItemsCompanion.insert(
          id: 'item-${n++}',
          title: 'Item',
          ownerId: Value(owner),
          sharedWithFamily: Value(shared),
          deletedAt: Value(deleted ? DateTime.utc(2026) : null),
        ),
      );

  test('no family on the device: null', () async {
    expect(await repository.watch('me').first, isNull);
  });

  test('reads the family from the device: owner first, counts what each shares', () async {
    await db
        .into(db.families)
        .insert(
          FamiliesCompanion.insert(id: 'f1', name: 'The Kamil family', resetAt: DateTime.utc(2026)),
        );
    await addMember('sara', 'member', DateTime.utc(2026, 12, 3));
    await addMember('me', 'member', DateTime.utc(2026, 12, 10));
    await addMember('sufyan', 'owner', DateTime.utc(2026, 12, 11));
    await addItem(); // mine, shared
    await addItem(shared: false); // mine, not shared
    await addItem(deleted: true); // mine, deleted
    await addItem(owner: 'sara');
    await addItem(owner: 'sara');
    await addItem(owner: 'sufyan');
    await db
        .into(db.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            id: 's1',
            name: 'Disney+',
            currency: 'AED',
            nextRenewalOn: DateTime(2027),
            sharedWithFamily: const Value(true),
          ),
        );

    final family = (await repository.watch('me').first)!;

    expect(family.name, 'The Kamil family');
    expect(family.members.map((m) => (m.userId, m.sharedCount)), [
      ('sufyan', 1),
      ('sara', 2),
      ('me', 2),
    ]);
    expect(family.you!.userId, 'me');
    expect(family.youOwn, isFalse);
    expect((family.sharedByYou, family.sharedByOthers), (2, 3));
  });

  test('changes need an account', () async {
    await expectLater(
      repository.leave(),
      throwsA(
        isA<FamilyException>().having((e) => e.problem, 'problem', FamilyProblem.notSignedIn),
      ),
    );
  });

  test("the server's error codes become problems", () {
    expect(
      SupabaseFamilyRepository.problemFor('invite_invalid', 'P0001'),
      FamilyProblem.inviteInvalid,
    );
    expect(SupabaseFamilyRepository.problemFor('family_full', 'P0001'), FamilyProblem.familyFull);
    expect(
      SupabaseFamilyRepository.problemFor('already_in_family', 'P0001'),
      FamilyProblem.alreadyInFamily,
    );
    expect(SupabaseFamilyRepository.problemFor('not_owner', 'P0001'), FamilyProblem.notOwner);
    expect(
      SupabaseFamilyRepository.problemFor('not_in_family', 'P0001'),
      FamilyProblem.notInFamily,
    );
    expect(
      SupabaseFamilyRepository.problemFor('not_signed_in', 'P0001'),
      FamilyProblem.notSignedIn,
    );
    expect(SupabaseFamilyRepository.problemFor('boom', '42501'), FamilyProblem.notSignedIn);
    expect(SupabaseFamilyRepository.problemFor('boom', 'XX000'), FamilyProblem.failed);
  });
}
