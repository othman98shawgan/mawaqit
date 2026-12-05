// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get language => 'العربية';

  @override
  String get appName => 'مواقيت بيت المقدس';

  @override
  String get fajrString => 'الفجر';

  @override
  String get shuruqString => 'الشروق';

  @override
  String get duhrString => 'الظهر';

  @override
  String get asrString => 'العصر';

  @override
  String get maghribString => 'المغرب';

  @override
  String get ishaString => 'العشاء';

  @override
  String timeUntil(String prayer) {
    return 'الوقت المتبقي حتى $prayer:';
  }

  @override
  String timeSince(String prayer) {
    return 'الوقت المنقضي منذ $prayer:';
  }

  @override
  String get calendarString => 'تقويم الصلاة';

  @override
  String get todayTooltip => 'اليوم';

  @override
  String get dstTooltip => 'التوقيت الصيفي/الشتوي';

  @override
  String get prevoiusDayTooltip => 'اليوم السابق';

  @override
  String get nextDayTooltip => 'اليوم التالي';

  @override
  String get qiblaString => 'القبلة';

  @override
  String get ourAppsString => 'تطبيقاتنا';

  @override
  String get contactUsString => 'للتواصل معنا';

  @override
  String get shareString => 'مشاركة';

  @override
  String get shareMessageTitle => 'مواقيت الصلاة ليوم';

  @override
  String get shareMessageDownload =>
      'لتحميل تطبيق مواقيت بيت المقدس عبر متجر جوجل';

  @override
  String get dhikrString => 'المسبحة';

  @override
  String get missedPrayersString => 'الصلوات الفائتة';

  @override
  String get notificationsString => 'التنبيهات';

  @override
  String get cancelPrayersTooltip => 'إلغاء الصلوات';

  @override
  String get settingsString => 'الإعدادات';

  @override
  String get resetCountTooltip => 'تصفير العداد';

  @override
  String get missedPrayersClearAll => 'مسح الكل';

  @override
  String get confirmString => 'تأكيد';

  @override
  String get cancelString => 'إلغاء';

  @override
  String get closeString => 'إغلاق';

  @override
  String get missedPrayersClearAllMessage =>
      'هل أنت متأكد من رغبتك في مسح كل الصلوات الفائتة؟';

  @override
  String get addMissedPrayersTitle => 'إضافة صلوات فائتة';

  @override
  String get addWeekString => 'إضافة أسبوع';

  @override
  String get addMonthString => 'إضافة شهر';

  @override
  String get addYearString => 'إضافة سنة';

  @override
  String get reminderDialogTitle => 'تذكير للصلاة';

  @override
  String get reminderDialogMessage => 'تعيين تذكير للصلاة';

  @override
  String reminderPrayerMessage(num reminder) {
    final intl.NumberFormat reminderNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String reminderString = reminderNumberFormat.format(reminder);

    return 'التذكير لكل صلاة: $reminderString';
  }

  @override
  String get settingsGeneralSection => 'عام';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsDarkMode => 'الوضع الليلي';

  @override
  String get settingsAutoDst => 'التوقيت الصيفي التلقائي';

  @override
  String get settingsAutoDstEnabled => 'تلقائي';

  @override
  String get settingsAutoDstDisabled => 'يدوي';

  @override
  String get settingsDaylightSaving => 'التوقيت الصيفي';

  @override
  String get settingsSummerTime => 'التوقيت الصيفي';

  @override
  String get settingsWinterTime => 'التوقيت الشتوي';

  @override
  String get settingsNotificationsSection => 'التنبيهات';

  @override
  String get settingsSendNotifications => 'إرسال التنبيهات';

  @override
  String get settingsPrayerReminder => 'تذكير الصلاة';

  @override
  String settingsPrayerReminderDescription(num reminder) {
    final intl.NumberFormat reminderNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String reminderString = reminderNumberFormat.format(reminder);

    return '$reminderString';
  }

  @override
  String get settingsPrayerReminderDescriptionOff => 'معطل';

  @override
  String get settingsDhikrSection => 'المسبحة';

  @override
  String get settingsDhikrVibrateOnTap => 'الاهتزاز عند العد';

  @override
  String get settingsDhikrVibrateOnTarget => 'الاهتزاز في نهاية الدورة';

  @override
  String get settingsTarget => 'الدورة';

  @override
  String settingsTargetDescription(num dhikrTarget) {
    final intl.NumberFormat dhikrTargetNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String dhikrTargetString =
        dhikrTargetNumberFormat.format(dhikrTarget);

    return 'الدورة الحالية هي: $dhikrTargetString';
  }

  @override
  String get settingsHelpSection => 'مساعدة';

  @override
  String get settingsResetNotifications => 'إعادة تعيين التنبيهات';

  @override
  String get targetDialogTitle => 'الهدف';

  @override
  String get languageDialogTitle => 'اللغة';

  @override
  String notificationsPrayerTimeTitle(String prayer) {
    return 'حان موعد صلاة $prayer';
  }

  @override
  String get notificationsShuruqPrayerTimeTitle => 'حان وقت الشروق';

  @override
  String get notificationsShuruqBody => 'صلاة الضحى بعد 20 دقيقة';

  @override
  String notificationsReminderTitle(String prayer, num reminder) {
    final intl.NumberFormat reminderNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String reminderString = reminderNumberFormat.format(reminder);

    return 'أذان صلاة $prayer بعد $reminderString دقيقة';
  }

  @override
  String notificationsReminderTitleMinutes(String prayer, num reminder) {
    final intl.NumberFormat reminderNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String reminderString = reminderNumberFormat.format(reminder);

    return 'أذان صلاة $prayer بعد $reminderString دقائق';
  }

  @override
  String notificationsShuruqReminderTitle(num reminder) {
    final intl.NumberFormat reminderNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String reminderString = reminderNumberFormat.format(reminder);

    return 'الشروق بعد $reminderString دقيقة';
  }

  @override
  String notificationsShuruqReminderTitleMinutes(num reminder) {
    final intl.NumberFormat reminderNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String reminderString = reminderNumberFormat.format(reminder);

    return 'الشروق بعد $reminderString دقائق';
  }

  @override
  String get citySelect => 'اختيار المدينة';

  @override
  String get cityCurrnet => 'المدينة الحالية';

  @override
  String get alQuds => 'القدس';

  @override
  String get kfarKama => 'كفر كما';

  @override
  String get ramallah => 'رام الله';

  @override
  String get bethlehem => 'بيت لحم';

  @override
  String get jenin => 'جنين';

  @override
  String get nablus => 'نابلس';

  @override
  String get nazareth => 'الناصرة';

  @override
  String get ummAlFahm => 'ام الفحم';

  @override
  String get jericho => 'أريحا';

  @override
  String get tiberias => 'طبريا';

  @override
  String get safad => 'صفد';

  @override
  String get beisan => 'بيسان';

  @override
  String get haifa => 'حيفا';

  @override
  String get acre => 'عكا';

  @override
  String get tulkarm => 'طولكرم';

  @override
  String get kafrQasim => 'كفر قاسم';

  @override
  String get tayibe => 'الطيبة';

  @override
  String get alKhalil => 'الخليل';

  @override
  String get alLid => 'اللد';

  @override
  String get ramla => 'الرملة';

  @override
  String get qalqilya => 'قلقيلية';

  @override
  String get birAsSaba => 'بئر السبع';

  @override
  String get jaffa => 'يافا';

  @override
  String get gaza => 'غزة';

  @override
  String get rafah => 'رفح';

  @override
  String get khanYunis => 'خانيونس';

  @override
  String get deirAlBalah => 'دير البلح';

  @override
  String get min1BeforeAlQuds => '1 دقائق قبل القدس';

  @override
  String get min2BeforeAlQuds => '2 دقائق قبل القدس';

  @override
  String get min3BeforeAlQuds => '3 دقائق قبل القدس';

  @override
  String get min1AfterAlQuds => '1 دقائق بعد القدس';

  @override
  String get min2AfterAlQuds => '2 دقائق بعد القدس';

  @override
  String get min3AfterAlQuds => '3 دقائق بعد القدس';

  @override
  String get dstSummerNotificationTitle => 'بدء التوقيت الصيفي غداً';

  @override
  String get dstSummerNotificationBody =>
      'سيتم تقديم الساعة 60 دقيقة الليلة. يرجى الانتباه لموعد صلاة الفجر غداً.';

  @override
  String get dstWinterNotificationTitle => 'بدء التوقيت الشتوي غداً';

  @override
  String get dstWinterNotificationBody =>
      'سيتم تأخير الساعة 60 دقيقة الليلة. يرجى الانتباه لموعد صلاة الفجر غداً.';

  @override
  String get prayerNotificationChannelName => 'أوقات الصلاة';

  @override
  String get prayerNotificationChannelDescription =>
      'تنبيهات عند حلول وقت الصلاة';

  @override
  String get reminderNotificationChannelName => 'تذكير الصلاة';

  @override
  String get reminderNotificationChannelDescription =>
      'تنبيهات تذكيرية قبل دخول وقت الصلاة';

  @override
  String get dstNotificationChannelName => 'التوقيت الصيفي والشتوي';

  @override
  String get dstNotificationChannelDescription =>
      'تنبيهات تغيير التوقيت الصيفي والشتوي';

  @override
  String developerModeSteps(int count) {
    return 'أنت على بعد $count نقرات من تفعيل وضع المطور';
  }

  @override
  String get developerModeEnabled => 'تم تفعيل وضع المطور!';

  @override
  String get developerModeDisabled => 'تم تعطيل وضع المطور';

  @override
  String get notificationTesting => 'اختبار الإشعارات';

  @override
  String appVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get testFajrTitle => 'تجربة أذان الفجر';

  @override
  String get testFajrBody => 'حان الآن موعد صلاة الفجر';

  @override
  String get dateNotSpecified => 'تاريخ غير محدد';

  @override
  String get notSpecified => 'غير محدد';

  @override
  String get dueNow => 'حان وقته';

  @override
  String inDaysHours(int days, int hours) {
    return 'بعد $days يوم و $hours س';
  }

  @override
  String inDays(int days) {
    return 'بعد $days يوم';
  }

  @override
  String inHoursMinutes(int hours, int minutes) {
    return 'بعد $hours س و $minutes د';
  }

  @override
  String inHours(int hours) {
    return 'بعد $hours س';
  }

  @override
  String inMinutes(int minutes) {
    return 'بعد $minutes دقيقة';
  }

  @override
  String inSeconds(int seconds) {
    return 'بعد $seconds ثانية';
  }

  @override
  String get testNotificationTitle => 'إشعار تجريبي';

  @override
  String get testNotificationBody =>
      'هذا إشعار تجريبي للتأكد من وصول التنبيهات';

  @override
  String get testScheduledNotificationTitle => 'إشعار تجريبي مجدول';

  @override
  String get testScheduledNotificationBody =>
      'هذا إشعار تجريبي مجدول للتأكد من التنبيهات';

  @override
  String get instantNotificationSent => 'تم إرسال الإشعار الفوري';

  @override
  String notificationScheduledInSeconds(int seconds) {
    return 'تم جدولة الإشعار بعد $seconds ثوانٍ';
  }

  @override
  String notificationCancelled(int id) {
    return 'تم إلغاء الإشعار ($id)';
  }

  @override
  String get allNotificationsCancelled => 'تم إلغاء جميع الإشعارات';

  @override
  String get refreshTooltip => 'تحديث';

  @override
  String get statusGranted => 'مفعل ومسموح';

  @override
  String get statusPermanentlyDenied => 'مرفوض بشكل دائم';

  @override
  String get statusDenied => 'غير مسموح';

  @override
  String get statusRestricted => 'غير مسموح';

  @override
  String get notificationPermissionStatus => 'حالة إذن الإشعارات';

  @override
  String get notificationPermissionDescription =>
      'يتطلب نظام أندرويد و iOS الإذن لعرض التنبيهات والأذان عند حلول وقت الصلاة.';

  @override
  String get requestPermission => 'طلب الإذن';

  @override
  String get appSettings => 'إعدادات النظام';

  @override
  String get exactAlarmsPermission => 'إذن التنبيهات الدقيقة (Exact Alarms)';

  @override
  String get exactAlarmsDescription =>
      'يتطلب نظام أندرويد 12 فأحدث إذناً خاصاً لجدولة الأذان والتنبيهات في وقتها بالدقيقة والثانية.';

  @override
  String get requestExactAlarmsPermission => 'طلب إذن التنبيهات الدقيقة';

  @override
  String get sendTestNotificationSection => 'إرسال إشعار تجريبي';

  @override
  String get notificationTitleLabel => 'عنوان الإشعار';

  @override
  String get notificationBodyLabel => 'نص الإشعار';

  @override
  String get scheduleDelayLabel => 'جدولة الإشعار بعد:';

  @override
  String get oneMinute => 'دقيقة';

  @override
  String secondsCount(int seconds) {
    return '$seconds ثوانٍ';
  }

  @override
  String get sendInstant => 'إرسال فوري';

  @override
  String get schedule => 'جدولة';

  @override
  String get activePendingNotifications => 'الإشعارات المجدولة النشطة';

  @override
  String get activePendingNotificationsDescription =>
      'قائمة التنبيهات المسجلة حالياً لدى نظام التشغيل في انتظار وقت التفعيل.';

  @override
  String get noPendingNotifications => 'لا توجد إشعارات مجدولة حالياً';

  @override
  String get untitled => 'بدون عنوان';

  @override
  String get deleteTooltip => 'حذف';

  @override
  String get cancelAllNotifications => 'إلغاء مسح جميع الإشعارات';

  @override
  String get contactUsEmailSubject => 'تطبيق مواقيت بيت المقدس';

  @override
  String get contactUsEmailBody => 'السلام عليكم ورحمة الله، \n';

  @override
  String get daylightSavingDialogTitle => 'التوقيت الصيفي';

  @override
  String get daylightSavingStatus => 'حالة التوقيت الصيفي: ';

  @override
  String get alarmSection => 'منبهات الصلاة';

  @override
  String get fajrAlarm => 'منبه الفجر';

  @override
  String prayerAlarmTitle(String prayer) {
    return 'منبه $prayer';
  }

  @override
  String get enableAlarm => 'تفعيل المنبه';

  @override
  String get alarmSound => 'نغمة المنبه';

  @override
  String get soundAlaqsa => 'أذان المسجد الأقصى';

  @override
  String get soundMakkah => 'أذان المسجد الحرام';

  @override
  String get soundMadina => 'أذان المسجد النبوي';

  @override
  String get soundSystem => 'نغمة منبه النظام';

  @override
  String get soundSilent => 'صامت (اهتزاز فقط)';

  @override
  String get alarmOffset => 'وقت التنبيه';

  @override
  String get alarmOffsetExact => 'في موعد الصلاة تماماً (0 د)';

  @override
  String alarmOffsetBefore(int minutes) {
    return 'قبل $minutes دقيقة';
  }

  @override
  String get alarmSnooze => 'غفوة';

  @override
  String get alarmSnoozeDuration => 'مدة الغفوة';

  @override
  String alarmSnoozeMinutes(int minutes) {
    return '$minutes دقائق';
  }

  @override
  String get alarmSnoozeOff => 'معطلة';

  @override
  String get alarmDismiss => 'إيقاف';

  @override
  String alarmRingingTitle(String prayer) {
    return 'منبه $prayer';
  }

  @override
  String alarmNowTimeMessage(String prayer) {
    return 'حان الآن موعد $prayer';
  }

  @override
  String alarmRemainingTimeMessage(int minutes, String prayer) {
    return 'بقي $minutes دقيقة على موعد $prayer';
  }

  @override
  String get alarmWakeupDhikr =>
      'الحمد لله الذي أحيانا بعد ما أماتنا وإليه النشور';

  @override
  String get batteryOptimizationTitle => 'تحسين البطارية';

  @override
  String get batteryOptimizationDesc =>
      'لضمان عمل منبه الصلاة بدقة عندما يكون الهاتف مقفلاً، يرجى استثناء تطبيق مواقيت من تحسين البطارية.';

  @override
  String get batteryOptimizationDisabled =>
      'تم استثناء التطبيق (التنبيه مضمون)';

  @override
  String get batteryOptimizationEnabled =>
      'تحسين البطارية مفعل (قد يتأخر المنبه)';

  @override
  String get disableBatteryOptimization => 'تعطيل تحسين البطارية';

  @override
  String get soundAbdulbasit => 'أذان الشيخ عبد الباسط عبد الصمد';

  @override
  String get soundMinshawi => 'أذان الشيخ محمد صديق المنشاوي';

  @override
  String get soundHussary => 'أذان الشيخ محمود خليل الحصري';

  @override
  String get soundNafees => 'أذان الشيخ أحمد النفيس';

  @override
  String get testAlarmTitle => 'اختبار منبه الصلاة';

  @override
  String get testAlarmDesc =>
      'تشغيل منبه تجريبي للتأكد من الصوت التكراري، واستيقاظ الشاشة أثناء القفل، وأزرار الإيقاف والغفوة.';

  @override
  String triggerAlarmInSeconds(int seconds) {
    return 'تشغيل المنبه بعد $seconds ثوانٍ';
  }

  @override
  String get testAlarmLockHint =>
      'ملاحظة: اقفل شاشة هاتفك بعد الضغط للتأكد من استيقاظ الشاشة أثناء القفل!';

  @override
  String get configuredPrayerAlarms => 'منبهات الصلوات المضبوطة';

  @override
  String get configuredPrayerAlarmsDesc =>
      'حالة وإعدادات المنبه لكل صلاة من الصلوات الخمس والشروق.';

  @override
  String alarmScheduledInSeconds(int seconds) {
    return 'تم جدولة المنبه التجريبي بعد $seconds ثوانٍ. اقفل شاشتك الآن!';
  }

  @override
  String get activeInOs => 'نشط لدى النظام';

  @override
  String get testAlarmButton => 'اختبار المنبه (5 ث)';

  @override
  String get fullScreenIntentTitle => 'إذن منبه شاشة القفل';

  @override
  String get fullScreenIntentDesc =>
      'يتطلب أندرويد 14 منح إذن لعرض المنبه وإيقاظ الشاشة تلقائياً أثناء قفل الهاتف.';

  @override
  String get fullScreenIntentAction => 'منح الإذن';

  @override
  String get alarmDelay => 'التأخير';

  @override
  String get fullScreenIntentGranted => 'إذن منبه شاشة القفل مفعّل';

  @override
  String get prayersTabString => 'المواقيت';

  @override
  String get calendarTabString => 'التقويم';

  @override
  String get moreString => 'المزيد';

  @override
  String daylightDuration(int hours, int minutes) {
    return 'النهار: $hours س $minutes د';
  }

  @override
  String fastingDuration(int hours, int minutes) {
    return 'الصيام: $hours س $minutes د';
  }

  @override
  String get settingsNavBarStyle => 'شريط التنقل';

  @override
  String get navBarStyleFloating => 'عائم';

  @override
  String get navBarStyleDocked => 'مثبت';

  @override
  String get qiblaDirection => 'اتجاه القبلة';

  @override
  String get deviceHeading => 'اتجاه الهاتف';

  @override
  String distanceToMakkah(String km) {
    return '$km كم إلى مكة المكرمة';
  }

  @override
  String get qiblaAligned => 'أنت باتجاه القبلة';

  @override
  String get qiblaTurnInstruction => 'أدِر هاتفك باتجاه رمز الكعبة المشرفة';

  @override
  String get qiblaCalibrateHint =>
      'دقة البوصلة منخفضة. حرّك الهاتف على شكل رقم 8 للمعايرة.';

  @override
  String get qiblaLocationPermissionTitle => 'مطلوب إذن الموقع';

  @override
  String get qiblaLocationPermissionDesc =>
      'نحتاج إلى موقعك الحالي عبر GPS لحساب اتجاه القبلة الدقيق والمسافة إلى مكة المكرمة أينما كنت.';

  @override
  String get qiblaLocationServicesDisabledTitle => 'خدمات الموقع معطلة';

  @override
  String get qiblaLocationServicesDisabledDesc =>
      'يرجى تفعيل خدمات الموقع (GPS) في جهازك لتحديد اتجاه القبلة.';

  @override
  String get enableLocationServices => 'تفعيل الموقع';

  @override
  String get qiblaSearchingLocation => 'جاري تحديد موقعك عبر GPS...';

  @override
  String get qiblaNoCompassSensor =>
      'لم يتم العثور على مستشعر البوصلة في هذا الجهاز. يتم عرض زاوية القبلة بالنسبة للشمال.';

  @override
  String get openArQiblaFinder => 'قبلة الواقع المعزز (Google)';

  @override
  String get northShort => 'ش';

  @override
  String get eastShort => 'ق';

  @override
  String get southShort => 'ج';

  @override
  String get westShort => 'غ';

  @override
  String get qiblaCalibrateTitle =>
      'دقة البوصلة منخفضة — حرّك الهاتف على شكل 8';

  @override
  String get qiblaWaitingForCompass => 'بانتظار إشارة البوصلة...';

  @override
  String get qiblaStaticNorthStatus => 'زاوية القبلة بالنسبة للشمال الحقيقي';

  @override
  String get qiblaWeakGpsHint =>
      'إشارة GPS ضعيفة. اقترب من نافذة أو اخرج لمكان مفتوح، أو استخدم مدينتك المحددة مؤقتاً.';

  @override
  String useSelectedCityFallback(String city) {
    return 'استخدام $city';
  }

  @override
  String usingCityFallbackBanner(String city) {
    return 'يتم استخدام إحداثيات $city بانتظار إشارة GPS';
  }

  @override
  String get alarmModeAdhan => 'أذان';

  @override
  String get alarmModeDefault => 'نغمة النظام';

  @override
  String get alarmModeSilent => 'إيقاف';

  @override
  String get alarmBeforePrayerSection => 'منبه قبل الصلاة';

  @override
  String get alarmBeforeLabel => 'تنبيه قبل';

  @override
  String get alarmNoPreAlert => 'في موعد الصلاة';

  @override
  String alarmMinutesValue(int minutes) {
    return '$minutes د';
  }

  @override
  String get alarmApplyToAll => 'تعيين هذا لكل الصلوات';

  @override
  String get alarmAppliedToAll => 'تم التعيين لكل الصلوات';

  @override
  String get alarmsNotRingingTitle => 'المنبهات لا تصل؟';

  @override
  String get alarmsNotRingingDesc =>
      'بعض هواتف أندرويد تغلق التطبيقات في الخلفية بشكل صارم. اضغط لاستثناء مواقيت.';

  @override
  String get alarmVibrateOnly => 'اهتزاز فقط';

  @override
  String alarmRingsAt(String time) {
    return 'المنبه الساعة $time';
  }

  @override
  String get mathuratTitle => 'المأثورات';

  @override
  String get mathuratMorning => 'الصباح';

  @override
  String get mathuratEvening => 'المساء';

  @override
  String get mathuratReset => 'إعادة ضبط';

  @override
  String get mathuratCompletedTitle => 'تم إتمام جميع الأذكار';

  @override
  String get mathuratCompletedSubtitle => 'تقبل الله ذكركم';

  @override
  String mathuratRemainingCount(int count) {
    return 'المتبقي $count';
  }

  @override
  String get mathuratHadithTitle => 'الحديث والمصدر';

  @override
  String get mathuratNoHadith => 'لم يُضف مصدر الحديث لهذا الذكر بعد.';

  @override
  String get mathuratShareTooltip => 'مشاركة';

  @override
  String get mathuratShareReward => 'شارك الفضل';

  @override
  String get mathuratVibrateOn => 'الاهتزاز مفعّل';

  @override
  String get mathuratVibrateOff => 'الاهتزاز متوقف';

  @override
  String get prayerAlertsTitle => 'تنبيهات الصلاة';

  @override
  String get alertModeNotification => 'إشعار';

  @override
  String get alertModeOff => 'إيقاف';

  @override
  String get prePrayerReminderLabel => 'تذكير قبل الصلاة';

  @override
  String get alertsMasterDisabledBanner => 'الإشعارات متوقفة مؤقتاً';

  @override
  String get alertsMasterEnableAction => 'تفعيل';

  @override
  String alertNotifiesAt(String time) {
    return 'إشعار الساعة $time';
  }

  @override
  String get noPrayerTimesForDate => 'لا توجد مواقيت صلاة لهذا التاريخ';

  @override
  String get customPrayerTimesTitle => 'مواقيت صلاة مخصصة';

  @override
  String get customPrayerTimesSubtitle => 'استيراد ملف CSV أو تنزيل القالب';

  @override
  String get downloadTemplateButton => 'تنزيل قالب CSV';

  @override
  String get downloadTemplateDesc =>
      'احفظ ملف CSV لـ 366 يوماً (Date,Fajr,Shuruq,Duhr,Asr,Maghrib,Isha)، عدّله لمدينتك، ثم استورده أدناه.';

  @override
  String get templateSavedSuccess => 'تم حفظ القالب بنجاح';

  @override
  String get importCsvButton => 'استيراد ملف CSV';

  @override
  String get savedPlacesSection => 'الأماكن المستوردة';

  @override
  String get noCustomPlacesYet => 'لم يتم استيراد أي أماكن مخصصة بعد.';

  @override
  String get placeNameLabel => 'اسم المكان';

  @override
  String get placeNameRequired => 'يرجى إدخال اسم المكان';

  @override
  String get csvDstModeTitle => 'التوقيت الصيفي في ملف CSV';

  @override
  String get csvDstIncludesDst =>
      'يتضمن التوقيت الصيفي (استخدام الأوقات كما هي)';

  @override
  String get csvDstWinterOnly =>
      'بالتوقيت الشتوي فقط (تطبيق التوقيت الصيفي للتطبيق)';

  @override
  String get csvDstIncludesDstShort => 'يشمل التوقيت الصيفي';

  @override
  String get csvDstWinterOnlyShort => 'توقيت شتوي (+صيفي التطبيق)';

  @override
  String get missingDatesAlertTitle => 'تنبيه: توجد تواريخ مفقودة';

  @override
  String missingDatesAlertBody(int missing, int populated) {
    return '$missing من أصل 366 يوماً بدون مواقيت ($populated يوماً محمّلاً). ستبقى التواريخ المفقودة فارغة بدون مواقيت أو إشعارات.';
  }

  @override
  String missingDaysBadge(int count) {
    return '$count يوم مفقود';
  }

  @override
  String previewSampleDate(String date) {
    return 'معاينة ($date)';
  }

  @override
  String get saveAndActivateButton => 'حفظ وتفعيل';

  @override
  String get saveChangesButton => 'حفظ التغييرات';

  @override
  String get editPlaceTitle => 'تعديل المكان';

  @override
  String get deletePlaceTitle => 'حذف المكان';

  @override
  String deletePlaceConfirm(String name) {
    return 'حذف \"$name\"؟ إذا كان مفعّلاً، سيعود التطبيق إلى القدس.';
  }

  @override
  String placeActivatedSuccess(String name) {
    return 'تم تفعيل \"$name\"';
  }

  @override
  String get csvImportErrorTitle => 'ملف CSV غير صالح';

  @override
  String get csvErrorFileTooLarge =>
      'حجم الملف كبير جداً (الحد الأقصى 2 ميجابايت).';

  @override
  String get csvErrorUnreadable => 'تعذّر قراءة الملف كنص UTF-8.';

  @override
  String get csvErrorEmpty => 'ملف CSV المختار فارغ.';

  @override
  String csvErrorMissingColumns(String columns) {
    return 'أعمدة مطلوبة مفقودة: $columns';
  }

  @override
  String csvErrorInvalidDate(int row, String value) {
    return 'السطر $row: تاريخ غير صالح \"$value\". الصيغة المطلوبة MM.DD (مثال 01.15).';
  }

  @override
  String csvErrorDuplicateDate(int row, String value) {
    return 'السطر $row: تاريخ مكرر \"$value\".';
  }

  @override
  String csvErrorIncompleteRow(int row, String date) {
    return 'السطر $row ($date): يجب تعبئة جميع الصلوات الست أو تركها جميعاً فارغة.';
  }

  @override
  String csvErrorInvalidTime(int row, String value) {
    return 'السطر $row: وقت غير صالح \"$value\". الصيغة المطلوبة HH:MM بنظام 24 ساعة.';
  }

  @override
  String csvErrorInvalidOrder(int row, String date) {
    return 'السطر $row ($date): يجب أن تكون أوقات الصلاة مرتبة تصاعدياً بنظام 24 ساعة (الفجر < الشروق < الظهر < العصر < المغرب < العشاء).';
  }

  @override
  String get csvErrorNoValidRows =>
      'لم يتم العثور على أي صفوف صالحة لمواقيت الصلاة في الملف.';
}
