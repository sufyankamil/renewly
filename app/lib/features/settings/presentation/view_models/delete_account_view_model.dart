import 'dart:ui' show Rect;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/file_sharer.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/export/data/data_exporter.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/sync/data/device_account_data.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'delete_account_view_model.freezed.dart';
part 'delete_account_view_model.g.dart';

/// How deleting the account went (#105).
enum AccountDeletion {
  /// The account and its synced data are gone, and nobody is signed in on this phone.
  deleted,

  /// The server couldn't be reached. Nothing changed.
  offline,

  /// The server refused or failed. Nothing changed.
  failed,
}

/// What the Delete account screen (`s-delete-account`) shows: what the user would lose.
@freezed
abstract class DeleteAccountState with _$DeleteAccountState {
  const factory({
    /// The signed-in account, or null once it's gone.
    AuthUser? account,

    /// The user's own documents and subscriptions on this phone, which sync to the account.
    @Default(0) int documents,
    @Default(0) int subscriptions,

    /// The family the user would leave, or null when they aren't in one.
    Family? family,
  }) = _DeleteAccountState;
}

/// ViewModel for the Delete account screen (`s-delete-account`, #105). It shows what deleting
/// costs and offers what to do instead, before the user decides. No Flutter UI imports allowed
/// here (AGENTS.md §4).
@riverpod
class DeleteAccountViewModel extends _$DeleteAccountViewModel {
  @override
  Stream<DeleteAccountState> build() {
    final account = ref.watch(currentUserProvider).value;
    final family = ref.watch(currentFamilyProvider).value;
    return ref
        .watch(deviceAccountDataProvider)
        .watchOwnCounts()
        .map(
          (counts) => DeleteAccountState(
            account: account,
            documents: counts.documents,
            subscriptions: counts.subscriptions,
            family: family,
          ),
        );
  }

  /// Writes documents and subscriptions to a zip of CSV files and opens the share sheet, so
  /// the user keeps a copy (#74). [origin] is where the sheet points from on iPad. Returns
  /// false if it failed.
  Future<bool> exportData({Rect? origin}) async {
    try {
      final file = await ref.read(dataExporterProvider).export(today: ref.read(todayProvider));
      await ref.read(fileSharerProvider).share(file, mimeType: 'application/zip', origin: origin);
      return true;
    } on Object {
      return false;
    }
  }

  /// Deletes the account and everything synced to it. This phone's documents and
  /// subscriptions stay, without an account, unless [eraseThisPhone] removes them too.
  Future<AccountDeletion> deleteAccount({required bool eraseThisPhone}) async {
    try {
      await ref.read(authRepositoryProvider).deleteAccount();
    } on AuthOfflineException {
      return AccountDeletion.offline;
    } on Object {
      return AccountDeletion.failed;
    }
    // The account is gone either way; a local step that fails leaves data the user can still
    // see and delete by hand, and the next sign-in starts from it.
    final local = ref.read(deviceAccountDataProvider);
    try {
      await (eraseThisPhone ? local.erase() : local.release());
    } on Object {
      // No personal data in logs (AGENTS.md §6).
    }
    return AccountDeletion.deleted;
  }
}
