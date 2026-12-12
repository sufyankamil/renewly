/// Scanned page images of documents, kept on this device only (AGENTS.md §6).
///
/// Pages belong to a document by its id. They never sync and are never stored in the
/// database: the files themselves are the record, so there are no paths to go stale.
abstract interface class ScanStore {
  /// Moves the images at [sourcePaths] into document [itemId]'s pages, after any it already
  /// has, and returns all of its pages in order.
  Future<List<String>> addPages(String itemId, List<String> sourcePaths);

  /// Document [itemId]'s page images in order, or none.
  Future<List<String>> pages(String itemId);

  /// Keeps the text read from document [itemId]'s pages, replacing any kept before. Callers
  /// pass it through `ScanText.redact` first, so no document number is stored.
  Future<void> saveText(String itemId, String text);

  /// The text kept for document [itemId], or null.
  Future<String?> text(String itemId);

  /// Deletes document [itemId]'s pages and text. Does nothing if it has none.
  Future<void> deletePages(String itemId);

  /// Deletes the pages of every document whose id isn't in [keep]: documents deleted here,
  /// on another device, or removed when another account signed in, and scans that were never
  /// saved.
  Future<void> deleteAllExcept(Set<String> keep);
}
