import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/settings/presentation/view_models/delete_account_view_model.dart';
import 'package:renewly/features/sync/data/device_account_data.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockDeviceAccountData extends Mock implements DeviceAccountData;

void main() {
  late _MockAuthRepository auth;
  late _MockDeviceAccountData local;
  late StreamController<OwnDataCounts> counts;

  setUp(() {
    auth = _MockAuthRepository();
    local = _MockDeviceAccountData();
    counts = StreamController<OwnDataCounts>.broadcast();
    when(() => auth.watchUser())
        .thenAnswer((_) => Stream.value(const AuthUser(id: 'u1', email: 'me@mail.org')));
    when(() => local.watchOwnCounts()).thenAnswer((_) => counts.stream);
    when(() => local.release()).thenAnswer((_) async {});
    when(() => local.erase()).thenAnswer((_) async {});
  });

  tearDown(() => counts.close());

  Future<ProviderContainer> create({Family? family}) async {
    final container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        deviceAccountDataProvider.overrideWithValue(local),
        currentFamilyProvider.overrideWithValue(AsyncData(family)),
      ],
    )..listen(deleteAccountViewModelProvider, (_, _) {});
    await pumpEventQueue();
    return container;
  }

  DeleteAccountViewModel viewModel(ProviderContainer c) =>
      c.read(deleteAccountViewModelProvider.notifier);

  test('shows what would be lost: the account, its counts and the family', () async {
    const family = Family(
      id: 'f1',
      name: 'The Kamil family',
      members: [],
      sharedByYou: 2,
      sharedByOthers: 3,
    );
    final container = await create(family: family);

    counts.add((documents: 12, subscriptions: 5));
    await pumpEventQueue();

    final state = container.read(deleteAccountViewModelProvider).requireValue;
    expect(state.account?.email, 'me@mail.org');
    expect(state.documents, 12);
    expect(state.subscriptions, 5);
    expect(state.family?.name, 'The Kamil family');
  });

  test("deletes the account and keeps this phone's data without an account", () async {
    when(() => auth.deleteAccount()).thenAnswer((_) async {});

    final result = await viewModel(await create()).deleteAccount(eraseThisPhone: false);

    expect(result, AccountDeletion.deleted);
    verify(() => auth.deleteAccount()).called(1);
    verify(() => local.release()).called(1);
    verifyNever(() => local.erase());
  });

  test('erases this phone too when asked', () async {
    when(() => auth.deleteAccount()).thenAnswer((_) async {});

    final result = await viewModel(await create()).deleteAccount(eraseThisPhone: true);

    expect(result, AccountDeletion.deleted);
    verify(() => local.erase()).called(1);
    verifyNever(() => local.release());
  });

  test('still reports deleted when tidying this phone fails', () async {
    when(() => auth.deleteAccount()).thenAnswer((_) async {});
    when(() => local.release()).thenThrow(StateError('disk'));

    final result = await viewModel(await create()).deleteAccount(eraseThisPhone: false);

    expect(result, AccountDeletion.deleted);
  });

  test('offline, nothing changes on the phone', () async {
    when(() => auth.deleteAccount()).thenThrow(const AuthOfflineException());

    final result = await viewModel(await create()).deleteAccount(eraseThisPhone: true);

    expect(result, AccountDeletion.offline);
    verifyNever(() => local.erase());
    verifyNever(() => local.release());
  });

  test('a refused deletion changes nothing on the phone', () async {
    when(() => auth.deleteAccount()).thenThrow(const AccountDeletionFailedException());

    final result = await viewModel(await create()).deleteAccount(eraseThisPhone: false);

    expect(result, AccountDeletion.failed);
    verifyNever(() => local.release());
  });
}
