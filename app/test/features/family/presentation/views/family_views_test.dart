import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/services/file_sharer.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/family/domain/family_repository.dart';
import 'package:renewly/features/sync/data/sync_controller.dart';

import '../../../../helpers/router_app.dart';

/// A family on the server, as far as the screens can tell.
class _FakeFamilies implements FamilyRepository {
  final _family = StreamController<Family?>.broadcast();
  Family? family;
  final calls = <String>[];
  FamilyProblem? refuse;

  void set(Family? value) {
    family = value;
    _family.add(value);
  }

  Future<void> _call(String name) async {
    calls.add(name);
    if (refuse case final problem?) throw FamilyException(problem);
  }

  @override
  Stream<Family?> watch(String? youId) async* {
    yield family;
    yield* _family.stream;
  }

  @override
  Future<void> create({required String name, required String displayName}) async {
    await _call('create $name / $displayName');
    set(_family3(owner: true, name: name));
  }

  @override
  Future<FamilyInvite> createInvite() async {
    await _call('invite');
    return FamilyInvite(code: 'K7QM4XPA', expiresAt: DateTime.utc(2026, 12, 19, 12));
  }

  @override
  Future<void> cancelInvite() => _call('cancel');

  @override
  Future<InvitePreview> preview(String code) async {
    await _call('preview $code');
    return const InvitePreview(
      familyName: 'The Kamil family',
      memberNames: ['Sufyan', 'Sara', 'Adam'],
    );
  }

  @override
  Future<void> join({required String code, required String displayName}) =>
      _call('join $code / $displayName');

  @override
  Future<void> leave() async {
    await _call('leave');
    set(null);
  }

  @override
  Future<void> remove(String userId) => _call('remove $userId');
}

class _FakeSharer implements FileSharer {
  final texts = <String>[];

  @override
  Future<void> share(Object file, {required String mimeType, Rect? origin}) async {}

  @override
  Future<void> shareText(String text, {Rect? origin}) async => texts.add(text);
}

FamilyMember _member(String name, {bool owner = false, bool you = false, int shares = 0}) =>
    FamilyMember(
      userId: name.toLowerCase(),
      displayName: name,
      isOwner: owner,
      joinedAt: DateTime.utc(2026, 12, 3, 12),
      sharedCount: shares,
      isYou: you,
    );

Family _family3({required bool owner, String name = 'The Kamil family', int extra = 0}) => Family(
  id: 'f1',
  name: name,
  members: [
    _member('Sufyan', owner: true, you: owner, shares: 4),
    _member('Sara', you: !owner, shares: 3),
    _member('Adam', shares: 2),
    for (var i = 0; i < extra; i++) _member('Guest$i'),
  ],
  sharedByYou: owner ? 4 : 3,
  sharedByOthers: owner ? 5 : 6,
);

