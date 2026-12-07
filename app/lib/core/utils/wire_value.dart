/// An enum value with a stable string used in storage and sync (SQLite and Supabase).
///
/// Dart names are camelCase (`appStore`); stored values match the Supabase schema
/// (`app_store`). Never change a [wire] value once released; add a new one instead.
abstract interface class WireValue {
  String get wire;
}

extension WireLookup<T extends WireValue> on List<T> {
  /// The value whose [WireValue.wire] equals [wire]. Throws if unknown.
  T byWire(String wire) => firstWhere(
    (value) => value.wire == wire,
    orElse: () => throw ArgumentError.value(wire, 'wire', 'Unknown value'),
  );
}
