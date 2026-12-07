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

  @override
  String get save => 'Save';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get addSheetTitle => 'Add to Renewly';

  @override
  String get addSheetScan => 'Scan a document or receipt';

  @override
  String get addSheetSubscription => 'Add a subscription';

  @override
  String get addSheetSubscriptionHint => 'Netflix, gym, app plans…';

  @override
  String get addSheetManual => 'Add manually';

  @override
  String get addSheetImport => 'Import from photos or files';

  @override
  String get subPickTitle => 'Add subscription';

  @override
  String get subPickSearchHint => 'Search services';

  @override
  String get subPickPopular => 'Popular';

  @override
  String get subPickNoMatch => 'No matching service. Add it as a custom subscription.';

  @override
  String get subPickCustom => 'Custom subscription';

  @override
  String get subFormCustomTitle => 'New subscription';

  @override
  String get subFormName => 'Name';

  @override
  String get subFormNameHint => 'e.g. Gym membership';

  @override
  String get subFormNameError => 'Enter a name (up to 80 characters).';

  @override
  String get subFormAmount => 'Amount';

  @override
  String get subFormAmountError => 'Enter an amount, e.g. 56.00.';

  @override
  String get subFormCurrency => 'Currency';

  @override
  String get subFormBillingCycle => 'Billing cycle';

  @override
  String get cycleWeekly => 'Weekly';

  @override
  String get cycleMonthly => 'Monthly';

  @override
  String get cycleYearly => 'Yearly';

  @override
  String get cycleCustom => 'Custom';

  @override
  String get subFormCycleDays => 'Renews every';

  @override
  String get subFormCycleDaysSuffix => 'days';

  @override
  String get subFormCycleDaysError => 'Enter a number of days from 1 to 3650.';

  @override
  String get subFormNextRenewal => 'Next renewal';

  @override
  String get subFormSubscribedVia => 'Subscribed via';

  @override
  String get viaAppStore => 'App Store';

  @override
  String get viaPlayStore => 'Play Store';

  @override
  String get viaWebsite => 'Website';

  @override
  String get viaOther => 'Other';

  @override
  String get subFormPaidWith => 'Paid with (optional)';

  @override
  String get subFormPaidWithHint => 'e.g. Visa ending 4821';

  @override
  String get subFormPaidWithHelper => 'A label only. Never enter a full card number.';

  @override
  String get subFormPaidWithError =>
      'This looks like a card number. Use a label such as \"Visa ending 4821\".';

  @override
  String get subFormFreeTrial => 'Free trial';

  @override
  String get subFormTrialEnds => 'Trial ends';

  @override
  String get subFormTrialEndsError => 'Pick the date the trial ends.';

  @override
  String get subFormPickDate => 'Pick a date';

  @override
  String get subFormRemindMe => 'Remind me';

  @override
  String get subFormRemindRenewal => 'Before it renews';

  @override
  String get subFormRemindTrial => 'Before the trial ends';

  @override
  String daysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String subFormSaved(String name) {
    return '$name added';
  }

  @override
  String get subFormSaveError => 'Couldn\'t save. Please try again.';

  @override
  String get reminderChannelName => 'Reminders';

  @override
  String get reminderChannelDescription =>
      'Before something renews, a trial ends or a document expires';

  @override
  String reminderRenewalBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Renews in $days days',
      one: 'Renews tomorrow',
      zero: 'Renews today',
    );
    return '$_temp0';
  }

  @override
  String reminderTrialBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Free trial ends in $days days',
      one: 'Free trial ends tomorrow',
      zero: 'Free trial ends today',
    );
    return '$_temp0';
  }

  @override
  String reminderExpiryBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expires in $days days',
      one: 'Expires tomorrow',
      zero: 'Expires today',
    );
    return '$_temp0';
  }
}
