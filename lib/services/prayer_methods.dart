import 'package:alfajr/services/locale_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alfajr/l10n/app_localizations.dart';

import '../models/prayer.dart';
import '../models/prayers.dart';
import 'day_of_year_service.dart';
import 'daylight_time_service.dart';
import 'prayer_data_service.dart';

bool isValidTimeString(String time) {
  if (time.isEmpty || !time.contains(':')) return false;
  final parts = time.split(':');
  if (parts.length < 2) return false;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  return h != null && m != null && h >= 0 && h <= 23 && m >= 0 && m <= 59;
}

void printSnackBar(String message, BuildContext context, {int durationInSeconds = 1}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    duration: Duration(seconds: durationInSeconds),
  ));
}

Prayer getNextPrayer(
    DateTime time, PrayersModel today, bool summerTime, int timeDiff, List prayerList,
    {bool isAutoMode = true}) {
  if (today.isNotEmpty) {
    DateTime fajr =
        DateTime(time.year, time.month, time.day, getHour(today.fajr), getMinute(today.fajr));
    DateTime shuruq =
        DateTime(time.year, time.month, time.day, getHour(today.shuruq), getMinute(today.shuruq));
    DateTime duhr =
        DateTime(time.year, time.month, time.day, getHour(today.duhr), getMinute(today.duhr));
    DateTime asr =
        DateTime(time.year, time.month, time.day, getHour(today.asr), getMinute(today.asr));
    DateTime maghrib =
        DateTime(time.year, time.month, time.day, getHour(today.maghrib), getMinute(today.maghrib));
    DateTime isha =
        DateTime(time.year, time.month, time.day, getHour(today.isha), getMinute(today.isha));

    if (summerTime) {
      fajr = fajr.add(const Duration(hours: 1));
      shuruq = shuruq.add(const Duration(hours: 1));
      duhr = duhr.add(const Duration(hours: 1));
      asr = asr.add(const Duration(hours: 1));
      maghrib = maghrib.add(const Duration(hours: 1));
      isha = isha.add(const Duration(hours: 1));
    }

    if (timeDiff != 0) {
      fajr = fajr.add(Duration(minutes: timeDiff));
      shuruq = shuruq.add(Duration(minutes: timeDiff));
      duhr = duhr.add(Duration(minutes: timeDiff));
      asr = asr.add(Duration(minutes: timeDiff));
      maghrib = maghrib.add(Duration(minutes: timeDiff));
      isha = isha.add(Duration(minutes: timeDiff));
    }

    if (time.isBefore(fajr)) return Prayer("Fajr", fajr);
    if (time.isBefore(shuruq)) return Prayer("Shuruq", shuruq);
    if (time.isBefore(duhr)) return Prayer("Duhr", duhr);
    if (time.isBefore(asr)) return Prayer("Asr", asr);
    if (time.isBefore(maghrib)) return Prayer("Maghrib", maghrib);
    if (time.isBefore(isha)) return Prayer("Isha", isha);
  }

  // After Isha or today has no prayer times: search upcoming non-empty days.
  if (prayerList.isNotEmpty) {
    for (int offset = 1; offset <= 366; offset++) {
      final targetDate = time.add(Duration(days: offset));
      final idx = dayOfYear(targetDate);
      if (idx < 0 || idx >= prayerList.length) continue;
      final candidate = PrayersModel.fromJson(Map<String, dynamic>.from(prayerList[idx] as Map));
      if (candidate.isEmpty) continue;

      DateTime fajrNext = DateTime(targetDate.year, targetDate.month, targetDate.day,
          getHour(candidate.fajr), getMinute(candidate.fajr));
      final bool nextSummer = isAutoMode
          ? DaylightSavingNotifier.isDstOnDate(targetDate)
          : summerTime;
      if (nextSummer) {
        fajrNext = fajrNext.add(const Duration(hours: 1));
      }
      if (timeDiff != 0) {
        fajrNext = fajrNext.add(Duration(minutes: timeDiff));
      }
      return Prayer("Fajr", fajrNext);
    }
  }

  return Prayer('', time);
}

