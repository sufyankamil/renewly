import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[delegate, ...GlobalMaterialLocalizations.delegates];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar'), Locale('en')];

  /// App name shown in the app bar and task switcher.
  ///
  /// In en, this message translates to:
  /// **'Renewly'**
  String get appTitle;

  /// Home screen empty state title.
  ///
  /// In en, this message translates to:
  /// **'Nothing to renew yet'**
  String get homeEmptyTitle;

  /// Home screen empty state body.
  ///
  /// In en, this message translates to:
  /// **'Add a document or subscription and we\'ll remind you before it expires or renews.'**
  String get homeEmptyMessage;

  /// Tooltip for the add (+) button on Home.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get homeAddItem;

  /// No description provided for @homeSectionOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get homeSectionOverdue;

  /// No description provided for @homeSectionThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get homeSectionThisWeek;

  /// No description provided for @homeSectionThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get homeSectionThisMonth;

  /// No description provided for @homeSectionLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get homeSectionLater;

  /// Shown when the Home timeline fails to load.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading your items.'**
  String get homeErrorMessage;

  /// Greeting above the app name on Home, before noon.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// Greeting on Home, noon to 6 pm.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// Greeting on Home, after 6 pm.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// Summary card headline: items overdue or due within a week.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing needs attention} other{{count} things need attention}}'**
  String homeSummaryAttention(int count);

  /// Summary card headline when nothing is overdue or due this week.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get homeSummaryAllClear;

  /// Summary card chip counting overdue items.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 overdue} other{{count} overdue}}'**
  String homeSummaryOverdue(int count);

  /// Summary card chip counting all saved items.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tracked} other{{count} tracked}}'**
  String homeSummaryTracked(int count);

  /// Label above the next upcoming item in the Home summary card; the row opens it.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get homeSummaryNextUp;

  /// No description provided for @homeFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeFilterAll;

  /// No description provided for @homeFilterDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get homeFilterDocuments;

  /// Home filter chip labels (All / Documents / Subscriptions).
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get homeFilterSubscriptions;

  /// Shown under the filter chips when the chosen filter has no items.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get homeFilterEmpty;

  /// Countdown badge for an upcoming item.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Today} =1{Tomorrow} other{In {days} days}}'**
  String dueInDays(int days);

  /// Badge for an item whose date has passed.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day ago} other{{days} days ago}}'**
  String overdueByDays(int days);

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Subtitle on an add option that isn't available yet.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// Onboarding slide 1 title (s-onboard).
  ///
  /// In en, this message translates to:
  /// **'Never miss a renewal again'**
  String get onboardingTrackTitle;

  /// Onboarding slide 1 text.
  ///
  /// In en, this message translates to:
  /// **'Passports, insurance, warranties and subscriptions, all in one place.'**
  String get onboardingTrackBody;

  /// Onboarding slide 2 title.
  ///
  /// In en, this message translates to:
  /// **'Reminded in good time'**
  String get onboardingRemindTitle;

  /// Onboarding slide 2 text.
  ///
  /// In en, this message translates to:
  /// **'We remind you before anything expires or renews, so there\'s time to act.'**
  String get onboardingRemindBody;

  /// Onboarding slide 3 title.
  ///
  /// In en, this message translates to:
  /// **'Private by default'**
  String get onboardingPrivateTitle;

  /// Onboarding slide 3 text.
  ///
  /// In en, this message translates to:
  /// **'No account needed. Your documents stay on this device.'**
  String get onboardingPrivateBody;

  /// Button that leaves onboarding and opens Home, with no account.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// Onboarding link to log in (s-auth).
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get onboardingHaveAccount;

  /// Example document in the onboarding illustration.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get onboardingSamplePassport;

  /// Example subscription in the onboarding illustration.
  ///
  /// In en, this message translates to:
  /// **'Music streaming'**
  String get onboardingSampleMusic;

  /// Example document in the onboarding illustration.
  ///
  /// In en, this message translates to:
  /// **'Car insurance'**
  String get onboardingSampleInsurance;

  /// Example reminder in the onboarding illustration.
  ///
  /// In en, this message translates to:
  /// **'Passport expires in 30 days'**
  String get onboardingSampleNotificationTitle;

  /// Example reminder text in the onboarding illustration.
  ///
  /// In en, this message translates to:
  /// **'Renew it before your next trip.'**
  String get onboardingSampleNotificationBody;

  /// Time on the example notification.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get onboardingSampleNow;

  /// No description provided for @onboardingChipOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Stays on this device'**
  String get onboardingChipOnDevice;

  /// No description provided for @onboardingChipNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account needed'**
  String get onboardingChipNoAccount;

  /// Chips on the Private by default onboarding slide.
  ///
  /// In en, this message translates to:
  /// **'Back up to your own cloud'**
  String get onboardingChipBackup;

  /// Sign up screen title (s-auth).
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authSignUpTitle;

  /// No description provided for @authSignUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Back up and sync across your devices.'**
  String get authSignUpSubtitle;

  /// Log in screen title (s-auth).
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authLogInTitle;

  /// No description provided for @authLogInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to sync your items.'**
  String get authLogInSubtitle;

  /// No description provided for @authContinueApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get authContinueApple;

  /// No description provided for @authContinueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueGoogle;

  /// Between the provider buttons and the email form.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get authEmailHint;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authLogIn;

  /// No description provided for @authPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your document images stay on this device. Only item details (name, dates, amount) sync.'**
  String get authPrivacyNote;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Have an account?'**
  String get authHaveAccount;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'New to Renewly?'**
  String get authNoAccount;

  /// No description provided for @authSwitchToLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authSwitchToLogIn;

  /// No description provided for @authSwitchToSignUp.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get authSwitchToSignUp;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Use at least {count} characters}}'**
  String authPasswordTooShort(int count);

  /// Shown when sign-in isn't available in this build yet.
  ///
  /// In en, this message translates to:
  /// **'Accounts are coming soon. Everything keeps working on this device meanwhile.'**
  String get authComingSoon;

  /// Snack bar when Apple or Google sign-in isn't available yet.
  ///
  /// In en, this message translates to:
  /// **'Coming soon. Use your email for now.'**
  String get authSocialComingSoon;

  /// Snack bar after sign up when the email must be confirmed.
  ///
  /// In en, this message translates to:
  /// **'Account created. Confirm your email from the message we sent, then log in.'**
  String get authCheckEmail;

  /// Snack bar when log in fails with wrong details.
  ///
  /// In en, this message translates to:
  /// **'That email and password don\'t match.'**
  String get authWrongCredentials;

  /// Snack bar when signing up with an email that has an account.
  ///
  /// In en, this message translates to:
  /// **'There\'s already an account with this email. Log in instead.'**
  String get authEmailInUse;

  /// Snack bar when logging in before confirming the email.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email first, using the link we sent you.'**
  String get authNotConfirmed;

  /// Snack bar when the server can't be reached.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach Renewly. Check your connection and try again.'**
  String get authOffline;

  /// Small label above the email on the Settings account card.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get settingsAccountSignedIn;

  /// Button on the Settings account card when signed out; opens Create account.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get settingsSignUp;

  /// Account row title when the account has no email.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get settingsAccountNoEmail;

  /// Account row subtitle on s-settings while syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get settingsSyncing;

  /// Account row subtitle after a sync. {time} is a time today ("at 12:41") or a date ("on 9 Dec").
  ///
  /// In en, this message translates to:
  /// **'Synced {time}'**
  String settingsSyncedAt(String time);

  /// Used in settingsSyncedAt for a sync today.
  ///
  /// In en, this message translates to:
  /// **'at {time}'**
  String settingsSyncedTimeToday(String time);

  /// Used in settingsSyncedAt for an earlier sync.
  ///
  /// In en, this message translates to:
  /// **'on {date}'**
  String settingsSyncedDate(String date);

  /// Account row subtitle before the first sync.
  ///
  /// In en, this message translates to:
  /// **'Signed in. Syncing starts shortly.'**
  String get settingsSyncNever;

  /// Account row subtitle when offline.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a connection. Changes are kept on this device.'**
  String get settingsSyncOffline;

  /// Account row subtitle when sync failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync. Trying again soon.'**
  String get settingsSyncFailed;

  /// Tooltip of the sync button on the account row.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get settingsSyncNow;

  /// Title of the log out dialog.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get settingsLogOutTitle;

  /// Body of the log out dialog.
  ///
  /// In en, this message translates to:
  /// **'Everything is backed up to your account and stays on this device. If a different account logs in here, this account\'s items are removed from this device.'**
  String get settingsLogOutBody;

  /// Body of the log out dialog when some changes are not synced.
  ///
  /// In en, this message translates to:
  /// **'Some changes haven\'t been backed up yet (no connection). They stay on this device and back up when you log in again. If a different account logs in here first, they are lost.'**
  String get settingsLogOutUnsynced;

  /// Confirm button in the log out dialog.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get settingsLogOut;

  /// Snack bar when log out fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t log out. Try again.'**
  String get settingsLogOutFailed;

  /// Snack bar when the server rate-limits sign-in or sign-up.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes and try again.'**
  String get authTooManyAttempts;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign you in. Please try again.'**
  String get authFailed;

  /// Home card title when notifications are not allowed.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off'**
  String get notificationsOffTitle;

  /// Home card text when notifications are not allowed.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications so Renewly can remind you before things expire or renew.'**
  String get notificationsOffMessage;

  /// Button on the Home card that turns notifications on.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get notificationsTurnOn;

  /// Settings row: whether reminders can show as notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// Settings notifications row value when allowed.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsNotificationsOn;

  /// Settings notifications row value when not allowed.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsNotificationsOff;

  /// Settings notifications row hint when allowed.
  ///
  /// In en, this message translates to:
  /// **'Reminders show as notifications'**
  String get settingsNotificationsOnHint;

  /// Settings notifications row hint after the user said no.
  ///
  /// In en, this message translates to:
  /// **'Tap to turn on in your phone\'s settings'**
  String get settingsNotificationsOffHint;

  /// Settings notifications row hint before the user has been asked.
  ///
  /// In en, this message translates to:
  /// **'Tap to allow reminders as notifications'**
  String get settingsNotificationsNotAskedHint;

  /// Screen-reader label for the onboarding page dots.
  ///
  /// In en, this message translates to:
  /// **'Slide {index} of {count}'**
  String onboardingSlideLabel(int index, int count);

  /// Bottom navigation tab (last).
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Title of the Settings tab (s-settings).
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Shown when Settings fails to load.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading your settings.'**
  String get settingsError;

  /// Snack bar when a setting fails to save.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save that change. Try again.'**
  String get settingsSaveFailed;

  /// Account row on s-settings when signed out; opens Create account.
  ///
  /// In en, this message translates to:
  /// **'Using Renewly without an account'**
  String get settingsAccount;

  /// Under the account row on s-settings.
  ///
  /// In en, this message translates to:
  /// **'Sign up to back up, sync and use AI scanning.'**
  String get settingsAccountHint;

  /// No description provided for @settingsSectionReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsSectionReminders;

  /// Row that sets the time of day reminders fire.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get settingsReminderTime;

  /// No description provided for @settingsReminderTimeHint.
  ///
  /// In en, this message translates to:
  /// **'When reminders arrive on their day'**
  String get settingsReminderTimeHint;

  /// Switch in Settings: whether documents get reminders.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get settingsDocumentReminders;

  /// Switch in Settings: whether subscriptions get reminders.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get settingsSubscriptionReminders;

  /// Under the Document reminders switch in Settings.
  ///
  /// In en, this message translates to:
  /// **'Before documents expire'**
  String get settingsDocumentRemindersHint;

  /// Under the Subscription reminders switch in Settings.
  ///
  /// In en, this message translates to:
  /// **'Before renewals and trial ends'**
  String get settingsSubscriptionRemindersHint;

  /// No description provided for @settingsSectionSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get settingsSectionSubscriptions;

  /// Row and sheet title: the currency new subscriptions start with.
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get settingsCurrency;

  /// No description provided for @settingsCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'For new subscriptions'**
  String get settingsCurrencyHint;

  /// Under the currency row while it follows the device's region.
  ///
  /// In en, this message translates to:
  /// **'For new subscriptions · follows your region ({currency})'**
  String settingsCurrencyDevice(String currency);

  /// Currency sheet option that uses the device's region.
  ///
  /// In en, this message translates to:
  /// **'Follow my region'**
  String get settingsCurrencyFollowDevice;

  /// No description provided for @settingsSectionBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsSectionBackup;

  /// No description provided for @settingsBackupICloud.
  ///
  /// In en, this message translates to:
  /// **'Back up to iCloud Drive'**
  String get settingsBackupICloud;

  /// No description provided for @settingsBackupGoogleDrive.
  ///
  /// In en, this message translates to:
  /// **'Back up to Google Drive'**
  String get settingsBackupGoogleDrive;

  /// No description provided for @settingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get settingsExport;

  /// Subtitle of the Export data row in Settings; it shares a zip of CSV files. Scans are not included.
  ///
  /// In en, this message translates to:
  /// **'Documents and subscriptions as spreadsheets (CSV)'**
  String get settingsExportHint;

  /// Snackbar when Export data in Settings fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export your data. Try again.'**
  String get settingsExportFailed;

  /// No description provided for @settingsSectionPrivacyPlan.
  ///
  /// In en, this message translates to:
  /// **'Privacy & plan'**
  String get settingsSectionPrivacyPlan;

  /// No description provided for @settingsAppLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get settingsAppLock;

  /// Subtitle of the App lock switch in Settings.
  ///
  /// In en, this message translates to:
  /// **'Ask for Face ID, fingerprint or your passcode to open Renewly'**
  String get settingsAppLockHint;

  /// Snackbar when App lock can't be turned on because the device has no biometrics or passcode.
  ///
  /// In en, this message translates to:
  /// **'Set up Face ID, a fingerprint or a passcode on this phone first.'**
  String get settingsAppLockUnavailable;

  /// Reason shown in the system Face ID / fingerprint prompt when turning App lock on.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to turn on App lock'**
  String get appLockTurnOnReason;

  /// Reason shown in the system prompt when turning App lock off.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to turn off App lock'**
  String get appLockTurnOffReason;

  /// Reason shown in the system prompt on the lock screen.
  ///
  /// In en, this message translates to:
  /// **'Unlock Renewly'**
  String get appLockUnlockReason;

  /// Heading on the lock screen shown while App lock is on.
  ///
  /// In en, this message translates to:
  /// **'Renewly is locked'**
  String get appLockTitle;

  /// Line under the lock screen heading.
  ///
  /// In en, this message translates to:
  /// **'Your documents and subscriptions are protected.'**
  String get appLockMessage;

  /// Lock screen button on a phone with Face ID; shows the system prompt.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Face ID'**
  String get appLockUnlockFace;

  /// Lock screen button on a phone with a fingerprint reader; shows the system prompt.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint'**
  String get appLockUnlockFingerprint;

  /// Lock screen button on a phone without biometrics; shows the passcode prompt.
  ///
  /// In en, this message translates to:
  /// **'Unlock with passcode'**
  String get appLockUnlockPasscode;

  /// Small line at the bottom of the lock screen.
  ///
  /// In en, this message translates to:
  /// **'Your documents stay private on this phone.'**
  String get appLockPrivacy;

  /// No description provided for @settingsFamily.
  ///
  /// In en, this message translates to:
  /// **'Family sharing'**
  String get settingsFamily;

  /// No description provided for @settingsPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get settingsPlan;

  /// Settings section, signed in only, that holds Delete account (#105).
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsSectionAccount;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Remove your account and everything synced to it'**
  String get settingsDeleteAccountHint;

  /// No description provided for @settingsDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get settingsDeleteAccountTitle;

  /// Confirm dialog body before deleting the account.
  ///
  /// In en, this message translates to:
  /// **'Your account and everything synced to it are deleted from our servers for good, and you leave your family. If you own it, the member who joined first takes over. This can\'t be undone.'**
  String get settingsDeleteAccountBody;

  /// No description provided for @settingsDeleteAccountErase.
  ///
  /// In en, this message translates to:
  /// **'Also erase everything on this phone'**
  String get settingsDeleteAccountErase;

  /// Under the erase checkbox while it's off.
  ///
  /// In en, this message translates to:
  /// **'Otherwise your documents, subscriptions and scans stay on this phone, without an account.'**
  String get settingsDeleteAccountKeep;

  /// Under the erase checkbox while it's on.
  ///
  /// In en, this message translates to:
  /// **'Your documents, subscriptions and scans are removed from this phone too.'**
  String get settingsDeleteAccountEraseOn;

  /// No description provided for @settingsDeleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccountConfirm;

  /// No description provided for @settingsDeletingAccount.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account…'**
  String get settingsDeletingAccount;

  /// No description provided for @settingsAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get settingsAccountDeleted;

  /// No description provided for @settingsDeleteAccountOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Connect to the internet to delete your account.'**
  String get settingsDeleteAccountOffline;

  /// No description provided for @settingsDeleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete your account. Try again later.'**
  String get settingsDeleteAccountFailed;

  /// Heading of the Delete account screen (s-delete-account, #105), which shows what the user would lose before they decide.
  ///
  /// In en, this message translates to:
  /// **'Before you go'**
  String get deleteAccountHeading;

  /// No description provided for @deleteAccountIntro.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account can\'t be undone. This is what you\'d lose:'**
  String get deleteAccountIntro;

  /// No description provided for @deleteAccountDocuments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document} other{{count} documents}}'**
  String deleteAccountDocuments(int count);

  /// No description provided for @deleteAccountSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subscription} other{{count} subscriptions}}'**
  String deleteAccountSubscriptions(int count);

  /// documents and subscriptions are the counted phrases above.
  ///
  /// In en, this message translates to:
  /// **'{documents} and {subscriptions} stop syncing between your devices'**
  String deleteAccountLoseSync(String documents, String subscriptions);

  /// No description provided for @deleteAccountLoseSyncEmpty.
  ///
  /// In en, this message translates to:
  /// **'Sync between your devices for what you add'**
  String get deleteAccountLoseSyncEmpty;

  /// No description provided for @deleteAccountLoseBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup to your own cloud, so a new phone starts where you left off'**
  String get deleteAccountLoseBackup;

  /// No description provided for @deleteAccountLoseFamily.
  ///
  /// In en, this message translates to:
  /// **'Your place in {family}, and what you share with its members'**
  String deleteAccountLoseFamily(String family);

  /// No description provided for @deleteAccountLoseFamilyNone.
  ///
  /// In en, this message translates to:
  /// **'Sharing chosen items with up to 5 people in your family'**
  String get deleteAccountLoseFamilyNone;

  /// No description provided for @deleteAccountLoseAi.
  ///
  /// In en, this message translates to:
  /// **'AI reading that fills in your scans for you'**
  String get deleteAccountLoseAi;

  /// No description provided for @deleteAccountInstead.
  ///
  /// In en, this message translates to:
  /// **'You could instead'**
  String get deleteAccountInstead;

  /// No description provided for @deleteAccountLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out instead'**
  String get deleteAccountLogOut;

  /// No description provided for @deleteAccountLogOutHint.
  ///
  /// In en, this message translates to:
  /// **'Keep your account. Everything stays safe, and you can log back in any time.'**
  String get deleteAccountLogOutHint;

  /// No description provided for @deleteAccountExport.
  ///
  /// In en, this message translates to:
  /// **'Export your data first'**
  String get deleteAccountExport;

  /// No description provided for @deleteAccountExportHint.
  ///
  /// In en, this message translates to:
  /// **'Keep your documents and subscriptions as spreadsheets (CSV).'**
  String get deleteAccountExportHint;

  /// No description provided for @deleteAccountKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get deleteAccountKeep;

  /// No description provided for @deleteAccountContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue to delete'**
  String get deleteAccountContinue;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// Privacy line in About.
  ///
  /// In en, this message translates to:
  /// **'Your documents stay on this device'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Document photos and scanned text are stored only on this phone, unless you back up to your own cloud. If you choose Improve with AI on a scan, its text, without document numbers, is sent to an AI service, which may use it to improve its products.'**
  String get settingsPrivacyBody;

  /// No description provided for @addSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to Renewly'**
  String get addSheetTitle;

  /// No description provided for @addSheetScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a document or receipt'**
  String get addSheetScan;

  /// No description provided for @addSheetSubscription.
  ///
  /// In en, this message translates to:
  /// **'Add a subscription'**
  String get addSheetSubscription;

  /// No description provided for @addSheetSubscriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Netflix, gym, app plans…'**
  String get addSheetSubscriptionHint;

  /// No description provided for @addSheetManual.
  ///
  /// In en, this message translates to:
  /// **'Add manually'**
  String get addSheetManual;

  /// No description provided for @addSheetImport.
  ///
  /// In en, this message translates to:
  /// **'Import from photos'**
  String get addSheetImport;

  /// No description provided for @subPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Add subscription'**
  String get subPickTitle;

  /// No description provided for @subPickSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search services'**
  String get subPickSearchHint;

  /// No description provided for @subPickPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get subPickPopular;

  /// No description provided for @subPickNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching service. Add it as a custom subscription.'**
  String get subPickNoMatch;

  /// No description provided for @subPickCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom subscription'**
  String get subPickCustom;

  /// No description provided for @subFormCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'New subscription'**
  String get subFormCustomTitle;

  /// No description provided for @subFormName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get subFormName;

  /// No description provided for @subFormNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Gym membership'**
  String get subFormNameHint;

  /// No description provided for @subFormNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter a name (up to 80 characters).'**
  String get subFormNameError;

  /// No description provided for @subFormAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get subFormAmount;

  /// No description provided for @subFormAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount, e.g. 56.00.'**
  String get subFormAmountError;

  /// No description provided for @subFormCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get subFormCurrency;

  /// No description provided for @subFormBillingCycle.
  ///
  /// In en, this message translates to:
  /// **'Billing cycle'**
  String get subFormBillingCycle;

  /// No description provided for @cycleWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get cycleWeekly;

  /// No description provided for @cycleMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get cycleMonthly;

  /// No description provided for @cycleYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get cycleYearly;

  /// No description provided for @cycleCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get cycleCustom;

  /// No description provided for @subFormCycleDays.
  ///
  /// In en, this message translates to:
  /// **'Renews every'**
  String get subFormCycleDays;

  /// No description provided for @subFormCycleDaysSuffix.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get subFormCycleDaysSuffix;

  /// No description provided for @subFormCycleDaysError.
  ///
  /// In en, this message translates to:
  /// **'Enter a number of days from 1 to 3650.'**
  String get subFormCycleDaysError;

  /// No description provided for @subFormNextRenewal.
  ///
  /// In en, this message translates to:
  /// **'Next renewal'**
  String get subFormNextRenewal;

  /// No description provided for @subFormSubscribedVia.
  ///
  /// In en, this message translates to:
  /// **'Subscribed via'**
  String get subFormSubscribedVia;

  /// No description provided for @viaAppStore.
  ///
  /// In en, this message translates to:
  /// **'App Store'**
  String get viaAppStore;

  /// No description provided for @viaPlayStore.
  ///
  /// In en, this message translates to:
  /// **'Play Store'**
  String get viaPlayStore;

  /// No description provided for @viaWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get viaWebsite;

  /// No description provided for @viaOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get viaOther;

  /// No description provided for @subFormPaidWith.
  ///
  /// In en, this message translates to:
  /// **'Paid with (optional)'**
  String get subFormPaidWith;

  /// No description provided for @subFormPaidWithHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Visa ending 4821'**
  String get subFormPaidWithHint;

  /// Helper under the payment label field. Card numbers are never stored.
  ///
  /// In en, this message translates to:
  /// **'A label only. Never enter a full card number.'**
  String get subFormPaidWithHelper;

  /// No description provided for @subFormPaidWithError.
  ///
  /// In en, this message translates to:
  /// **'This looks like a card number. Use a label such as \"Visa ending 4821\".'**
  String get subFormPaidWithError;

  /// No description provided for @subFormFreeTrial.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get subFormFreeTrial;

  /// No description provided for @subFormTrialEnds.
  ///
  /// In en, this message translates to:
  /// **'Trial ends'**
  String get subFormTrialEnds;

  /// No description provided for @subFormTrialEndsError.
  ///
  /// In en, this message translates to:
  /// **'Pick the date the trial ends.'**
  String get subFormTrialEndsError;

  /// No description provided for @subFormPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get subFormPickDate;

  /// No description provided for @subFormRemindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get subFormRemindMe;

  /// No description provided for @subFormRemindRenewal.
  ///
  /// In en, this message translates to:
  /// **'Before it renews'**
  String get subFormRemindRenewal;

  /// No description provided for @subFormRemindTrial.
  ///
  /// In en, this message translates to:
  /// **'Before the trial ends'**
  String get subFormRemindTrial;

  /// Reminder offset choice.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day before} other{{days} days before}}'**
  String daysBefore(int days);

  /// Snackbar after saving a subscription.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String subFormSaved(String name);

  /// No description provided for @subFormSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Please try again.'**
  String get subFormSaveError;

  /// No description provided for @subFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit subscription'**
  String get subFormEditTitle;

  /// Snackbar after saving changes to a subscription.
  ///
  /// In en, this message translates to:
  /// **'{name} updated'**
  String subFormUpdated(String name);

  /// No description provided for @subDetailEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get subDetailEdit;

  /// Android notification channel name.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Before something renews, a trial ends or a document expires'**
  String get reminderChannelDescription;

  /// Notification body for an upcoming subscription renewal.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Renews today} =1{Renews tomorrow} other{Renews in {days} days}}'**
  String reminderRenewalBody(int days);

  /// Notification body before a free trial ends.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Free trial ends today} =1{Free trial ends tomorrow} other{Free trial ends in {days} days}}'**
  String reminderTrialBody(int days);

  /// Notification body before a document expires.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Expires today} =1{Expires tomorrow} other{Expires in {days} days}}'**
  String reminderExpiryBody(int days);

  /// Label under the number of days in the ring.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{due today} =1{day left} other{days left}}'**
  String subDetailDaysLeft(int days);

  /// Ring label when the date has passed.
  ///
  /// In en, this message translates to:
  /// **'overdue'**
  String get subDetailOverdue;

  /// Screen reader text for the ring.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Due today} =1{1 day left} other{{days} days left}}'**
  String subDetailRingSemantics(int days);

  /// Price of a weekly plan.
  ///
  /// In en, this message translates to:
  /// **'{amount} / week'**
  String subDetailPerWeek(String amount);

  /// Price of a monthly plan.
  ///
  /// In en, this message translates to:
  /// **'{amount} / month'**
  String subDetailPerMonth(String amount);

  /// Price of a yearly plan, or the yearly equivalent.
  ///
  /// In en, this message translates to:
  /// **'{amount} / year'**
  String subDetailPerYear(String amount);

  /// Price of a custom cycle.
  ///
  /// In en, this message translates to:
  /// **'{amount} every {days} days'**
  String subDetailPerDays(String amount, int days);

  /// When the next renewal is.
  ///
  /// In en, this message translates to:
  /// **'renews {date}'**
  String subDetailRenewsOn(String date);

  /// When the free trial ends.
  ///
  /// In en, this message translates to:
  /// **'free trial ends {date}'**
  String subDetailTrialEndsOn(String date);

  /// Row label: when the subscription started.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get subDetailStarted;

  /// Row label: the payment label, such as Visa ending 4821.
  ///
  /// In en, this message translates to:
  /// **'Paid with'**
  String get subDetailPaidWith;

  /// Row label: the reminder offset.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get subDetailReminder;

  /// Row value when there is nothing to show.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get subDetailNotSet;

  /// Title of the cancel card.
  ///
  /// In en, this message translates to:
  /// **'How to cancel'**
  String get subDetailHowToCancel;

  /// Cancel steps for an App Store subscription.
  ///
  /// In en, this message translates to:
  /// **'On your iPhone: Settings → your name → Subscriptions → {name} → Cancel Subscription.'**
  String subDetailCancelAppStore(String name);

  /// Cancel steps for a Play Store subscription.
  ///
  /// In en, this message translates to:
  /// **'On your Android phone: Play Store → your profile → Payments & subscriptions → Subscriptions → {name} → Cancel subscription.'**
  String subDetailCancelPlayStore(String name);

  /// Cancel steps for a subscription bought on the service's website.
  ///
  /// In en, this message translates to:
  /// **'Sign in to {name} on its website and cancel from your account page.'**
  String subDetailCancelWebsite(String name);

  /// Cancel steps when we don't know where it was bought.
  ///
  /// In en, this message translates to:
  /// **'Cancel it wherever you signed up for {name}.'**
  String subDetailCancelOther(String name);

  /// Button that opens the cancel page in the browser.
  ///
  /// In en, this message translates to:
  /// **'Open cancel page'**
  String get subDetailOpenCancelPage;

  /// Shown when the cancel page can't be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the page'**
  String get subDetailOpenFailed;

  /// Button that archives the subscription.
  ///
  /// In en, this message translates to:
  /// **'Mark as cancelled'**
  String get subDetailMarkCancelled;

  /// Confirmation dialog title.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as cancelled?'**
  String subDetailConfirmTitle(String name);

  /// Confirmation dialog text.
  ///
  /// In en, this message translates to:
  /// **'It leaves Home and its reminders stop. This doesn\'t cancel it with {name}: do that first.'**
  String subDetailConfirmBody(String name);

  /// Dialog button that closes without changes.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get subDetailKeep;

  /// Shown after marking a subscription as cancelled.
  ///
  /// In en, this message translates to:
  /// **'{name} marked as cancelled'**
  String subDetailMarkedCancelled(String name);

  /// Shown when marking as cancelled fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get subDetailMarkFailed;

  /// Shown instead of the button on a cancelled subscription.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get subDetailCancelled;

  /// Shown when the subscription was deleted.
  ///
  /// In en, this message translates to:
  /// **'This subscription no longer exists.'**
  String get subDetailNotFound;

  /// Shown when loading fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this subscription.'**
  String get subDetailError;

  /// Bottom navigation tab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom navigation tab.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get navSubscriptions;

  /// Title of the Subscriptions tab (s-subs).
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get subsTitle;

  /// Tooltip of the + button on s-subs.
  ///
  /// In en, this message translates to:
  /// **'Add subscription'**
  String get subsAdd;

  /// Heading of the totals card on s-subs.
  ///
  /// In en, this message translates to:
  /// **'You spend'**
  String get subsYouSpend;

  /// Note under the totals when there are free trials.
  ///
  /// In en, this message translates to:
  /// **'Free trials aren\'t counted until they end.'**
  String get subsTrialsNotCounted;

  /// Sort option.
  ///
  /// In en, this message translates to:
  /// **'Next renewal'**
  String get subsSortNextRenewal;

  /// Sort option: highest monthly cost first.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get subsSortCost;

  /// Sort option: A to Z.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get subsSortName;

  /// Marks a subscription in its free trial.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get subsTrial;

  /// When a free trial ends, on a row.
  ///
  /// In en, this message translates to:
  /// **'Trial ends {date}'**
  String subsTrialEnds(String date);

  /// Section of cancelled subscriptions.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get subsArchived;

  /// Status of an archived subscription.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get subsCancelled;

  /// Shown when every subscription is cancelled.
  ///
  /// In en, this message translates to:
  /// **'No active subscriptions.'**
  String get subsNoActive;

  /// Empty state title.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions yet'**
  String get subsEmptyTitle;

  /// Empty state message.
  ///
  /// In en, this message translates to:
  /// **'Add one to see what you spend each month and when it renews.'**
  String get subsEmptyMessage;

  /// Shown when loading fails.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading your subscriptions.'**
  String get subsError;

  /// Bottom tab: documents grouped by category.
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get navVault;

  /// Under "Add manually" in the add sheet.
  ///
  /// In en, this message translates to:
  /// **'Documents, warranties and receipts'**
  String get addSheetManualHint;

  /// Document category.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get catIdentity;

  /// Document category.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get catVehicle;

  /// Document category.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get catInsurance;

  /// Document category.
  ///
  /// In en, this message translates to:
  /// **'Warranties & receipts'**
  String get catWarranty;

  /// Document category.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get catHome;

  /// Document category.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// Document category.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// Title of the document form when adding.
  ///
  /// In en, this message translates to:
  /// **'New document'**
  String get docFormNewTitle;

  /// Title of the document form when editing.
  ///
  /// In en, this message translates to:
  /// **'Edit document'**
  String get docFormEditTitle;

  /// Document name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get docFormName;

  /// Hint in the name field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Passport'**
  String get docFormNameHint;

  /// Shown when the name is missing or too long.
  ///
  /// In en, this message translates to:
  /// **'Enter a name (up to 120 characters).'**
  String get docFormNameError;

  /// Issue date field.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get docFormIssued;

  /// Expiry date field.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get docFormExpires;

  /// Date field with no date.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get docFormNoDate;

  /// Tooltip of the button that removes a date.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get docFormClearDate;

  /// Shown when the issue date is after the expiry date.
  ///
  /// In en, this message translates to:
  /// **'The issue date must be on or before the expiry date.'**
  String get docFormDateError;

  /// Where the physical original is kept.
  ///
  /// In en, this message translates to:
  /// **'Original kept in'**
  String get docFormOriginal;

  /// Hint in the original location field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bedroom drawer'**
  String get docFormOriginalHint;

  /// Notes field.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get docFormNotes;

  /// Privacy reminder under the notes field.
  ///
  /// In en, this message translates to:
  /// **'Don\'t add document or ID numbers.'**
  String get docFormNotesHelper;

  /// Label above the reminder chips.
  ///
  /// In en, this message translates to:
  /// **'Remind me before it expires'**
  String get docFormRemindMe;

  /// Shown instead of the reminder chips when there is no expiry date.
  ///
  /// In en, this message translates to:
  /// **'Add an expiry date to get reminders.'**
  String get docFormRemindNeedsDate;

  /// Snackbar after adding a document.
  ///
  /// In en, this message translates to:
  /// **'{title} saved'**
  String docFormSaved(String title);

  /// Snackbar after editing a document.
  ///
  /// In en, this message translates to:
  /// **'{title} updated'**
  String docFormUpdated(String title);

  /// Shown when saving fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get docFormSaveError;

  /// App bar action on the document detail screen.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get docDetailEdit;

  /// Expiry line on the document detail screen.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String docDetailExpires(String date);

  /// Expiry line for an expired document.
  ///
  /// In en, this message translates to:
  /// **'Expired {date}'**
  String docDetailExpired(String date);

  /// Shown when the document has no expiry date.
  ///
  /// In en, this message translates to:
  /// **'No expiry date'**
  String get docDetailNoExpiry;

  /// Detail row label.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get docDetailCategory;

  /// Detail row label.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get docDetailReminders;

  /// Reminder offsets, e.g. "60, 30, 7 days before".
  ///
  /// In en, this message translates to:
  /// **'{days} days before'**
  String docDetailRemindersValue(String days);

  /// Detail row value when nothing is set.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get docDetailNone;

  /// Button that asks for the new expiry date.
  ///
  /// In en, this message translates to:
  /// **'Mark as renewed'**
  String get docDetailMarkRenewed;

  /// Title of the date picker after renewing.
  ///
  /// In en, this message translates to:
  /// **'New expiry date'**
  String get docDetailNewExpiry;

  /// Snackbar after marking a document as renewed.
  ///
  /// In en, this message translates to:
  /// **'{title} now expires {date}'**
  String docDetailRenewed(String title, String date);

  /// Shown when marking as renewed fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update. Try again.'**
  String get docDetailRenewFailed;

  /// Button that deletes the document.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get docDetailDelete;

  /// Delete confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete {title}?'**
  String docDetailDeleteTitle(String title);

  /// Delete confirmation body.
  ///
  /// In en, this message translates to:
  /// **'It\'s removed from Renewly on all your devices and its reminders stop.'**
  String get docDetailDeleteBody;

  /// Generic cancel button.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Snackbar after deleting a document.
  ///
  /// In en, this message translates to:
  /// **'{title} deleted'**
  String docDetailDeleted(String title);

  /// Shown when deleting fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete. Try again.'**
  String get docDetailDeleteFailed;

  /// Shown when the document was deleted.
  ///
  /// In en, this message translates to:
  /// **'This document no longer exists.'**
  String get docDetailNotFound;

  /// Shown when loading fails.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading this document.'**
  String get docDetailError;

  /// Vault tab title.
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get vaultTitle;

  /// Tooltip of the search button.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get vaultSearch;

  /// Tooltip of the add button on the Vault.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get vaultAdd;

  /// Number of documents in a category.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document} other{{count} documents}}'**
  String vaultCount(int count);

  /// Row text for a document without an expiry date.
  ///
  /// In en, this message translates to:
  /// **'No expiry'**
  String get vaultNoExpiry;

  /// Empty state title.
  ///
  /// In en, this message translates to:
  /// **'Your vault is empty'**
  String get vaultEmptyTitle;

  /// Empty state message.
  ///
  /// In en, this message translates to:
  /// **'Add passports, insurance, warranties and receipts to keep their dates and where the originals are.'**
  String get vaultEmptyMessage;

  /// Shown when loading fails.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading your documents.'**
  String get vaultError;

  /// Hint in the search field.
  ///
  /// In en, this message translates to:
  /// **'Search names, notes, categories and scans'**
  String get searchHint;

  /// Search filter chip.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get searchAll;

  /// Search filter chip.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get searchDocuments;

  /// Search filter chip.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get searchSubscriptions;

  /// Search filter chip, and the badge on an expired document.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get searchExpired;

  /// Number of search results.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{1 result} other{{count} results}}'**
  String searchResults(int count);

  /// Shown before anything is typed.
  ///
  /// In en, this message translates to:
  /// **'Search everything you keep in Renewly. It all stays on this phone.'**
  String get searchPrompt;

  /// Kind shown under a subscription result.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get searchSubscription;

  /// Shown when loading fails.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while searching.'**
  String get searchError;

  /// Under "Scan a document or receipt" in the add sheet.
  ///
  /// In en, this message translates to:
  /// **'Keeps a photo of it on this phone'**
  String get addSheetScanHint;

  /// Under "Import from photos" in the add sheet.
  ///
  /// In en, this message translates to:
  /// **'Use a photo you already took'**
  String get addSheetImportHint;

  /// Title of the document form after a scan.
  ///
  /// In en, this message translates to:
  /// **'Check details'**
  String get docFormScanTitle;

  /// App bar action on the form after a scan: drops the scan and keeps the form.
  ///
  /// In en, this message translates to:
  /// **'Skip scan'**
  String get docFormSkipScan;

  /// Snackbar when the document scanner fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the scanner. You can fill in the details by hand.'**
  String get docFormScanFailed;

  /// Snackbar when camera access was refused.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Turn it on in Settings to scan, or fill in the details by hand.'**
  String get docFormScanPermission;

  /// Screen reader label of the scan on the document detail screen.
  ///
  /// In en, this message translates to:
  /// **'Document image, {count, plural, =1{1 page} other{{count} pages}}. Opens full screen.'**
  String docDetailImage(int count);

  /// Badge on the scan when it has several pages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String docDetailPageCount(int count);

  /// Title of the full-screen scan viewer, and label of each page thumbnail.
  ///
  /// In en, this message translates to:
  /// **'Page {number} of {count}'**
  String scanPageLabel(int number, int count);

  /// Full-screen scan viewer: loading failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this scan.'**
  String get scanPagesError;

  /// Shown in place of a scanned page whose image can't be read.
  ///
  /// In en, this message translates to:
  /// **'This page can\'t be shown.'**
  String get scanPageMissing;

  /// Search found nothing for what was typed.
  ///
  /// In en, this message translates to:
  /// **'No matches for “{query}”'**
  String searchNoMatch(String query);

  /// Under searchNoMatch with the All chip selected.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or try a name, a note, a category or a word on a scan.'**
  String get searchNoMatchHint;

  /// Under searchNoMatch when a chip narrows the search.
  ///
  /// In en, this message translates to:
  /// **'Searching “{filter}” only. It may be somewhere else.'**
  String searchNoMatchInFilter(String filter);

  /// Button that switches search back to the All chip.
  ///
  /// In en, this message translates to:
  /// **'Search everything'**
  String get searchEverything;

  /// Documents chip with nothing typed and no documents.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get searchNoDocuments;

  /// Under searchNoDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents you add show up here.'**
  String get searchNoDocumentsHint;

  /// Subscriptions chip with nothing typed and no subscriptions.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions yet'**
  String get searchNoSubscriptions;

  /// Under searchNoSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions you add show up here.'**
  String get searchNoSubscriptionsHint;

  /// Expired chip with nothing typed and nothing expired.
  ///
  /// In en, this message translates to:
  /// **'Nothing has expired'**
  String get searchNothingExpired;

  /// Under searchNothingExpired.
  ///
  /// In en, this message translates to:
  /// **'Everything you keep in Renewly is still valid.'**
  String get searchNothingExpiredHint;

  /// Subtitle of a search result that matched only the text read from the document's scan.
  ///
  /// In en, this message translates to:
  /// **'{category} · Found on the scan'**
  String searchFoundOnScan(String category);

  /// Search screen before anything is typed. Above searchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search Renewly'**
  String get searchPromptTitle;

  /// Banner on the form while the scan's text is read on the device.
  ///
  /// In en, this message translates to:
  /// **'Reading your scan…'**
  String get docFormReading;

  /// Banner title when some fields were filled in from the scan.
  ///
  /// In en, this message translates to:
  /// **'We read these from your scan'**
  String get docFormReadTitle;

  /// Under docFormReadTitle.
  ///
  /// In en, this message translates to:
  /// **'Please check them before saving. Your scan stays on this phone.'**
  String get docFormReadBody;

  /// Banner title when nothing could be read from the scan.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t read the details'**
  String get docFormNotReadTitle;

  /// Under docFormNotReadTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill them in below. Your scan stays on this phone.'**
  String get docFormNotReadBody;

  /// Under a field filled in from the scan, until the user changes it.
  ///
  /// In en, this message translates to:
  /// **'From your scan'**
  String get docFormFromScan;

  /// Under an empty field the scan couldn't fill in.
  ///
  /// In en, this message translates to:
  /// **'Not found on the scan'**
  String get docFormNotFound;

  /// Under a field filled in by AI reading, until the user changes it.
  ///
  /// In en, this message translates to:
  /// **'Filled in by AI'**
  String get docFormFromAi;

  /// Button on the scan form that asks AI to read the scan's text.
  ///
  /// In en, this message translates to:
  /// **'Improve with AI'**
  String get docFormAiAction;

  /// Beside docFormAiAction, before the user asks. Says what is sent and to whom (ADR 0003).
  ///
  /// In en, this message translates to:
  /// **'Sends the scan\'s text, without document numbers, to an AI service. The image stays on this phone. The service may use the text to improve its products.'**
  String get docFormAiNote;

  /// While AI reading runs. The form stays editable.
  ///
  /// In en, this message translates to:
  /// **'Reading with AI…'**
  String get docFormAiReading;

  /// After AI reading filled in at least one field.
  ///
  /// In en, this message translates to:
  /// **'AI filled in what it found. Please check before saving.'**
  String get docFormAiFilled;

  /// After AI reading found nothing new.
  ///
  /// In en, this message translates to:
  /// **'AI didn\'t find anything more to fill in.'**
  String get docFormAiNothing;

  /// AI reading refused: the account's daily allowance is used up.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used today\'s AI readings. Try again tomorrow.'**
  String get docFormAiLimited;

  /// AI reading failed because the phone is offline. The button stays.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again when you\'re online.'**
  String get docFormAiOffline;

  /// AI reading failed for another reason. The button stays.
  ///
  /// In en, this message translates to:
  /// **'AI reading didn\'t work this time. Try again.'**
  String get docFormAiFailed;

  /// Suggested document name when a scan looks like a passport.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get kindPassport;

  /// Suggested document name for an Emirates ID card.
  ///
  /// In en, this message translates to:
  /// **'Emirates ID'**
  String get kindEmiratesId;

  /// Suggested document name for a national identity card.
  ///
  /// In en, this message translates to:
  /// **'ID card'**
  String get kindNationalId;

  /// Suggested document name for a driving licence.
  ///
  /// In en, this message translates to:
  /// **'Driving licence'**
  String get kindDrivingLicence;

  /// Suggested document name for a residence permit.
  ///
  /// In en, this message translates to:
  /// **'Residence permit'**
  String get kindResidencePermit;

  /// Suggested document name for a visa.
  ///
  /// In en, this message translates to:
  /// **'Visa'**
  String get kindVisa;

  /// Suggested document name for a vehicle registration card.
  ///
  /// In en, this message translates to:
  /// **'Vehicle registration'**
  String get kindVehicleRegistration;

  /// Suggested document name for an insurance policy.
  ///
  /// In en, this message translates to:
  /// **'Insurance policy'**
  String get kindInsurancePolicy;

  /// Suggested document name for a health or medical card.
  ///
  /// In en, this message translates to:
  /// **'Health card'**
  String get kindHealthCard;

  /// Suggested document name for a warranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get kindWarranty;

  /// Suggested document name for a receipt or invoice.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get kindReceipt;

  /// Suggested document name for a tenancy contract.
  ///
  /// In en, this message translates to:
  /// **'Tenancy contract'**
  String get kindTenancyContract;

  /// Backup row subtitle. {time} is settingsSyncedTimeToday or settingsSyncedDate.
  ///
  /// In en, this message translates to:
  /// **'Last backup {time}'**
  String settingsBackupLast(String time);

  /// Backup row subtitle before the first backup.
  ///
  /// In en, this message translates to:
  /// **'Once a day while you use the app. Not backed up yet.'**
  String get settingsBackupNever;

  /// Backup row subtitle while a backup runs.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get settingsBackingUp;

  /// Backup row subtitle while a restore runs.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get settingsRestoring;

  /// Backup row subtitle when signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign in to back up to your own cloud.'**
  String get settingsBackupSignIn;

  /// Backup row subtitle where there is no cloud to back up to.
  ///
  /// In en, this message translates to:
  /// **'Not available on this device.'**
  String get settingsBackupUnsupported;

  /// Row that starts a backup straight away.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get settingsBackupNow;

  /// Row that replaces this phone's data with the backup.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get settingsRestore;

  /// Snackbar after a backup.
  ///
  /// In en, this message translates to:
  /// **'Backed up {items} documents and {subscriptions} subscriptions.'**
  String settingsBackupDone(String items, String subscriptions);

  /// Restore confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Restore your backup?'**
  String get settingsRestoreTitle;

  /// Restore confirmation text.
  ///
  /// In en, this message translates to:
  /// **'Your backup from {date} replaces the documents, subscriptions, settings and scans on this phone. Anything you synced since then comes back with the next sync.'**
  String settingsRestoreBody(String date);

  /// Confirms the restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get settingsRestoreAction;

  /// Snackbar after a restore.
  ///
  /// In en, this message translates to:
  /// **'Restored {items} documents and {subscriptions} subscriptions.'**
  String settingsRestoreDone(String items, String subscriptions);

  /// No backup in the user's cloud.
  ///
  /// In en, this message translates to:
  /// **'There\'s no backup to restore yet.'**
  String get backupNoBackup;

  /// Backup needs an account.
  ///
  /// In en, this message translates to:
  /// **'Sign in to back up.'**
  String get backupNotSignedIn;

  /// iCloud Drive is off or the phone has no iCloud account.
  ///
  /// In en, this message translates to:
  /// **'Turn on iCloud Drive for Renewly in the Settings app, then try again.'**
  String get backupICloudUnavailable;

  /// Android without Google Play services.
  ///
  /// In en, this message translates to:
  /// **'Google Drive isn\'t available on this phone.'**
  String get backupDriveUnavailable;

  /// The user declined Google's consent screen.
  ///
  /// In en, this message translates to:
  /// **'Renewly needs your permission to use its own folder in your Google Drive.'**
  String get backupNotAuthorized;

  /// Backup or restore needs the internet.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again when you\'re online.'**
  String get backupOffline;

  /// The backup file is damaged.
  ///
  /// In en, this message translates to:
  /// **'This backup can\'t be read.'**
  String get backupUnreadable;

  /// Backup from a newer app version.
  ///
  /// In en, this message translates to:
  /// **'This backup is from a newer version of Renewly. Update the app to restore it.'**
  String get backupTooNew;

  /// Any other backup failure.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t finish. Please try again.'**
  String get backupFailed;

  /// Settings → Family sharing subtitle when not in a family.
  ///
  /// In en, this message translates to:
  /// **'Share with up to 5 people'**
  String get settingsFamilyHint;

  /// Settings → Family sharing subtitle: the family's name and size.
  ///
  /// In en, this message translates to:
  /// **'{name} · {count, plural, =1{1 member} other{{count} members}}'**
  String settingsFamilySummary(String name, int count);

  /// Settings → Family sharing subtitle when signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign in to share with your family'**
  String get settingsFamilySignedOut;

  /// Title of the Family screen (s-family).
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get familyTitle;

  /// Family screen heading when not in a family.
  ///
  /// In en, this message translates to:
  /// **'Share with your family'**
  String get familyEmptyTitle;

  /// Family screen explainer when not in a family.
  ///
  /// In en, this message translates to:
  /// **'Share the documents and subscriptions you choose with up to 5 people. Nothing is shared until you turn on Share with family on an item.'**
  String get familyEmptyBody;

  /// Button: start a family, and the title of its sheet.
  ///
  /// In en, this message translates to:
  /// **'Create a family'**
  String get familyCreate;

  /// Button: open Join a family.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get familyJoinWithCode;

  /// Family card: members so far out of the limit.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} members'**
  String familyMemberCount(int count, int max);

  /// Family card: how many items the user shares.
  ///
  /// In en, this message translates to:
  /// **'you share {count, plural, =0{nothing yet} =1{1 item} other{{count} items}}'**
  String familyYouShare(int count);

  /// Family card, after familyYouShare: how many items the others share.
  ///
  /// In en, this message translates to:
  /// **'they share {count, plural, =0{nothing yet} =1{1} other{{count}}}'**
  String familyTheyShare(int count);

  /// Family screen section header.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get familyMembers;

  /// The user's own row in the member list.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String familyYou(String name);

  /// Member row: this member owns the family.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get familyOwner;

  /// Member row: when they joined.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String familyJoined(String date);

  /// Member row: how many items they share.
  ///
  /// In en, this message translates to:
  /// **'shares {count, plural, =0{nothing yet} =1{1 item} other{{count} items}}'**
  String familyMemberShares(int count);

  /// Tooltip of the owner's menu button on a member row.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String familyMemberOptions(String name);

  /// Owner's menu on a member, and the confirm button.
  ///
  /// In en, this message translates to:
  /// **'Remove from family'**
  String get familyRemove;

  /// Confirm dialog title.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String familyRemoveTitle(String name);

  /// Confirm dialog text.
  ///
  /// In en, this message translates to:
  /// **'{name} will stop seeing what the family shares, and the family will stop seeing what {name} shares.'**
  String familyRemoveBody(String name);

  /// Button on the Family screen and title of s-family-invite.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get familyInvite;

  /// Button and confirm button.
  ///
  /// In en, this message translates to:
  /// **'Leave family'**
  String get familyLeave;

  /// Confirm dialog title.
  ///
  /// In en, this message translates to:
  /// **'Leave the family?'**
  String get familyLeaveTitle;

  /// Confirm dialog text; names like "Sara and Adam".
  ///
  /// In en, this message translates to:
  /// **'You\'ll stop seeing what {names} share, and they\'ll stop seeing what you share. Your items stay on this phone and stop being shared.'**
  String familyLeaveBody(String names);

  /// Confirm dialog text when the user is the only member.
  ///
  /// In en, this message translates to:
  /// **'The family will be deleted. Your items stay on this phone and stop being shared.'**
  String get familyLeaveBodyAlone;

  /// Joins the last two names in a list: "Sara and Adam".
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String familyAnd(String first, String last);

  /// Create a family: field label.
  ///
  /// In en, this message translates to:
  /// **'Family name'**
  String get familyNameLabel;

  /// Create a family: example in the empty field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Home, or The Smiths'**
  String get familyNameHint;

  /// Create a family: error when the name is empty.
  ///
  /// In en, this message translates to:
  /// **'Give the family a name'**
  String get familyNameRequired;

  /// Create and join: field label for the name the family sees.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get familyYourName;

  /// Help under the Your name field.
  ///
  /// In en, this message translates to:
  /// **'What your family sees, as in \"Shared by Sara\"'**
  String get familyYourNameHelp;

  /// Error when Your name is empty.
  ///
  /// In en, this message translates to:
  /// **'Add the name your family will see'**
  String get familyYourNameRequired;

  /// Create a family sheet: confirm button.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get familyCreateAction;

  /// Invite screen explainer.
  ///
  /// In en, this message translates to:
  /// **'Send this code to someone you trust. They enter it in Renewly → Settings → Family sharing → Join with a code.'**
  String get familyInviteBody;

  /// Under the invite code.
  ///
  /// In en, this message translates to:
  /// **'Works once · expires {date}'**
  String familyInviteExpiry(String date);

  /// Invite screen: opens the share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share code'**
  String get familyInviteShare;

  /// Invite screen: cancels the code.
  ///
  /// In en, this message translates to:
  /// **'Cancel this code'**
  String get familyInviteCancel;

  /// Text sent through the share sheet with an invite code.
  ///
  /// In en, this message translates to:
  /// **'Join my family on Renewly. Open Settings → Family sharing → Join with a code and enter {code}. It works once and expires in 7 days.'**
  String familyInviteMessage(String code);

  /// Privacy note heading on the invite and join screens.
  ///
  /// In en, this message translates to:
  /// **'Only what you choose'**
  String get familyPrivacyTitle;

  /// Privacy note text.
  ///
  /// In en, this message translates to:
  /// **'Your family sees only the items you turn on Share with family for, and can\'t change them. Scans stay on the phone that took them.'**
  String get familyPrivacyBody;

  /// Title of s-family-join.
  ///
  /// In en, this message translates to:
  /// **'Join a family'**
  String get familyJoinTitle;

  /// Join screen: code field label.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get familyCodeLabel;

  /// Join screen: the family a valid code belongs to.
  ///
  /// In en, this message translates to:
  /// **'Joining {name}'**
  String familyJoining(String name);

  /// Join screen text; names like "Sufyan, Sara and Adam".
  ///
  /// In en, this message translates to:
  /// **'You\'ll see what {names} share. They\'ll see only the items you choose to share, and can\'t change them. Your scans stay on this phone.'**
  String familyJoinBody(String names);

  /// Join screen: confirm button.
  ///
  /// In en, this message translates to:
  /// **'Join family'**
  String get familyJoinAction;

  /// Join screen: leave without joining.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get familyNotNow;

  /// Family error.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Try again when you\'re connected.'**
  String get familyProblemOffline;

  /// Family error.
  ///
  /// In en, this message translates to:
  /// **'That code is wrong or has expired.'**
  String get familyProblemInvite;

  /// Family error.
  ///
  /// In en, this message translates to:
  /// **'That family already has 6 members.'**
  String get familyProblemFull;

  /// Family error.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in a family. Leave it first.'**
  String get familyProblemAlreadyIn;

  /// Family error.
  ///
  /// In en, this message translates to:
  /// **'Only the family\'s owner can do that.'**
  String get familyProblemNotOwner;

  /// Family error.
  ///
  /// In en, this message translates to:
  /// **'Sign in to share with your family.'**
  String get familyProblemSignedOut;

  /// Family error.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again.'**
  String get familyProblemFailed;

  /// Button: retry loading the invite code.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get familyTryAgain;

  /// Compact monthly cost on a currency chip in the You spend card.
  ///
  /// In en, this message translates to:
  /// **'{amount} / mo'**
  String subsPerMonthShort(String amount);

  /// Chip in the You spend card when more currencies don't fit.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String subsMoreCurrencies(int count);

  /// Title of the sheet listing totals per currency.
  ///
  /// In en, this message translates to:
  /// **'Spend by currency'**
  String get subsSpendByCurrency;

  /// Semantic hint on the You spend card: opens the sheet with all currencies.
  ///
  /// In en, this message translates to:
  /// **'Show spending in every currency'**
  String get subsSpendShowAll;

  /// Note in the Spend by currency sheet.
  ///
  /// In en, this message translates to:
  /// **'Each currency is totalled on its own: Renewly doesn\'t convert between them.'**
  String get subsNotConverted;

  /// Example in the empty Your name field.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get familyYourNameHint;

  /// Label on the search result that best matches what was typed (#98).
  ///
  /// In en, this message translates to:
  /// **'Best match'**
  String get searchBestMatch;

  /// Home greeting with the user's family display name, e.g. 'Good evening, Sara'.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String homeGreetingNamed(String greeting, String name);

  /// Tooltip of the search icon at the top of Home.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get homeSearch;

  /// Screen reader label of a day in the Home week strip.
  ///
  /// In en, this message translates to:
  /// **'{date}: {count, plural, =0{nothing due} =1{1 thing due} other{{count} things due}}'**
  String homeWeekDayDue(String date, int count);

  /// Home list when the day picked in the week strip has nothing due.
  ///
  /// In en, this message translates to:
  /// **'Nothing due that day.'**
  String get homeDayEmpty;

  /// Clears the day picked in the Home week strip.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get homeShowAll;

  /// Switch on forms and detail screens (ADR 0004).
  ///
  /// In en, this message translates to:
  /// **'Share with family'**
  String get shareWithFamily;

  /// Under the Share with family switch for a document.
  ///
  /// In en, this message translates to:
  /// **'Your family will see this document and get its reminders. The scan stays on this phone.'**
  String get shareDocumentHint;

  /// Under the Share with family switch for a subscription.
  ///
  /// In en, this message translates to:
  /// **'Your family will see this subscription and get its reminders.'**
  String get shareSubscriptionHint;

  /// On a shared item's detail screen and as the shared mark's label.
  ///
  /// In en, this message translates to:
  /// **'Shared by {name}'**
  String sharedBy(String name);

  /// Shared document's detail: the scan isn't on this phone.
  ///
  /// In en, this message translates to:
  /// **'Scan on {name}\'s phone'**
  String sharedScanOnPhone(String name);

  /// Shared item's detail: why there are no edit actions.
  ///
  /// In en, this message translates to:
  /// **'Only {name} can change this.'**
  String sharedReadOnly(String name);

  /// Stands in for the owner's name when it isn't known yet.
  ///
  /// In en, this message translates to:
  /// **'a family member'**
  String get sharedSomeone;

  /// Snackbar when the share switch couldn't be saved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change sharing. Try again.'**
  String get shareSaveFailed;

  /// Settings → Reminders switch for what the family shares.
  ///
  /// In en, this message translates to:
  /// **'Shared by family'**
  String get settingsSharedReminders;

  /// Subtitle of the Shared by family switch.
  ///
  /// In en, this message translates to:
  /// **'Reminders for what your family shares'**
  String get settingsSharedRemindersHint;

  /// Label of the document category picker on the document form.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get docFormCategory;

  /// Label of the document type picker (ADR 0005), and title of its sheet.
  ///
  /// In en, this message translates to:
  /// **'Document type'**
  String get docFormDocType;

  /// Shown in the document type field while no type is picked.
  ///
  /// In en, this message translates to:
  /// **'Optional. Helps remind you in time'**
  String get docFormDocTypeHint;

  /// A document type saved by a newer version of the app, which this one doesn't know.
  ///
  /// In en, this message translates to:
  /// **'Other type'**
  String get docTypeUnknown;

  /// First choice in the document type sheet: the document has no type.
  ///
  /// In en, this message translates to:
  /// **'No type'**
  String get docTypeNone;

  /// Hint of the search field in the document type sheet.
  ///
  /// In en, this message translates to:
  /// **'Search types'**
  String get docTypeSearch;

  /// Shown in the document type sheet when the search finds nothing.
  ///
  /// In en, this message translates to:
  /// **'No type matches. Pick “No type” and choose the category yourself.'**
  String get docTypeNoMatch;

  /// Document type.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get docTypePassport;

  /// Document type.
  ///
  /// In en, this message translates to:
  /// **'National ID card'**
  String get docTypeNationalId;

  /// Document type.
  ///
  /// In en, this message translates to:
  /// **'Driving licence'**
  String get docTypeDrivingLicence;

  /// Document type.
  ///
  /// In en, this message translates to:
  /// **'Car registration'**
  String get docTypeCarRegistration;

  /// Document type.
  ///
  /// In en, this message translates to:
  /// **'Car insurance'**
  String get docTypeCarInsurance;

  /// Document type.
  ///
  /// In en, this message translates to:
  /// **'Health insurance'**
  String get docTypeHealthInsurance;

  /// Checklist step for a renewal.
  ///
  /// In en, this message translates to:
  /// **'Your current document'**
  String get checklistCurrentDocument;

  /// Checklist step for a renewal.
  ///
  /// In en, this message translates to:
  /// **'A recent photo'**
  String get checklistPhoto;

  /// Checklist step for a renewal.
  ///
  /// In en, this message translates to:
  /// **'The application form'**
  String get checklistApplicationForm;

  /// Checklist step for a renewal.
  ///
  /// In en, this message translates to:
  /// **'The fee'**
  String get checklistFee;

  /// Checklist step for a renewal.
  ///
  /// In en, this message translates to:
  /// **'Proof of address'**
  String get checklistProofOfAddress;

  /// Checklist step for a renewal.
  ///
  /// In en, this message translates to:
  /// **'Valid insurance'**
  String get checklistValidInsurance;

  /// Checklist step for a renewal.
  ///
  /// In en, this message translates to:
  /// **'A vehicle inspection'**
  String get checklistVehicleInspection;

  /// Checklist step for a renewal.
  ///
  /// In en, this message translates to:
  /// **'An eye test'**
  String get checklistEyeTest;

  /// Settings row: the country whose document types are offered (ADR 0005). Kept on this phone.
  ///
  /// In en, this message translates to:
  /// **'Where you live'**
  String get settingsHomeCountry;

  /// Subtitle of the Where you live row.
  ///
  /// In en, this message translates to:
  /// **'Offers the documents used there'**
  String get settingsHomeCountryHint;

  /// Country name in Where you live.
  ///
  /// In en, this message translates to:
  /// **'United Arab Emirates'**
  String get countryUnitedArabEmirates;

  /// Country name in Where you live.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia'**
  String get countrySaudiArabia;

  /// Where you live: any other country. Only types found everywhere are offered.
  ///
  /// In en, this message translates to:
  /// **'Somewhere else'**
  String get countryOther;

  /// Subtitle of a type in the document type sheet: its typical renewal time (an estimate).
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Renewal usually takes about 1 day} other{Renewal usually takes about {days} days}}'**
  String docTypeLeadTime(int days);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
