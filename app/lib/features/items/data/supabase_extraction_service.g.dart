// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supabase_extraction_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// AI reading, or null when this build has no Supabase project. Override in tests.

@ProviderFor(extractionService)
final extractionServiceProvider = ExtractionServiceProvider._();

/// AI reading, or null when this build has no Supabase project. Override in tests.

final class ExtractionServiceProvider
    extends $FunctionalProvider<ExtractionService?, ExtractionService?, ExtractionService?>
    with $Provider<ExtractionService?> {
  /// AI reading, or null when this build has no Supabase project. Override in tests.
  ExtractionServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'extractionServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$extractionServiceHash();

  @$internal
  @override
  $ProviderElement<ExtractionService?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ExtractionService? create(Ref ref) {
    return extractionService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExtractionService? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExtractionService?>(value),
    );
  }
}

String _$extractionServiceHash() => r'8fed2410fb7949b8e0e369e244083e3bbe4704e5';
