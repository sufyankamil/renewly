// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_exporter.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dataExporter)
final dataExporterProvider = DataExporterProvider._();

final class DataExporterProvider
    extends $FunctionalProvider<DataExporter, DataExporter, DataExporter>
    with $Provider<DataExporter> {
  DataExporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dataExporterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dataExporterHash();

  @$internal
  @override
  $ProviderElement<DataExporter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DataExporter create(Ref ref) {
    return dataExporter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DataExporter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DataExporter>(value),
    );
  }
}

String _$dataExporterHash() => r'9c37b25ecc9368fab36fde378ebb9fba737f9a8e';