Prayer getPrevPrayer(
    DateTime time, PrayersModel today, bool summerTime, int timeDiff, List prayerList,
    {bool isAutoMode = true}) {
  if (today.isNotEmpty) {
    DateTime fajr =
        DateTime(time.year, time.month, time.day, getHour(today.fajr), getMinute(today.fajr));
    DateTime shuruq =
        DateTime(time.year, time.month, time.day, getHour(today.shuruq), getMinute(today.shuruq));
    DateTime duhr =
        DateTime(time.year, time.month, time.day, getHour(today.duhr), getMinute(today.duhr));
    DateTime asr =
        DateTime(time.year, time.month, time.day, getHour(today.asr), getMinute(today.asr));
    DateTime maghrib =
        DateTime(time.year, time.month, time.day, getHour(today.maghrib), getMinute(today.maghrib));
    DateTime isha =
        DateTime(time.year, time.month, time.day, getHour(today.isha), getMinute(today.isha));

    if (summerTime) {
      fajr = fajr.add(const Duration(hours: 1));
      shuruq = shuruq.add(const Duration(hours: 1));
      duhr = duhr.add(const Duration(hours: 1));
      asr = asr.add(const Duration(hours: 1));
      maghrib = maghrib.add(const Duration(hours: 1));
      isha = isha.add(const Duration(hours: 1));
    }

    if (timeDiff != 0) {
      fajr = fajr.add(Duration(minutes: timeDiff));
      shuruq = shuruq.add(Duration(minutes: timeDiff));
      duhr = duhr.add(Duration(minutes: timeDiff));
      asr = asr.add(Duration(minutes: timeDiff));
      maghrib = maghrib.add(Duration(minutes: timeDiff));
      isha = isha.add(Duration(minutes: timeDiff));
    }

    if (time.isAfter(isha)) return Prayer("Isha", isha);
    if (time.isAfter(maghrib)) return Prayer("Maghrib", maghrib);
    if (time.isAfter(asr)) return Prayer("Asr", asr);
    if (time.isAfter(duhr)) return Prayer("Duhr", duhr);
    if (time.isAfter(shuruq)) return Prayer("Shuruq", shuruq);
    if (time.isAfter(fajr)) return Prayer("Fajr", fajr);
  }

  // Before Fajr or today has no prayer times: search previous non-empty days.
  if (prayerList.isNotEmpty) {
    for (int offset = 1; offset <= 366; offset++) {
      final targetDate = time.subtract(Duration(days: offset));
      final idx = dayOfYear(targetDate);
      if (idx < 0 || idx >= prayerList.length) continue;
      final candidate = PrayersModel.fromJson(Map<String, dynamic>.from(prayerList[idx] as Map));
      if (candidate.isEmpty) continue;

      DateTime ishaPrev = DateTime(targetDate.year, targetDate.month, targetDate.day,
          getHour(candidate.isha), getMinute(candidate.isha));
      final bool prevSummer = isAutoMode
          ? DaylightSavingNotifier.isDstOnDate(targetDate)
          : summerTime;
      if (prevSummer) {
        ishaPrev = ishaPrev.add(const Duration(hours: 1));
      }
      if (timeDiff != 0) {
        ishaPrev = ishaPrev.add(Duration(minutes: timeDiff));
      }
      return Prayer("Isha", ishaPrev);
    }
  }

  return Prayer('', time);
}

int getHour(String time) {
  return int.parse(time.split(':')[0]);
}

int getMinute(String time) {
  return int.parse(time.split(':')[1]);
}

DateTime getDateFromId(String prayerId) {
  int year = int.parse(prayerId.substring(0, 4));
  int month = int.parse(prayerId.substring(4, 6));
  int day = int.parse(prayerId.substring(6, 8));
  int hour = int.parse(prayerId.substring(8, 10));
  int minute = int.parse(prayerId.substring(10, 12));
  DateTime time = DateTime(year, month, day, hour, minute);
  return time;
}

