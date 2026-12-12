import 'package:renewly/features/items/data/local_scan_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'scan_pages_view_model.g.dart';

/// ViewModel for the full-screen scan viewer, opened from the document detail screen
/// (`s-doc-detail`, "tap to view full"). Its state is the document's page images in order.
@riverpod
class ScanPagesViewModel extends _$ScanPagesViewModel {
  @override
  Future<List<String>> build(String id) => ref.watch(scanStoreProvider).pages(id);
}
