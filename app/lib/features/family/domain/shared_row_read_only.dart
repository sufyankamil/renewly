/// Thrown when saving or deleting a document or subscription another family member shared:
/// only its owner can change it (ADR 0004).
class SharedRowReadOnlyException implements Exception {
  const new();

  @override
  String toString() => 'SharedRowReadOnlyException';
}