String getPrayerNotificationId(DateTime time) {
  return DateFormat('yyyyMMddkkmm').format(time);
}

bool removePassedPrayers(List<String> prayers) {
  List<String> toDelete = [];
  var removed = false;
  for (final prayer in prayers) {
    var time = getDateFromId(prayer);
    if (time.isBefore(DateTime.now())) {
      toDelete.add(prayer);
      removed = true;
    }
  }
  for (final element in toDelete) {
    prayers.remove(element);
  }
  return removed;
}

List<Prayer> getTodayPrayers(PrayersModel prayersToday, bool summerTime, int timeDiff) {
  if (prayersToday.isEmpty) return [];
  var time = DateTime.now();
  List<Prayer> today = [];
  DateTime fajr = DateTime(
      time.year, time.month, time.day, getHour(prayersToday.fajr), getMinute(prayersToday.fajr));
  DateTime shuruq = DateTime(time.year, time.month, time.day, getHour(prayersToday.shuruq),
      getMinute(prayersToday.shuruq));
  DateTime duhr = DateTime(
      time.year, time.month, time.day, getHour(prayersToday.duhr), getMinute(prayersToday.duhr));
  DateTime asr = DateTime(
      time.year, time.month, time.day, getHour(prayersToday.asr), getMinute(prayersToday.asr));
  DateTime maghrib = DateTime(time.year, time.month, time.day, getHour(prayersToday.maghrib),
      getMinute(prayersToday.maghrib));
  DateTime isha = DateTime(
      time.year, time.month, time.day, getHour(prayersToday.isha), getMinute(prayersToday.isha));

  if (summerTime) {
    fajr = fajr.add(const Duration(hours: 1));
    shuruq = shuruq.add(const Duration(hours: 1));
    duhr = duhr.add(const Duration(hours: 1));
    asr = asr.add(const Duration(hours: 1));
    maghrib = maghrib.add(const Duration(hours: 1));
    isha = isha.add(const Duration(hours: 1));
  }

  if (timeDiff != 0) {
    fajr = fajr.add(Duration(minutes: timeDiff));
    shuruq = shuruq.add(Duration(minutes: timeDiff));
    duhr = duhr.add(Duration(minutes: timeDiff));
    asr = asr.add(Duration(minutes: timeDiff));
    maghrib = maghrib.add(Duration(minutes: timeDiff));
    isha = isha.add(Duration(minutes: timeDiff));
  }

  if (fajr.isAfter(time)) today.add(Prayer('Fajr', fajr));
  if (shuruq.isAfter(time)) today.add(Prayer('Shuruq', shuruq));
  if (duhr.isAfter(time)) today.add(Prayer('Duhr', duhr));
  if (asr.isAfter(time)) today.add(Prayer('Asr', asr));
  if (maghrib.isAfter(time)) today.add(Prayer('Maghrib', maghrib));
  if (isha.isAfter(time)) today.add(Prayer('Isha', isha));

  return today;
}

List<Prayer> getNextWeekPrayers(
    PrayersModel prayersToday, List prayerList, int dayInYear, bool summerTime, int timeDiff,
    {bool isAutoMode = true, int daysCount = 6}) {
  List<Prayer> prayersList = [];
  final now = DateTime.now();

  for (int i = 1; i <= daysCount; i++) {
    final day = now.add(Duration(days: i));
    final daySummer = isAutoMode ? DaylightSavingNotifier.isDstOnDate(day) : summerTime;
    final dayPrayers = PrayersModel.fromJson(prayerList[dayOfYear(day)]);
    prayersList.addAll(getDayPrayers(day, dayPrayers, daySummer, timeDiff));
  }

  return prayersList;
}

