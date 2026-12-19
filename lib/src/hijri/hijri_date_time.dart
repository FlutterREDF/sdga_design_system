import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/src/hijri/hijri_month_names.dart';
import 'package:sdga_design_system/src/shared/digits.dart';

part 'hijri_date_time_collection.dart';

String _convertWesternNumberToEastern(String westernNumber) {
  StringBuffer stringBuffer = StringBuffer();
  for (int rune in westernNumber.runes) {
    String character = String.fromCharCode(rune);
    final int? digit = int.tryParse(character);
    stringBuffer.write(
      digit == null ? character : _easternArabicNumerals[digit],
    );
  }
  return stringBuffer.toString();
}

/// Whether [locale] is an Arabic locale code, such as `ar`, `ar_SA` or `ar-EG`.
bool _isArabicLocale(String locale) =>
    locale == 'ar' || locale.startsWith('ar_') || locale.startsWith('ar-');

// ---------------------------------------------------------------------------
// Calendar arithmetic.
//
// Days are counted as Julian Day Numbers (JDN), months as the number of
// months elapsed since 1 Muharram 1 AH: `(year - 1) * 12 + (month - 1)`.
// ---------------------------------------------------------------------------

/// JDN of 1970-01-01.
const int _kEpochJdn = 2440588;

/// Months elapsed before 1 Muharram 1343, the first month of the table.
const int _kTableFirstMonth = 1342 * 12;

/// Offset between a table entry and a JDN.
const int _kTableJdnOffset = 2400000;

/// Floor division for a positive [b].
int _floorDiv(int a, int b) => (a - a % b) ~/ b;

