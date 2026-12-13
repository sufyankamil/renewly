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
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String homeSummaryAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things need attention',
      one: '1 thing needs attention',
    );
    return '$_temp0';
  }

  @override
  String get homeSummaryAllClear => 'You\'re all caught up';

  @override
  String homeSummaryOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count overdue',
      one: '1 overdue',
    );
    return '$_temp0';
  }

  @override
  String homeSummaryTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracked',
      one: '1 tracked',
    );
    return '$_temp0';
  }

  @override
  String get homeSummaryNextUp => 'Next up';

  @override
  String get homeFilterAll => 'All';

  @override
  String get homeFilterDocuments => 'Documents';

  @override
  String get homeFilterSubscriptions => 'Subscriptions';

  @override
  String get homeFilterEmpty => 'Nothing here yet';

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
  String get onboardingTrackTitle => 'Never miss a renewal again';

  @override
  String get onboardingTrackBody =>
      'Passports, insurance, warranties and subscriptions, all in one place.';

  @override
  String get onboardingRemindTitle => 'Reminded in good time';

  @override
  String get onboardingRemindBody =>
      'We remind you before anything expires or renews, so there\'s time to act.';

  @override
  String get onboardingPrivateTitle => 'Private by default';

  @override
  String get onboardingPrivateBody => 'No account needed. Your documents stay on this device.';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get onboardingHaveAccount => 'I already have an account';

  @override
  String get onboardingSamplePassport => 'Passport';

  @override
  String get onboardingSampleMusic => 'Music streaming';

  @override
  String get onboardingSampleInsurance => 'Car insurance';

  @override
  String get onboardingSampleNotificationTitle => 'Passport expires in 30 days';

  @override
  String get onboardingSampleNotificationBody => 'Renew it before your next trip.';

  @override
  String get onboardingSampleNow => 'now';

  @override
  String get onboardingChipOnDevice => 'Stays on this device';

  @override
  String get onboardingChipNoAccount => 'No account needed';

  @override
  String get onboardingChipBackup => 'Back up to your own cloud';

  @override
  String get authSignUpTitle => 'Create your account';

  @override
  String get authSignUpSubtitle => 'Back up and sync across your devices.';

  @override
  String get authLogInTitle => 'Welcome back';

  @override
  String get authLogInSubtitle => 'Log in to sync your items.';

  @override
  String get authContinueApple => 'Continue with Apple';

  @override
  String get authContinueGoogle => 'Continue with Google';

  @override
  String get authOr => 'or';

  @override
  String get authEmail => 'Email';

  @override
  String get authEmailHint => 'name@example.com';

  @override
  String get authPassword => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authLogIn => 'Log in';

  @override
  String get authPrivacyNote =>
      'Your document images stay on this device. Only item details (name, dates, amount) sync.';

  @override
  String get authHaveAccount => 'Have an account?';

  @override
  String get authNoAccount => 'New to Renewly?';

  @override
  String get authSwitchToLogIn => 'Log in';

  @override
  String get authSwitchToSignUp => 'Create an account';

  @override
  String get authEmailInvalid => 'Enter a valid email address';

  @override
  String authPasswordTooShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Use at least $count characters',
    );
    return '$_temp0';
  }

  @override
  String get authComingSoon =>
      'Accounts are coming soon. Everything keeps working on this device meanwhile.';

  @override
  String get authSocialComingSoon => 'Coming soon. Use your email for now.';

  @override
  String get authCheckEmail =>
      'Account created. Confirm your email from the message we sent, then log in.';

  @override
  String get authWrongCredentials => 'That email and password don\'t match.';

  @override
  String get authEmailInUse => 'There\'s already an account with this email. Log in instead.';

  @override
  String get authNotConfirmed => 'Confirm your email first, using the link we sent you.';

  @override
  String get authOffline => 'Can\'t reach Renewly. Check your connection and try again.';

  @override
  String get settingsAccountSignedIn => 'Signed in as';

  @override
  String get settingsSignUp => 'Sign up';

  @override
  String get settingsAccountNoEmail => 'Your account';

  @override
  String get settingsSyncing => 'Syncing…';

  @override
  String settingsSyncedAt(String time) {
    return 'Synced $time';
  }

  @override
  String settingsSyncedTimeToday(String time) {
    return 'at $time';
  }

  @override
  String settingsSyncedDate(String date) {
    return 'on $date';
  }

  @override
  String get settingsSyncNever => 'Signed in. Syncing starts shortly.';

  @override
  String get settingsSyncOffline => 'Waiting for a connection. Changes are kept on this device.';

  @override
  String get settingsSyncFailed => 'Couldn\'t sync. Trying again soon.';

  @override
  String get settingsSyncNow => 'Sync now';

  @override
  String get settingsLogOutTitle => 'Log out?';

  @override
  String get settingsLogOutBody =>
      'Everything is backed up to your account and stays on this device. If a different account logs in here, this account\'s items are removed from this device.';

  @override
  String get settingsLogOutUnsynced =>
      'Some changes haven\'t been backed up yet (no connection). They stay on this device and back up when you log in again. If a different account logs in here first, they are lost.';

  @override
  String get settingsLogOut => 'Log out';

  @override
  String get settingsLogOutFailed => 'Couldn\'t log out. Try again.';

  @override
  String get authTooManyAttempts => 'Too many attempts. Wait a few minutes and try again.';

  @override
  String get authFailed => 'Couldn\'t sign you in. Please try again.';

  @override
  String get notificationsOffTitle => 'Reminders are off';

  @override
  String get notificationsOffMessage =>
      'Turn on notifications so Renewly can remind you before things expire or renew.';

  @override
  String get notificationsTurnOn => 'Turn on';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsOn => 'On';

  @override
  String get settingsNotificationsOff => 'Off';

  @override
  String get settingsNotificationsOnHint => 'Reminders show as notifications';

  @override
  String get settingsNotificationsOffHint => 'Tap to turn on in your phone\'s settings';

  @override
  String get settingsNotificationsNotAskedHint => 'Tap to allow reminders as notifications';

  @override
  String onboardingSlideLabel(int index, int count) {
    return 'Slide $index of $count';
  }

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
  String get settingsDocumentRemindersHint => 'Before documents expire';

  @override
  String get settingsSubscriptionRemindersHint => 'Before renewals and trial ends';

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
  String get settingsExportHint => 'Documents and subscriptions as spreadsheets (CSV)';

  @override
  String get settingsExportFailed => 'Couldn\'t export your data. Try again.';

  @override
  String get settingsSectionPrivacyPlan => 'Privacy & plan';

  @override
  String get settingsAppLock => 'App lock';

  @override
  String get settingsAppLockHint => 'Ask for Face ID, fingerprint or your passcode to open Renewly';

  @override
  String get settingsAppLockUnavailable =>
      'Set up Face ID, a fingerprint or a passcode on this phone first.';

  @override
  String get appLockTurnOnReason => 'Confirm it\'s you to turn on App lock';

  @override
  String get appLockTurnOffReason => 'Confirm it\'s you to turn off App lock';

  @override
  String get appLockUnlockReason => 'Unlock Renewly';

  @override
  String get appLockTitle => 'Renewly is locked';

  @override
  String get appLockMessage => 'Your documents and subscriptions are protected.';

  @override
  String get appLockUnlockFace => 'Unlock with Face ID';

  @override
  String get appLockUnlockFingerprint => 'Unlock with fingerprint';

  @override
  String get appLockUnlockPasscode => 'Unlock with passcode';

  @override
  String get appLockPrivacy => 'Your documents stay private on this phone.';

  @override
  String get settingsFamily => 'Family sharing';

  @override
  String get settingsPlan => 'Plan';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteAccountHint => 'Remove your account and everything synced to it';

  @override
  String get settingsDeleteAccountTitle => 'Delete your account?';

  @override
  String get settingsDeleteAccountBody =>
      'Your account and everything synced to it are deleted from our servers for good, and you leave your family. If you own it, the member who joined first takes over. This can\'t be undone.';

  @override
  String get settingsDeleteAccountErase => 'Also erase everything on this phone';

  @override
  String get settingsDeleteAccountKeep =>
      'Otherwise your documents, subscriptions and scans stay on this phone, without an account.';

  @override
  String get settingsDeleteAccountEraseOn =>
      'Your documents, subscriptions and scans are removed from this phone too.';

  @override
  String get settingsDeleteAccountConfirm => 'Delete account';

  @override
  String get settingsDeletingAccount => 'Deleting your account…';

  @override
  String get settingsAccountDeleted => 'Your account was deleted.';

  @override
  String get settingsDeleteAccountOffline =>
      'You\'re offline. Connect to the internet to delete your account.';

  @override
  String get settingsDeleteAccountFailed => 'Couldn\'t delete your account. Try again later.';

  @override
  String get deleteAccountHeading => 'Before you go';

  @override
  String get deleteAccountIntro =>
      'Deleting your account can\'t be undone. This is what you\'d lose:';

  @override
  String deleteAccountDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return '$_temp0';
  }

  @override
  String deleteAccountSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions',
      one: '1 subscription',
    );
    return '$_temp0';
  }

  @override
  String deleteAccountLoseSync(String documents, String subscriptions) {
    return '$documents and $subscriptions stop syncing between your devices';
  }

  @override
  String get deleteAccountLoseSyncEmpty => 'Sync between your devices for what you add';

  @override
  String get deleteAccountLoseBackup =>
      'Backup to your own cloud, so a new phone starts where you left off';

  @override
  String deleteAccountLoseFamily(String family) {
    return 'Your place in $family, and what you share with its members';
  }

  @override
  String get deleteAccountLoseFamilyNone =>
      'Sharing chosen items with up to 5 people in your family';

  @override
  String get deleteAccountLoseAi => 'AI reading that fills in your scans for you';

  @override
  String get deleteAccountInstead => 'You could instead';

  @override
  String get deleteAccountLogOut => 'Log out instead';

  @override
  String get deleteAccountLogOutHint =>
      'Keep your account. Everything stays safe, and you can log back in any time.';

  @override
  String get deleteAccountExport => 'Export your data first';

  @override
  String get deleteAccountExportHint =>
      'Keep your documents and subscriptions as spreadsheets (CSV).';

  @override
  String get deleteAccountKeep => 'Keep my account';

  @override
  String get deleteAccountContinue => 'Continue to delete';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsPrivacy => 'Your documents stay on this device';

  @override
  String get settingsPrivacyBody =>
      'Document photos and scanned text are stored only on this phone, unless you back up to your own cloud. If you choose Improve with AI on a scan, its text, without document numbers, is sent to an AI service, which may use it to improve its products.';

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
  String get addSheetImport => 'Import from photos';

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

  @override
  String get navVault => 'Vault';

  @override
  String get addSheetManualHint => 'Documents, warranties and receipts';

  @override
  String get catIdentity => 'Identity';

  @override
  String get catVehicle => 'Vehicle';

  @override
  String get catInsurance => 'Insurance';

  @override
  String get catWarranty => 'Warranties & receipts';

  @override
  String get catHome => 'Home';

  @override
  String get catHealth => 'Health';

  @override
  String get catOther => 'Other';

  @override
  String get docFormNewTitle => 'New document';

  @override
  String get docFormEditTitle => 'Edit document';

  @override
  String get docFormName => 'Name';

  @override
  String get docFormNameHint => 'e.g. Passport';

  @override
  String get docFormNameError => 'Enter a name (up to 120 characters).';

  @override
  String get docFormIssued => 'Issued';

  @override
  String get docFormExpires => 'Expires';

  @override
  String get docFormNoDate => 'Not set';

  @override
  String get docFormClearDate => 'Clear date';

  @override
  String get docFormDateError => 'The issue date must be on or before the expiry date.';

  @override
  String get docFormOriginal => 'Original kept in';

  @override
  String get docFormOriginalHint => 'e.g. Bedroom drawer';

  @override
  String get docFormNotes => 'Notes';

  @override
  String get docFormNotesHelper => 'Don\'t add document or ID numbers.';

  @override
  String get docFormRemindMe => 'Remind me before it expires';

  @override
  String get docFormRemindNeedsDate => 'Add an expiry date to get reminders.';

  @override
  String docFormSaved(String title) {
    return '$title saved';
  }

  @override
  String docFormUpdated(String title) {
    return '$title updated';
  }

  @override
  String get docFormSaveError => 'Couldn\'t save. Try again.';

  @override
  String get docDetailEdit => 'Edit';

  @override
  String docDetailExpires(String date) {
    return 'Expires $date';
  }

  @override
  String docDetailExpired(String date) {
    return 'Expired $date';
  }

  @override
  String get docDetailNoExpiry => 'No expiry date';

  @override
  String get docDetailCategory => 'Category';

  @override
  String get docDetailReminders => 'Reminders';

  @override
  String docDetailRemindersValue(String days) {
    return '$days days before';
  }

  @override
  String get docDetailNone => 'None';

  @override
  String get docDetailMarkRenewed => 'Mark as renewed';

  @override
  String get docDetailNewExpiry => 'New expiry date';

  @override
  String docDetailRenewed(String title, String date) {
    return '$title now expires $date';
  }

  @override
  String get docDetailRenewFailed => 'Couldn\'t update. Try again.';

  @override
  String get docDetailDelete => 'Delete';

  @override
  String docDetailDeleteTitle(String title) {
    return 'Delete $title?';
  }

  @override
  String get docDetailDeleteBody =>
      'It\'s removed from Renewly on all your devices and its reminders stop.';

  @override
  String get cancel => 'Cancel';

  @override
  String docDetailDeleted(String title) {
    return '$title deleted';
  }

  @override
  String get docDetailDeleteFailed => 'Couldn\'t delete. Try again.';

  @override
  String get docDetailNotFound => 'This document no longer exists.';

  @override
  String get docDetailError => 'Something went wrong loading this document.';

  @override
  String get vaultTitle => 'Vault';

  @override
  String get vaultSearch => 'Search';

  @override
  String get vaultAdd => 'Add document';

  @override
  String vaultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return '$_temp0';
  }

  @override
  String get vaultNoExpiry => 'No expiry';

  @override
  String get vaultEmptyTitle => 'Your vault is empty';

  @override
  String get vaultEmptyMessage =>
      'Add passports, insurance, warranties and receipts to keep their dates and where the originals are.';

  @override
  String get vaultError => 'Something went wrong loading your documents.';

  @override
  String get searchHint => 'Search names, notes, categories and scans';

  @override
  String get searchAll => 'All';

  @override
  String get searchDocuments => 'Documents';

  @override
  String get searchSubscriptions => 'Subscriptions';

  @override
  String get searchExpired => 'Expired';

  @override
  String searchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get searchPrompt => 'Search everything you keep in Renewly. It all stays on this phone.';

  @override
  String get searchSubscription => 'Subscription';

  @override
  String get searchError => 'Something went wrong while searching.';

  @override
  String get addSheetScanHint => 'Keeps a photo of it on this phone';

  @override
  String get addSheetImportHint => 'Use a photo you already took';

  @override
  String get docFormScanTitle => 'Check details';

  @override
  String get docFormSkipScan => 'Skip scan';

  @override
  String get docFormScanFailed =>
      'Couldn\'t open the scanner. You can fill in the details by hand.';

  @override
  String get docFormScanPermission =>
      'Camera access is off. Turn it on in Settings to scan, or fill in the details by hand.';

  @override
  String docDetailImage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return 'Document image, $_temp0. Opens full screen.';
  }

  @override
  String docDetailPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String scanPageLabel(int number, int count) {
    return 'Page $number of $count';
  }

  @override
  String get scanPagesError => 'Couldn\'t load this scan.';

  @override
  String get scanPageMissing => 'This page can\'t be shown.';

  @override
  String searchNoMatch(String query) {
    return 'No matches for “$query”';
  }

  @override
  String get searchNoMatchHint =>
      'Check the spelling, or try a name, a note, a category or a word on a scan.';

  @override
  String searchNoMatchInFilter(String filter) {
    return 'Searching “$filter” only. It may be somewhere else.';
  }

  @override
  String get searchEverything => 'Search everything';

  @override
  String get searchNoDocuments => 'No documents yet';

  @override
  String get searchNoDocumentsHint => 'Documents you add show up here.';

  @override
  String get searchNoSubscriptions => 'No subscriptions yet';

  @override
  String get searchNoSubscriptionsHint => 'Subscriptions you add show up here.';

  @override
  String get searchNothingExpired => 'Nothing has expired';

  @override
  String get searchNothingExpiredHint => 'Everything you keep in Renewly is still valid.';

  @override
  String searchFoundOnScan(String category) {
    return '$category · Found on the scan';
  }

  @override
  String get searchPromptTitle => 'Search Renewly';

  @override
  String get docFormReading => 'Reading your scan…';

  @override
  String get docFormReadTitle => 'We read these from your scan';

  @override
  String get docFormReadBody => 'Please check them before saving. Your scan stays on this phone.';

  @override
  String get docFormNotReadTitle => 'We couldn\'t read the details';

  @override
  String get docFormNotReadBody => 'Fill them in below. Your scan stays on this phone.';

  @override
  String get docFormFromScan => 'From your scan';

  @override
  String get docFormNotFound => 'Not found on the scan';

  @override
  String get docFormFromAi => 'Filled in by AI';

  @override
  String get docFormAiAction => 'Improve with AI';

  @override
  String get docFormAiNote =>
      'Sends the scan\'s text, without document numbers, to an AI service. The image stays on this phone. The service may use the text to improve its products.';

  @override
  String get docFormAiReading => 'Reading with AI…';

  @override
  String get docFormAiFilled => 'AI filled in what it found. Please check before saving.';

  @override
  String get docFormAiNothing => 'AI didn\'t find anything more to fill in.';

  @override
  String get docFormAiLimited => 'You\'ve used today\'s AI readings. Try again tomorrow.';

  @override
  String get docFormAiOffline => 'No connection. Try again when you\'re online.';

  @override
  String get docFormAiFailed => 'AI reading didn\'t work this time. Try again.';

  @override
  String get kindPassport => 'Passport';

  @override
  String get kindEmiratesId => 'Emirates ID';

  @override
  String get kindNationalId => 'ID card';

  @override
  String get kindDrivingLicence => 'Driving licence';

  @override
  String get kindResidencePermit => 'Residence permit';

  @override
  String get kindVisa => 'Visa';

  @override
  String get kindVehicleRegistration => 'Vehicle registration';

  @override
  String get kindInsurancePolicy => 'Insurance policy';

  @override
  String get kindHealthCard => 'Health card';

  @override
  String get kindWarranty => 'Warranty';

  @override
  String get kindReceipt => 'Receipt';

  @override
  String get kindTenancyContract => 'Tenancy contract';

  @override
  String settingsBackupLast(String time) {
    return 'Last backup $time';
  }

  @override
  String get settingsBackupNever => 'Once a day while you use the app. Not backed up yet.';

  @override
  String get settingsBackingUp => 'Backing up…';

  @override
  String get settingsRestoring => 'Restoring…';

  @override
  String get settingsBackupSignIn => 'Sign in to back up to your own cloud.';

  @override
  String get settingsBackupUnsupported => 'Not available on this device.';

  @override
  String get settingsBackupNow => 'Back up now';

  @override
  String get settingsRestore => 'Restore from backup';

  @override
  String settingsBackupDone(String items, String subscriptions) {
    return 'Backed up $items documents and $subscriptions subscriptions.';
  }

  @override
  String get settingsRestoreTitle => 'Restore your backup?';

  @override
  String settingsRestoreBody(String date) {
    return 'Your backup from $date replaces the documents, subscriptions, settings and scans on this phone. Anything you synced since then comes back with the next sync.';
  }

  @override
  String get settingsRestoreAction => 'Restore';

  @override
  String settingsRestoreDone(String items, String subscriptions) {
    return 'Restored $items documents and $subscriptions subscriptions.';
  }

  @override
  String get backupNoBackup => 'There\'s no backup to restore yet.';

  @override
  String get backupNotSignedIn => 'Sign in to back up.';

  @override
  String get backupICloudUnavailable =>
      'Turn on iCloud Drive for Renewly in the Settings app, then try again.';

  @override
  String get backupDriveUnavailable => 'Google Drive isn\'t available on this phone.';

  @override
  String get backupNotAuthorized =>
      'Renewly needs your permission to use its own folder in your Google Drive.';

  @override
  String get backupOffline => 'No connection. Try again when you\'re online.';

  @override
  String get backupUnreadable => 'This backup can\'t be read.';

  @override
  String get backupTooNew =>
      'This backup is from a newer version of Renewly. Update the app to restore it.';

  @override
  String get backupFailed => 'Couldn\'t finish. Please try again.';

  @override
  String get settingsFamilyHint => 'Share with up to 5 people';

  @override
  String settingsFamilySummary(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$name · $_temp0';
  }

  @override
  String get settingsFamilySignedOut => 'Sign in to share with your family';

  @override
  String get familyTitle => 'Family';

  @override
  String get familyEmptyTitle => 'Share with your family';

  @override
  String get familyEmptyBody =>
      'Share the documents and subscriptions you choose with up to 5 people. Nothing is shared until you turn on Share with family on an item.';

  @override
  String get familyCreate => 'Create a family';

  @override
  String get familyJoinWithCode => 'Join with a code';

  @override
  String familyMemberCount(int count, int max) {
    return '$count of $max members';
  }

  @override
  String familyYouShare(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'nothing yet',
    );
    return 'you share $_temp0';
  }

  @override
  String familyTheyShare(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '1',
      zero: 'nothing yet',
    );
    return 'they share $_temp0';
  }

  @override
  String get familyMembers => 'Members';

  @override
  String familyYou(String name) {
    return '$name (you)';
  }

  @override
  String get familyOwner => 'Owner';

  @override
  String familyJoined(String date) {
    return 'Joined $date';
  }

  @override
  String familyMemberShares(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'nothing yet',
    );
    return 'shares $_temp0';
  }

  @override
  String familyMemberOptions(String name) {
    return 'Options for $name';
  }

  @override
  String get familyRemove => 'Remove from family';

  @override
  String familyRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String familyRemoveBody(String name) {
    return '$name will stop seeing what the family shares, and the family will stop seeing what $name shares.';
  }

  @override
  String get familyInvite => 'Invite someone';

  @override
  String get familyLeave => 'Leave family';

  @override
  String get familyLeaveTitle => 'Leave the family?';

  @override
  String familyLeaveBody(String names) {
    return 'You\'ll stop seeing what $names share, and they\'ll stop seeing what you share. Your items stay on this phone and stop being shared.';
  }

  @override
  String get familyLeaveBodyAlone =>
      'The family will be deleted. Your items stay on this phone and stop being shared.';

  @override
  String familyAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String get familyNameLabel => 'Family name';

  @override
  String get familyNameHint => 'e.g. Home, or The Smiths';

  @override
  String get familyNameRequired => 'Give the family a name';

  @override
  String get familyYourName => 'Your name';

  @override
  String get familyYourNameHelp => 'What your family sees, as in \"Shared by Sara\"';

  @override
  String get familyYourNameRequired => 'Add the name your family will see';

  @override
  String get familyCreateAction => 'Create';

  @override
  String get familyInviteBody =>
      'Send this code to someone you trust. They enter it in Renewly → Settings → Family sharing → Join with a code.';

  @override
  String familyInviteExpiry(String date) {
    return 'Works once · expires $date';
  }

  @override
  String get familyInviteShare => 'Share code';

  @override
  String get familyInviteCancel => 'Cancel this code';

  @override
  String familyInviteMessage(String code) {
    return 'Join my family on Renewly. Open Settings → Family sharing → Join with a code and enter $code. It works once and expires in 7 days.';
  }

  @override
  String get familyPrivacyTitle => 'Only what you choose';

  @override
  String get familyPrivacyBody =>
      'Your family sees only the items you turn on Share with family for, and can\'t change them. Scans stay on the phone that took them.';

  @override
  String get familyJoinTitle => 'Join a family';

  @override
  String get familyCodeLabel => 'Invite code';

  @override
  String familyJoining(String name) {
    return 'Joining $name';
  }

  @override
  String familyJoinBody(String names) {
    return 'You\'ll see what $names share. They\'ll see only the items you choose to share, and can\'t change them. Your scans stay on this phone.';
  }

  @override
  String get familyJoinAction => 'Join family';

  @override
  String get familyNotNow => 'Not now';

  @override
  String get familyProblemOffline => 'You\'re offline. Try again when you\'re connected.';

  @override
  String get familyProblemInvite => 'That code is wrong or has expired.';

  @override
  String get familyProblemFull => 'That family already has 6 members.';

  @override
  String get familyProblemAlreadyIn => 'You\'re already in a family. Leave it first.';

  @override
  String get familyProblemNotOwner => 'Only the family\'s owner can do that.';

  @override
  String get familyProblemSignedOut => 'Sign in to share with your family.';

  @override
  String get familyProblemFailed => 'That didn\'t work. Try again.';

  @override
  String get familyTryAgain => 'Try again';

  @override
  String subsPerMonthShort(String amount) {
    return '$amount / mo';
  }

  @override
  String subsMoreCurrencies(int count) {
    return '+$count more';
  }

  @override
  String get subsSpendByCurrency => 'Spend by currency';

  @override
  String get subsSpendShowAll => 'Show spending in every currency';

  @override
  String get subsNotConverted =>
      'Each currency is totalled on its own: Renewly doesn\'t convert between them.';

  @override
  String get familyYourNameHint => 'First name';

  @override
  String get searchBestMatch => 'Best match';

  @override
  String homeGreetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get homeSearch => 'Search';

  @override
  String homeWeekDayDue(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things due',
      one: '1 thing due',
      zero: 'nothing due',
    );
    return '$date: $_temp0';
  }

  @override
  String get homeDayEmpty => 'Nothing due that day.';

  @override
  String get homeShowAll => 'Show all';

  @override
  String get shareWithFamily => 'Share with family';

  @override
  String get shareDocumentHint =>
      'Your family will see this document and get its reminders. The scan stays on this phone.';

  @override
  String get shareSubscriptionHint =>
      'Your family will see this subscription and get its reminders.';

  @override
  String sharedBy(String name) {
    return 'Shared by $name';
  }

  @override
  String sharedScanOnPhone(String name) {
    return 'Scan on $name\'s phone';
  }

  @override
  String sharedReadOnly(String name) {
    return 'Only $name can change this.';
  }

  @override
  String get sharedSomeone => 'a family member';

  @override
  String get shareSaveFailed => 'Couldn\'t change sharing. Try again.';

  @override
  String get settingsSharedReminders => 'Shared by family';

  @override
  String get settingsSharedRemindersHint => 'Reminders for what your family shares';

  @override
  String get docFormCategory => 'Category';

  @override
  String get docFormDocType => 'Document type';

  @override
  String get docFormDocTypeHint => 'Optional. Helps remind you in time';

  @override
  String get docTypeUnknown => 'Other type';

  @override
  String get docTypeNone => 'No type';

  @override
  String get docTypeSearch => 'Search types';

  @override
  String get docTypeNoMatch => 'No type matches. Pick “No type” and choose the category yourself.';

  @override
  String get docTypePassport => 'Passport';

  @override
  String get docTypeNationalId => 'National ID card';

  @override
  String get docTypeDrivingLicence => 'Driving licence';

  @override
  String get docTypeCarRegistration => 'Car registration';

  @override
  String get docTypeCarInsurance => 'Car insurance';

  @override
  String get docTypeHealthInsurance => 'Health insurance';

  @override
  String get checklistCurrentDocument => 'Your current document';

  @override
  String get checklistPhoto => 'A recent photo';

  @override
  String get checklistApplicationForm => 'The application form';

  @override
  String get checklistFee => 'The fee';

  @override
  String get checklistProofOfAddress => 'Proof of address';

  @override
  String get checklistValidInsurance => 'Valid insurance';

  @override
  String get checklistVehicleInspection => 'A vehicle inspection';

  @override
  String get checklistEyeTest => 'An eye test';

  @override
  String get settingsHomeCountry => 'Where you live';

  @override
  String get settingsHomeCountryHint => 'Offers the documents used there';

  @override
  String get countryUnitedArabEmirates => 'United Arab Emirates';

  @override
  String get countrySaudiArabia => 'Saudi Arabia';

  @override
  String get countryOther => 'Somewhere else';

  @override
  String docTypeLeadTime(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Renewal usually takes about $days days',
      one: 'Renewal usually takes about 1 day',
    );
    return '$_temp0';
  }
}
