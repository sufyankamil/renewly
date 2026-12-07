import 'package:uuid/uuid.dart';

/// Record IDs are generated on the device so offline rows sync without remapping.
///
/// UUID v7 is time-ordered, which keeps database indexes compact (AGENTS.md §5).
abstract final class Ids {
  static const _uuid = Uuid();

  static String newId() => _uuid.v7();
}
