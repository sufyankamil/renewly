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
  String get navSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsError => 'Something went wrong loading your settings.';

  @override
  String get settingsSaveFailed => 'Couldn\'t save that change. Try again.';

  @override
  String get settingsAccount => 'Using Renewly without an account';

  @override
  String get settingsAccountHint => 'Sign up to back up, sync and use AI scanning.';

  @override
  String get settingsSectionReminders => 'Reminders';

  @override
  String get settingsReminderTime => 'Reminder time';

  @override
  String get settingsReminderTimeHint => 'When reminders arrive on their day';

  @override
  String get settingsDocumentReminders => 'Documents';

  @override
  String get settingsSubscriptionReminders => 'Subscriptions';

  @override
  String get settingsSectionSubscriptions => 'Subscriptions';

  @override
  String get settingsCurrency => 'Default currency';

  @override
  String get settingsCurrencyHint => 'For new subscriptions';

  @override
  String settingsCurrencyDevice(String currency) {
    return 'For new subscriptions · follows your region ($currency)';
  }

  @override
  String get settingsCurrencyFollowDevice => 'Follow my region';

  @override
  String get settingsSectionBackup => 'Backup';

  @override
  String get settingsBackupICloud => 'Back up to iCloud Drive';

  @override
  String get settingsBackupGoogleDrive => 'Back up to Google Drive';

  @override
  String get settingsExport => 'Export data';

  @override
  String get settingsSectionPrivacyPlan => 'Privacy & plan';

  @override
  String get settingsAppLock => 'App lock';

  @override
  String get settingsFamily => 'Family sharing';

  @override
  String get settingsPlan => 'Plan';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsPrivacy => 'Your documents stay on this device';

  @override
  String get settingsPrivacyBody =>
      'Document photos and scanned text are stored only on this phone. Nothing is uploaded unless you choose to back up to your own cloud.';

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
  String get subFormEditTitle => 'Edit subscription';

  @override
  String subFormUpdated(String name) {
    return '$name updated';
  }

  @override
  String get subDetailEdit => 'Edit';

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

  @override
  String subDetailDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days left',
      one: 'day left',
      zero: 'due today',
    );
    return '$_temp0';
  }

  @override
  String get subDetailOverdue => 'overdue';

  @override
  String subDetailRingSemantics(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String subDetailPerWeek(String amount) {
    return '$amount / week';
  }

  @override
  String subDetailPerMonth(String amount) {
    return '$amount / month';
  }

  @override
  String subDetailPerYear(String amount) {
    return '$amount / year';
  }

  @override
  String subDetailPerDays(String amount, int days) {
    return '$amount every $days days';
  }

  @override
  String subDetailRenewsOn(String date) {
    return 'renews $date';
  }

  @override
  String subDetailTrialEndsOn(String date) {
    return 'free trial ends $date';
  }

  @override
  String get subDetailStarted => 'Started';

  @override
  String get subDetailPaidWith => 'Paid with';

  @override
  String get subDetailReminder => 'Reminder';

  @override
  String get subDetailNotSet => 'Not set';

  @override
  String get subDetailHowToCancel => 'How to cancel';

  @override
  String subDetailCancelAppStore(String name) {
    return 'On your iPhone: Settings → your name → Subscriptions → $name → Cancel Subscription.';
  }

  @override
  String subDetailCancelPlayStore(String name) {
    return 'On your Android phone: Play Store → your profile → Payments & subscriptions → Subscriptions → $name → Cancel subscription.';
  }

  @override
  String subDetailCancelWebsite(String name) {
    return 'Sign in to $name on its website and cancel from your account page.';
  }

  @override
  String subDetailCancelOther(String name) {
    return 'Cancel it wherever you signed up for $name.';
  }

  @override
  String get subDetailOpenCancelPage => 'Open cancel page';

  @override
  String get subDetailOpenFailed => 'Couldn\'t open the page';

  @override
  String get subDetailMarkCancelled => 'Mark as cancelled';

  @override
  String subDetailConfirmTitle(String name) {
    return 'Mark $name as cancelled?';
  }

  @override
  String subDetailConfirmBody(String name) {
    return 'It leaves Home and its reminders stop. This doesn\'t cancel it with $name: do that first.';
  }

  @override
  String get subDetailKeep => 'Keep it';

  @override
  String subDetailMarkedCancelled(String name) {
    return '$name marked as cancelled';
  }

  @override
  String get subDetailMarkFailed => 'Couldn\'t save. Try again.';

  @override
  String get subDetailCancelled => 'Cancelled';

  @override
  String get subDetailNotFound => 'This subscription no longer exists.';

  @override
  String get subDetailError => 'Couldn\'t load this subscription.';

  @override
  String get navHome => 'Home';

  @override
  String get navSubscriptions => 'Subscriptions';

  @override
  String get subsTitle => 'Subscriptions';

  @override
  String get subsAdd => 'Add subscription';

  @override
  String get subsYouSpend => 'You spend';

  @override
  String get subsTrialsNotCounted => 'Free trials aren\'t counted until they end.';

  @override
  String get subsSortNextRenewal => 'Next renewal';

  @override
  String get subsSortCost => 'Cost';

  @override
  String get subsSortName => 'Name';

  @override
  String get subsTrial => 'Free trial';

  @override
  String subsTrialEnds(String date) {
    return 'Trial ends $date';
  }

  @override
  String get subsArchived => 'Archived';

  @override
  String get subsCancelled => 'Cancelled';

  @override
  String get subsNoActive => 'No active subscriptions.';

  @override
  String get subsEmptyTitle => 'No subscriptions yet';

  @override
  String get subsEmptyMessage => 'Add one to see what you spend each month and when it renews.';

  @override
  String get subsError => 'Something went wrong loading your subscriptions.';
}
