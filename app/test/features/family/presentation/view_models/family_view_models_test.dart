import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:renewly/core/services/file_sharer.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/family/domain/family_repository.dart';
import 'package:renewly/features/family/presentation/view_models/family_invite_view_model.dart';
import 'package:renewly/features/family/presentation/view_models/family_join_view_model.dart';
import 'package:renewly/features/family/presentation/view_models/family_view_model.dart';
import 'package:renewly/features/sync/data/sync_controller.dart';

class _MockRepository extends Mock implements FamilyRepository;

class _MockSharer extends Mock implements FileSharer;

void main() {
  const user = AuthUser(id: 'me', email: 'sara.k@mail.com');
  late _MockRepository repository;
  late _MockSharer sharer;

  setUp(() {
    repository = _MockRepository();
    sharer = _MockSharer();
    when(() => repository.watch(any())).thenAnswer((_) => Stream.value(null));
  });

  ProviderContainer container({AuthUser? signedIn = user}) => ProviderContainer.test(
    retry: (_, _) => null,
    overrides: [
      currentUserProvider.overrideWithValue(AsyncData(signedIn)),
      syncRemoteProvider.overrideWithValue(null),
      familyRepositoryProvider.overrideWithValue(repository),
      fileSharerProvider.overrideWithValue(sharer),
    ],
  );

  group('FamilyViewModel', () {
    test('signed in without a family: suggests a name from the email', () async {
      final c = container()..listen(familyViewModelProvider, (_, _) {});
      final state = await c.read(familyViewModelProvider.future);
      expect((state.signedIn, state.family, state.suggestedName), (true, null, 'Sara'));
      verify(() => repository.watch('me')).called(1);
    });

    test('signed out', () async {
      final c = container(signedIn: null)..listen(familyViewModelProvider, (_, _) {});
      expect((await c.read(familyViewModelProvider.future)).signedIn, isFalse);
    });

    test('create, leave and remove go to the repository', () async {
      when(() => repository.create(name: 'The Kamils', displayName: 'Sara'))
          .thenAnswer((_) async {});
      when(() => repository.leave()).thenAnswer((_) async {});
      when(() => repository.remove('adam')).thenAnswer((_) async {});
      final c = container()..listen(familyViewModelProvider, (_, _) {});
      final viewModel = c.read(familyViewModelProvider.notifier);

      expect(await viewModel.create(name: 'The Kamils', displayName: 'Sara'), isNull);
      expect(await viewModel.leave(), isNull);
      expect(await viewModel.remove('adam'), isNull);
    });

    test('a refused change says why', () async {
      when(() => repository.remove(any())).thenThrow(const FamilyException(FamilyProblem.notOwner));
      when(() => repository.leave()).thenThrow(StateError('boom'));
      final c = container()..listen(familyViewModelProvider, (_, _) {});
      final viewModel = c.read(familyViewModelProvider.notifier);

      expect(await viewModel.remove('adam'), FamilyProblem.notOwner);
      expect(await viewModel.leave(), FamilyProblem.failed);
    });
  });

  group('FamilyInviteViewModel', () {
    final invite = FamilyInvite(code: 'K7QM4XPA', expiresAt: DateTime.utc(2026, 12, 19));

    test('loads the code, shares it and cancels it', () async {
      when(() => repository.createInvite()).thenAnswer((_) async => invite);
      when(() => repository.cancelInvite()).thenAnswer((_) async {});
      when(() => sharer.shareText(any(), origin: any(named: 'origin'))).thenAnswer((_) async {});
      final c = container()..listen(familyInviteViewModelProvider, (_, _) {});

      expect(await c.read(familyInviteViewModelProvider.future), invite);
      await c.read(familyInviteViewModelProvider.notifier).share('Join with K7QM-4XPA');
      verify(() => sharer.shareText('Join with K7QM-4XPA')).called(1);
      expect(await c.read(familyInviteViewModelProvider.notifier).cancel(), isNull);
      verify(() => repository.cancelInvite()).called(1);
    });

    test('a full family gets no code', () async {
      when(() => repository.createInvite())
          .thenThrow(const FamilyException(FamilyProblem.familyFull));
      final c = container()..listen(familyInviteViewModelProvider, (_, _) {});
      await expectLater(
        c.read(familyInviteViewModelProvider.future),
        throwsA(isA<FamilyException>()),
      );
    });
  });

  group('FamilyJoinViewModel', () {
    const preview = InvitePreview(familyName: 'The Kamil family', memberNames: ['Sufyan']);

    test('looks a code up only once it could be one, then joins with it', () async {
      when(() => repository.preview('K7QM4XPA')).thenAnswer((_) async => preview);
      when(() => repository.join(code: 'K7QM4XPA', displayName: 'Sara')).thenAnswer((_) async {});
      final c = container()..listen(familyJoinViewModelProvider, (_, _) {});
      final viewModel = c.read(familyJoinViewModelProvider.notifier);
      expect(c.read(familyJoinViewModelProvider).suggestedName, 'Sara');

      await viewModel.codeChanged('K7QM');
      expect(c.read(familyJoinViewModelProvider).preview, const AsyncData<InvitePreview?>(null));
      verifyNever(() => repository.preview(any()));

      await viewModel.codeChanged('k7qm-4xpa');
      expect(c.read(familyJoinViewModelProvider).preview.value, preview);

      expect(await viewModel.join('Sara'), isNull);
      verify(() => repository.join(code: 'K7QM4XPA', displayName: 'Sara')).called(1);
    });

    test('a wrong code shows the problem', () async {
      when(() => repository.preview(any()))
          .thenThrow(const FamilyException(FamilyProblem.inviteInvalid));
      final c = container()..listen(familyJoinViewModelProvider, (_, _) {});

      await c.read(familyJoinViewModelProvider.notifier).codeChanged('K7QM4XPA');

      final error = c.read(familyJoinViewModelProvider).preview.error;
      expect(error, isA<FamilyException>());
    });

    test('an older lookup that answers late is ignored', () async {
      final slow = Completer<InvitePreview>();
      when(() => repository.preview('AAAAAAAA')).thenAnswer((_) => slow.future);
      when(() => repository.preview('BBBBBBBB')).thenAnswer((_) async => preview);
      final c = container()..listen(familyJoinViewModelProvider, (_, _) {});
      final viewModel = c.read(familyJoinViewModelProvider.notifier);

      final first = viewModel.codeChanged('AAAAAAAA');
      await viewModel.codeChanged('BBBBBBBB');
      slow.complete(const InvitePreview(familyName: 'Old', memberNames: []));
      await first;

      expect(c.read(familyJoinViewModelProvider).preview.value?.familyName, 'The Kamil family');
    });
  });
}
