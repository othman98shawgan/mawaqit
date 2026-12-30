import '../data/prayer_times.dart';
import '../models/prayers.dart';

/// Validation error types returned by [PrayerCsvService.parseCsv].
enum PrayerCsvErrorType {
  emptyFile,
  missingColumns,
  invalidDate,
  duplicateDate,
  incompleteRow,
  invalidTime,
  invalidOrder,
  noValidRows,
}

/// Structured error describing why a CSV import failed.
class PrayerCsvError {
  final PrayerCsvErrorType type;
  final int? rowNumber;
  final String? detail;

  const PrayerCsvError({
    required this.type,
    this.rowNumber,
    this.detail,
  });
}

/// Result of parsing a prayer times CSV file.
class PrayerCsvParseResult {
  final bool isSuccess;
  final List<Map<String, dynamic>> prayers;
  final int populatedDaysCount;
  final int missingDaysCount;
  final List<String> missingDates;
  final PrayerCsvError? error;

  const PrayerCsvParseResult._({
    required this.isSuccess,
    required this.prayers,
    required this.populatedDaysCount,
    required this.missingDaysCount,
    required this.missingDates,
    this.error,
  });

  factory PrayerCsvParseResult.success({
    required List<Map<String, dynamic>> prayers,
    required int populatedDaysCount,
    required int missingDaysCount,
    required List<String> missingDates,
  }) {
    return PrayerCsvParseResult._(
      isSuccess: true,
      prayers: prayers,
      populatedDaysCount: populatedDaysCount,
      missingDaysCount: missingDaysCount,
      missingDates: missingDates,
    );
  }

  factory PrayerCsvParseResult.failure(PrayerCsvError error) {
    return PrayerCsvParseResult._(
      isSuccess: false,
      prayers: const [],
      populatedDaysCount: 0,
      missingDaysCount: 0,
      missingDates: const [],
      error: error,
    );
  }
}

/// Pure-Dart generator and strict parser for prayer times CSV files.
class PrayerCsvService {
  static const List<int> _daysInMonthLeap = [
    31, // Jan
    29, // Feb (leap-year index 0..365)
    31, // Mar
    30, // Apr
    31, // May
    30, // Jun
    31, // Jul
    31, // Aug
    30, // Sep
    31, // Oct
    30, // Nov
    31, // Dec
  ];

  static final List<String> allYearDates = _buildAllYearDates();

  static List<String> _buildAllYearDates() {
    final dates = <String>[];
    for (int month = 1; month <= 12; month++) {
      final days = _daysInMonthLeap[month - 1];
      final mm = month.toString().padLeft(2, '0');
      for (int day = 1; day <= days; day++) {
        final dd = day.toString().padLeft(2, '0');
        dates.add('$mm.$dd');
      }
    }
    return List.unmodifiable(dates);
  }

  /// Generates a 366-day CSV template matching `Date,Fajr,Shuruq,Duhr,Asr,Maghrib,Isha`
  /// pre-filled with Al-Quds prayer times as a ready-to-edit example.
  /// Dates are formatted as `="MM.DD"` so Excel/Sheets preserve leading and trailing zeros.
  static String generateTemplateCsv() {
    final buffer = StringBuffer();
    buffer.write('Date,Fajr,Shuruq,Duhr,Asr,Maghrib,Isha\r\n');
    for (final entry in cachedPrayersList) {
      final model = PrayersModel.fromJson(Map<String, dynamic>.from(entry as Map));
      buffer.write(
        '="${model.date}",${model.fajr},${model.shuruq},${model.duhr},${model.asr},${model.maghrib},${model.isha}\r\n',
      );
    }
    return buffer.toString();
  }

