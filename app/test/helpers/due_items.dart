import 'package:renewly/features/home/domain/due_item.dart';

/// Fixed "today" used across tests.
final testToday = DateTime(2026, 12, 6);

DueItem dueItem(String title, {required int inDays, DueItemKind kind = DueItemKind.document}) =>
    DueItem(
      id: title,
      title: title,
      kind: kind,
      dueOn: testToday.add(Duration(days: inDays)),
    );
