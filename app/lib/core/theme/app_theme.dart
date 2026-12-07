import 'package:material_ui/material_ui.dart';

/// Placeholder theme until the visual design issue defines brand tokens.
abstract final class AppTheme {
  static const _seed = Color(0xFF1F1F1F);

  static ThemeData get light => ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: _seed));

  static ThemeData get dark => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark),
  );
}
