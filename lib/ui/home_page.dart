import 'dart:async';
import 'package:alfajr/resources/colors.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:alfajr/services/day_of_year_service.dart';
import 'package:alfajr/services/locale_service.dart';
import 'package:alfajr/services/theme_service.dart';
import 'package:alfajr/ui/calendar_page.dart';
import 'package:alfajr/ui/more_page.dart';
import 'package:alfajr/ui/qibla_page.dart';
import 'package:alfajr/ui/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:alfajr/l10n/app_localizations.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../main.dart';
import '../models/prayer.dart';
import '../models/prayers.dart';
import '../services/daylight_time_service.dart';
import '../services/desktop_service.dart';
import '../services/nav_style_service.dart';
import '../services/notifications_service.dart';
import '../services/prayer_alarm_service.dart';
import '../services/prayer_data_service.dart';
import 'alarm_ringing_page.dart';
import '../services/prayer_methods.dart';
import '../services/reminder_service.dart';
import '../services/store_manager.dart';
import 'widgets/card_widget.dart';
import 'widgets/clock_widget.dart';
import 'widgets/prayer_widget.dart';
import 'dart:ui' as ui;

// PrayersModel dummyDay =
//     PrayersModel("31.12", "00:11", "00:12", "00:13", "14:45", "21:32", "22:33"); //TODO: FOR TESTING

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  bool summerTime = false;
  List _prayerList = [];
  int dayInYear = 0;
  List<String> _scheduledPrayers = [];
  PrayersModel prayersToday = PrayersModel.empty();
  int reminderValue = 10;
  int timeDiff = 0;
  StreamSubscription? _notificationsSub;
  StreamSubscription? _nativeAlarmSub;
  bool _isAlarmRingingOpen = false;
  Timer? _midnightTimer;
  int _currentTabIndex = 0;

  void _openAlarmRingingPage(String payload) {
    if (_isAlarmRingingOpen || !mounted) return;
    if (!payload.contains('alarm|')) return;

    final clean = payload.substring(payload.indexOf('alarm|'));
    final parts = clean.split('|');
    final prayer = parts.length >= 2 ? parts[1] : 'Fajr';
    final sound = parts.length >= 3 ? parts[2] : null;
    final snoozeMinutes = parts.length >= 4 ? int.tryParse(parts[3]) : null;
    final offsetMinutes = parts.length >= 5 ? int.tryParse(parts[4]) : null;
    final isAutoStopped = parts.length >= 6 && parts[5] == 'auto_stopped';

    _isAlarmRingingOpen = true;
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => AlarmRingingPage(
          prayerName: prayer,
          soundType: sound,
          snoozeMinutes: snoozeMinutes,
          offsetMinutes: offsetMinutes,
          isAutoStopped: isAutoStopped,
        ),
        fullscreenDialog: true,
      ),
    )
        .then((_) {
      _isAlarmRingingOpen = false;
    });
  }

  Future<void> checkForUpdate() async {
    InAppUpdate.checkForUpdate().then((info) {
      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        InAppUpdate.startFlexibleUpdate().then((_) {
          InAppUpdate.completeFlexibleUpdate().then((_) {
            if (mounted) printSnackBar("Success!", context);
          }).catchError((e) {
            debugPrint("InAppUpdate check error: $e");
          });
        }).catchError((e) {
          debugPrint("InAppUpdate check error: $e");
        });
      }
    }).catchError((e) {
      debugPrint("InAppUpdate check error: $e");
    });
  }

  Future<void> updateReminderValue(int val) async {
    Provider.of<ReminderNotifier>(context, listen: false).setReminderTime(val);
    setState(() {
      reminderValue = val;
    });
  }

  void updatePrayers() {
    readJson();
    if (!isAndroid && !isWindows && !isIOS) {
      return;
    }
    Future.delayed(Duration.zero, () async {
      await cancelAllPrayers();
      if (!mounted) return;
      await scheduleNextPrayers(DateTime.now());
      if (mounted) {
        setState(() {});
      }
    });
  }

  void updateReminder(int newReminderTime) {
    cancelAllPrayers();
    updateReminderValue(newReminderTime);
    scheduleNextPrayers(DateTime.now());
    setState(() {});
  }

  Future<void> cancelAllPrayers() async {
    await NotificationsService.cancelAll();
    setScheduledPrayers([]);
  }

  Future<void> _scheduleDstTransitionNotification() async {
    final now = DateTime.now();
    final nextTransition = DaylightSavingNotifier.getNextDstTransitionEve(now);
    final eveTime = nextTransition.notificationTime;
    final toSummer = nextTransition.toSummerTime;

    const int dstNotificationId = 888000;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final title = toSummer ? l10n.dstSummerNotificationTitle : l10n.dstWinterNotificationTitle;
    final body = toSummer ? l10n.dstSummerNotificationBody : l10n.dstWinterNotificationBody;

    await NotificationsService.scheduleNotifications(
      id: dstNotificationId,
      channelId: 'dst_transition_alert',
      title: title,
      body: body,
      payload: 'dst_transition',
      sheduledDate: eveTime,
    );
  }

  Future<void> scheduleNextPrayers(DateTime time) async {
    try {
      if (!isAndroid && !isWindows && !isIOS) {
        return;
      }
      // prayersToday = dummyDay; //TODO: FOR TESTING

      final migrated = await StorageManager.readData('autoDstScheduleMigrated_v1');
      if (migrated != true) {
        await cancelAllPrayers();
        StorageManager.saveData('autoDstScheduleMigrated_v1', true);
      }

      await PrayerAlarmService.migrateLegacyAlertsIfNeeded();

      _scheduledPrayers = await getScheduledPrayers();
      if (removePassedPrayers(_scheduledPrayers)) {
        setScheduledPrayers(_scheduledPrayers);
      }
      if (!mounted) return; //Make sure widget is mounted

      final alarmSettingsMap = await PrayerAlarmService.loadAllAlarmSettings();
      if (!mounted) return;

      final localeNotifier = Provider.of<LocaleNotifier>(context, listen: false);
      final prayerData = Provider.of<PrayerDataNotifier>(context, listen: false);
      prayerData.syncActiveCity(localeNotifier.city);
      final currentPrayerList = prayerData.getPrayerListForCity(localeNotifier.city);
      final applyDst = prayerData.shouldApplyDstForCity(localeNotifier.city);

      if (isAndroid) {
        final dstNotifier = Provider.of<DaylightSavingNotifier>(context, listen: false);
        final diff = localeNotifier.timeDiff;
        final titles = getLocalizedPrayerAlarmTitles(context);
        final offsets = alarmSettingsMap.map((k, v) => MapEntry(k, v.offsetMinutes));
        final localizedBodies = getLocalizedPrayerAlarmMessages(context, offsets);
        await PrayerAlarmService.scheduleUpcomingAlarms(
          prayerList: currentPrayerList,
          summerTime: applyDst ? dstNotifier.getSummerTime() : false,
          timeDiff: diff,
          localizedTitles: titles,
          localizedBodies: localizedBodies,
        );
      }
      if (!mounted) return;

      var notificationsStatus =
          Provider.of<NotificationsStatusNotifier>(context, listen: false).getNotificationsStatus();
      if (!notificationsStatus) {
        return;
      }

      await _scheduleDstTransitionNotification();
      if (!mounted) return;

      final anyReminderEnabled = alarmSettingsMap.values.any(
        (s) => s.isAlertActive && s.reminderEnabled && s.reminderMinutes > 0,
      );
      final earlyReturnLimit = anyReminderEnabled ? (isIOS ? 45 : 71) : (isIOS ? 30 : 35);
      if (_scheduledPrayers.length > earlyReturnLimit) {
        return;
      }
      List<Prayer> prayersToSchedule = [];
      final dstNotifier = Provider.of<DaylightSavingNotifier>(context, listen: false);
      summerTime = applyDst ? dstNotifier.getSummerTime() : false;
      timeDiff = localeNotifier.timeDiff;

      final int maxDays = (isIOS && anyReminderEnabled) ? 4 : 6;
      final todayPrayers = currentPrayerList.isNotEmpty && dayInYear < currentPrayerList.length
          ? PrayersModel.fromJson(Map<String, dynamic>.from(currentPrayerList[dayInYear] as Map))
          : prayersToday;
      prayersToSchedule.addAll(getTodayPrayers(todayPrayers, summerTime, timeDiff));
      prayersToSchedule.addAll(getNextWeekPrayers(
        todayPrayers,
        currentPrayerList,
        dayInYear,
        summerTime,
        timeDiff,
        isAutoMode: applyDst && dstNotifier.isAutoDst,
        daysCount: maxDays,
      ));
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      final Map<String, String> prayerLabels = {
        'Fajr': getPrayerTranslation('Fajr', context),
        'Shuruq': getPrayerTranslation('Shuruq', context),
        'Duhr': getPrayerTranslation('Duhr', context),
        'Asr': getPrayerTranslation('Asr', context),
        'Maghrib': getPrayerTranslation('Maghrib', context),
        'Isha': getPrayerTranslation('Isha', context),
      };

      for (final prayer in prayersToSchedule) {
        final settings = alarmSettingsMap[prayer.label];
        if (settings != null && settings.isOff) {
          continue;
        }

        final localizedLabel = prayerLabels[prayer.label] ?? prayer.label;

        // Schedule standard prayer-time notification unless handled by native Android alarm
        final shouldSchedulePrayerNotification =
            settings == null || settings.isNotification || (!isAndroid && settings.isAlarm);
        if (shouldSchedulePrayerNotification) {
          var id = getPrayerNotificationId(prayer.time);
          if (!_scheduledPrayers.contains(id)) {
            var prayerBody = '';
            var prayerTitle = '';
            if (prayer.label == 'Shuruq') {
              prayerBody = l10n.notificationsShuruqBody;
              prayerTitle = l10n.notificationsShuruqPrayerTimeTitle;
            } else {
              prayerTitle = l10n.notificationsPrayerTimeTitle(localizedLabel);
            }

            await NotificationsService.scheduleNotifications(
              id: int.parse(id.substring(6)),
              channelId: id,
              title: prayerTitle,
              body: prayerBody,
              payload: 'alfajr',
              sheduledDate: prayer.time,
            );

            _scheduledPrayers.add(id);
          }
        }

        // Schedule per-prayer pre-prayer reminder notification if enabled
        if (settings != null && settings.reminderEnabled && settings.reminderMinutes > 0) {
          final reminderMins = settings.reminderMinutes;
          var reminderTime = prayer.time.subtract(Duration(minutes: reminderMins));
          if (reminderTime.isBefore(DateTime.now())) {
            continue;
          }
          var reminderId = getPrayerNotificationId(reminderTime);
          if (_scheduledPrayers.contains(reminderId)) {
            continue;
          }
          var reminderTitle = '';
          if (prayer.label == 'Shuruq') {
            reminderTitle = l10n.notificationsShuruqReminderTitle(reminderMins);
            if (reminderMins <= 10) {
              reminderTitle = l10n.notificationsShuruqReminderTitleMinutes(reminderMins);
            }
          } else {
            reminderTitle = l10n.notificationsReminderTitle(localizedLabel, reminderMins);
            if (reminderMins <= 10) {
              reminderTitle = l10n.notificationsReminderTitleMinutes(localizedLabel, reminderMins);
            }
          }

          await NotificationsService.scheduleNotifications(
            id: int.parse(reminderId.substring(6)),
            channelId: reminderId,
            title: reminderTitle,
            payload: 'alfajr',
            sheduledDate: reminderTime,
          );

          _scheduledPrayers.add(reminderId);
        }
      }

      setScheduledPrayers(_scheduledPrayers);
    } catch (e) {
      debugPrint("Error scheduling next prayers: $e");
    }
  }

  String adjustTime(String time) {
    if (!isValidTimeString(time)) return '--:--';
    var currTimeDiff = Provider.of<LocaleNotifier>(context, listen: false).timeDiff;
    if (!summerTime && currTimeDiff == 0) return time;
    int hour = int.parse(time.split(':')[0]);
    int minute = int.parse(time.split(':')[1]);
    var today = DateTime.now();
    var dateTime = DateTime(today.year, today.month, today.day, hour, minute);
    dateTime = dateTime.add(Duration(hours: summerTime ? 1 : 0, minutes: currTimeDiff));
    time = "${dateTime.hour.toString()}:${dateTime.minute.toString().padLeft(2, '0')}";
    return time;
  }

  void readJson() {
    dayInYear = dayOfYear(DateTime.now());
    final localeNotifier = Provider.of<LocaleNotifier>(context, listen: false);
    final prayerData = Provider.of<PrayerDataNotifier>(context, listen: false);
    prayerData.syncActiveCity(localeNotifier.city);
    final data = prayerData.getPrayerListForCity(localeNotifier.city);

    setState(() {
      _prayerList = data;
      prayersToday = PrayersModel.fromJson(Map<String, dynamic>.from(data[dayInYear] as Map));
    });
  }

  void checkAndRefreshDay({bool force = false}) {
    if (!mounted) return;
    final currentDay = dayOfYear(DateTime.now());
    if (force || currentDay != dayInYear) {
      readJson();
      scheduleNextPrayers(DateTime.now());
      _setupMidnightTimer();
    } else {
      setState(() {});
    }
  }

  void _setupMidnightTimer() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final durationUntilMidnight = tomorrow.difference(now) + const Duration(seconds: 1);

    _midnightTimer = Timer(durationUntilMidnight, () {
      if (mounted) {
        checkAndRefreshDay(force: true);
      }
    });
  }

  void _onWindowRestored() {
    checkAndRefreshDay();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final activeBg = Provider.of<ThemeNotifier>(context, listen: false).backgroundImage ?? 'images/bg.png';
    final otherBg = activeBg == 'images/bg.png' ? 'images/bgGreen.png' : 'images/bg.png';
    precacheImage(AssetImage(activeBg), context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        precacheImage(AssetImage(otherBg), context);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    PrayerAlarmService.onRescheduleNotifications = updatePrayers;
    PrayerAlarmService.initPlatformChannel();
    PrayerAlarmService.getPendingAlarmPayload().then((payload) {
      if (payload != null && mounted) {
        _openAlarmRingingPage(payload);
      }
    });
    if (isAndroid) {
      checkForUpdate();
      WakelockPlus.enable();
    } else if (isIOS) {
      WakelockPlus.enable();
    } else if (isWindows) {
      setScheduledPrayers([]);
    }

    readJson();
    listenNotifications();
    _setupMidnightTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        NotificationsService.ensureInitialized();
        scheduleNextPrayers(DateTime.now());
      }
    });
    if (isWindows) {
      DesktopService.windowRestoredNotifier.addListener(_onWindowRestored);
    }
  }

  void listenNotifications() {
    _nativeAlarmSub?.cancel();
    _nativeAlarmSub = PrayerAlarmService.onNativeAlarmTriggered.stream.listen((payload) {
      if (payload != null && mounted) {
        _openAlarmRingingPage(payload);
      }
    });
    _notificationsSub?.cancel();
    _notificationsSub = NotificationsService.onNotifications.stream.listen((payload) {
      if (payload != null && mounted) {
        _openAlarmRingingPage(payload);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      checkAndRefreshDay();
      PrayerAlarmService.getPendingAlarmPayload().then((payload) {
        if (payload != null && mounted) {
          _openAlarmRingingPage(payload);
        }
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (PrayerAlarmService.onRescheduleNotifications == updatePrayers) {
      PrayerAlarmService.onRescheduleNotifications = null;
    }
    if (isWindows) {
      DesktopService.windowRestoredNotifier.removeListener(_onWindowRestored);
    }
    _midnightTimer?.cancel();
    _notificationsSub?.cancel();
    _nativeAlarmSub?.cancel();
    super.dispose();
  }

  Widget _buildPrayersTab(
    BuildContext context,
    ThemeNotifier theme,
    DaylightSavingNotifier daylightSaving,
    ReminderNotifier reminder,
    LocaleNotifier localeProvider,
    String title,
  ) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double screenHeight = MediaQuery.of(context).size.height;
          final EdgeInsets viewPadding = MediaQuery.of(context).viewPadding;
          final double safeBottom = MediaQuery.of(context).padding.bottom;
          final double availableHeight = (constraints.maxHeight - safeBottom).clamp(0.0, double.infinity);
          final double height3 = screenHeight - viewPadding.top - kToolbarHeight;
          final double idealTotal = height3 * 0.9;
          final double scale = idealTotal > availableHeight ? (availableHeight / idealTotal) : 1.0;
          final double prayerCardHeight = height3 * 0.1 * scale;
          final double mainCardHeight = height3 * 0.3 * scale;

          final prayerData = Provider.of<PrayerDataNotifier>(context);
          final activeList = prayerData.getPrayerListForCity(localeProvider.city);
          final currentDayIdx = dayOfYear(DateTime.now());
          final currentPrayersToday = currentDayIdx < activeList.length
              ? PrayersModel.fromJson(Map<String, dynamic>.from(activeList[currentDayIdx] as Map))
              : prayersToday;
          _prayerList = activeList;
          prayersToday = currentPrayersToday;

          final applyDst = prayerData.shouldApplyDstForCity(localeProvider.city);
          summerTime = applyDst ? daylightSaving.getSummerTime() : false;
          reminderValue = reminder.getReminderTime();
          timeDiff = localeProvider.timeDiff;
          return Container(
            decoration:
                BoxDecoration(image: DecorationImage(image: AssetImage(theme.backgroundImage!), fit: BoxFit.cover)),
            child: SafeArea(
              top: false,
              child: Column(
                children: <Widget>[
                  MyCard(
                      height: mainCardHeight,
                      widget: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6.0, bottom: 4.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    DateFormat('dd MMM yyyy', localeProvider.locale.toString()).format(DateTime.now()),
                                    strutStyle: const StrutStyle(forceStrutHeight: true),
                                    style: const TextStyle(fontSize: 16, color: Colors.white),
                                  ),
                                  const Text(
                                    "  -  ",
                                    style: TextStyle(fontSize: 16, color: Colors.white),
                                  ),
                                  Text(
                                    (HijriCalendar.now().toFormat('dd MMMM yyyy')),
                                    locale: localeProvider.locale,
                                    strutStyle: const StrutStyle(forceStrutHeight: true),
                                    style: const TextStyle(fontSize: 16, color: Colors.white),
                                  ),
                                ],
                              ),
                              const Padding(padding: EdgeInsets.only(top: 4.0, bottom: 4.0), child: ClockWidget()),
                              PrayerClockWidget(
                                prayersToday: prayersToday,
                                summerTime: summerTime,
                                timeDiff: timeDiff,
                                prayerList: _prayerList,
                                applyDst: applyDst,
                              ),
                            ],
                          ),
                        ),
                      )),
                  PrayerWidget(
                    label: "Fajr",
                    time: adjustTime(prayersToday.fajr),
                    height: prayerCardHeight,
                  ),
                  PrayerWidget(
                    label: "Shuruq",
                    time: adjustTime(prayersToday.shuruq),
                    height: prayerCardHeight,
                  ),
                  PrayerWidget(
                    label: "Duhr",
                    time: adjustTime(prayersToday.duhr),
                    height: prayerCardHeight,
                  ),
                  PrayerWidget(
                    label: "Asr",
                    time: adjustTime(prayersToday.asr),
                    height: prayerCardHeight,
                  ),
                  PrayerWidget(
                    label: "Maghrib",
                    time: adjustTime(prayersToday.maghrib),
                    height: prayerCardHeight,
                  ),
                  PrayerWidget(
                    label: "Isha",
                    time: adjustTime(prayersToday.isha),
                    height: prayerCardHeight,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _onTabTap(int index) async {
    if (index == 4) {
      await showMoreBottomSheet(context, prayersToday);
      return;
    }
    setState(() {
      _currentTabIndex = index;
    });
  }

  Widget _buildBottomNavBar(AppLocalizations l10n, bool isDark, bool isFloating) {
    final bgColor = isDark ? appBarColor : color5;
    final selectedColor = isDark ? Colors.tealAccent : Colors.white;
    const unselectedColor = Colors.white60;

    final items = [
      (icon: Icons.access_time, activeIcon: Icons.access_time_filled, label: l10n.prayersTabString),
      (icon: Icons.calendar_month_outlined, activeIcon: Icons.calendar_month, label: l10n.calendarTabString),
      (icon: Icons.mosque_outlined, activeIcon: Icons.mosque, label: l10n.qiblaString),
      (icon: Icons.settings_outlined, activeIcon: Icons.settings, label: l10n.settingsString),
      (icon: Icons.more_horiz, activeIcon: Icons.more_horiz, label: l10n.moreString),
    ];

    if (!isFloating) {
      return NavigationBar(
        selectedIndex: _currentTabIndex,
        height: 66,
        backgroundColor: bgColor,
        indicatorColor: isDark ? Colors.teal.withValues(alpha: 0.35) : color3,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? selectedColor : unselectedColor,
          );
        }),
        onDestinationSelected: _onTabTap,
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: Icon(item.icon, color: unselectedColor),
              selectedIcon: Icon(item.activeIcon, color: selectedColor),
              label: item.label,
            ),
        ],
      );
    }

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (i) {
            final selected = i == _currentTabIndex;
            final item = items[i];
            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => _onTabTap(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            height: 30,
                            width: selected ? 54 : 0,
                            decoration: BoxDecoration(
                              color: selected
                                  ? (isDark
                                      ? Colors.teal.withValues(alpha: 0.35)
                                      : Colors.white.withValues(alpha: 0.22))
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          AnimatedScale(
                            scale: selected ? 1.18 : 1.0,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOutBack,
                            child: Icon(
                              selected ? item.activeIcon : item.icon,
                              color: selected ? selectedColor : unselectedColor,
                              size: 22,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: selected ? 12 : 11,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                          color: selected ? selectedColor : unselectedColor,
                        ),
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // prayersToday = dummyDay; //TODO: FOR TESTING

    final l10n = AppLocalizations.of(context)!;
    final title = kDebugMode ? '[DEV] ${l10n.appName}' : l10n.appName;

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    HijriCalendar.setLocal(Provider.of<LocaleNotifier>(context, listen: false).locale.toString());

    return Consumer6<ThemeNotifier, DaylightSavingNotifier, ReminderNotifier, LocaleNotifier,
        NotificationsStatusNotifier, NavStyleNotifier>(
      builder: (context, theme, daylightSaving, reminder, localeProvider, notifications, navStyle, child) {
        final isDark = theme.themeMode == ThemeMode.dark;
        final textDirection = localeProvider.getTextDirection(localeProvider.locale);
        final isFloating = navStyle.isFloating;

        return PopScope(
          canPop: _currentTabIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _currentTabIndex != 0) {
              setState(() {
                _currentTabIndex = 0;
              });
            }
          },
          child: Directionality(
            textDirection: ui.TextDirection.ltr,
            child: Scaffold(
              extendBody: isFloating,
              body: IndexedStack(
                index: _currentTabIndex,
                children: [
                  _buildPrayersTab(context, theme, daylightSaving, reminder, localeProvider, title),
                  const CalendarPage(),
                  QiblaPage(isActive: _currentTabIndex == 2),
                  SettingsPage(
                    updatePrayers: updatePrayers,
                    updateReminder: updateReminder,
                    cancelNotifications: cancelAllPrayers,
                  ),
                  const SizedBox.shrink(),
                ],
              ),
              bottomNavigationBar: Directionality(
                textDirection: textDirection,
                child: _buildBottomNavBar(l10n, isDark, isFloating),
              ),
            ),
          ),
        );
      },
    );
  }
}
