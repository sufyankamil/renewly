import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/shared/widgets/icon_badge.dart';

/// A tinted badge with a service's first letter. No brand logos are bundled; the colour is
/// picked from the name, so a service always gets the same one.
class ServiceAvatar extends StatelessWidget {
  const new({required this.name, super.key, this.radius = 24});

  final String name;

  /// Half the badge's size.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase();
    const palette = AppColors.badgePalette;
    final hash = trimmed.toLowerCase().codeUnits.fold(0, (sum, unit) => sum + unit);
    final (foreground, background) = palette[hash % palette.length];
    return IconBadge(
      letter: initial,
      foreground: foreground,
      background: background,
      size: radius * 2,
    );
  }
}
