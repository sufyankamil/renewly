// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Renewly';

  @override
  String get homeEmptyTitle => 'Nothing to renew yet';

  @override
  String get homeEmptyMessage =>
      'Add a document or subscription and we\'ll remind you before it expires or renews.';

  @override
  String get homeAddItem => 'Add item';

  @override
  String get homeSectionOverdue => 'Overdue';

  @override
  String get homeSectionThisWeek => 'This week';

  @override
  String get homeSectionThisMonth => 'This month';

  @override
  String get homeSectionLater => 'Later';

  @override
  String get homeErrorMessage => 'Something went wrong loading your items.';

  @override
  String dueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String overdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }
}