List<Prayer> getDayPrayers(DateTime day, PrayersModel prayers, bool summerTime, int timeDiff) {
  if (prayers.isEmpty) return [];
  var time = day;
  List<Prayer> prayersList = [];
  DateTime fajr =
      DateTime(time.year, time.month, time.day, getHour(prayers.fajr), getMinute(prayers.fajr));
  DateTime shuruq =
      DateTime(time.year, time.month, time.day, getHour(prayers.shuruq), getMinute(prayers.shuruq));
  DateTime duhr =
      DateTime(time.year, time.month, time.day, getHour(prayers.duhr), getMinute(prayers.duhr));
  DateTime asr =
      DateTime(time.year, time.month, time.day, getHour(prayers.asr), getMinute(prayers.asr));
  DateTime maghrib = DateTime(
      time.year, time.month, time.day, getHour(prayers.maghrib), getMinute(prayers.maghrib));
  DateTime isha =
      DateTime(time.year, time.month, time.day, getHour(prayers.isha), getMinute(prayers.isha));

  if (summerTime) {
    fajr = fajr.add(const Duration(hours: 1));
    shuruq = shuruq.add(const Duration(hours: 1));
    duhr = duhr.add(const Duration(hours: 1));
    asr = asr.add(const Duration(hours: 1));
    maghrib = maghrib.add(const Duration(hours: 1));
    isha = isha.add(const Duration(hours: 1));
  }

  if (timeDiff != 0) {
    fajr = fajr.add(Duration(minutes: timeDiff));
    shuruq = shuruq.add(Duration(minutes: timeDiff));
    duhr = duhr.add(Duration(minutes: timeDiff));
    asr = asr.add(Duration(minutes: timeDiff));
    maghrib = maghrib.add(Duration(minutes: timeDiff));
    isha = isha.add(Duration(minutes: timeDiff));
  }

  prayersList.add(Prayer('Fajr', fajr));
  prayersList.add(Prayer('Shuruq', shuruq));
  prayersList.add(Prayer('Duhr', duhr));
  prayersList.add(Prayer('Asr', asr));
  prayersList.add(Prayer('Maghrib', maghrib));
  prayersList.add(Prayer('Isha', isha));

  return prayersList;
}

Future<List<String>> getScheduledPrayers() async {
  final prefs = await SharedPreferences.getInstance();
  final scheduledPrayers = prefs.getStringList('scheduledPrayers') ?? [];
  return scheduledPrayers;
}

Future<void> setScheduledPrayers(List<String> scheduledPrayers) async {
  final prefs = await SharedPreferences.getInstance();
  prefs.setStringList('scheduledPrayers', scheduledPrayers);
}

String getPrayerTranslation(String label, BuildContext context) {
  var map = {
    'Fajr': AppLocalizations.of(context)!.fajrString,
    'Shuruq': AppLocalizations.of(context)!.shuruqString,
    'Duhr': AppLocalizations.of(context)!.duhrString,
    'Asr': AppLocalizations.of(context)!.asrString,
    'Maghrib': AppLocalizations.of(context)!.maghribString,
    'Isha': AppLocalizations.of(context)!.ishaString,
    'Test': AppLocalizations.of(context)!.testAlarmTitle,
  };
  return map[label] ?? label;
}

Map<String, String> getLocalizedPrayerAlarmTitles(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return {
    'Fajr': l10n.prayerAlarmTitle(getPrayerTranslation('Fajr', context)),
    'Shuruq': l10n.prayerAlarmTitle(getPrayerTranslation('Shuruq', context)),
    'Duhr': l10n.prayerAlarmTitle(getPrayerTranslation('Duhr', context)),
    'Asr': l10n.prayerAlarmTitle(getPrayerTranslation('Asr', context)),
    'Maghrib': l10n.prayerAlarmTitle(getPrayerTranslation('Maghrib', context)),
    'Isha': l10n.prayerAlarmTitle(getPrayerTranslation('Isha', context)),
  };
}

