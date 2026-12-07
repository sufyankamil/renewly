import 'package:renewly/core/utils/wire_value.dart';

/// Who or what an item belongs to (Vault, `s-vault`).
enum PersonKind implements WireValue {
  self('self'),
  person('person'),
  vehicle('vehicle'),
  home('home');

  new(this.wire);

  @override
  final String wire;
}
