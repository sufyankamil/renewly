import 'package:material_ui/material_ui.dart';

/// Brand colours for the light theme ("Fresh & calm"). Screens read colours from the
/// [ColorScheme] or `AppTones`; use these directly only inside `core/theme/`.
abstract final class AppColors {
  // Brand.
  static const teal = Color(0xFF0E8C7F);
  static const tealDeep = Color(0xFF0A6B61);
  static const mint = Color(0xFF5FD3B5);
  static const tealSoft = Color(0xFFE3F5F1);

  // Surfaces and text.
  static const background = Color(0xFFF5F7F6);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFEEF2F1);
  static const ink = Color(0xFF14201E);
  static const inkMuted = Color(0xFF5E6E6B);
  static const outline = Color(0xFFDDE5E3);
  static const outlineStrong = Color(0xFFB9C6C3);

  // Status.
  static const danger = Color(0xFFD93D42);
  static const dangerSoft = Color(0xFFFDECEC);
  static const warning = Color(0xFFB86E00);
  static const warningSoft = Color(0xFFFFF3DC);
  static const neutralSoft = Color(0xFFEEF2F1);

  // Kinds.
  static const document = Color(0xFF3F6FE0);
  static const documentSoft = Color(0xFFE8EEFD);

  /// Letter badges for services: (letter, background). Picked by name so a service keeps
  /// its colour.
  static const badgePalette = [
    (Color(0xFF0A6B61), Color(0xFFE3F5F1)),
    (Color(0xFF3F6FE0), Color(0xFFE8EEFD)),
    (Color(0xFF8A4FD8), Color(0xFFF1E9FC)),
    (Color(0xFFC2410C), Color(0xFFFFEDE3)),
    (Color(0xFFBE185D), Color(0xFFFCE7F1)),
    (Color(0xFF0369A1), Color(0xFFE0F2FE)),
    (Color(0xFF4D7C0F), Color(0xFFECF7DC)),
  ];
}

/// Spacing and corner radii, so screens line up.
abstract final class AppSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;

  /// Side padding of a screen's content.
  static const page = 20.0;
}

abstract final class AppRadius {
  static const sm = 10.0;
  static const md = 14.0;
  static const lg = 20.0;
  static const xl = 28.0;
}