  /// Parses and validates a CSV string into a 366-day prayer table (`01.01`..`12.31`).
  ///
  /// Supports `,` and `;` delimiters, UTF-8 BOM, `\r\n` / `\n` / `\r`, quoted fields,
  /// `H:MM` / `HH:MM` / `HH:MM:SS` times, and `MM.DD` / `M.D` / `MM/DD` / `MM-DD` dates.
  /// Any date omitted or having all 6 prayer cells blank is kept empty and reported
  /// in [PrayerCsvParseResult.missingDates].
  static PrayerCsvParseResult parseCsv(String content) {
    final stripped = content.startsWith('\uFEFF') ? content.substring(1) : content;
    final rawLines = stripped.split(RegExp(r'\r\n|\r|\n'));
    final lines = <({int lineNumber, String text})>[];
    for (int i = 0; i < rawLines.length; i++) {
      final trimmed = rawLines[i].trim();
      if (trimmed.isNotEmpty) {
        lines.add((lineNumber: i + 1, text: trimmed));
      }
    }

    if (lines.isEmpty) {
      return PrayerCsvParseResult.failure(
        const PrayerCsvError(type: PrayerCsvErrorType.emptyFile),
      );
    }

    final headerLine = lines.first.text;
    final delimiter = _detectDelimiter(headerLine);
    final headers = _splitCsvLine(headerLine, delimiter)
        .map((h) => h.trim().toLowerCase())
        .toList();

    final dateIdx = headers.indexOf('date');
    final fajrIdx = headers.indexOf('fajr');
    final shuruqIdx = _firstMatchingIndex(headers, const ['shuruq', 'sunrise', 'shorooq']);
    final duhrIdx = _firstMatchingIndex(headers, const ['duhr', 'dhuhr', 'zuhr']);
    final asrIdx = headers.indexOf('asr');
    final maghribIdx = headers.indexOf('maghrib');
    final ishaIdx = headers.indexOf('isha');

    final missingCols = <String>[];
    if (dateIdx < 0) missingCols.add('Date');
    if (fajrIdx < 0) missingCols.add('Fajr');
    if (shuruqIdx < 0) missingCols.add('Shuruq');
    if (duhrIdx < 0) missingCols.add('Duhr');
    if (asrIdx < 0) missingCols.add('Asr');
    if (maghribIdx < 0) missingCols.add('Maghrib');
    if (ishaIdx < 0) missingCols.add('Isha');

    if (missingCols.isNotEmpty) {
      return PrayerCsvParseResult.failure(
        PrayerCsvError(
          type: PrayerCsvErrorType.missingColumns,
          rowNumber: lines.first.lineNumber,
          detail: missingCols.join(', '),
        ),
      );
    }

    final requiredMaxIdx = [
      dateIdx,
      fajrIdx,
      shuruqIdx,
      duhrIdx,
      asrIdx,
      maghribIdx,
      ishaIdx,
    ].reduce((a, b) => a > b ? a : b);

    final parsedByDate = <String, PrayersModel>{};

    // Detect if the file uses zero-padded dot days (e.g. 10.01..10.09), which means
    // single-digit dot days like 10.1, 10.2, 10.3 were truncated by Excel from 10.10, 10.20, 10.30.
    bool hasZeroPaddedDotDays = false;
    final rowCells = <({int lineNumber, List<String> cells})>[];
    for (int i = 1; i < lines.length; i++) {
      final line = lines[i];
      final cells = _splitCsvLine(line.text, delimiter);
      rowCells.add((lineNumber: line.lineNumber, cells: cells));
      if (dateIdx < cells.length) {
        final cleanedDate = _stripExcelDateWrapper(cells[dateIdx]);
        if (RegExp(r'^\d{1,2}\.0[1-9]$').hasMatch(cleanedDate)) {
          hasZeroPaddedDotDays = true;
        }
      }
    }

    for (final row in rowCells) {
      final cells = row.cells;
      String cellAt(int idx) => idx < cells.length ? cells[idx].trim() : '';

      final rawDate = cellAt(dateIdx);
      final normalizedDate = _parseDateKey(
        rawDate,
        treatSingleDigitDotAsTens: hasZeroPaddedDotDays,
      );
      if (normalizedDate == null) {
        return PrayerCsvParseResult.failure(
          PrayerCsvError(
            type: PrayerCsvErrorType.invalidDate,
            rowNumber: row.lineNumber,
            detail: rawDate,
          ),
        );
      }

      if (parsedByDate.containsKey(normalizedDate)) {
        return PrayerCsvParseResult.failure(
          PrayerCsvError(
            type: PrayerCsvErrorType.duplicateDate,
            rowNumber: row.lineNumber,
            detail: normalizedDate,
          ),
        );
      }

      final rawTimes = [
        cellAt(fajrIdx),
        cellAt(shuruqIdx),
        cellAt(duhrIdx),
        cellAt(asrIdx),
        cellAt(maghribIdx),
        cellAt(ishaIdx),
      ];

      final allEmpty = rawTimes.every((t) => t.isEmpty);
      if (allEmpty) {
        parsedByDate[normalizedDate] = PrayersModel.emptyForDate(normalizedDate);
        continue;
      }

      if (cells.length <= requiredMaxIdx || rawTimes.any((t) => t.isEmpty)) {
        return PrayerCsvParseResult.failure(
          PrayerCsvError(
            type: PrayerCsvErrorType.incompleteRow,
            rowNumber: row.lineNumber,
            detail: normalizedDate,
          ),
        );
      }

      final parsedMinutes = <int>[];
      final normalizedTimes = <String>[];
      for (final rawTime in rawTimes) {
        final parsed = _parseTime(rawTime);
        if (parsed == null) {
          return PrayerCsvParseResult.failure(
            PrayerCsvError(
              type: PrayerCsvErrorType.invalidTime,
              rowNumber: row.lineNumber,
              detail: rawTime,
            ),
          );
        }
        parsedMinutes.add(parsed.totalMinutes);
        normalizedTimes.add(parsed.formatted);
      }

      for (int p = 1; p < parsedMinutes.length; p++) {
        if (parsedMinutes[p] <= parsedMinutes[p - 1]) {
          return PrayerCsvParseResult.failure(
            PrayerCsvError(
              type: PrayerCsvErrorType.invalidOrder,
              rowNumber: row.lineNumber,
              detail: normalizedDate,
            ),
          );
        }
      }

      parsedByDate[normalizedDate] = PrayersModel(
        normalizedDate,
        normalizedTimes[0],
        normalizedTimes[1],
        normalizedTimes[2],
        normalizedTimes[3],
        normalizedTimes[4],
        normalizedTimes[5],
      );
    }

    final fullYear = <Map<String, dynamic>>[];
    final missingDates = <String>[];
    int populatedCount = 0;

    for (final dateKey in allYearDates) {
      final entry = parsedByDate[dateKey];
      if (entry == null || entry.isEmpty) {
        fullYear.add(PrayersModel.emptyForDate(dateKey).toStorageJson());
        missingDates.add(dateKey);
      } else {
        fullYear.add(entry.toStorageJson());
        populatedCount++;
      }
    }

    if (populatedCount == 0) {
      return PrayerCsvParseResult.failure(
        const PrayerCsvError(type: PrayerCsvErrorType.noValidRows),
      );
    }

    return PrayerCsvParseResult.success(
      prayers: fullYear,
      populatedDaysCount: populatedCount,
      missingDaysCount: missingDates.length,
      missingDates: List.unmodifiable(missingDates),
    );
  }

