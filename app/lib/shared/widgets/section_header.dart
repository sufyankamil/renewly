import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/theme/app_colors.dart';

/// A small heading above a group of rows, with an optional count or action on the right.
class SectionHeader extends StatelessWidget {
  const new(this.title, {super.key, this.trailing, this.padding});

  final String title;
  final Widget? trailing;

  /// Defaults to space above and a little below, with no side padding.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: padding ?? const EdgeInsets.only(top: AppSpace.xl, bottom: AppSpace.sm),
      child: Semantics(
        header: true,
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