String getPrayerAlarmMessage({
  required BuildContext context,
  required String prayerName,
  required int offsetMinutes,
}) {
  final l10n = AppLocalizations.of(context)!;
  final prayerTitle = getPrayerTranslation(prayerName, context);
  if (offsetMinutes.abs() == 0) {
    return l10n.alarmNowTimeMessage(prayerTitle);
  } else {
    return l10n.alarmRemainingTimeMessage(offsetMinutes.abs(), prayerTitle);
  }
}

Map<String, String> getLocalizedPrayerAlarmMessages(
  BuildContext context,
  Map<String, int> offsets,
) {
  final prayers = ['Fajr', 'Shuruq', 'Duhr', 'Asr', 'Maghrib', 'Isha'];
  final Map<String, String> messages = {};
  for (final p in prayers) {
    final offset = offsets[p] ?? 0;
    messages[p] = getPrayerAlarmMessage(context: context, prayerName: p, offsetMinutes: offset);
  }
  return messages;
}

String adjustTime(BuildContext context, String time, [DateTime? forDate]) {
  if (!isValidTimeString(time)) return '--:--';
  final localeNotifier = Provider.of<LocaleNotifier>(context, listen: false);
  final currTimeDiff = localeNotifier.timeDiff;
  final dstNotifier = Provider.of<DaylightSavingNotifier>(context, listen: false);
  bool applyDst = true;
  try {
    applyDst = Provider.of<PrayerDataNotifier>(context, listen: false)
        .shouldApplyDstForCity(localeNotifier.city);
  } catch (_) {}
  final summerTime = applyDst
      ? (forDate != null ? dstNotifier.getSummerTimeForDate(forDate) : dstNotifier.getSummerTime())
      : false;
  if (!summerTime && currTimeDiff == 0) return time;
  int hour = int.parse(time.split(':')[0]);
  int minute = int.parse(time.split(':')[1]);
  var today = DateTime.now();
  var dateTime = DateTime(today.year, today.month, today.day, hour, minute);
  dateTime = dateTime.add(Duration(hours: summerTime ? 1 : 0, minutes: currTimeDiff));
  time = "${dateTime.hour.toString()}:${dateTime.minute.toString().padLeft(2, '0')}";
  return time;
}

void sharePrayerTimes(BuildContext context, LocaleNotifier localeNotifier, PrayersModel prayersToday, DateTime date) {
  var locale = localeNotifier.locale;
  var localization = AppLocalizations.of(context)!;

  var title = localization.shareMessageTitle;  
  var day = DateFormat('EEEE', locale.toString()).format(date);
  var dateFormatted = DateFormat('dd/MM/yyyy').format(date);
  var fajrPryaer = '${localization.fajrString} - ${adjustTime(context, prayersToday.fajr, date)}';
  var shuruqPryaer = '${localization.shuruqString} - ${adjustTime(context, prayersToday.shuruq, date)}';
  var duhrPryaer = '${localization.duhrString} - ${adjustTime(context, prayersToday.duhr, date)}';
  var asrPryaer = '${localization.asrString} - ${adjustTime(context, prayersToday.asr, date)}';
  var maghribPryaer =
      '${localization.maghribString} - ${adjustTime(context, prayersToday.maghrib, date)}';
  var ishaPryaer = '${localization.ishaString} - ${adjustTime(context, prayersToday.isha, date)}';
  var downloadApp = localization.shareMessageDownload;
  var downloadLink = 'https://bit.ly/mawaqitquds';
  var newLine = '\n';
  var space = ' ';
  var dash = ' - ';
  Share.share(title +
      space +
      day +
      space +
      dateFormatted +
      newLine +
      newLine +
      fajrPryaer +
      newLine +
      shuruqPryaer +
      newLine +
      duhrPryaer +
      newLine +
      asrPryaer +
      newLine +
      maghribPryaer +
      newLine +
      ishaPryaer +
      newLine +
      newLine +
      downloadApp +
      dash +
      downloadLink);
}
