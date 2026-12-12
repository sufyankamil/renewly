import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/data/local_scan_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'scan_cleanup.g.dart';

/// Removes scan images whose document is gone (issue #61).
///
/// Deleting a document here removes its images straight away. This catches the rest:
/// documents deleted on another device, documents removed when another account signed in,
/// and scans left behind if the app closed before the form was saved or cancelled. It runs
/// on app start, before any form is open, so it never removes a scan still being filled in.
@Riverpod(keepAlive: true)
class ScanCleanup extends _$ScanCleanup {
  @override
  void build() {}

  Future<void> run() async {
    try {
      final keep = await ref.read(itemRepositoryProvider).savedIds();
      await ref.read(scanStoreProvider).deleteAllExcept(keep);
    } on Object {
      // Leftover files only take space. The next start tries again.
    }
  }
}
