import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:timer_builder/timer_builder.dart';
import 'package:alfajr/l10n/app_localizations.dart';

import '../../models/prayer.dart';
import '../../models/prayers.dart';
import '../../services/locale_service.dart';
import '../../services/prayer_methods.dart';
import '../../services/daylight_time_service.dart';

class ClockWidget extends StatelessWidget {
  const ClockWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return TimerBuilder.periodic(const Duration(seconds: 1), builder: (context) {
      return Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Text(
            DateFormat('HH:mm:ss').format(DateTime.now()),
            style: GoogleFonts.roboto(
              fontWeight: FontWeight.w300,
              fontSize: 48,
              color: Colors.white,
            ),
          ));
    });
  }
}

class PrayerClockWidget extends StatefulWidget {
  const PrayerClockWidget(
      {super.key,
      required this.prayersToday,
      required this.summerTime,
      required this.timeDiff,
      required this.prayerList,
      this.applyDst = true});

  final PrayersModel prayersToday;
  final bool summerTime;
  final int timeDiff;
  final List prayerList;
  final bool applyDst;

  @override
  State<PrayerClockWidget> createState() => _PrayerClockState();
}

class _PrayerClockState extends State<PrayerClockWidget> {
  late Prayer next;
  late Prayer prev;

  void updatePrayers() {
    final dstNotifier = Provider.of<DaylightSavingNotifier>(context, listen: false);
    final effectiveSummer = widget.applyDst ? widget.summerTime : false;
    final effectiveAuto = widget.applyDst && dstNotifier.isAutoDst;
    next = getNextPrayer(
        DateTime.now(), widget.prayersToday, effectiveSummer, widget.timeDiff, widget.prayerList,
        isAutoMode: effectiveAuto);
    prev = getPrevPrayer(
        DateTime.now(), widget.prayersToday, effectiveSummer, widget.timeDiff, widget.prayerList,
        isAutoMode: effectiveAuto);
  }

  String printDuration(Duration duration) {
    if (duration.isNegative) {
      updatePrayers();
    }
    final safeDuration = duration.isNegative ? Duration.zero : duration;
    return "${safeDuration.inHours.toString().padLeft(2, '0')}:"
        "${safeDuration.inMinutes.remainder(60).toString().padLeft(2, '0')}:"
        "${safeDuration.inSeconds.remainder(60).toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    var locale = Provider.of<LocaleNotifier>(context, listen: false).locale.toString();
    var prayerTextAlingment = locale == 'ar' ? Alignment.centerRight : Alignment.centerLeft;
    var prayerTextWidth = locale == 'ar' ? width * 0.45 : width * 0.4;

    updatePrayers();
    var prayerTextStyle = const TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 18,
      color: Colors.white,
    );

    var prayerTimeStyle = GoogleFonts.roboto(
      fontWeight: FontWeight.w300,
      fontSize: 24,
      color: Colors.white,
    );

    return TimerBuilder.periodic(const Duration(seconds: 1), builder: (context) {
      final hasNext = next.label.isNotEmpty;
      final hasPrev = prev.label.isNotEmpty;
      var nextText = hasNext ? printDuration(next.time.difference(DateTime.now())) : '--:--:--';
      var prevText = hasPrev ? printDuration(DateTime.now().difference(prev.time)) : '--:--:--';

      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: width * 0.1,
              ),
              SizedBox(
                width: prayerTextWidth,
                child: FittedBox(
                  alignment: prayerTextAlingment,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    hasNext
                        ? AppLocalizations.of(context)!
                            .timeUntil(getPrayerTranslation(next.label, context))
                        : '--',
                    style: prayerTextStyle,
                  ),
                ),
              ),
              SizedBox(
                width: width * 0.025,
              ),
              SizedBox(
                width: width * 0.3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(nextText, style: prayerTimeStyle, textAlign: TextAlign.center),
                ),
              ),
              SizedBox(
                width: width * 0.1,
              ),
            ],
          ),
          const SizedBox(
            height: 4,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: width * 0.1,
              ),
              SizedBox(
                width: prayerTextWidth,
                child: FittedBox(
                  alignment: prayerTextAlingment,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    hasPrev
                        ? AppLocalizations.of(context)!
                            .timeSince(getPrayerTranslation(prev.label, context))
                        : '--',
                    style: prayerTextStyle,
                  ),
                ),
              ),
              SizedBox(
                width: width * 0.025,
              ),
              SizedBox(
                width: width * 0.3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(prevText, style: prayerTimeStyle, textAlign: TextAlign.center),
                ),
              ),
              SizedBox(
                width: width * 0.1,
              ),
            ],
          ),
        ],
      );
    });
  }
}