/// JDN of the Gregorian calendar date [year]-[month]-[day].
int _gregorianToJdn(int year, int month, int day) =>
    DateTime.utc(year, month, day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay +
    _kEpochJdn;

/// The Gregorian calendar date (as a UTC midnight) of [jdn].
DateTime _jdnToGregorian(int jdn) =>
    DateTime.utc(1970, 1, 1 + jdn - _kEpochJdn);

/// JDN of the first day of [month] (0-based) of [year] in the arithmetic
/// (tabular, civil epoch) Islamic calendar.
int _arithmeticMonthStart(int year, int month) =>
    (59 * month + 1) ~/ 2 +
    (year - 1) * 354 +
    _floorDiv(3 + 11 * year, 30) +
    1948440;

int _arithmeticMonthStartOf(int monthIndex) => _arithmeticMonthStart(
  _floorDiv(monthIndex, 12) + 1,
  monthIndex - 12 * _floorDiv(monthIndex, 12),
);

/// Shift applied to the arithmetic calendar before the table, so that the
/// fallback joins the table exactly at 1 Muharram 1343.
final int _kLowShift =
    _kDateCollection.first +
    _kTableJdnOffset -
    _arithmeticMonthStartOf(_kTableFirstMonth);

/// Shift applied to the arithmetic calendar after the table, so that the
/// fallback joins the table exactly at 1 Muharram 1501.
final int _kHighShift =
    _kDateCollection.last +
    _kTableJdnOffset -
    _arithmeticMonthStartOf(_kTableFirstMonth + _kDateCollection.length - 1);

/// JDN of the first day of the Hijri month [monthIndex].
int _hijriMonthStart(int monthIndex) {
  final int i = monthIndex - _kTableFirstMonth;
  if (i < 0) return _arithmeticMonthStartOf(monthIndex) + _kLowShift;
  if (i >= _kDateCollection.length) {
    return _arithmeticMonthStartOf(monthIndex) + _kHighShift;
  }
  return _kDateCollection[i] + _kTableJdnOffset;
}

/// The Hijri month index and day (1-based) that contain [jdn].
(int, int) _jdnToHijri(int jdn) {
  final int tableStart = _kDateCollection.first + _kTableJdnOffset;
  final int tableEnd = _kDateCollection.last + _kTableJdnOffset;
  if (jdn >= tableStart && jdn < tableEnd) {
    // Binary search for the last month start on or before jdn.
    int lo = 0;
    int hi = _kDateCollection.length - 1;
    final int value = jdn - _kTableJdnOffset;
    while (hi - lo > 1) {
      final int mid = (lo + hi) >> 1;
      if (_kDateCollection[mid] <= value) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return (_kTableFirstMonth + lo, value - _kDateCollection[lo] + 1);
  }
  // Arithmetic calendar, shifted to join the table.
  final int shifted = jdn - (jdn < tableStart ? _kLowShift : _kHighShift);
  int year = _floorDiv(30 * (shifted - 1948440) + 10646, 10631);
  while (shifted < _arithmeticMonthStart(year, 0)) {
    year--;
  }
  while (shifted >= _arithmeticMonthStart(year + 1, 0)) {
    year++;
  }
  int month = 0;
  while (month < 11 && shifted >= _arithmeticMonthStart(year, month + 1)) {
    month++;
  }
  return (
    (year - 1) * 12 + month,
    shifted - _arithmeticMonthStart(year, month) + 1,
  );
}

/// A [DateTime] extension that provides Hijri (Islamic) calendar support.
///
/// [HijriDateTime] extends [DateTime] to include Hijri calendar components
/// ([hYear], [hMonth], [hDay], [hWeekday]) while maintaining full compatibility
/// with Gregorian dates.
///
/// The internal representation uses Gregorian dates, with Hijri components
/// automatically calculated and kept in sync.
///
/// **Supported range:** Dates from 1 Muharram 1343 to 29 Dhu al-Hijjah 1500
/// (1 August 1924 to 16 November 2077) use the Umm al-Qura table. Dates
/// outside this range use the arithmetic (tabular) Islamic calendar, shifted
/// by at most a few days so that it joins the table without a gap or overlap.
/// Every date therefore converts to a valid Hijri date (months of 29 or 30
/// days), but dates outside the table can differ from the official Umm
/// al-Qura calendar by a day or two.
///
/// **Calendar fields:** [year], [month], [day] and [weekday] return the
/// *Hijri* values so that [HijriDateTime] works with a [CalendarDelegate].
/// Use [gYear], [gMonth] and [gDay], or [toDateTime], for the Gregorian
/// values. Code that is not Hijri-aware and rebuilds a [DateTime] from
/// `year`/`month`/`day` (such as `DateUtils.dateOnly`, or the
/// `DateTime.copyWith` extension when the static type is [DateTime]) gets a
/// wrong date; convert with [toDateTime] before passing a [HijriDateTime] to
/// such code.
///
/// Example usage:
/// ```dart
/// // Create from Gregorian date
/// final date1 = HijriDateTime(2024, 2, 15);
/// print('Hijri: ${date1.hYear}/${date1.hMonth}/${date1.hDay}');
///
/// // Create from Hijri date
/// final date2 = HijriDateTime.fromHijri(1446, 8, 15);
/// print('Gregorian: ${date2.year}/${date2.month}/${date2.day}');
///
/// // Format as Hijri
/// print(date2.formatHijri('d MMMM yyyy', 'en', false)); // "15 Sha'aban 1446"
/// ```
class HijriDateTime extends DateTime {
  /// The Hijri year component.
  late int hYear;

  /// The Hijri month component (1-12).
  late int hMonth;

  /// The Hijri day component (1-30).
  late int hDay;

  /// The Hijri weekday (1 = Monday, 7 = Sunday).
  late int hWeekday;

  /// The Gregorian year component.
  ///
  /// Access this property to get the Gregorian year. The [year] property
  /// returns the Hijri year for compatibility with [CalendarDelegate].
  int get gYear => super.year;

  /// The Gregorian month component.
  ///
  /// Access this property to get the Gregorian month. The [month] property
  /// returns the Hijri month for compatibility with [CalendarDelegate].
  int get gMonth => super.month;

  /// The Gregorian day component.
  ///
  /// Access this property to get the Gregorian day. The [day] property
  /// returns the Hijri day for compatibility with [CalendarDelegate].
  int get gDay => super.day;

  /// Returns the Hijri year component.
  ///
  /// This overrides [DateTime.year] to return the Hijri year instead of the
  /// Gregorian year for compatibility with [CalendarDelegate].
  @override
  int get year => hYear;

  /// Returns the Hijri month component (1-12).
  ///
  /// This overrides [DateTime.month] to return the Hijri month instead of the
  /// Gregorian month for compatibility with [CalendarDelegate].
  @override
  int get month => hMonth;

  /// Returns the Hijri day component (1-30).
  ///
  /// This overrides [DateTime.day] to return the Hijri day instead of the
  /// Gregorian day for compatibility with [CalendarDelegate].
  @override
  int get day => hDay;

  /// Returns the Hijri weekday (1 = Monday, 7 = Sunday).
  ///
  /// This overrides [DateTime.weekday] to return the Hijri weekday.
  @override
  int get weekday => hWeekday;

  /// Constructs a [HijriDateTime] from Gregorian calendar components in local time.
  ///
  /// The [year], [month], and [day] represent a Gregorian date. The corresponding
  /// Hijri date components are automatically calculated.
  ///
  /// Example:
  /// ```dart
  /// final date = HijriDateTime(2024, 2, 15, 14, 30);
  /// print('Gregorian: ${date.year}-${date.month}-${date.day}');
  /// print('Hijri: ${date.hYear}-${date.hMonth}-${date.hDay}');
  /// ```
  HijriDateTime(
    super.year, [
    super.month,
    super.day,
    super.hour,
    super.minute,
    super.second,
    super.millisecond,
    super.microsecond,
  ]) {
    _updateHijriDate();
  }

  /// Constructs a [HijriDateTime] from Gregorian calendar components in UTC.
  ///
  /// The [year], [month], and [day] represent a Gregorian date in UTC.
  /// The corresponding Hijri date components are automatically calculated.
  ///
  /// Example:
  /// ```dart
  /// final utcDate = HijriDateTime.utc(2024, 2, 15, 14, 30);
  /// print('UTC: ${utcDate.toIso8601String()}');
  /// ```
  HijriDateTime.utc(
    super.year, [
    super.month,
    super.day,
    super.hour,
    super.minute,
    super.second,
    super.millisecond,
    super.microsecond,
  ]) : super.utc() {
    _updateHijriDate();
  }

  /// Constructs a [HijriDateTime] instance with current date and time in the
  /// local time zone.
  ///
  /// ```dart
  /// final now = HijriDateTime.now();
  /// ```
  HijriDateTime.now() : super.now() {
    _updateHijriDate();
  }

  /// Constructs a [HijriDateTime] from the number of milliseconds since the
  /// "Unix epoch" 1970-01-01T00:00:00Z (UTC).
  ///
  /// The constructed [HijriDateTime] represents 1970-01-01T00:00:00Z + [millisecondsSinceEpoch] ms
  /// in the local time zone, or in UTC if [isUtc] is true.
  HijriDateTime.fromMillisecondsSinceEpoch(
    super.millisecondsSinceEpoch, {
    super.isUtc = false,
  }) : super.fromMillisecondsSinceEpoch() {
    _updateHijriDate();
  }

  /// Constructs a [HijriDateTime] from the number of microseconds since the
  /// "Unix epoch" 1970-01-01T00:00:00Z (UTC).
  ///
  /// The constructed [HijriDateTime] represents 1970-01-01T00:00:00Z + [microsecondsSinceEpoch] us
  /// in the local time zone, or in UTC if [isUtc] is true.
  HijriDateTime.fromMicrosecondsSinceEpoch(
    super.microsecondsSinceEpoch, {
    super.isUtc = false,
  }) : super.fromMicrosecondsSinceEpoch() {
    _updateHijriDate();
  }

  /// Constructs a [HijriDateTime] from Hijri calendar components.
  ///
  /// The [year], [month], and [day] parameters represent a Hijri date which
  /// is then converted to the corresponding Gregorian date.
  ///
  /// **Accuracy Note:** Hijri years 1343-1500 (Gregorian 1924-2077) use the
  /// Umm al-Qura table. Other years use the arithmetic Islamic calendar,
  /// joined to the table without a gap; see [HijriDateTime].
  ///
  /// Example:
  /// ```dart
  /// // Creates a HijriDateTime for 15 Sha'ban 1446 H
  /// final hijriDate = HijriDateTime.fromHijri(1446, 8, 15);
  /// ```
  static HijriDateTime fromHijri(int year, [int month = 1, int day = 1]) {
    assert(year != 0);
    assert(month != 0);
    if (day < 1) day = 1;

    // Months outside 1..12 roll into the neighbouring years, and days past
    // the end of the month roll into the following month.
    final int jdn = _hijriMonthStart((year - 1) * 12 + (month - 1)) + day - 1;
    final DateTime g = _jdnToGregorian(jdn);
    return HijriDateTime(g.year, g.month, g.day);
  }

  /// Constructs a [HijriDateTime] from a [DateTime] instance.
  ///
  /// The Hijri date components are automatically calculated from the
  /// Gregorian date.
  ///
  /// Example:
  /// ```dart
  /// final gregorianDate = DateTime(2024, 2, 15);
  /// final hijriDate = HijriDateTime.fromDatetime(gregorianDate);
  /// ```
  /// The result is in UTC if [date] is in UTC, and in local time otherwise.
  static HijriDateTime fromDatetime(DateTime date) {
    return HijriDateTime.fromMicrosecondsSinceEpoch(
      date.microsecondsSinceEpoch,
      isUtc: date.isUtc,
    );
  }

  /// Constructs a new [HijriDateTime] instance based on [formattedString].
  ///
  /// Throws a [FormatException] if the input string cannot be parsed.
  ///
  /// The function parses Hijri dates in a format similar to ISO 8601, and the
  /// day-first dates that APIs and the SDGA date fields write.
  ///
  /// The accepted inputs are currently:
  ///
  /// * A date, year first or day first:
  ///   * a Hijri year of four to six digits, then the month and the day:
  ///     "1446-08-15", "1446/08/15", "1446.08.15", "14460815";
  ///   * or the day, the month and the year: "15-08-1446", "15/08/1446",
  ///     "15.08.1446", "15081446".
  ///
  ///   The parts are separated by `-`, `/` or `.` (the same one twice), or
  ///   not separated at all. With separators the day and the month can have
  ///   one digit ("5/8/1446"); without, they have two.
  /// * An optional time part, separated from the date by either `T` or a space.
  ///   The time part is a two digit hour,
  ///   then optionally a two digit minutes value,
  ///   then optionally a two digit seconds value, and
  ///   then optionally a '.' or ',' followed by at least a one digit
  ///   second fraction.
  ///   The minutes and seconds may be separated from the previous parts by a ':'.
  ///   Examples: "12", "12:30:24.124", "12:30:24,124", "123010.50".
  /// * An optional time-zone offset part,
  ///   possibly separated from the previous by a space.
  ///   The time zone is either 'z' or 'Z', or it is a signed two digit hour
  ///   part and an optional two digit minute part. The sign must be either
  ///   "+" or "-", and cannot be omitted.
  ///   The minutes may be separated from the hours by a ':'.
  ///   Examples: "Z", "-10", "+01:30", "+1130".
  ///
  /// Eastern Arabic (`٠`-`٩`) and Persian (`۰`-`۹`) digits are read like
  /// Western ones, and bidi marks and spaces around the text are ignored, so
  /// text written by an Arabic `DateFormat` or [HijriDateFormat] with
  /// `useNativeDigits` parses too.
  ///
  /// Examples of accepted strings:
  ///
  /// * `"1446-08-15"` - Hijri date only
  /// * `"15/08/1446"`, `"1446/08/15"`, `"15.08.1446"` - other separators
  /// * `"١٥/٠٨/١٤٤٦"` - Eastern Arabic digits
  /// * `"1446-08-15 13:27:00"` - Hijri date with time
  /// * `"1446-08-15T13:27:00"` - Hijri date with time (ISO format)
  /// * `"14460815"` - Hijri date without separators
  /// * `"1446-08-15 13:27:00.123456789z"` - Hijri date with time and timezone
  /// * `"1446-08-15T14Z"` - Hijri date with hour and UTC timezone
  /// * `"1446-08-15T14+00:00"` - Hijri date with hour and timezone offset
  ///
  /// The date part is interpreted as a Hijri date (year, month, day),
  /// which is then converted to the corresponding Gregorian date.
  /// The month must be 1-12 and the day must exist in that month (1 to 29
  /// or 30, see [HijriCalendarDelegate.getDaysInMonth]), otherwise a
  /// [FormatException] is thrown: "1446-01-30" is rejected when Muharram
  /// 1446 has 29 days. A date that is valid both year first and day first
  /// is read year first, so an undelimited 8-digit date is read as YYYYMMDD
  /// when that gives a valid date, and as DDMMYYYY otherwise.
  /// The time and timezone parts follow the same rules as [DateTime.parse].
  ///
  /// For other layouts, such as month names, use [HijriDateFormat.parse].
  ///
  /// **Gregorian text:** the year must be from [minYear] to [maxYear]
  /// (1 to 1600 by default, 1600 AH being about 2174 CE), otherwise a
  /// [FormatException] is thrown. So a Gregorian date sent where a Hijri one
  /// was expected, such as "2024-01-01" or "01/01/2024", is rejected instead
  /// of being read as the Hijri year 2024, six centuries ahead. A Gregorian
  /// date before 1600 CE can't be told apart and is still read as Hijri.
  /// Pass a narrower range to be stricter, for example
  /// `minYear: 1300, maxYear: 1500` for current records.
  ///
  /// **Accuracy Note:** Hijri years 1343-1500 (Gregorian 1924-2077) use the
  /// Umm al-Qura table. Other years use the arithmetic Islamic calendar,
  /// joined to the table without a gap; see [HijriDateTime].
  static HijriDateTime parse(
    String formattedString, {
    int minYear = 1,
    int maxYear = 1600,
  }) {
    assert(minYear <= maxYear, 'minYear must not be greater than maxYear.');
    final String text = normalizeDigits(formattedString).trim();
    // Time and time-zone part (groups 1-8), after the date.
    final RegExp timePart = RegExp(
      r'^(?:[ T](\d\d)(?::?(\d\d)(?::?(\d\d)(?:[.,](\d+))?)?)?'
      r'( ?[zZ]| ?([-+])(\d\d)(?::?(\d\d))?)?)?$',
    );
    // YYYY-MM-DD and DD-MM-YYYY, with "-", "/" or "." (the same one twice)
    // or no separator at all.
    final RegExp yearFirst = RegExp(
      r'^([+-]?\d{4,6})(?:([-/.])(\d\d?)\2(\d\d?)|(\d\d)(\d\d))',
    );
    final RegExp dayFirst = RegExp(
      r'^(?:(\d\d?)([-/.])(\d\d?)\2|(\d\d)(\d\d))([+-]?\d{4,6})',
    );

    // Whether the date exists: the month is 1-12 and the day is in it.
    bool isValidDate(int year, int month, int day) {
      if (year == 0 ||
          year < minYear ||
          year > maxYear ||
          month < 1 ||
          month > 12 ||
          day < 1 ||
          day > 30) {
        return false;
      }
      return fromHijri(year, month, day).hDay == day;
    }

    // Try YYYY-MM-DD first, then DD-MM-YYYY, so that an undelimited
    // "15081446" is read as 15/08/1446 rather than an invalid 1508/14/46.
    Match? match;
    int hYear = 0, hMonth = 0, hDay = 0;
    final Match? yearFirstMatch = yearFirst.firstMatch(text);
    if (yearFirstMatch != null) {
      final int year = int.parse(yearFirstMatch[1]!);
      final int month = int.parse(yearFirstMatch[3] ?? yearFirstMatch[5]!);
      final int day = int.parse(yearFirstMatch[4] ?? yearFirstMatch[6]!);
      final Match? time = timePart.firstMatch(
        text.substring(yearFirstMatch.end),
      );
      if (time != null && isValidDate(year, month, day)) {
        (hYear, hMonth, hDay, match) = (year, month, day, time);
      }
    }
    if (match == null) {
      final Match? dayFirstMatch = dayFirst.firstMatch(text);
      if (dayFirstMatch != null) {
        final int day = int.parse(dayFirstMatch[1] ?? dayFirstMatch[4]!);
        final int month = int.parse(dayFirstMatch[3] ?? dayFirstMatch[5]!);
        final int year = int.parse(dayFirstMatch[6]!);
        final Match? time = timePart.firstMatch(
          text.substring(dayFirstMatch.end),
        );
        if (time != null && isValidDate(year, month, day)) {
          (hYear, hMonth, hDay, match) = (year, month, day, time);
        }
      }
    }
    if (match == null) {
      throw FormatException("Invalid Hijri date format", formattedString);
    }

    int parseIntOrZero(String? matched) =>
        matched == null ? 0 : int.parse(matched);

    // Parse fractional second digits into microseconds
    int parseMilliAndMicroseconds(String? matched) {
      if (matched == null) return 0;
      int length = matched.length;
      assert(length >= 1);
      int result = 0;
      for (int i = 0; i < 6; i++) {
        result *= 10;
        if (i < length) {
          result += matched.codeUnitAt(i) ^ 0x30;
        }
      }
      return result;
    }

    // Parse time components
    int hour = parseIntOrZero(match[1]);
    int minute = parseIntOrZero(match[2]);
    int second = parseIntOrZero(match[3]);
    int milliAndMicroseconds = parseMilliAndMicroseconds(match[4]);
    int millisecond = milliAndMicroseconds ~/ 1000;
    int microsecond = milliAndMicroseconds.remainder(1000);

    // Parse timezone
    bool isUtc = false;
    if (match[5] != null) {
      isUtc = true;
      String? tzSign = match[6];
      if (tzSign != null) {
        int sign = (tzSign == '-') ? -1 : 1;
        int hourDifference = int.parse(match[7]!);
        int minuteDifference = parseIntOrZero(match[8]) + (60 * hourDifference);
        minute -= sign * minuteDifference;
      }
    }

    // Convert Hijri date to Gregorian
    HijriDateTime baseHijriDate = fromHijri(hYear, hMonth, hDay);
    int gYear = baseHijriDate.gYear;
    int gMonth = baseHijriDate.gMonth;
    int gDay = baseHijriDate.gDay;

    // Create DateTime with the Gregorian date and parsed time components
    DateTime result;
    try {
      if (isUtc) {
        result = DateTime.utc(
          gYear,
          gMonth,
          gDay,
          hour,
          minute,
          second,
          millisecond,
          microsecond,
        );
      } else {
        result = DateTime(
          gYear,
          gMonth,
          gDay,
          hour,
          minute,
          second,
          millisecond,
          microsecond,
        );
      }
    } catch (e) {
      throw FormatException("Time out of range", formattedString);
    }

    return fromDatetime(result);
  }

  /// Constructs a new [HijriDateTime] instance based on [formattedString].
  ///
  /// Works like [parse] except that this function returns `null`
  /// where [parse] would throw a [FormatException].
  ///
  /// The [formattedString] should represent a Hijri date year first
  /// ("1446-08-15", "1446/08/15") or day first ("15/08/1446", "15.08.1446"),
  /// with Western or Eastern Arabic digits; a day past the end of its month
  /// gives `null`, and so does a year outside [minYear]..[maxYear] (1 to
  /// 1600 by default), such as a Gregorian "2024-01-01" sent where a Hijri
  /// date was expected. See [parse] for accepted formats.
  static HijriDateTime? tryParse(
    String formattedString, {
    int minYear = 1,
    int maxYear = 1600,
  }) {
    try {
      return parse(formattedString, minYear: minYear, maxYear: maxYear);
    } on FormatException {
      return null;
    }
  }

  /// Converts this [HijriDateTime] to a standard [DateTime] instance.
  ///
  /// Returns a new [DateTime] with the Gregorian date components. This is
  /// useful when you need to interact with APIs or libraries that expect
  /// a standard [DateTime] where the [year], [month], and [day] getters
  /// return Gregorian values instead of Hijri values.
  ///
  /// The returned [DateTime] preserves the time components (hour, minute,
  /// second, millisecond, microsecond) and timezone (UTC or local) from
  /// this instance.
  ///
  /// Example:
  /// ```dart
  /// final hijriDate = HijriDateTime.fromHijri(1446, 8, 15);
  /// print('Hijri: ${hijriDate.year}/${hijriDate.month}/${hijriDate.day}'); // "1446/8/15"
  ///
  /// final gregorianDate = hijriDate.toDateTime();
  /// print('Gregorian: ${gregorianDate.year}/${gregorianDate.month}/${gregorianDate.day}');
  /// ```
  DateTime toDateTime() {
    if (isUtc) {
      return DateTime.utc(
        gYear,
        gMonth,
        gDay,
        hour,
        minute,
        second,
        millisecond,
        microsecond,
      );
    } else {
      return DateTime(
        gYear,
        gMonth,
        gDay,
        hour,
        minute,
        second,
        millisecond,
        microsecond,
      );
    }
  }

  @override
  HijriDateTime add(Duration duration) {
    return fromDatetime(super.add(duration));
  }

  @override
  HijriDateTime subtract(Duration duration) {
    return fromDatetime(super.subtract(duration));
  }

  @override
  HijriDateTime toLocal() {
    return fromDatetime(super.toLocal());
  }

  @override
  HijriDateTime toUtc() {
    return fromDatetime(super.toUtc());
  }

  /// Returns a copy of this date with the given fields replaced.
  ///
  /// As with the getters, [year], [month] and [day] are *Hijri* values. A day
  /// past the end of the month rolls into the following month, like
  /// [fromHijri]. The time fields and [isUtc] work like
  /// [DateTime.copyWith]: the result is built from the fields, not converted
  /// to another time zone.
  ///
  /// ```dart
  /// final date = HijriDateTime.fromHijri(1446, 8, 15);
  /// final atFive = date.copyWith(hour: 5); // 15 Sha'aban 1446, 05:00
  /// final ramadan = date.copyWith(month: 9, day: 1); // 1 Ramadan 1446
  /// ```
  HijriDateTime copyWith({
    int? year,
    int? month,
    int? day,
    int? hour,
    int? minute,
    int? second,
    int? millisecond,
    int? microsecond,
    bool? isUtc,
  }) {
    int gregorianYear = gYear;
    int gregorianMonth = gMonth;
    int gregorianDay = gDay;
    if (year != null || month != null || day != null) {
      final HijriDateTime date = fromHijri(
        year ?? hYear,
        month ?? hMonth,
        day ?? hDay,
      );
      gregorianYear = date.gYear;
      gregorianMonth = date.gMonth;
      gregorianDay = date.gDay;
    }
    return (isUtc ?? this.isUtc)
        ? HijriDateTime.utc(
            gregorianYear,
            gregorianMonth,
            gregorianDay,
            hour ?? this.hour,
            minute ?? this.minute,
            second ?? this.second,
            millisecond ?? this.millisecond,
            microsecond ?? this.microsecond,
          )
        : HijriDateTime(
            gregorianYear,
            gregorianMonth,
            gregorianDay,
            hour ?? this.hour,
            minute ?? this.minute,
            second ?? this.second,
            millisecond ?? this.millisecond,
            microsecond ?? this.microsecond,
          );
  }

  /// Returns the *Gregorian* date and time in the same format as
  /// [DateTime.toString], so that [DateTime.parse] reads back the same
  /// instant. Use [formatHijri] or [HijriDateFormat] for a Hijri string.
  @override
  String toString() => toDateTime().toString();

  /// Returns the *Gregorian* date and time as an ISO 8601 string, like
  /// [DateTime.toIso8601String]. Use [formatHijri] or [HijriDateFormat] for
  /// a Hijri string.
  @override
  String toIso8601String() => toDateTime().toIso8601String();

  /// Returns true if the current time is before this date plus [seconds] seconds.
  ///
  /// Example:
  /// ```dart
  /// final future = HijriDateTime.now();
  /// print(future.isBeforeSeconds(60)); // true if now is within the next 60 seconds
  /// ```
  bool isBeforeSeconds(int seconds) {
    return DateTime.now().isBefore(add(Duration(seconds: seconds)));
  }

  /// Returns true if the current time is before this date plus [minutes] minutes.
  ///
  /// Example:
  /// ```dart
  /// final future = HijriDateTime.now();
  /// print(future.isBeforeMinutes(5)); // true if now is within the next 5 minutes
  /// ```
  bool isBeforeMinutes(int minutes) {
    return DateTime.now().isBefore(add(Duration(minutes: minutes)));
  }

  void _updateHijriDate() {
    // The Hijri fields follow this value's own calendar date (local or UTC).
    final (int monthIndex, int hijriDay) = _jdnToHijri(
      _gregorianToJdn(super.year, super.month, super.day),
    );
    final int hijriYear = _floorDiv(monthIndex, 12) + 1;
    hYear = hijriYear;
    hMonth = monthIndex - (hijriYear - 1) * 12 + 1;
    hDay = hijriDay;
    hWeekday = super.weekday;
  }

  /// Formats the Hijri date according to the given [format] string.
  ///
  /// The [format] string can contain the following tokens (each is replaced
  /// once, at its first occurrence):
  /// - `dd` - Day with leading zero (01-30)
  /// - `d` - Day without leading zero (1-30)
  /// - `DDDD` - Full day name (e.g., "Monday" or "الإثنين")
  /// - `DD` - Short day name (e.g., "Mon" or "إثنين")
  /// - `mm` - Month with leading zero (01-12)
  /// - `m` - Month without leading zero (1-12)
  /// - `MMMM` - Full month name (e.g., "Muharram" or "محرم")
  /// - `MM` - Short month name (e.g., "Muh" or "محرم")
  /// - `yyyy` - Full year (e.g., "1446")
  /// - `yy` - Two digit year (e.g., "46")
  ///
  /// The [locale] parameter determines the language for month and day names
  /// (defaults to 'en' for English). Use 'ar' (or a regional Arabic locale
  /// such as 'ar_SA') for Arabic.
  ///
  /// If [useArabicNumerals] is true, every number in the output uses Eastern
  /// Arabic numerals. Otherwise, Western numerals are used.
  ///
  /// Example:
  /// ```dart
  /// final hijriDate = HijriDateTime.fromHijri(1446, 8, 5);
  /// print(hijriDate.formatHijri('dd MMMM yyyy', 'en', false)); // "05 Sha'aban 1446"
  /// print(hijriDate.formatHijri('d MMMM yyyy', 'ar', true));   // "٥ شعبان ١٤٤٦"
  /// ```
  String formatHijri(String format, String locale, bool useArabicNumerals) {
    _HijriLocalization localization = _isArabicLocale(locale)
        ? _HijriLocalizationArabic()
        : _HijriLocalizationEnglish();
    String newFormat = format;

    String number(int value, [int width = 1]) {
      final String western = value.toString().padLeft(width, '0');
      return useArabicNumerals
          ? _convertWesternNumberToEastern(western)
          : western;
    }

    if (newFormat.contains("dd")) {
      newFormat = newFormat.replaceFirst("dd", number(hDay, 2));
    } else {
      if (newFormat.contains("d")) {
        newFormat = newFormat.replaceFirst("d", number(hDay));
      }
    }

    //=========== Day Name =============//
    // Friday
    if (newFormat.contains("DDDD")) {
      newFormat = newFormat.replaceFirst(
        "DDDD",
        localization.getLongDay(hWeekday) ?? number(hDay),
      );

      // Fri
    } else if (newFormat.contains("DD")) {
      newFormat = newFormat.replaceFirst(
        "DD",
        localization.getShortDay(hWeekday) ?? number(hDay),
      );
    }

    //============== Month ========================//
    // 1
    if (newFormat.contains("mm")) {
      newFormat = newFormat.replaceFirst("mm", number(hMonth, 2));
    } else {
      newFormat = newFormat.replaceFirst("m", number(hMonth));
    }

    // Muharram
    if (newFormat.contains("MMMM")) {
      newFormat = newFormat.replaceFirst(
        "MMMM",
        localization.getLongMonth(hMonth) ?? number(hMonth),
      );
    } else {
      if (newFormat.contains("MM")) {
        newFormat = newFormat.replaceFirst(
          "MM",
          localization.getShortMonth(hMonth) ?? number(hMonth),
        );
      }
    }

    //================= Year ========================//
    if (newFormat.contains("yyyy")) {
      newFormat = newFormat.replaceFirst("yyyy", number(hYear));
    } else {
      newFormat = newFormat.replaceFirst("yy", number(hYear.abs() % 100, 2));
    }
    return newFormat;
  }
}

abstract class _HijriLocalization {
  // The long month names, Muharram first (shared with HijriDateFormat).
  List<String> get longMonths;
  Map<int, String> get shortMonths;
  Map<int, String> get longDays;
  Map<int, String> get shortDays;

  String? getShortMonth(int index) => shortMonths[index];
  String? getLongMonth(int index) =>
      index >= 1 && index <= longMonths.length ? longMonths[index - 1] : null;
  String? getShortDay(int index) => shortDays[index];
  String? getLongDay(int index) => longDays[index];
}

// cSpell: disable
class _HijriLocalizationEnglish extends _HijriLocalization {
  @override
  List<String> get longMonths => hijriMonthNamesEn;

  @override
  Map<int, String> get shortMonths => const <int, String>{
    1: 'Muh',
    2: 'Saf',
    3: 'Rab1',
    4: 'Rab2',
    5: 'Jum1',
    6: 'Jum2',
    7: 'Raj',
    8: 'Sha\'',
    9: 'Ram',
    10: 'Shaw',
    11: 'DhuQ',
    12: 'DhuH',
  };
  @override
  Map<int, String> get longDays => const <int, String>{
    7: "Sunday",
    1: "Monday",
    2: "Tuesday",
    3: "Wednesday",
    4: "Thursday",
    5: "Friday",
    6: "Saturday",
  };

  @override
  Map<int, String> get shortDays => const <int, String>{
    7: "Sun",
    1: "Mon",
    2: "Tue",
    3: "Wed",
    4: "Thu",
    5: "Fri",
    6: "Sat",
  };
}

class _HijriLocalizationArabic extends _HijriLocalization {
  @override
  List<String> get longMonths => hijriMonthNamesAr;

  @override
  Map<int, String> get shortMonths => const <int, String>{
    1: 'محرم',
    2: 'صفر',
    3: 'ربيع١',
    4: 'ربيع٢',
    5: 'جمادى١',
    6: 'جمادى٢',
    7: 'رجب',
    8: 'شعب',
    9: 'رمض',
    10: 'شوال',
    11: 'القعدة',
    12: 'الحجة',
  };
  @override
  Map<int, String> get longDays => const <int, String>{
    7: "الأحد",
    1: "الإثنين",
    2: "الثلاثاء",
    3: "الأربعاء",
    4: "الخميس",
    5: "الجمعة",
    6: "السبت",
  };

  @override
  Map<int, String> get shortDays => const <int, String>{
    7: "أحد",
    1: "إثنين",
    2: "ثلاثاء",
    3: "أربعاء",
    4: "خميس",
    5: "جمعة",
    6: "سبت",
  };
}
