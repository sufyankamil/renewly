import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/theme/app_colors.dart';

/// A friendly message for a screen with nothing to show yet, with an optional action.
class EmptyState extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
    this.action,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  /// A smaller version, for a screen that shares its space with the keyboard (search).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(compact ? AppSpace.xl : AppSpace.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: compact ? 88 : 120,
              height: compact ? 88 : 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.primaryContainer, colors.surface],
                ),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Icon(icon, size: compact ? 40 : 52, color: colors.primary),
            ),
            SizedBox(height: compact ? AppSpace.lg : AppSpace.xl),
            Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: AppSpace.sm),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (action case final action?) ...[const SizedBox(height: AppSpace.xl), action],
          ],
        ),
      ),
    );
  }
}
