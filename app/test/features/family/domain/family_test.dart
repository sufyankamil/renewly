import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/family/domain/family.dart';

void main() {
  group('InviteCodes', () {
    test('ignore case, spaces and the dash', () {
      expect(InviteCodes.normalize(' k7qm-4xpa '), 'K7QM4XPA');
      expect(InviteCodes.looksValid('k7qm-4xpa'), isTrue);
    });

    test('need 8 characters without look-alikes', () {
      expect(InviteCodes.looksValid('K7QM4XP'), isFalse);
      expect(InviteCodes.looksValid('K7QM4XPA1'), isFalse);
      expect(InviteCodes.looksValid('K0QM4XPA'), isFalse, reason: 'no zero');
      expect(InviteCodes.looksValid('KIQM4XPA'), isFalse, reason: 'no I');
      expect(InviteCodes.looksValid('KLQM4XPA'), isFalse, reason: 'no L');
      expect(InviteCodes.looksValid('K1QM4XPA'), isFalse, reason: 'no one');
    });
  });

  test('an invite shows in two groups of four', () {
    expect(FamilyInvite(code: 'K7QM4XPA', expiresAt: DateTime.utc(2026)).display, 'K7QM-4XPA');
  });

  test('the suggested name comes from the email', () {
    expect(DisplayNames.suggest('sara.k@mail.com'), 'Sara');
    expect(DisplayNames.suggest('ADAM_99@mail.com'), 'Adam');
    expect(DisplayNames.suggest('42@mail.com'), '');
    expect(DisplayNames.suggest(null), '');
  });

  test('a family knows who owns it, who is in it and when it is full', () {
    FamilyMember member(String id, {bool owner = false, bool you = false}) => FamilyMember(
      userId: id,
      displayName: id,
      isOwner: owner,
      joinedAt: DateTime.utc(2026),
      sharedCount: 0,
      isYou: you,
    );
    final family = Family(
      id: 'f',
      name: 'The Kamil family',
      members: [member('Sufyan', owner: true), member('Sara', you: true), member('Adam')],
      sharedByYou: 0,
      sharedByOthers: 0,
    );
    expect(family.you!.displayName, 'Sara');
    expect(family.youOwn, isFalse);
    expect(family.otherNames, ['Sufyan', 'Adam']);
    expect(family.isFull, isFalse);
  });
}
