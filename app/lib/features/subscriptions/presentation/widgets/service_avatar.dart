import 'package:material_ui/material_ui.dart';

/// A round badge with a service's first letter. No brand logos are bundled.
class ServiceAvatar extends StatelessWidget {
  const new({required this.name, super.key, this.radius = 24});

  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final initial = name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: radius,
        backgroundColor: colors.secondaryContainer,
        foregroundColor: colors.onSecondaryContainer,
        child: Text(initial, style: TextStyle(fontSize: radius * 0.8)),
      ),
    );
  }
}
