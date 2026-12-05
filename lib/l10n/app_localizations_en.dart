// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'English';

  @override
  String get appName => 'Mawaqit Al-Quds';

  @override
  String get fajrString => 'Fajr';

  @override
  String get shuruqString => 'Shuruq';

  @override
  String get duhrString => 'Duhr';

  @override
  String get asrString => 'Asr';

  @override
  String get maghribString => 'Maghrib';

  @override
  String get ishaString => 'Isha';

  @override
  String timeUntil(String prayer) {
    return 'Time until $prayer:';
  }

  @override
  String timeSince(String prayer) {
    return 'Time since $prayer:';
  }

  @override
  String get calendarString => 'Prayers Calendar';

  @override
  String get todayTooltip => 'Today';

  @override
  String get dstTooltip => 'Daylight Saving Mode';

  @override
  String get prevoiusDayTooltip => 'Prevoius Day';

  @override
  String get nextDayTooltip => 'Next Day';

  @override
  String get qiblaString => 'Qibla';

  @override
  String get ourAppsString => 'Our Apps';

  @override
  String get contactUsString => 'Contact Us';

  @override
  String get shareString => 'Share';

  @override
  String get shareMessageTitle => 'Prayer Times for';

  @override
  String get shareMessageDownload => 'Download Mawaqit Al-Quds using';

  @override
  String get dhikrString => 'Tasbeeh Counter';

  @override
  String get missedPrayersString => 'Missed Prayers';

  @override
  String get notificationsString => 'Notifications';

  @override
  String get cancelPrayersTooltip => 'Cancel Prayers';

  @override
  String get settingsString => 'Settings';

  @override
  String get resetCountTooltip => 'Reset Count';

  @override
  String get missedPrayersClearAll => 'Clear All';

  @override
  String get confirmString => 'Confirm';

  @override
  String get cancelString => 'Cancel';

  @override
  String get closeString => 'Close';

  @override
  String get missedPrayersClearAllMessage =>
      'Are you sure you want to clear all missed prayers?';

  @override
  String get addMissedPrayersTitle => 'Add missed prayers';

  @override
  String get addWeekString => 'Add Week';

  @override
  String get addMonthString => 'Add Month';

  @override
  String get addYearString => 'Add Year';

  @override
  String get reminderDialogTitle => 'Prayer reminder';

  @override
  String get reminderDialogMessage => 'Set prayer reminder';

  @override
  String reminderPrayerMessage(num reminder) {
    final intl.NumberFormat reminderNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String reminderString = reminderNumberFormat.format(reminder);

    return 'Reminder for each prayer: $reminderString';
  }

  @override
  String get settingsGeneralSection => 'General';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsDarkMode => 'Dark Mode';

  @override
  String get settingsAutoDst => 'Automatic Daylight Saving';

  @override
  String get settingsAutoDstEnabled => 'Automatic';

  @override
  String get settingsAutoDstDisabled => 'Manual';

  @override
  String get settingsDaylightSaving => 'Daylight Saving';

  @override
  String get settingsSummerTime => 'Summer Time';

  @override
  String get settingsWinterTime => 'Winter Time';

  @override
  String get settingsNotificationsSection => 'Notifications';

  @override
  String get settingsSendNotifications => 'Send Notifications';

  @override
  String get settingsPrayerReminder => 'Prayer Reminder';

  @override
  String settingsPrayerReminderDescription(num reminder) {
    final intl.NumberFormat reminderNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String reminderString = reminderNumberFormat.format(reminder);

    return '$reminderString mins';
  }

  @override
  String get settingsPrayerReminderDescriptionOff => 'Off';

  @override
  String get settingsDhikrSection => 'Tasbeeh';

  @override
  String get settingsDhikrVibrateOnTap => 'Vibrate on each Tap';

  @override
  String get settingsDhikrVibrateOnTarget => 'Vibrate on finishing Cycle';

  @override
  String get settingsTarget => 'Cycle length';

  @override
  String settingsTargetDescription(num dhikrTarget) {
    final intl.NumberFormat dhikrTargetNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String dhikrTargetString =
        dhikrTargetNumberFormat.format(dhikrTarget);

    return 'Current Cycle is: $dhikrTargetString';
  }

  @override
  String get settingsHelpSection => 'Help';

  @override
  String get settingsResetNotifications => 'Reset Notifications';

  @override
  String get targetDialogTitle => 'Counter target';

  @override
  String get languageDialogTitle => 'Language';

  @override
  String notificationsPrayerTimeTitle(String prayer) {
    return 'Time for $prayer';
  }

  @override
  String get notificationsShuruqPrayerTimeTitle => 'Time for Shuruq';

  @override
  String get notificationsShuruqBody => 'Duha is in 20 minutes';

  @override
  String notificationsReminderTitle(String prayer, num reminder) {
    final intl.NumberFormat reminderNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String reminderString = reminderNumberFormat.format(reminder);

    return '$prayer Azan is in $reminderString minutes';
  }

  @override
  String notificationsReminderTitleMinutes(String prayer, num reminder) {
    final intl.NumberFormat reminderNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String reminderString = reminderNumberFormat.format(reminder);

    return '$prayer Azan is in $reminderString minutes';
  }

  @override
  String notificationsShuruqReminderTitle(num reminder) {
    final intl.NumberFormat reminderNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String reminderString = reminderNumberFormat.format(reminder);

    return 'Shuruq is in $reminderString minutes';
  }

  @override
  String notificationsShuruqReminderTitleMinutes(num reminder) {
    final intl.NumberFormat reminderNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String reminderString = reminderNumberFormat.format(reminder);

    return 'Shuruq is in $reminderString minutes';
  }

  @override
  String get citySelect => 'Selcet your city';

  @override
  String get cityCurrnet => 'Currnet city';

  @override
  String get alQuds => 'Al-Quds';

  @override
  String get kfarKama => 'Kfar Kama';

  @override
  String get ramallah => 'Ramallah';

  @override
  String get bethlehem => 'Bethlehem';

  @override
  String get jenin => 'Jenin';

  @override
  String get nablus => 'Nablus';

  @override
  String get nazareth => 'Nazareth';

  @override
  String get ummAlFahm => 'Umm al-Fahm';

  @override
  String get jericho => 'Jericho';

  @override
  String get tiberias => 'Tiberias';

  @override
  String get safad => 'Safad';

  @override
  String get beisan => 'Beisan';

  @override
  String get haifa => 'Haifa';

  @override
  String get acre => 'Acre';

  @override
  String get tulkarm => 'Tulkarm';

  @override
  String get kafrQasim => 'Kafr Qasim';

  @override
  String get tayibe => 'Tayibe';

  @override
  String get alKhalil => 'Al-Khalil';

  @override
  String get alLid => 'Al-Lid';

  @override
  String get ramla => 'Ramla';

  @override
  String get qalqilya => 'Qalqilya';

  @override
  String get birAsSaba => 'Bir as-Saba';

  @override
  String get jaffa => 'Jaffa';

  @override
  String get gaza => 'Gaza';

  @override
  String get rafah => 'Rafah';

  @override
  String get khanYunis => 'Khan Yunis';

  @override
  String get deirAlBalah => 'Deir al-Balah';

  @override
  String get min1BeforeAlQuds => '1 minutes before Al-Quds';

  @override
  String get min2BeforeAlQuds => '2 minutes before Al-Quds';

  @override
  String get min3BeforeAlQuds => '3 minutes before Al-Quds';

  @override
  String get min1AfterAlQuds => '1 minutes after Al-Quds';

  @override
  String get min2AfterAlQuds => '2 minutes after Al-Quds';

  @override
  String get min3AfterAlQuds => '3 minutes after Al-Quds';

  @override
  String get dstSummerNotificationTitle =>
      'Daylight Saving Time Starts Tomorrow';

  @override
  String get dstSummerNotificationBody =>
      'Clocks will move forward 1 hour tonight. Please be mindful of tomorrow\'s Fajr prayer time.';

  @override
  String get dstWinterNotificationTitle => 'Winter Time Starts Tomorrow';

  @override
  String get dstWinterNotificationBody =>
      'Clocks will move back 1 hour tonight. Please be mindful of tomorrow\'s Fajr prayer time.';

  @override
  String get prayerNotificationChannelName => 'Prayer Times';

  @override
  String get prayerNotificationChannelDescription =>
      'Notifications when prayer time arrives';

  @override
  String get reminderNotificationChannelName => 'Prayer Reminder';

  @override
  String get reminderNotificationChannelDescription =>
      'Reminder notifications before prayer time';

  @override
  String get dstNotificationChannelName => 'Daylight Saving Time';

  @override
  String get dstNotificationChannelDescription =>
      'Notifications for daylight saving time transitions';

  @override
  String developerModeSteps(int count) {
    return 'You are $count steps away from developer mode';
  }

  @override
  String get developerModeEnabled => 'Developer mode enabled!';

  @override
  String get developerModeDisabled => 'Developer mode disabled';

  @override
  String get notificationTesting => 'Notification Testing';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get testFajrTitle => 'Test Fajr Azan';

  @override
  String get testFajrBody => 'It is now time for Fajr prayer';

  @override
  String get dateNotSpecified => 'Date not specified';

  @override
  String get notSpecified => 'Not specified';

  @override
  String get dueNow => 'Due now';

  @override
  String inDaysHours(int days, int hours) {
    return 'in ${days}d ${hours}h';
  }

  @override
  String inDays(int days) {
    return 'in ${days}d';
  }

  @override
  String inHoursMinutes(int hours, int minutes) {
    return 'in ${hours}h ${minutes}m';
  }

  @override
  String inHours(int hours) {
    return 'in ${hours}h';
  }

  @override
  String inMinutes(int minutes) {
    return 'in ${minutes}m';
  }

  @override
  String inSeconds(int seconds) {
    return 'in ${seconds}s';
  }

  @override
  String get testNotificationTitle => 'Test Notification';

  @override
  String get testNotificationBody => 'This is a test notification';

  @override
  String get testScheduledNotificationTitle => 'Scheduled Test Notification';

  @override
  String get testScheduledNotificationBody =>
      'This is a scheduled test notification';

  @override
  String get instantNotificationSent => 'Instant notification sent';

  @override
  String notificationScheduledInSeconds(int seconds) {
    return 'Notification scheduled in $seconds seconds';
  }

  @override
  String notificationCancelled(int id) {
    return 'Cancelled notification ($id)';
  }

  @override
  String get allNotificationsCancelled => 'All notifications cancelled';

  @override
  String get refreshTooltip => 'Refresh';

  @override
  String get statusGranted => 'Granted';

  @override
  String get statusPermanentlyDenied => 'Permanently Denied';

  @override
  String get statusDenied => 'Denied';

  @override
  String get statusRestricted => 'Restricted';

  @override
  String get notificationPermissionStatus => 'Notification Permission';

  @override
  String get notificationPermissionDescription =>
      'Android and iOS require permission to display notifications and azan at prayer times.';

  @override
  String get requestPermission => 'Request Permission';

  @override
  String get appSettings => 'App Settings';

  @override
  String get exactAlarmsPermission => 'Exact Alarms Permission';

  @override
  String get exactAlarmsDescription =>
      'Android 12+ requires a special permission to schedule azan and reminders at exact minutes.';

  @override
  String get requestExactAlarmsPermission => 'Request Exact Alarm Permission';

  @override
  String get sendTestNotificationSection => 'Send Test Notification';

  @override
  String get notificationTitleLabel => 'Notification Title';

  @override
  String get notificationBodyLabel => 'Notification Body';

  @override
  String get scheduleDelayLabel => 'Schedule Delay:';

  @override
  String get oneMinute => '1 min';

  @override
  String secondsCount(int seconds) {
    return '${seconds}s';
  }

  @override
  String get sendInstant => 'Send Instant';

  @override
  String get schedule => 'Schedule';

  @override
  String get activePendingNotifications => 'Active Pending Notifications';

  @override
  String get activePendingNotificationsDescription =>
      'List of notifications currently registered with the OS awaiting trigger time.';

  @override
  String get noPendingNotifications => 'No pending notifications';

  @override
  String get untitled => 'Untitled';

  @override
  String get deleteTooltip => 'Delete';

  @override
  String get cancelAllNotifications => 'Cancel All Notifications';

  @override
  String get contactUsEmailSubject => 'Mawaqit Al-Quds App';

  @override
  String get contactUsEmailBody => 'Peace be upon you,\n';

  @override
  String get daylightSavingDialogTitle => 'Daylight saving time';

  @override
  String get daylightSavingStatus => 'Daylight saving time is: ';

  @override
  String get alarmSection => 'Prayer Alarms';

  @override
  String get fajrAlarm => 'Fajr Alarm';

  @override
  String prayerAlarmTitle(String prayer) {
    return '$prayer Alarm';
  }

  @override
  String get enableAlarm => 'Enable Alarm';

  @override
  String get alarmSound => 'Alarm Sound';

  @override
  String get soundAlaqsa => 'Al-Aqsa Mosque Adhan';

  @override
  String get soundMakkah => 'Makkah Adhan';

  @override
  String get soundMadina => 'Madinah Adhan';

  @override
  String get soundSystem => 'System Default Alarm';

  @override
  String get soundSilent => 'Silent (Vibrate only)';

  @override
  String get alarmOffset => 'Alarm Time';

  @override
  String get alarmOffsetExact => 'At prayer time (0m)';

  @override
  String alarmOffsetBefore(int minutes) {
    return '$minutes min before';
  }

  @override
  String get alarmSnooze => 'Snooze';

  @override
  String get alarmSnoozeDuration => 'Snooze Duration';

  @override
  String alarmSnoozeMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get alarmSnoozeOff => 'Disabled';

  @override
  String get alarmDismiss => 'Dismiss';

  @override
  String alarmRingingTitle(String prayer) {
    return '$prayer Alarm';
  }

  @override
  String alarmNowTimeMessage(String prayer) {
    return 'It is now time for $prayer';
  }

  @override
  String alarmRemainingTimeMessage(int minutes, String prayer) {
    return '$minutes minutes remaining until $prayer';
  }

  @override
  String get alarmWakeupDhikr =>
      'All praise is for Allah who gave us life after having taken it, and unto Him is the resurrection.';

  @override
  String get batteryOptimizationTitle => 'Battery Optimization';

  @override
  String get batteryOptimizationDesc =>
      'To ensure your prayer alarms ring reliably even when the phone is locked, please exempt Mawaqit from battery optimizations.';

  @override
  String get batteryOptimizationDisabled => 'Exempted (Alarms Reliable)';

  @override
  String get batteryOptimizationEnabled =>
      'Optimization Active (Alarms May Delay)';

  @override
  String get disableBatteryOptimization => 'Disable Battery Optimization';

  @override
  String get soundAbdulbasit => 'Abdulbasit Abdusamad';

  @override
  String get soundMinshawi => 'Mohamed Siddiq El-Minshawi';

  @override
  String get soundHussary => 'Mahmoud Khalil Al-Hussary';

  @override
  String get soundNafees => 'Ahmad Al-Nafees';

  @override
  String get testAlarmTitle => 'Test Prayer Alarm';

  @override
  String get testAlarmDesc =>
      'Trigger a test alarm to verify looping audio, lock screen wake-up, and dismiss/snooze actions.';

  @override
  String triggerAlarmInSeconds(int seconds) {
    return 'Trigger Alarm in ${seconds}s';
  }

  @override
  String get testAlarmLockHint =>
      'Tip: Lock your phone right after pressing to verify lock-screen wake-up!';

  @override
  String get configuredPrayerAlarms => 'Configured Prayer Alarms';

  @override
  String get configuredPrayerAlarmsDesc =>
      'Status and configuration of in-app prayer alarms for each prayer.';

  @override
  String alarmScheduledInSeconds(int seconds) {
    return 'Test alarm scheduled in $seconds seconds. Lock your phone now!';
  }

  @override
  String get activeInOs => 'Active in OS';

  @override
  String get testAlarmButton => 'Test Alarm (5s)';

  @override
  String get fullScreenIntentTitle => 'Full-Screen Alarm Permission';

  @override
  String get fullScreenIntentDesc =>
      'Android 14 requires permission to wake up the screen and show the alarm when your device is locked.';

  @override
  String get fullScreenIntentAction => 'Grant Permission';

  @override
  String get alarmDelay => 'Delay';

  @override
  String get fullScreenIntentGranted => 'Full-screen alarm permission granted';

  @override
  String get prayersTabString => 'Prayers';

  @override
  String get calendarTabString => 'Calendar';

  @override
  String get moreString => 'More';

  @override
  String daylightDuration(int hours, int minutes) {
    return 'Daylight: ${hours}h ${minutes}m';
  }

  @override
  String fastingDuration(int hours, int minutes) {
    return 'Fasting: ${hours}h ${minutes}m';
  }

  @override
  String get settingsNavBarStyle => 'Navigation Bar';

  @override
  String get navBarStyleFloating => 'Floating';

  @override
  String get navBarStyleDocked => 'Docked';

  @override
  String get qiblaDirection => 'Qibla Direction';

  @override
  String get deviceHeading => 'Heading';

  @override
  String distanceToMakkah(String km) {
    return '$km km to Makkah';
  }

  @override
  String get qiblaAligned => 'Facing the Qibla';

  @override
  String get qiblaTurnInstruction => 'Rotate your phone toward the Kaaba icon';

  @override
  String get qiblaCalibrateHint =>
      'Compass accuracy is low. Move your phone in a figure-8 motion to calibrate.';

  @override
  String get qiblaLocationPermissionTitle => 'Location Permission Required';

  @override
  String get qiblaLocationPermissionDesc =>
      'We need your current GPS location to calculate the exact Qibla direction and distance to Makkah wherever you are.';

  @override
  String get qiblaLocationServicesDisabledTitle => 'Location Services Disabled';

  @override
  String get qiblaLocationServicesDisabledDesc =>
      'Please enable Location Services (GPS) on your device to determine your Qibla direction.';

  @override
  String get enableLocationServices => 'Enable Location';

  @override
  String get qiblaSearchingLocation => 'Determining your GPS location...';

  @override
  String get qiblaNoCompassSensor =>
      'Compass sensor not detected on this device. Showing Qibla angle relative to North.';

  @override
  String get openArQiblaFinder => 'Google AR Qibla Finder';

  @override
  String get northShort => 'N';

  @override
  String get eastShort => 'E';

  @override
  String get southShort => 'S';

  @override
  String get westShort => 'W';

  @override
  String get qiblaCalibrateTitle => 'Low compass accuracy — move in a figure-8';

  @override
  String get qiblaWaitingForCompass => 'Waiting for compass signal...';

  @override
  String get qiblaStaticNorthStatus => 'Qibla angle from True North';

  @override
  String get qiblaWeakGpsHint =>
      'GPS signal is weak. Move near a window or outdoors, or use your selected city temporarily.';

  @override
  String useSelectedCityFallback(String city) {
    return 'Use $city';
  }

  @override
  String usingCityFallbackBanner(String city) {
    return 'Using $city coordinates while waiting for GPS';
  }

  @override
  String get alarmModeAdhan => 'Adhan';

  @override
  String get alarmModeDefault => 'Default';

  @override
  String get alarmModeSilent => 'Silent';

  @override
  String get alarmBeforePrayerSection => 'Pre-prayer alarm';

  @override
  String get alarmBeforeLabel => 'Alert before';

  @override
  String get alarmNoPreAlert => 'At prayer time';

  @override
  String alarmMinutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get alarmApplyToAll => 'Apply this to all prayers';

  @override
  String get alarmAppliedToAll => 'Applied to all prayers';

  @override
  String get alarmsNotRingingTitle => 'Alarms not ringing?';

  @override
  String get alarmsNotRingingDesc =>
      'Some Android phones restrict background apps. Tap to exempt Mawaqit from battery optimization.';

  @override
  String get alarmVibrateOnly => 'Vibrate only';

  @override
  String alarmRingsAt(String time) {
    return 'Rings at $time';
  }

  @override
  String get mathuratTitle => 'Al-Ma\'thurat';

  @override
  String get mathuratMorning => 'Morning';

  @override
  String get mathuratEvening => 'Evening';

  @override
  String get mathuratReset => 'Reset';

  @override
  String get mathuratCompletedTitle => 'All Adhkar Completed';

  @override
  String get mathuratCompletedSubtitle => 'May Allah accept your remembrance';

  @override
  String mathuratRemainingCount(int count) {
    return '$count remaining';
  }

  @override
  String get mathuratHadithTitle => 'Hadith & Source';

  @override
  String get mathuratNoHadith => 'No hadith source added yet for this dhikr.';

  @override
  String get mathuratShareTooltip => 'Share';

  @override
  String get mathuratShareReward => 'Share the reward';

  @override
  String get mathuratVibrateOn => 'Vibration on';

  @override
  String get mathuratVibrateOff => 'Vibration off';

  @override
  String get prayerAlertsTitle => 'Prayer Alerts';

  @override
  String get alertModeNotification => 'Notification';

  @override
  String get alertModeOff => 'Off';

  @override
  String get prePrayerReminderLabel => 'Pre-prayer reminder';

  @override
  String get alertsMasterDisabledBanner => 'Notifications are paused';

  @override
  String get alertsMasterEnableAction => 'Enable';

  @override
  String alertNotifiesAt(String time) {
    return 'Notifies at $time';
  }

  @override
  String get noPrayerTimesForDate => 'No prayer times available for this date';

  @override
  String get customPrayerTimesTitle => 'Custom Prayer Times';

  @override
  String get customPrayerTimesSubtitle => 'Import CSV or download template';

  @override
  String get downloadTemplateButton => 'Download CSV Template';

  @override
  String get downloadTemplateDesc =>
      'Save a 366-day CSV file (Date,Fajr,Shuruq,Duhr,Asr,Maghrib,Isha), edit it for your location, then import it below.';

  @override
  String get templateSavedSuccess => 'Template saved successfully';

  @override
  String get importCsvButton => 'Import CSV File';

  @override
  String get savedPlacesSection => 'Imported Places';

  @override
  String get noCustomPlacesYet => 'No custom places imported yet.';

  @override
  String get placeNameLabel => 'Place Name';

  @override
  String get placeNameRequired => 'Please enter a place name';

  @override
  String get csvDstModeTitle => 'Daylight Saving Time (DST) in CSV';

  @override
  String get csvDstIncludesDst => 'Includes DST (use times as-is)';

  @override
  String get csvDstWinterOnly => 'All in Winter Time (apply app DST)';

  @override
  String get csvDstIncludesDstShort => 'Includes DST';

  @override
  String get csvDstWinterOnlyShort => 'Winter Time (+app DST)';

  @override
  String get missingDatesAlertTitle => 'Missing Dates Detected';

  @override
  String missingDatesAlertBody(int missing, int populated) {
    return '$missing of 366 dates have no prayer times ($populated loaded). Missing dates will remain empty with no prayer times or notifications.';
  }

  @override
  String missingDaysBadge(int count) {
    return '$count missing days';
  }

  @override
  String previewSampleDate(String date) {
    return 'Preview ($date)';
  }

  @override
  String get saveAndActivateButton => 'Save & Activate';

  @override
  String get saveChangesButton => 'Save Changes';

  @override
  String get editPlaceTitle => 'Edit Place';

  @override
  String get deletePlaceTitle => 'Delete Place';

  @override
  String deletePlaceConfirm(String name) {
    return 'Delete \"$name\"? If active, the app will switch back to Al-Quds.';
  }

  @override
  String placeActivatedSuccess(String name) {
    return '\"$name\" is now active';
  }

  @override
  String get csvImportErrorTitle => 'Invalid CSV File';

  @override
  String get csvErrorFileTooLarge => 'File is too large (max 2 MB).';

  @override
  String get csvErrorUnreadable => 'Could not read file as UTF-8 text.';

  @override
  String get csvErrorEmpty => 'The selected CSV file is empty.';

  @override
  String csvErrorMissingColumns(String columns) {
    return 'Missing required columns: $columns';
  }

  @override
  String csvErrorInvalidDate(int row, String value) {
    return 'Row $row: Invalid date \"$value\". Expected MM.DD (e.g. 01.15).';
  }

  @override
  String csvErrorDuplicateDate(int row, String value) {
    return 'Row $row: Duplicate date \"$value\".';
  }

  @override
  String csvErrorIncompleteRow(int row, String date) {
    return 'Row $row ($date): Either fill all 6 prayer times or leave all 6 empty.';
  }

  @override
  String csvErrorInvalidTime(int row, String value) {
    return 'Row $row: Invalid time \"$value\". Expected HH:MM (24-hour format).';
  }

  @override
  String csvErrorInvalidOrder(int row, String date) {
    return 'Row $row ($date): Prayer times must be in chronological 24-hour order (Fajr < Shuruq < Duhr < Asr < Maghrib < Isha).';
  }

  @override
  String get csvErrorNoValidRows =>
      'No valid prayer time rows were found in the file.';
}
