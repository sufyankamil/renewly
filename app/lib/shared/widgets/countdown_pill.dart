import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// "In 3 days" / "2 days ago" in a coloured pill: red when overdue, amber within a week,
/// teal within a month, grey after that.
class CountdownPill extends StatelessWidget {
  const new({required this.days, super.key});

  /// Days from today to the date; negative when it has passed.
  final int days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tones = AppTones.of(context);
    final (foreground, background) = switch (days) {
      < 0 => (tones.overdue, tones.overdueSoft),
      <= 7 => (tones.soon, tones.soonSoft),
      <= 31 => (tones.upcoming, tones.upcomingSoft),
      _ => (tones.later, tones.laterSoft),
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          days < 0 ? l10n.overdueByDays(-days) : l10n.dueInDays(days),
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
