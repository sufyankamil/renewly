// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Renewly';

  @override
  String get homeEmptyTitle => 'لا شيء للتجديد بعد';

  @override
  String get homeEmptyMessage => 'أضف مستندًا أو اشتراكًا وسنذكّرك قبل انتهائه أو تجديده.';

  @override
  String get homeAddItem => 'إضافة عنصر';

  @override
  String get homeSectionOverdue => 'متأخر';

  @override
  String get homeSectionThisWeek => 'هذا الأسبوع';

  @override
  String get homeSectionThisMonth => 'هذا الشهر';

  @override
  String get homeSectionLater => 'لاحقًا';

  @override
  String get homeErrorMessage => 'حدث خطأ أثناء تحميل عناصرك.';

  @override
  String get homeGreetingMorning => 'صباح الخير';

  @override
  String get homeGreetingAfternoon => 'طاب يومك';

  @override
  String get homeGreetingEvening => 'مساء الخير';

  @override
  String homeSummaryAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر يحتاج إلى انتباه',
      many: '$count عنصرًا يحتاج إلى انتباه',
      few: '$count عناصر تحتاج إلى انتباه',
      two: 'عنصران يحتاجان إلى انتباه',
      one: 'عنصر واحد يحتاج إلى انتباه',
      zero: 'لا شيء يحتاج إلى انتباه',
    );
    return '$_temp0';
  }

  @override
  String get homeSummaryAllClear => 'كل شيء على ما يرام';

  @override
  String homeSummaryOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متأخر',
      many: '$count متأخرًا',
      few: '$count متأخرة',
      two: 'اثنان متأخران',
      one: 'واحد متأخر',
      zero: 'لا شيء متأخر',
    );
    return '$_temp0';
  }

  @override
  String homeSummaryTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قيد المتابعة',
      many: '$count قيد المتابعة',
      few: '$count قيد المتابعة',
      two: 'اثنان قيد المتابعة',
      one: 'واحد قيد المتابعة',
      zero: 'لا شيء قيد المتابعة',
    );
    return '$_temp0';
  }

  @override
  String get homeSummaryNextUp => 'التالي';

  @override
  String get homeFilterAll => 'الكل';

  @override
  String get homeFilterDocuments => 'المستندات';

  @override
  String get homeFilterSubscriptions => 'الاشتراكات';

  @override
  String get homeFilterEmpty => 'لا شيء هنا بعد';

  @override
  String dueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'بعد $days يوم',
      many: 'بعد $days يومًا',
      few: 'بعد $days أيام',
      two: 'بعد يومين',
      one: 'غدًا',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String overdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'منذ $days يوم',
      many: 'منذ $days يومًا',
      few: 'منذ $days أيام',
      two: 'منذ يومين',
      one: 'منذ يوم',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String get save => 'حفظ';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get onboardingTrackTitle => 'لن يفوتك أي تجديد بعد اليوم';

  @override
  String get onboardingTrackBody =>
      'جوازات السفر والتأمين والضمانات والاشتراكات، كلها في مكان واحد.';

  @override
  String get onboardingRemindTitle => 'تذكير في الوقت المناسب';

  @override
  String get onboardingRemindBody => 'نذكّرك قبل انتهاء أي شيء أو تجديده، ليكون لديك وقت للتصرف.';

  @override
  String get onboardingPrivateTitle => 'خصوصيتك أولًا';

  @override
  String get onboardingPrivateBody => 'لا حاجة إلى حساب. تبقى مستنداتك على هذا الجهاز.';

  @override
  String get onboardingGetStarted => 'ابدأ الآن';

  @override
  String get onboardingHaveAccount => 'لدي حساب بالفعل';

  @override
  String get onboardingSamplePassport => 'جواز السفر';

  @override
  String get onboardingSampleMusic => 'بث الموسيقى';

  @override
  String get onboardingSampleInsurance => 'تأمين السيارة';

  @override
  String get onboardingSampleNotificationTitle => 'ينتهي جواز السفر بعد 30 يومًا';

  @override
  String get onboardingSampleNotificationBody => 'جدّده قبل رحلتك القادمة.';

  @override
  String get onboardingSampleNow => 'الآن';

  @override
  String get onboardingChipOnDevice => 'يبقى على هذا الجهاز';

  @override
  String get onboardingChipNoAccount => 'لا حاجة إلى حساب';

  @override
  String get onboardingChipBackup => 'نسخ احتياطي إلى سحابتك الخاصة';

  @override
  String get authSignUpTitle => 'أنشئ حسابك';

  @override
  String get authSignUpSubtitle => 'انسخ بياناتك احتياطيًا وزامنها بين أجهزتك.';

  @override
  String get authLogInTitle => 'مرحبًا بعودتك';

  @override
  String get authLogInSubtitle => 'سجّل الدخول لمزامنة عناصرك.';

  @override
  String get authContinueApple => 'المتابعة باستخدام Apple';

  @override
  String get authContinueGoogle => 'المتابعة باستخدام Google';

  @override
  String get authOr => 'أو';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authEmailHint => 'name@example.com';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authShowPassword => 'إظهار كلمة المرور';

  @override
  String get authHidePassword => 'إخفاء كلمة المرور';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authLogIn => 'تسجيل الدخول';

  @override
  String get authPrivacyNote =>
      'تبقى صور مستنداتك على هذا الجهاز. تتم مزامنة تفاصيل العناصر فقط (الاسم والتواريخ والمبلغ).';

  @override
  String get authHaveAccount => 'لديك حساب؟';

  @override
  String get authNoAccount => 'جديد في Renewly؟';

  @override
  String get authSwitchToLogIn => 'تسجيل الدخول';

  @override
  String get authSwitchToSignUp => 'إنشاء حساب';

  @override
  String get authEmailInvalid => 'أدخل عنوان بريد إلكتروني صحيحًا';

  @override
  String authPasswordTooShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استخدم $count حرف على الأقل',
      many: 'استخدم $count حرفًا على الأقل',
      few: 'استخدم $count أحرف على الأقل',
      two: 'استخدم حرفين على الأقل',
      one: 'استخدم حرفًا واحدًا على الأقل',
      zero: 'استخدم $count أحرف على الأقل',
    );
    return '$_temp0';
  }

  @override
  String get authComingSoon =>
      'الحسابات قادمة قريبًا. يستمر كل شيء في العمل على هذا الجهاز في الأثناء.';

  @override
  String get authSocialComingSoon => 'قريبًا. استخدم بريدك الإلكتروني الآن.';

  @override
  String get authCheckEmail =>
      'تم إنشاء الحساب. أكّد بريدك الإلكتروني من الرسالة التي أرسلناها، ثم سجّل الدخول.';

  @override
  String get authWrongCredentials => 'البريد الإلكتروني وكلمة المرور غير متطابقين.';

  @override
  String get authEmailInUse => 'يوجد حساب بهذا البريد الإلكتروني. سجّل الدخول بدلًا من ذلك.';

  @override
  String get authNotConfirmed => 'أكّد بريدك الإلكتروني أولًا باستخدام الرابط الذي أرسلناه إليك.';

  @override
  String get authOffline => 'تعذّر الوصول إلى Renewly. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get settingsAccountSignedIn => 'تم تسجيل الدخول باسم';

  @override
  String get settingsSignUp => 'إنشاء حساب';

  @override
  String get settingsAccountNoEmail => 'حسابك';

  @override
  String get settingsSyncing => 'جارٍ المزامنة…';

  @override
  String settingsSyncedAt(String time) {
    return 'تمت المزامنة $time';
  }

  @override
  String settingsSyncedTimeToday(String time) {
    return 'الساعة $time';
  }

  @override
  String settingsSyncedDate(String date) {
    return 'في $date';
  }

  @override
  String get settingsSyncNever => 'تم تسجيل الدخول. تبدأ المزامنة قريبًا.';

  @override
  String get settingsSyncOffline => 'بانتظار الاتصال. التغييرات محفوظة على هذا الجهاز.';

  @override
  String get settingsSyncFailed => 'تعذّرت المزامنة. سنحاول مرة أخرى قريبًا.';

  @override
  String get settingsSyncNow => 'مزامنة الآن';

  @override
  String get settingsLogOutTitle => 'تسجيل الخروج؟';

  @override
  String get settingsLogOutBody =>
      'كل شيء محفوظ احتياطيًا في حسابك ويبقى على هذا الجهاز. إذا سجّل حساب آخر الدخول هنا، تُزال عناصر هذا الحساب من هذا الجهاز.';

  @override
  String get settingsLogOutUnsynced =>
      'لم يتم نسخ بعض التغييرات احتياطيًا بعد (لا يوجد اتصال). تبقى على هذا الجهاز وتُنسخ احتياطيًا عند تسجيل الدخول مرة أخرى. إذا سجّل حساب آخر الدخول هنا أولًا، فستُفقد.';

  @override
  String get settingsLogOut => 'تسجيل الخروج';

  @override
  String get settingsLogOutFailed => 'تعذّر تسجيل الخروج. حاول مرة أخرى.';

  @override
  String get authTooManyAttempts => 'محاولات كثيرة جدًا. انتظر بضع دقائق وحاول مرة أخرى.';

  @override
  String get authFailed => 'تعذّر تسجيل دخولك. يرجى المحاولة مرة أخرى.';

  @override
  String get notificationsOffTitle => 'التذكيرات متوقفة';

  @override
  String get notificationsOffMessage =>
      'فعّل الإشعارات ليتمكن Renewly من تذكيرك قبل انتهاء الأشياء أو تجديدها.';

  @override
  String get notificationsTurnOn => 'تفعيل';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get settingsNotificationsOn => 'مفعّلة';

  @override
  String get settingsNotificationsOff => 'متوقفة';

  @override
  String get settingsNotificationsOnHint => 'تظهر التذكيرات كإشعارات';

  @override
  String get settingsNotificationsOffHint => 'اضغط لتفعيلها من إعدادات هاتفك';

  @override
  String get settingsNotificationsNotAskedHint => 'اضغط للسماح بالتذكيرات كإشعارات';

  @override
  String onboardingSlideLabel(int index, int count) {
    return 'الشريحة $index من $count';
  }

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsError => 'حدث خطأ أثناء تحميل إعداداتك.';

  @override
  String get settingsSaveFailed => 'تعذّر حفظ هذا التغيير. حاول مرة أخرى.';

  @override
  String get settingsAccount => 'تستخدم Renewly بدون حساب';

  @override
  String get settingsAccountHint =>
      'أنشئ حسابًا للنسخ الاحتياطي والمزامنة والمسح بالذكاء الاصطناعي.';

  @override
  String get settingsSectionReminders => 'التذكيرات';

  @override
  String get settingsReminderTime => 'وقت التذكير';

  @override
  String get settingsReminderTimeHint => 'متى تصل التذكيرات في يومها';

  @override
  String get settingsDocumentReminders => 'المستندات';

  @override
  String get settingsSubscriptionReminders => 'الاشتراكات';

  @override
  String get settingsDocumentRemindersHint => 'قبل انتهاء المستندات';

  @override
  String get settingsSubscriptionRemindersHint => 'قبل التجديد وانتهاء الفترات التجريبية';

  @override
  String get settingsSectionSubscriptions => 'الاشتراكات';

  @override
  String get settingsCurrency => 'العملة الافتراضية';

  @override
  String get settingsCurrencyHint => 'للاشتراكات الجديدة';

  @override
  String settingsCurrencyDevice(String currency) {
    return 'للاشتراكات الجديدة · تتبع منطقتك ($currency)';
  }

  @override
  String get settingsCurrencyFollowDevice => 'اتباع منطقتي';

  @override
  String get settingsSectionBackup => 'النسخ الاحتياطي';

  @override
  String get settingsBackupICloud => 'نسخ احتياطي إلى iCloud Drive';

  @override
  String get settingsBackupGoogleDrive => 'نسخ احتياطي إلى Google Drive';

  @override
  String get settingsExport => 'تصدير البيانات';

  @override
  String get settingsExportHint => 'المستندات والاشتراكات كجداول بيانات (CSV)';

  @override
  String get settingsExportFailed => 'تعذّر تصدير بياناتك. حاول مرة أخرى.';

  @override
  String get settingsSectionPrivacyPlan => 'الخصوصية والخطة';

  @override
  String get settingsAppLock => 'قفل التطبيق';

  @override
  String get settingsAppLockHint => 'طلب بصمة الوجه أو بصمة الإصبع أو رمز الدخول لفتح Renewly';

  @override
  String get settingsAppLockUnavailable =>
      'أعدّ بصمة الوجه أو بصمة الإصبع أو رمز دخول على هذا الهاتف أولًا.';

  @override
  String get appLockTurnOnReason => 'أكّد هويتك لتفعيل قفل التطبيق';

  @override
  String get appLockTurnOffReason => 'أكّد هويتك لإيقاف قفل التطبيق';

  @override
  String get appLockUnlockReason => 'فتح قفل Renewly';

  @override
  String get appLockTitle => 'Renewly مقفل';

  @override
  String get appLockMessage => 'مستنداتك واشتراكاتك محمية.';

  @override
  String get appLockUnlockFace => 'الفتح ببصمة الوجه';

  @override
  String get appLockUnlockFingerprint => 'الفتح ببصمة الإصبع';

  @override
  String get appLockUnlockPasscode => 'الفتح برمز الدخول';

  @override
  String get appLockPrivacy => 'تبقى مستنداتك خاصة على هذا الهاتف.';

  @override
  String get settingsFamily => 'المشاركة العائلية';

  @override
  String get settingsPlan => 'الخطة';

  @override
  String get settingsSectionAccount => 'الحساب';

  @override
  String get settingsDeleteAccount => 'حذف الحساب';

  @override
  String get settingsDeleteAccountHint => 'احذف حسابك وكل ما تمت مزامنته معه';

  @override
  String get settingsDeleteAccountTitle => 'هل تريد حذف حسابك؟';

  @override
  String get settingsDeleteAccountBody =>
      'سيُحذف حسابك وكل ما تمت مزامنته معه من خوادمنا نهائيًا، وستغادر عائلتك. إذا كنت مالكها، يصبح العضو الذي انضم أولًا هو المالك. لا يمكن التراجع عن ذلك.';

  @override
  String get settingsDeleteAccountErase => 'امسح أيضًا كل شيء على هذا الهاتف';

  @override
  String get settingsDeleteAccountKeep =>
      'وإلا تبقى مستنداتك واشتراكاتك ومسوحاتك على هذا الهاتف، دون حساب.';

  @override
  String get settingsDeleteAccountEraseOn =>
      'ستُحذف مستنداتك واشتراكاتك ومسوحاتك من هذا الهاتف أيضًا.';

  @override
  String get settingsDeleteAccountConfirm => 'حذف الحساب';

  @override
  String get settingsDeletingAccount => 'جارٍ حذف حسابك…';

  @override
  String get settingsAccountDeleted => 'تم حذف حسابك.';

  @override
  String get settingsDeleteAccountOffline => 'أنت غير متصل. اتصل بالإنترنت لحذف حسابك.';

  @override
  String get settingsDeleteAccountFailed => 'تعذّر حذف حسابك. حاول مرة أخرى لاحقًا.';

  @override
  String get deleteAccountHeading => 'قبل أن تغادر';

  @override
  String get deleteAccountIntro => 'لا يمكن التراجع عن حذف حسابك. هذا ما ستفقده:';

  @override
  String deleteAccountDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مستند',
      many: '$count مستندًا',
      few: '$count مستندات',
      two: 'مستندان',
      one: 'مستند واحد',
      zero: 'لا مستندات',
    );
    return '$_temp0';
  }

  @override
  String deleteAccountSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اشتراك',
      many: '$count اشتراكًا',
      few: '$count اشتراكات',
      two: 'اشتراكان',
      one: 'اشتراك واحد',
      zero: 'لا اشتراكات',
    );
    return '$_temp0';
  }

  @override
  String deleteAccountLoseSync(String documents, String subscriptions) {
    return 'تتوقف مزامنة $documents و$subscriptions بين أجهزتك';
  }

  @override
  String get deleteAccountLoseSyncEmpty => 'المزامنة بين أجهزتك لكل ما تضيفه';

  @override
  String get deleteAccountLoseBackup =>
      'النسخ الاحتياطي إلى سحابتك الخاصة، ليبدأ أي هاتف جديد من حيث توقفت';

  @override
  String deleteAccountLoseFamily(String family) {
    return 'مكانك في $family، وما تشاركه مع أعضائها';
  }

  @override
  String get deleteAccountLoseFamilyNone => 'مشاركة العناصر التي تختارها مع حتى 5 أشخاص من عائلتك';

  @override
  String get deleteAccountLoseAi => 'القراءة بالذكاء الاصطناعي التي تملأ بيانات مسوحاتك نيابة عنك';

  @override
  String get deleteAccountInstead => 'يمكنك بدلًا من ذلك';

  @override
  String get deleteAccountLogOut => 'سجّل الخروج بدلًا من ذلك';

  @override
  String get deleteAccountLogOutHint =>
      'احتفظ بحسابك. يبقى كل شيء آمنًا، ويمكنك تسجيل الدخول مجددًا في أي وقت.';

  @override
  String get deleteAccountExport => 'صدّر بياناتك أولًا';

  @override
  String get deleteAccountExportHint => 'احتفظ بمستنداتك واشتراكاتك كجداول بيانات (CSV).';

  @override
  String get deleteAccountKeep => 'احتفظ بحسابي';

  @override
  String get deleteAccountContinue => 'متابعة الحذف';

  @override
  String get settingsSectionAbout => 'حول';

  @override
  String get settingsVersion => 'الإصدار';

  @override
  String get settingsPrivacy => 'تبقى مستنداتك على هذا الجهاز';

  @override
  String get settingsPrivacyBody =>
      'تُخزَّن صور المستندات والنصوص الممسوحة على هذا الهاتف فقط، إلا إذا نسختها احتياطيًا إلى سحابتك الخاصة. إذا اخترت «التحسين بالذكاء الاصطناعي» في عملية مسح، يُرسل نصها، بدون أرقام المستندات، إلى خدمة ذكاء اصطناعي قد تستخدمه لتحسين منتجاتها.';

  @override
  String get addSheetTitle => 'إضافة إلى Renewly';

  @override
  String get addSheetScan => 'مسح مستند أو إيصال';

  @override
  String get addSheetSubscription => 'إضافة اشتراك';

  @override
  String get addSheetSubscriptionHint => 'Netflix، النادي الرياضي، خطط التطبيقات…';

  @override
  String get addSheetManual => 'إضافة يدويًا';

  @override
  String get addSheetImport => 'استيراد من الصور';

  @override
  String get subPickTitle => 'إضافة اشتراك';

  @override
  String get subPickSearchHint => 'البحث عن خدمات';

  @override
  String get subPickPopular => 'الأكثر شيوعًا';

  @override
  String get subPickNoMatch => 'لا توجد خدمة مطابقة. أضفها كاشتراك مخصص.';

  @override
  String get subPickCustom => 'اشتراك مخصص';

  @override
  String get subFormCustomTitle => 'اشتراك جديد';

  @override
  String get subFormName => 'الاسم';

  @override
  String get subFormNameHint => 'مثلًا: عضوية النادي الرياضي';

  @override
  String get subFormNameError => 'أدخل اسمًا (حتى 80 حرفًا).';

  @override
  String get subFormAmount => 'المبلغ';

  @override
  String get subFormAmountError => 'أدخل مبلغًا، مثلًا 56.00.';

  @override
  String get subFormCurrency => 'العملة';

  @override
  String get subFormBillingCycle => 'دورة الفوترة';

  @override
  String get cycleWeekly => 'أسبوعيًا';

  @override
  String get cycleMonthly => 'شهريًا';

  @override
  String get cycleYearly => 'سنويًا';

  @override
  String get cycleCustom => 'مخصص';

  @override
  String get subFormCycleDays => 'يتجدد كل';

  @override
  String get subFormCycleDaysSuffix => 'يوم';

  @override
  String get subFormCycleDaysError => 'أدخل عدد أيام من 1 إلى 3650.';

  @override
  String get subFormNextRenewal => 'التجديد القادم';

  @override
  String get subFormSubscribedVia => 'تم الاشتراك عبر';

  @override
  String get viaAppStore => 'App Store';

  @override
  String get viaPlayStore => 'Play Store';

  @override
  String get viaWebsite => 'الموقع الإلكتروني';

  @override
  String get viaOther => 'أخرى';

  @override
  String get subFormPaidWith => 'طريقة الدفع (اختياري)';

  @override
  String get subFormPaidWithHint => 'مثلًا: Visa تنتهي بـ 4821';

  @override
  String get subFormPaidWithHelper => 'تسمية فقط. لا تُدخل رقم البطاقة كاملًا أبدًا.';

  @override
  String get subFormPaidWithError => 'يبدو هذا رقم بطاقة. استخدم تسمية مثل \"Visa تنتهي بـ 4821\".';

  @override
  String get subFormFreeTrial => 'فترة تجريبية مجانية';

  @override
  String get subFormTrialEnds => 'تنتهي الفترة التجريبية';

  @override
  String get subFormTrialEndsError => 'اختر تاريخ انتهاء الفترة التجريبية.';

  @override
  String get subFormPickDate => 'اختر تاريخًا';

  @override
  String get subFormRemindMe => 'ذكّرني';

  @override
  String get subFormRemindRenewal => 'قبل التجديد';

  @override
  String get subFormRemindTrial => 'قبل انتهاء الفترة التجريبية';

  @override
  String daysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'قبل $days يوم',
      many: 'قبل $days يومًا',
      few: 'قبل $days أيام',
      two: 'قبل يومين',
      one: 'قبل يوم',
      zero: 'في اليوم نفسه',
    );
    return '$_temp0';
  }

  @override
  String subFormSaved(String name) {
    return 'تمت إضافة $name';
  }

  @override
  String get subFormSaveError => 'تعذّر الحفظ. يرجى المحاولة مرة أخرى.';

  @override
  String get subFormEditTitle => 'تعديل الاشتراك';

  @override
  String subFormUpdated(String name) {
    return 'تم تحديث $name';
  }

  @override
  String get subDetailEdit => 'تعديل';

  @override
  String get reminderChannelName => 'التذكيرات';

  @override
  String get reminderChannelDescription => 'قبل تجديد شيء أو انتهاء فترة تجريبية أو انتهاء مستند';

  @override
  String reminderRenewalBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يتجدد بعد $days يوم',
      many: 'يتجدد بعد $days يومًا',
      few: 'يتجدد بعد $days أيام',
      two: 'يتجدد بعد يومين',
      one: 'يتجدد غدًا',
      zero: 'يتجدد اليوم',
    );
    return '$_temp0';
  }

  @override
  String reminderTrialBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'تنتهي الفترة التجريبية بعد $days يوم',
      many: 'تنتهي الفترة التجريبية بعد $days يومًا',
      few: 'تنتهي الفترة التجريبية بعد $days أيام',
      two: 'تنتهي الفترة التجريبية بعد يومين',
      one: 'تنتهي الفترة التجريبية غدًا',
      zero: 'تنتهي الفترة التجريبية اليوم',
    );
    return '$_temp0';
  }

  @override
  String reminderExpiryBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ينتهي بعد $days يوم',
      many: 'ينتهي بعد $days يومًا',
      few: 'ينتهي بعد $days أيام',
      two: 'ينتهي بعد يومين',
      one: 'ينتهي غدًا',
      zero: 'ينتهي اليوم',
    );
    return '$_temp0';
  }

  @override
  String subDetailDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يوم متبقٍ',
      many: 'يومًا متبقيًا',
      few: 'أيام متبقية',
      two: 'يومان متبقيان',
      one: 'يوم متبقٍ',
      zero: 'مستحق اليوم',
    );
    return '$_temp0';
  }

  @override
  String get subDetailOverdue => 'متأخر';

  @override
  String subDetailRingSemantics(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم متبقٍ',
      many: '$days يومًا متبقيًا',
      few: '$days أيام متبقية',
      two: 'يومان متبقيان',
      one: 'يوم واحد متبقٍ',
      zero: 'مستحق اليوم',
    );
    return '$_temp0';
  }

  @override
  String subDetailPerWeek(String amount) {
    return '$amount / أسبوع';
  }

  @override
  String subDetailPerMonth(String amount) {
    return '$amount / شهر';
  }

  @override
  String subDetailPerYear(String amount) {
    return '$amount / سنة';
  }

  @override
  String subDetailPerDays(String amount, int days) {
    return '$amount كل $days يوم';
  }

  @override
  String subDetailRenewsOn(String date) {
    return 'يتجدد في $date';
  }

  @override
  String subDetailTrialEndsOn(String date) {
    return 'تنتهي الفترة التجريبية في $date';
  }

  @override
  String get subDetailStarted => 'تاريخ البدء';

  @override
  String get subDetailPaidWith => 'طريقة الدفع';

  @override
  String get subDetailReminder => 'التذكير';

  @override
  String get subDetailNotSet => 'غير محدد';

  @override
  String get subDetailHowToCancel => 'طريقة الإلغاء';

  @override
  String subDetailCancelAppStore(String name) {
    return 'على iPhone: الإعدادات ← اسمك ← الاشتراكات ← $name ← إلغاء الاشتراك.';
  }

  @override
  String subDetailCancelPlayStore(String name) {
    return 'على هاتف Android: Play Store ← ملفك الشخصي ← الدفعات والاشتراكات ← الاشتراكات ← $name ← إلغاء الاشتراك.';
  }

  @override
  String subDetailCancelWebsite(String name) {
    return 'سجّل الدخول إلى $name على موقعه الإلكتروني وألغِ الاشتراك من صفحة حسابك.';
  }

  @override
  String subDetailCancelOther(String name) {
    return 'ألغِه من حيث اشتركت في $name.';
  }

  @override
  String get subDetailOpenCancelPage => 'فتح صفحة الإلغاء';

  @override
  String get subDetailOpenFailed => 'تعذّر فتح الصفحة';

  @override
  String get subDetailMarkCancelled => 'تحديد كملغى';

  @override
  String subDetailConfirmTitle(String name) {
    return 'تحديد $name كملغى؟';
  }

  @override
  String subDetailConfirmBody(String name) {
    return 'يختفي من الرئيسية وتتوقف تذكيراته. هذا لا يلغيه لدى $name: افعل ذلك أولًا.';
  }

  @override
  String get subDetailKeep => 'الإبقاء عليه';

  @override
  String subDetailMarkedCancelled(String name) {
    return 'تم تحديد $name كملغى';
  }

  @override
  String get subDetailMarkFailed => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get subDetailCancelled => 'ملغى';

  @override
  String get subDetailNotFound => 'لم يعد هذا الاشتراك موجودًا.';

  @override
  String get subDetailError => 'تعذّر تحميل هذا الاشتراك.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navSubscriptions => 'الاشتراكات';

  @override
  String get subsTitle => 'الاشتراكات';

  @override
  String get subsAdd => 'إضافة اشتراك';

  @override
  String get subsYouSpend => 'إنفاقك';

  @override
  String get subsTrialsNotCounted => 'لا تُحتسب الفترات التجريبية المجانية حتى تنتهي.';

  @override
  String get subsSortNextRenewal => 'التجديد القادم';

  @override
  String get subsSortCost => 'التكلفة';

  @override
  String get subsSortName => 'الاسم';

  @override
  String get subsTrial => 'فترة تجريبية';

  @override
  String subsTrialEnds(String date) {
    return 'تنتهي الفترة التجريبية $date';
  }

  @override
  String get subsArchived => 'المؤرشفة';

  @override
  String get subsCancelled => 'ملغى';

  @override
  String get subsNoActive => 'لا توجد اشتراكات نشطة.';

  @override
  String get subsEmptyTitle => 'لا توجد اشتراكات بعد';

  @override
  String get subsEmptyMessage => 'أضف اشتراكًا لترى ما تنفقه كل شهر وموعد تجديده.';

  @override
  String get subsError => 'حدث خطأ أثناء تحميل اشتراكاتك.';

  @override
  String get navVault => 'الخزنة';

  @override
  String get addSheetManualHint => 'المستندات والضمانات والإيصالات';

  @override
  String get catIdentity => 'الهوية';

  @override
  String get catVehicle => 'المركبة';

  @override
  String get catInsurance => 'التأمين';

  @override
  String get catWarranty => 'الضمانات والإيصالات';

  @override
  String get catHome => 'المنزل';

  @override
  String get catHealth => 'الصحة';

  @override
  String get catOther => 'أخرى';

  @override
  String get docFormNewTitle => 'مستند جديد';

  @override
  String get docFormEditTitle => 'تعديل المستند';

  @override
  String get docFormName => 'الاسم';

  @override
  String get docFormNameHint => 'مثلًا: جواز السفر';

  @override
  String get docFormNameError => 'أدخل اسمًا (حتى 120 حرفًا).';

  @override
  String get docFormIssued => 'تاريخ الإصدار';

  @override
  String get docFormExpires => 'تاريخ الانتهاء';

  @override
  String get docFormNoDate => 'غير محدد';

  @override
  String get docFormClearDate => 'مسح التاريخ';

  @override
  String get docFormDateError => 'يجب أن يكون تاريخ الإصدار في تاريخ الانتهاء أو قبله.';

  @override
  String get docFormOriginal => 'مكان حفظ الأصل';

  @override
  String get docFormOriginalHint => 'مثلًا: درج غرفة النوم';

  @override
  String get docFormNotes => 'ملاحظات';

  @override
  String get docFormNotesHelper => 'لا تُضف أرقام المستندات أو الهويات.';

  @override
  String get docFormRemindMe => 'ذكّرني قبل الانتهاء';

  @override
  String get docFormRemindNeedsDate => 'أضف تاريخ انتهاء لتصلك التذكيرات.';

  @override
  String docFormSaved(String title) {
    return 'تم حفظ $title';
  }

  @override
  String docFormUpdated(String title) {
    return 'تم تحديث $title';
  }

  @override
  String get docFormSaveError => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get docDetailEdit => 'تعديل';

  @override
  String docDetailExpires(String date) {
    return 'ينتهي في $date';
  }

  @override
  String docDetailExpired(String date) {
    return 'انتهى في $date';
  }

  @override
  String get docDetailNoExpiry => 'بدون تاريخ انتهاء';

  @override
  String get docDetailCategory => 'الفئة';

  @override
  String get docDetailReminders => 'التذكيرات';

  @override
  String docDetailRemindersValue(String days) {
    return 'قبل $days يوم';
  }

  @override
  String get docDetailNone => 'لا يوجد';

  @override
  String get docDetailMarkRenewed => 'تحديد كمجدَّد';

  @override
  String get docDetailNewExpiry => 'تاريخ الانتهاء الجديد';

  @override
  String docDetailRenewed(String title, String date) {
    return 'ينتهي $title الآن في $date';
  }

  @override
  String get docDetailRenewFailed => 'تعذّر التحديث. حاول مرة أخرى.';

  @override
  String get docDetailDelete => 'حذف';

  @override
  String docDetailDeleteTitle(String title) {
    return 'حذف $title؟';
  }

  @override
  String get docDetailDeleteBody => 'يُزال من Renewly على جميع أجهزتك وتتوقف تذكيراته.';

  @override
  String get cancel => 'إلغاء';

  @override
  String docDetailDeleted(String title) {
    return 'تم حذف $title';
  }

  @override
  String get docDetailDeleteFailed => 'تعذّر الحذف. حاول مرة أخرى.';

  @override
  String get docDetailNotFound => 'لم يعد هذا المستند موجودًا.';

  @override
  String get docDetailError => 'حدث خطأ أثناء تحميل هذا المستند.';

  @override
  String get vaultTitle => 'الخزنة';

  @override
  String get vaultSearch => 'بحث';

  @override
  String get vaultAdd => 'إضافة مستند';

  @override
  String vaultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مستند',
      many: '$count مستندًا',
      few: '$count مستندات',
      two: 'مستندان',
      one: 'مستند واحد',
      zero: 'لا توجد مستندات',
    );
    return '$_temp0';
  }

  @override
  String get vaultNoExpiry => 'بدون انتهاء';

  @override
  String get vaultEmptyTitle => 'خزنتك فارغة';

  @override
  String get vaultEmptyMessage =>
      'أضف جوازات السفر والتأمين والضمانات والإيصالات لتحفظ تواريخها وأماكن أصولها.';

  @override
  String get vaultError => 'حدث خطأ أثناء تحميل مستنداتك.';

  @override
  String get searchHint => 'ابحث في الأسماء والملاحظات والفئات والمسوحات';

  @override
  String get searchAll => 'الكل';

  @override
  String get searchDocuments => 'المستندات';

  @override
  String get searchSubscriptions => 'الاشتراكات';

  @override
  String get searchExpired => 'منتهية';

  @override
  String searchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
      zero: 'لا توجد نتائج',
    );
    return '$_temp0';
  }

  @override
  String get searchPrompt => 'ابحث في كل ما تحفظه في Renewly. يبقى كل شيء على هذا الهاتف.';

  @override
  String get searchSubscription => 'اشتراك';

  @override
  String get searchError => 'حدث خطأ أثناء البحث.';

  @override
  String get addSheetScanHint => 'يحتفظ بصورة منه على هذا الهاتف';

  @override
  String get addSheetImportHint => 'استخدم صورة التقطتها من قبل';

  @override
  String get docFormScanTitle => 'راجع التفاصيل';

  @override
  String get docFormSkipScan => 'تخطي المسح';

  @override
  String get docFormScanFailed => 'تعذّر فتح الماسح. يمكنك إدخال التفاصيل يدويًا.';

  @override
  String get docFormScanPermission =>
      'الوصول إلى الكاميرا متوقف. فعّله من الإعدادات للمسح، أو أدخل التفاصيل يدويًا.';

  @override
  String docDetailImage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحة',
      many: '$count صفحة',
      few: '$count صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
      zero: 'بدون صفحات',
    );
    return 'صورة المستند، $_temp0. تُفتح بملء الشاشة.';
  }

  @override
  String docDetailPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحة',
      many: '$count صفحة',
      few: '$count صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
      zero: 'بدون صفحات',
    );
    return '$_temp0';
  }

  @override
  String scanPageLabel(int number, int count) {
    return 'الصفحة $number من $count';
  }

  @override
  String get scanPagesError => 'تعذّر تحميل هذا المسح.';

  @override
  String get scanPageMissing => 'لا يمكن عرض هذه الصفحة.';

  @override
  String searchNoMatch(String query) {
    return 'لا نتائج لـ «$query»';
  }

  @override
  String get searchNoMatchHint =>
      'تحقّق من الإملاء، أو جرّب اسمًا أو ملاحظة أو فئة أو كلمة من مسح.';

  @override
  String searchNoMatchInFilter(String filter) {
    return 'البحث في «$filter» فقط. قد يكون في مكان آخر.';
  }

  @override
  String get searchEverything => 'البحث في كل شيء';

  @override
  String get searchNoDocuments => 'لا توجد مستندات بعد';

  @override
  String get searchNoDocumentsHint => 'تظهر هنا المستندات التي تضيفها.';

  @override
  String get searchNoSubscriptions => 'لا توجد اشتراكات بعد';

  @override
  String get searchNoSubscriptionsHint => 'تظهر هنا الاشتراكات التي تضيفها.';

  @override
  String get searchNothingExpired => 'لا شيء منتهٍ';

  @override
  String get searchNothingExpiredHint => 'كل ما تحفظه في Renewly لا يزال ساريًا.';

  @override
  String searchFoundOnScan(String category) {
    return '$category · موجود في المسح';
  }

  @override
  String get searchPromptTitle => 'البحث في Renewly';

  @override
  String get docFormReading => 'جارٍ قراءة المسح…';

  @override
  String get docFormReadTitle => 'قرأنا هذه من المسح';

  @override
  String get docFormReadBody => 'يرجى مراجعتها قبل الحفظ. يبقى المسح على هذا الهاتف.';

  @override
  String get docFormNotReadTitle => 'تعذّرت قراءة التفاصيل';

  @override
  String get docFormNotReadBody => 'أدخلها أدناه. يبقى المسح على هذا الهاتف.';

  @override
  String get docFormFromScan => 'من المسح';

  @override
  String get docFormNotFound => 'غير موجود في المسح';

  @override
  String get docFormFromAi => 'مُدخل بالذكاء الاصطناعي';

  @override
  String get docFormAiAction => 'التحسين بالذكاء الاصطناعي';

  @override
  String get docFormAiNote =>
      'يرسل نص المسح، بدون أرقام المستندات، إلى خدمة ذكاء اصطناعي. تبقى الصورة على هذا الهاتف. قد تستخدم الخدمة النص لتحسين منتجاتها.';

  @override
  String get docFormAiReading => 'جارٍ القراءة بالذكاء الاصطناعي…';

  @override
  String get docFormAiFilled => 'أدخل الذكاء الاصطناعي ما وجده. يرجى المراجعة قبل الحفظ.';

  @override
  String get docFormAiNothing => 'لم يجد الذكاء الاصطناعي شيئًا آخر لإدخاله.';

  @override
  String get docFormAiLimited => 'استخدمت قراءات اليوم بالذكاء الاصطناعي. حاول مرة أخرى غدًا.';

  @override
  String get docFormAiOffline => 'لا يوجد اتصال. حاول مرة أخرى عند الاتصال بالإنترنت.';

  @override
  String get docFormAiFailed => 'لم تنجح القراءة بالذكاء الاصطناعي هذه المرة. حاول مرة أخرى.';

  @override
  String get kindPassport => 'جواز السفر';

  @override
  String get kindEmiratesId => 'الهوية الإماراتية';

  @override
  String get kindNationalId => 'بطاقة الهوية';

  @override
  String get kindDrivingLicence => 'رخصة القيادة';

  @override
  String get kindResidencePermit => 'تصريح الإقامة';

  @override
  String get kindVisa => 'التأشيرة';

  @override
  String get kindVehicleRegistration => 'ملكية المركبة';

  @override
  String get kindInsurancePolicy => 'وثيقة التأمين';

  @override
  String get kindHealthCard => 'البطاقة الصحية';

  @override
  String get kindWarranty => 'الضمان';

  @override
  String get kindReceipt => 'الإيصال';

  @override
  String get kindTenancyContract => 'عقد الإيجار';

  @override
  String settingsBackupLast(String time) {
    return 'آخر نسخة احتياطية $time';
  }

  @override
  String get settingsBackupNever => 'مرة يوميًا أثناء استخدامك للتطبيق. لم يُنسخ احتياطيًا بعد.';

  @override
  String get settingsBackingUp => 'جارٍ النسخ الاحتياطي…';

  @override
  String get settingsRestoring => 'جارٍ الاستعادة…';

  @override
  String get settingsBackupSignIn => 'سجّل الدخول للنسخ الاحتياطي إلى سحابتك الخاصة.';

  @override
  String get settingsBackupUnsupported => 'غير متاح على هذا الجهاز.';

  @override
  String get settingsBackupNow => 'نسخ احتياطي الآن';

  @override
  String get settingsRestore => 'الاستعادة من نسخة احتياطية';

  @override
  String settingsBackupDone(String items, String subscriptions) {
    return 'تم نسخ $items مستند و$subscriptions اشتراك احتياطيًا.';
  }

  @override
  String get settingsRestoreTitle => 'استعادة نسختك الاحتياطية؟';

  @override
  String settingsRestoreBody(String date) {
    return 'تحل نسختك الاحتياطية من $date محل المستندات والاشتراكات والإعدادات والمسوحات على هذا الهاتف. أي شيء زامنته منذ ذلك الحين يعود مع المزامنة التالية.';
  }

  @override
  String get settingsRestoreAction => 'استعادة';

  @override
  String settingsRestoreDone(String items, String subscriptions) {
    return 'تمت استعادة $items مستند و$subscriptions اشتراك.';
  }

  @override
  String get backupNoBackup => 'لا توجد نسخة احتياطية لاستعادتها بعد.';

  @override
  String get backupNotSignedIn => 'سجّل الدخول للنسخ الاحتياطي.';

  @override
  String get backupICloudUnavailable =>
      'فعّل iCloud Drive لـ Renewly من تطبيق الإعدادات، ثم حاول مرة أخرى.';

  @override
  String get backupDriveUnavailable => 'Google Drive غير متاح على هذا الهاتف.';

  @override
  String get backupNotAuthorized => 'يحتاج Renewly إلى إذنك لاستخدام مجلده الخاص في Google Drive.';

  @override
  String get backupOffline => 'لا يوجد اتصال. حاول مرة أخرى عند الاتصال بالإنترنت.';

  @override
  String get backupUnreadable => 'لا يمكن قراءة هذه النسخة الاحتياطية.';

  @override
  String get backupTooNew =>
      'هذه النسخة الاحتياطية من إصدار أحدث من Renewly. حدّث التطبيق لاستعادتها.';

  @override
  String get backupFailed => 'تعذّر الإكمال. يرجى المحاولة مرة أخرى.';

  @override
  String get settingsFamilyHint => 'شارك مع حتى 5 أشخاص';

  @override
  String settingsFamilySummary(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عضو',
      many: '$count عضوًا',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
      zero: 'بدون أعضاء',
    );
    return '$name · $_temp0';
  }

  @override
  String get settingsFamilySignedOut => 'سجّل الدخول للمشاركة مع عائلتك';

  @override
  String get familyTitle => 'العائلة';

  @override
  String get familyEmptyTitle => 'شارك مع عائلتك';

  @override
  String get familyEmptyBody =>
      'شارك المستندات والاشتراكات التي تختارها مع حتى 5 أشخاص. لا تتم مشاركة أي شيء حتى تفعّل «المشاركة مع العائلة» على عنصر.';

  @override
  String get familyCreate => 'إنشاء عائلة';

  @override
  String get familyJoinWithCode => 'الانضمام برمز';

  @override
  String familyMemberCount(int count, int max) {
    return '$count من $max أعضاء';
  }

  @override
  String familyYouShare(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصرين',
      one: 'عنصرًا واحدًا',
      zero: 'لا شيء بعد',
    );
    return 'تشارك $_temp0';
  }

  @override
  String familyTheyShare(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: 'اثنين',
      one: 'واحدًا',
      zero: 'لا شيء بعد',
    );
    return 'يشاركون $_temp0';
  }

  @override
  String get familyMembers => 'الأعضاء';

  @override
  String familyYou(String name) {
    return '$name (أنت)';
  }

  @override
  String get familyOwner => 'المالك';

  @override
  String familyJoined(String date) {
    return 'انضم في $date';
  }

  @override
  String familyMemberShares(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصرين',
      one: 'عنصرًا واحدًا',
      zero: 'لا شيء بعد',
    );
    return 'يشارك $_temp0';
  }

  @override
  String familyMemberOptions(String name) {
    return 'خيارات $name';
  }

  @override
  String get familyRemove => 'إزالة من العائلة';

  @override
  String familyRemoveTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String familyRemoveBody(String name) {
    return 'سيتوقف $name عن رؤية ما تشاركه العائلة، وستتوقف العائلة عن رؤية ما يشاركه $name.';
  }

  @override
  String get familyInvite => 'دعوة شخص';

  @override
  String get familyLeave => 'مغادرة العائلة';

  @override
  String get familyLeaveTitle => 'مغادرة العائلة؟';

  @override
  String familyLeaveBody(String names) {
    return 'ستتوقف عن رؤية ما يشاركه $names، وسيتوقفون عن رؤية ما تشاركه. تبقى عناصرك على هذا الهاتف وتتوقف مشاركتها.';
  }

  @override
  String get familyLeaveBodyAlone =>
      'سيتم حذف العائلة. تبقى عناصرك على هذا الهاتف وتتوقف مشاركتها.';

  @override
  String familyAnd(String first, String last) {
    return '$first و$last';
  }

  @override
  String get familyNameLabel => 'اسم العائلة';

  @override
  String get familyNameHint => 'مثلًا: البيت، أو عائلة أحمد';

  @override
  String get familyNameRequired => 'أعطِ العائلة اسمًا';

  @override
  String get familyYourName => 'اسمك';

  @override
  String get familyYourNameHelp => 'ما تراه عائلتك، كما في \"شاركته سارة\"';

  @override
  String get familyYourNameRequired => 'أضف الاسم الذي ستراه عائلتك';

  @override
  String get familyCreateAction => 'إنشاء';

  @override
  String get familyInviteBody =>
      'أرسل هذا الرمز إلى شخص تثق به. يدخله في Renewly ← الإعدادات ← المشاركة العائلية ← الانضمام برمز.';

  @override
  String familyInviteExpiry(String date) {
    return 'يعمل مرة واحدة · ينتهي في $date';
  }

  @override
  String get familyInviteShare => 'مشاركة الرمز';

  @override
  String get familyInviteCancel => 'إلغاء هذا الرمز';

  @override
  String familyInviteMessage(String code) {
    return 'انضم إلى عائلتي على Renewly. افتح الإعدادات ← المشاركة العائلية ← الانضمام برمز وأدخل $code. يعمل مرة واحدة وينتهي خلال 7 أيام.';
  }

  @override
  String get familyPrivacyTitle => 'فقط ما تختاره';

  @override
  String get familyPrivacyBody =>
      'ترى عائلتك فقط العناصر التي تفعّل لها «المشاركة مع العائلة»، ولا يمكنها تغييرها. تبقى المسوحات على الهاتف الذي التقطها.';

  @override
  String get familyJoinTitle => 'الانضمام إلى عائلة';

  @override
  String get familyCodeLabel => 'رمز الدعوة';

  @override
  String familyJoining(String name) {
    return 'الانضمام إلى $name';
  }

  @override
  String familyJoinBody(String names) {
    return 'سترى ما يشاركه $names. سيرون فقط العناصر التي تختار مشاركتها، ولا يمكنهم تغييرها. تبقى مسوحاتك على هذا الهاتف.';
  }

  @override
  String get familyJoinAction => 'الانضمام إلى العائلة';

  @override
  String get familyNotNow => 'ليس الآن';

  @override
  String get familyProblemOffline => 'أنت غير متصل. حاول مرة أخرى عند الاتصال.';

  @override
  String get familyProblemInvite => 'هذا الرمز غير صحيح أو منتهي الصلاحية.';

  @override
  String get familyProblemFull => 'تضم هذه العائلة 6 أعضاء بالفعل.';

  @override
  String get familyProblemAlreadyIn => 'أنت في عائلة بالفعل. غادرها أولًا.';

  @override
  String get familyProblemNotOwner => 'فقط مالك العائلة يمكنه فعل ذلك.';

  @override
  String get familyProblemSignedOut => 'سجّل الدخول للمشاركة مع عائلتك.';

  @override
  String get familyProblemFailed => 'لم ينجح ذلك. حاول مرة أخرى.';

  @override
  String get familyTryAgain => 'حاول مرة أخرى';

  @override
  String subsPerMonthShort(String amount) {
    return '$amount / شهر';
  }

  @override
  String subsMoreCurrencies(int count) {
    return '+$count أخرى';
  }

  @override
  String get subsSpendByCurrency => 'الإنفاق حسب العملة';

  @override
  String get subsSpendShowAll => 'عرض الإنفاق بكل العملات';

  @override
  String get subsNotConverted => 'تُجمع كل عملة على حدة: لا يحوّل Renewly بين العملات.';

  @override
  String get familyYourNameHint => 'الاسم الأول';

  @override
  String get searchBestMatch => 'أفضل تطابق';

  @override
  String homeGreetingNamed(String greeting, String name) {
    return '$greeting، $name';
  }

  @override
  String get homeSearch => 'بحث';

  @override
  String homeWeekDayDue(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر مستحق',
      many: '$count عنصرًا مستحقًا',
      few: '$count عناصر مستحقة',
      two: 'عنصران مستحقان',
      one: 'عنصر واحد مستحق',
      zero: 'لا شيء مستحق',
    );
    return '$date: $_temp0';
  }

  @override
  String get homeDayEmpty => 'لا شيء مستحق في ذلك اليوم.';

  @override
  String get homeShowAll => 'عرض الكل';

  @override
  String get shareWithFamily => 'المشاركة مع العائلة';

  @override
  String get shareDocumentHint =>
      'سترى عائلتك هذا المستند وتصلها تذكيراته. يبقى المسح على هذا الهاتف.';

  @override
  String get shareSubscriptionHint => 'سترى عائلتك هذا الاشتراك وتصلها تذكيراته.';

  @override
  String sharedBy(String name) {
    return 'شاركه $name';
  }

  @override
  String sharedScanOnPhone(String name) {
    return 'المسح على هاتف $name';
  }

  @override
  String sharedReadOnly(String name) {
    return '$name فقط يمكنه تغيير هذا.';
  }

  @override
  String get sharedSomeone => 'أحد أفراد العائلة';

  @override
  String get shareSaveFailed => 'تعذّر تغيير المشاركة. حاول مرة أخرى.';

  @override
  String get settingsSharedReminders => 'مشاركات العائلة';

  @override
  String get settingsSharedRemindersHint => 'تذكيرات لما تشاركه عائلتك';

  @override
  String get docFormCategory => 'الفئة';

  @override
  String get docFormDocType => 'نوع المستند';

  @override
  String get docFormDocTypeHint => 'اختياري. يساعد على تذكيرك في الوقت المناسب';

  @override
  String get docTypeUnknown => 'نوع آخر';

  @override
  String get docTypeNone => 'بدون نوع';

  @override
  String get docTypeSearch => 'ابحث في الأنواع';

  @override
  String get docTypeNoMatch => 'لا يوجد نوع مطابق. اختر «بدون نوع» وحدّد الفئة بنفسك.';

  @override
  String get docTypePassport => 'جواز السفر';

  @override
  String get docTypeNationalId => 'بطاقة الهوية الوطنية';

  @override
  String get docTypeDrivingLicence => 'رخصة القيادة';

  @override
  String get docTypeCarRegistration => 'تسجيل المركبة';

  @override
  String get docTypeCarInsurance => 'تأمين المركبة';

  @override
  String get docTypeHealthInsurance => 'التأمين الصحي';

  @override
  String get checklistCurrentDocument => 'مستندك الحالي';

  @override
  String get checklistPhoto => 'صورة حديثة';

  @override
  String get checklistApplicationForm => 'نموذج الطلب';

  @override
  String get checklistFee => 'الرسوم';

  @override
  String get checklistProofOfAddress => 'إثبات العنوان';

  @override
  String get checklistValidInsurance => 'تأمين ساري المفعول';

  @override
  String get checklistVehicleInspection => 'فحص المركبة';

  @override
  String get checklistEyeTest => 'فحص النظر';

  @override
  String get settingsHomeCountry => 'مكان إقامتك';

  @override
  String get settingsHomeCountryHint => 'يعرض المستندات المستخدمة هناك';

  @override
  String get countryUnitedArabEmirates => 'الإمارات العربية المتحدة';

  @override
  String get countrySaudiArabia => 'المملكة العربية السعودية';

  @override
  String get countryOther => 'مكان آخر';

  @override
  String docTypeLeadTime(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يستغرق التجديد عادةً $days يوم تقريبًا',
      many: 'يستغرق التجديد عادةً $days يومًا تقريبًا',
      few: 'يستغرق التجديد عادةً $days أيام تقريبًا',
      two: 'يستغرق التجديد عادةً يومين تقريبًا',
      one: 'يستغرق التجديد عادةً يومًا واحدًا تقريبًا',
    );
    return '$_temp0';
  }
}
