import 'package:renewly/core/utils/wire_value.dart';

/// Local-only flag for the sync service: has this row's latest change reached Supabase?
enum SyncState implements WireValue {
  pending('pending'),
  synced('synced');

  new(this.wire);

  @override
  final String wire;
}
