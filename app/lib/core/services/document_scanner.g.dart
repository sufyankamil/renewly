// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_scanner.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The document scanner. Override in tests.

@ProviderFor(documentScanner)
final documentScannerProvider = DocumentScannerProvider._();

/// The document scanner. Override in tests.

final class DocumentScannerProvider
    extends $FunctionalProvider<DocumentScanner, DocumentScanner, DocumentScanner>
    with $Provider<DocumentScanner> {
  /// The document scanner. Override in tests.
  DocumentScannerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'documentScannerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$documentScannerHash();

  @$internal
  @override
  $ProviderElement<DocumentScanner> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DocumentScanner create(Ref ref) {
    return documentScanner(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DocumentScanner value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DocumentScanner>(value),
    );
  }
}

String _$documentScannerHash() => r'8ffb10b6bee1623d1dc28386bc89d98be7212bbc';
