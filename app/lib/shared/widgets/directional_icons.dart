import 'package:material_ui/material_ui.dart';

/// Icons that point a way, flipped in right-to-left languages such as Arabic (#77).
///
/// Material mirrors these in RTL, but Flutter's [Icons.logout] and [Icons.exit_to_app] don't set
/// `matchTextDirection`. Same glyphs, so icon tree shaking still works.
abstract final class DirectionalIcons {
  /// [Icons.logout], mirrored in RTL.
  static const logout = IconData(0xe3b3, fontFamily: 'MaterialIcons', matchTextDirection: true);

  /// [Icons.exit_to_app], mirrored in RTL.
  static const exitToApp = IconData(0xe243, fontFamily: 'MaterialIcons', matchTextDirection: true);
}