void main() {
  const user = AuthUser(id: 'me', email: 'sufyan@mail.com');
  late _FakeFamilies families;
  late _FakeSharer sharer;

  setUp(() {
    families = _FakeFamilies();
    sharer = _FakeSharer();
  });

  Future<void> pump(WidgetTester tester, String location, {AuthUser? signedIn = user}) =>
      pumpRouterApp(
        tester,
        location: location,
        overrides: [
          currentUserProvider.overrideWithValue(AsyncData(signedIn)),
          syncRemoteProvider.overrideWithValue(null),
          familyRepositoryProvider.overrideWithValue(families),
          fileSharerProvider.overrideWithValue(sharer),
        ],
      );

  group('Family', () {
    testWidgets('signed out: asks to sign in', (tester) async {
      await pump(tester, AppRoutes.family, signedIn: null);
      expect(find.text('Sign in to share with your family.'), findsOneWidget);
      expect(find.text('Create a family'), findsNothing);
    });

    testWidgets('no family: create one from a sheet', (tester) async {
      await pump(tester, AppRoutes.family);
      expect(find.text('Share with your family'), findsOneWidget);
      expect(find.text('Join with a code'), findsOneWidget);

      await tester.tap(find.text('Create a family'));
      await tester.pumpAndSettle();
      // Nothing is guessed: both fields start empty.
      expect(find.text('e.g. Home, or The Smiths'), findsOneWidget);
      expect(find.text('First name'), findsOneWidget);
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(find.text('Give the family a name'), findsOneWidget);
      expect(find.text('Add the name your family will see'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextFormField, 'Family name'), 'The Kamils');
      await tester.enterText(find.widgetWithText(TextFormField, 'Your name'), 'Sufyan');
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(families.calls, ['create The Kamils / Sufyan']);
      expect(find.text('The Kamils'), findsOneWidget);
      expect(find.text('Sufyan (you)'), findsOneWidget);
    });

    testWidgets('the owner sees members, can invite, remove and leave', (tester) async {
      families.family = _family3(owner: true);
      await pump(tester, AppRoutes.family);

      expect(find.text('The Kamil family'), findsOneWidget);
      expect(find.text('3 of 6 members · you share 4 items, they share 5'), findsOneWidget);
      expect(find.text('Sufyan (you)'), findsOneWidget);
      expect(find.text('Owner · shares 4 items'), findsOneWidget);
      expect(find.text('Joined Dec 3 · shares 3 items'), findsOneWidget);
      expect(find.text('Invite someone'), findsOneWidget);
      // A ⋯ on each other member, none on the owner's own row.
      expect(find.byTooltip('Options for Sara'), findsOneWidget);
      expect(find.byTooltip('Options for Sufyan'), findsNothing);

      await tester.tap(find.byTooltip('Options for Sara'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove from family'));
      await tester.pumpAndSettle();
      expect(find.text('Remove Sara?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Remove from family'));
      await tester.pumpAndSettle();
      expect(families.calls, ['remove sara']);

      await tester.tap(find.text('Leave family'));
      await tester.pumpAndSettle();
      expect(find.textContaining('what Sara and Adam share'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Leave family'));
      await tester.pumpAndSettle();
      expect(families.calls.last, 'leave');
      expect(find.text('Create a family'), findsOneWidget);
    });

    testWidgets('a member sees no ⋯ and no invite', (tester) async {
      families.family = _family3(owner: false);
      await pump(tester, AppRoutes.family);

      expect(find.text('Sara (you)'), findsOneWidget);
      expect(find.byTooltip('Options for Adam'), findsNothing);
      expect(find.text('Invite someone'), findsNothing);
      expect(find.text('Leave family'), findsOneWidget);
    });

    testWidgets('a full family hides Invite someone', (tester) async {
      families.family = _family3(owner: true, extra: 3);
      await pump(tester, AppRoutes.family);
      expect(find.text('6 of 6 members · you share 4 items, they share 5'), findsOneWidget);
      expect(find.text('Invite someone'), findsNothing);
    });

    testWidgets('a refused change says why', (tester) async {
      families
        ..family = _family3(owner: true)
        ..refuse = FamilyProblem.offline;
      await pump(tester, AppRoutes.family);

      await tester.tap(find.text('Leave family'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Leave family'));
      await tester.pumpAndSettle();

      expect(find.text("You're offline. Try again when you're connected."), findsOneWidget);
      expect(find.text('The Kamil family'), findsOneWidget);
    });
  });

  group('Invite someone', () {
    testWidgets('shows the code and shares it in a message', (tester) async {
      await pump(tester, AppRoutes.familyInvite);

      expect(find.text('K7QM-4XPA'), findsOneWidget);
      expect(find.text('Works once · expires Dec 19'), findsOneWidget);
      expect(find.text('Only what you choose'), findsOneWidget);

      await tester.tap(find.text('Share code'));
      await tester.pump();
      expect(sharer.texts.single, contains('K7QM-4XPA'));

      await tester.tap(find.text('Cancel this code'));
      await tester.pumpAndSettle();
      expect(families.calls, ['invite', 'cancel']);
    });

    testWidgets('a full family gets a reason and Try again', (tester) async {
      families.refuse = FamilyProblem.familyFull;
      await pump(tester, AppRoutes.familyInvite);

      expect(find.text('That family already has 6 members.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('Join a family', () {
    testWidgets('a valid code shows the family, then joins', (tester) async {
      await pump(tester, AppRoutes.familyJoin);
      expect(find.text('Join family'), findsNothing);

      await tester.enterText(find.byType(TextField).first, 'k7qm-4xpa');
      await tester.pumpAndSettle();

      expect(families.calls, ['preview K7QM4XPA']);
      expect(find.text('Joining The Kamil family'), findsOneWidget);
      expect(find.textContaining('what Sufyan, Sara and Adam share'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextFormField, 'Your name'), 'Sara');
      await tester.tap(find.text('Join family'));
      await tester.pumpAndSettle();
      expect(families.calls.last, 'join K7QM4XPA / Sara');
    });

    testWidgets('a wrong code says so', (tester) async {
      families.refuse = FamilyProblem.inviteInvalid;
      await pump(tester, AppRoutes.familyJoin);

      await tester.enterText(find.byType(TextField).first, 'K7QM4XPA');
      await tester.pumpAndSettle();

      expect(find.text('That code is wrong or has expired.'), findsOneWidget);
      expect(find.text('Join family'), findsNothing);
    });
  });
}
