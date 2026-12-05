import 'package:alfajr/models/prayers.dart';
import 'package:alfajr/services/prayer_csv_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PrayerCsvService', () {
    test('generateTemplateCsv creates valid 366-day CSV with Excel-safe dates that round-trips cleanly', () {
      final csv = PrayerCsvService.generateTemplateCsv();
      expect(csv, contains('="10.10",'));
      expect(csv, contains('="10.20",'));
      final result = PrayerCsvService.parseCsv(csv);

      expect(result.isSuccess, isTrue);
      expect(result.prayers.length, 366);
      expect(result.populatedDaysCount, 366);
      expect(result.missingDaysCount, 0);
      expect(result.missingDates, isEmpty);
      expect(result.prayers.first['Date'], '01.01');
      expect(result.prayers.last['Date'], '12.31');
    });

    test('recovers Excel-truncated trailing-zero dot dates like 10.1, 10.2, 10.3, 1.1', () {
      const csv = 'Date,Fajr,Shuruq,Duhr,Asr,Maghrib,Isha\n'
          '1.01,5:12,6:36,11:42,14:27,16:52,18:13\n'
          '1.1,5:13,6:37,11:46,14:34,16:59,18:19\n'
          '10.01,4:12,5:31,11:28,14:51,17:30,18:45\n'
          '10.09,4:17,5:36,11:26,14:44,17:20,18:35\n'
          '10.1,4:18,5:37,11:26,14:43,17:18,18:33\n'
          '10.2,4:25,5:44,11:23,14:35,17:07,18:22\n'
          '10.3,4:32,5:52,11:22,14:27,16:57,18:13\n'
          '11.1,4:39,6:01,11:22,14:20,16:48,18:05\n'
          '12.1,5:00,6:23,11:30,14:18,16:41,18:01\n';

      final result = PrayerCsvService.parseCsv(csv);

      expect(result.isSuccess, isTrue);
      expect(result.populatedDaysCount, 9);
      expect(PrayersModel.fromJson(result.prayers[0]).fajr, '5:12'); // 01.01
      expect(PrayersModel.fromJson(result.prayers[9]).fajr, '5:13'); // 01.10
      expect(PrayersModel.fromJson(result.prayers[274]).fajr, '4:12'); // 10.01
      expect(PrayersModel.fromJson(result.prayers[282]).fajr, '4:17'); // 10.09
      expect(PrayersModel.fromJson(result.prayers[283]).fajr, '4:18'); // 10.10
      expect(PrayersModel.fromJson(result.prayers[293]).fajr, '4:25'); // 10.20
      expect(PrayersModel.fromJson(result.prayers[303]).fajr, '4:32'); // 10.30
      expect(PrayersModel.fromJson(result.prayers[314]).fajr, '4:39'); // 11.10
      expect(PrayersModel.fromJson(result.prayers[344]).fajr, '5:00'); // 12.10
    });

    test('parses semicolon delimiter, UTF-8 BOM, HH:MM:SS, and column aliases', () {
      const csv = '\uFEFFDate;Fajr;Sunrise;Dhuhr;Asr;Maghrib;Isha\n'
          '1.5;05:13:00;06:37:00;11:44:00;14:30:00;16:55:00;18:15:00\n';

      final result = PrayerCsvService.parseCsv(csv);

      expect(result.isSuccess, isTrue);
      expect(result.populatedDaysCount, 1);
      expect(result.missingDaysCount, 365);

      final jan5 = PrayersModel.fromJson(result.prayers[4]);
      expect(jan5.date, '01.05');
      expect(jan5.fajr, '5:13');
      expect(jan5.shuruq, '6:37');
      expect(jan5.duhr, '11:44');
      expect(jan5.asr, '14:30');
      expect(jan5.maghrib, '16:55');
      expect(jan5.isha, '18:15');
    });

    test('keeps omitted dates and all-empty rows as empty and reports missingDates', () {
      const csv = 'Date,Fajr,Shuruq,Duhr,Asr,Maghrib,Isha\n'
          '01.01,5:12,6:36,11:42,14:27,16:52,18:13\n'
          '01.02,,,,,,\n'
          '03.10,4:34,5:52,11:49,15:11,17:50,19:04\n';

      final result = PrayerCsvService.parseCsv(csv);

      expect(result.isSuccess, isTrue);
      expect(result.populatedDaysCount, 2);
      expect(result.missingDaysCount, 364);
      expect(result.missingDates, contains('01.02'));
      expect(PrayersModel.fromJson(result.prayers[1]).isEmpty, isTrue);
    });

    test('returns emptyFile on blank content', () {
      final result = PrayerCsvService.parseCsv('   \n  ');
      expect(result.isSuccess, isFalse);
      expect(result.error?.type, PrayerCsvErrorType.emptyFile);
    });

    test('returns missingColumns when required header is missing', () {
      const csv = 'Date,Fajr,Shuruq,Duhr,Asr,Maghrib\n01.01,5:12,6:36,11:42,14:27,16:52\n';
      final result = PrayerCsvService.parseCsv(csv);
      expect(result.isSuccess, isFalse);
      expect(result.error?.type, PrayerCsvErrorType.missingColumns);
      expect(result.error?.detail, contains('Isha'));
    });

    test('returns invalidDate on bad date format', () {
      const csv = 'Date,Fajr,Shuruq,Duhr,Asr,Maghrib,Isha\n13.01,5:12,6:36,11:42,14:27,16:52,18:13\n';
      final result = PrayerCsvService.parseCsv(csv);
      expect(result.isSuccess, isFalse);
      expect(result.error?.type, PrayerCsvErrorType.invalidDate);
      expect(result.error?.rowNumber, 2);
    });

    test('returns duplicateDate when same date appears twice', () {
      const csv = 'Date,Fajr,Shuruq,Duhr,Asr,Maghrib,Isha\n'
          '01.01,5:12,6:36,11:42,14:27,16:52,18:13\n'
          '1.01,5:12,6:36,11:42,14:27,16:52,18:13\n';
      final result = PrayerCsvService.parseCsv(csv);
      expect(result.isSuccess, isFalse);
      expect(result.error?.type, PrayerCsvErrorType.duplicateDate);
      expect(result.error?.rowNumber, 3);
    });

    test('returns incompleteRow when row has partial empty cells', () {
      const csv = 'Date,Fajr,Shuruq,Duhr,Asr,Maghrib,Isha\n01.01,5:12,6:36,11:42,,16:52,18:13\n';
      final result = PrayerCsvService.parseCsv(csv);
      expect(result.isSuccess, isFalse);
      expect(result.error?.type, PrayerCsvErrorType.incompleteRow);
      expect(result.error?.rowNumber, 2);
    });

    test('returns invalidTime on malformed time', () {
      const csv = 'Date,Fajr,Shuruq,Duhr,Asr,Maghrib,Isha\n01.01,25:12,6:36,11:42,14:27,16:52,18:13\n';
      final result = PrayerCsvService.parseCsv(csv);
      expect(result.isSuccess, isFalse);
      expect(result.error?.type, PrayerCsvErrorType.invalidTime);
      expect(result.error?.rowNumber, 2);
    });

    test('returns invalidOrder when 12-hour PM time breaks chronological order', () {
      const csv = 'Date,Fajr,Shuruq,Duhr,Asr,Maghrib,Isha\n01.01,5:12,6:36,11:42,2:27,16:52,18:13\n';
      final result = PrayerCsvService.parseCsv(csv);
      expect(result.isSuccess, isFalse);
      expect(result.error?.type, PrayerCsvErrorType.invalidOrder);
      expect(result.error?.rowNumber, 2);
    });

    test('returns noValidRows when all rows are empty', () {
      const csv = 'Date,Fajr,Shuruq,Duhr,Asr,Maghrib,Isha\n01.01,,,,,,\n';
      final result = PrayerCsvService.parseCsv(csv);
      expect(result.isSuccess, isFalse);
      expect(result.error?.type, PrayerCsvErrorType.noValidRows);
    });
  });
}