  static String _detectDelimiter(String headerLine) {
    final commas = ','.allMatches(headerLine).length;
    final semicolons = ';'.allMatches(headerLine).length;
    return semicolons > commas ? ';' : ',';
  }

  static int _firstMatchingIndex(List<String> headers, List<String> aliases) {
    for (final alias in aliases) {
      final idx = headers.indexOf(alias);
      if (idx >= 0) return idx;
    }
    return -1;
  }

  static List<String> _splitCsvLine(String line, String delimiter) {
    final result = <String>[];
    final buffer = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buffer.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == delimiter && !inQuotes) {
        result.add(buffer.toString());
        buffer.clear();
      } else {
        buffer.write(ch);
      }
    }
    result.add(buffer.toString());
    return result;
  }

  static String _stripExcelDateWrapper(String raw) {
    var trimmed = raw.trim();
    if (trimmed.startsWith('=')) {
      trimmed = trimmed.substring(1).trim();
    }
    if (trimmed.startsWith('"') && trimmed.endsWith('"') && trimmed.length >= 2) {
      trimmed = trimmed.substring(1, trimmed.length - 1).trim();
    }
    return trimmed;
  }

  static String? _parseDateKey(String raw, {bool treatSingleDigitDotAsTens = false}) {
    final trimmed = _stripExcelDateWrapper(raw);
    if (trimmed.isEmpty) return null;

    final match = RegExp(r'^(\d{1,2})([./-])(\d{1,2})$').firstMatch(trimmed);
    if (match == null) return null;

    final month = int.tryParse(match.group(1)!);
    final separator = match.group(2)!;
    final rawDay = match.group(3)!;
    var day = int.tryParse(rawDay);
    if (month == null || day == null) return null;
    if (month < 1 || month > 12) return null;

    final maxDays = _daysInMonthLeap[month - 1];
    if (separator == '.' &&
        rawDay.length == 1 &&
        treatSingleDigitDotAsTens &&
        day * 10 <= maxDays) {
      day = day * 10;
    }

    if (day < 1 || day > maxDays) return null;

    return '${month.toString().padLeft(2, '0')}.${day.toString().padLeft(2, '0')}';
  }

  static ({int totalMinutes, String formatted})? _parseTime(String raw) {
    final trimmed = raw.trim();
    final match = RegExp(r'^(\d{1,2}):(\d{1,2})(?::(\d{1,2}))?$').firstMatch(trimmed);
    if (match == null) return null;

    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    final second = match.group(3) != null ? int.tryParse(match.group(3)!) : 0;

    if (hour == null || minute == null || second == null) return null;
    if (hour < 0 || hour > 23) return null;
    if (minute < 0 || minute > 59) return null;
    if (second < 0 || second > 59) return null;

    return (
      totalMinutes: hour * 60 + minute,
      formatted: '$hour:${minute.toString().padLeft(2, '0')}',
    );
  }
}
