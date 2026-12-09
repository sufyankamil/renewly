import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/theme/app_colors.dart';

/// An icon or a letter on a softly tinted rounded square, leading a row.
class IconBadge extends StatelessWidget {
  const new({
    required this.foreground,
    required this.background,
    super.key,
    this.icon,
    this.letter,
    this.size = 44,
  }) : assert(icon != null || letter != null, 'Give an icon or a letter.');

  final IconData? icon;

  /// Shown instead of [icon], such as a service's first letter.
  final String? letter;
  final Color foreground;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(
            size * 0.3 > AppRadius.md ? AppRadius.md : size * 0.3,
          ),
        ),
        child: letter != null
            ? Text(
                letter!,
                style: TextStyle(
                  color: foreground,
                  fontSize: size * 0.42,
                  fontWeight: FontWeight.w700,
                ),
              )
            : Icon(icon, color: foreground, size: size * 0.5),
      ),
    );
  }
}
