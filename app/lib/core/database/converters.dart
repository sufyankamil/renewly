import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:renewly/core/utils/wire_value.dart';

/// Calendar dates (expiry, renewal) stored as `YYYY-MM-DD` text: no time, no time zone, the
/// same format as Postgres `date` (AGENTS.md §5). Text sorts chronologically.
class DateOnlyConverter extends TypeConverter<DateTime, String> {
  const new();

  @override
  DateTime fromSql(String fromDb) {
    final parts = fromDb.split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }

  @override
  String toSql(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}

/// Small integer lists (reminder offsets) stored as JSON text, e.g. `[60,30,7]`.
class IntListConverter extends TypeConverter<List<int>, String> {
  const new();

  @override
  List<int> fromSql(String fromDb) => (jsonDecode(fromDb) as List<dynamic>).cast<int>();

  @override
  String toSql(List<int> value) => jsonEncode(value);
}

/// Enums stored by their [WireValue.wire] string, matching the Supabase schema.
class WireEnumConverter<T extends WireValue> extends TypeConverter<T, String> {
  const new(this.values);

  final List<T> values;

  @override
  T fromSql(String fromDb) => values.byWire(fromDb);

  @override
  String toSql(T value) => value.wire;
}
