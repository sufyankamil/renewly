import 'package:renewly/core/services/document_scanner.dart';
import 'package:renewly/features/items/domain/scan_store.dart';

/// Returns [pages] (null: the user cancelled) or throws [error], without a camera.
class FakeDocumentScanner implements DocumentScanner {
  new({this.pages, this.error});

  List<String>? pages;
  Exception? error;
  final sources = <ScanSource>[];

  @override
  Future<List<String>?> scan(ScanSource source) async {
    sources.add(source);
    final failure = error;
    if (failure != null) throw failure;
    return pages;
  }
}

/// Pages per document id, in memory. A moved page keeps its source path.
class InMemoryScanStore implements ScanStore {
  final byItem = <String, List<String>>{};

  @override
  Future<List<String>> addPages(String itemId, List<String> sourcePaths) async =>
      List.of((byItem[itemId] ??= [])..addAll(sourcePaths));

  @override
  Future<List<String>> pages(String itemId) async => List.of(byItem[itemId] ?? const []);

  @override
  Future<void> deletePages(String itemId) async => byItem.remove(itemId);

  @override
  Future<void> deleteAllExcept(Set<String> keep) async =>
      byItem.removeWhere((id, _) => !keep.contains(id));
}
