import 'package:flutter/material.dart';

part 'hijri_date_time_collection.dart';

String _convertWesternNumberToEastern(int? easternNumber) {
  String englishNumber = easternNumber.toString();
  StringBuffer stringBuffer = StringBuffer();
  for (int rune in englishNumber.runes) {
    String character = String.fromCharCode(rune);
    stringBuffer.write(_easternArabicNumerals[int.parse(character)]);
  }
  return stringBuffer.toString();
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
/// **Accuracy Note:** Dates are most accurate within the Hijri year range 1343-1500
/// (Gregorian 1924-2077), which uses tabular astronomical data. Dates outside this
/// range use a calculated fallback method and may be less accurate.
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
/// print(date2.formatHijri('dd MMMM yyyy', false)); // "15 Sha'ban 1446"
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
  HijriDateTime(super.year,
      [super.month,
      super.day,
      super.hour,
      super.minute,
      super.second,
      super.millisecond,
      super.microsecond]) {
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
  HijriDateTime.utc(super.year,
      [super.month,
      super.day,
      super.hour,
      super.minute,
      super.second,
      super.millisecond,
      super.microsecond])
      : super.utc() {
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
  /// in the given time zone (local or UTC).
  HijriDateTime.fromMillisecondsSinceEpoch(super.millisecondsSinceEpoch)
      : super.fromMillisecondsSinceEpoch() {
    _updateHijriDate();
  }

  /// Constructs a [HijriDateTime] from the number of microseconds since the
  /// "Unix epoch" 1970-01-01T00:00:00Z (UTC).
  ///
  /// The constructed [HijriDateTime] represents 1970-01-01T00:00:00Z + [microsecondsSinceEpoch] us
  /// in the given time zone (local or UTC).
  HijriDateTime.fromMicrosecondsSinceEpoch(super.microsecondsSinceEpoch)
      : super.fromMicrosecondsSinceEpoch() {
    _updateHijriDate();
  }

  /// Constructs a [HijriDateTime] from Hijri calendar components.
  ///
  /// The [year], [month], and [day] parameters represent a Hijri date which
  /// is then converted to the corresponding Gregorian date.
  ///
  /// **Accuracy Note:** Dates are most accurate within the Hijri year range
  /// 1343-1500 (Gregorian 1924-2077), which uses tabular astronomical data.
  /// Dates outside this range use a calculated fallback method and may be
  /// less accurate.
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

    int iy = year;
    int im = month;
    int id = day;
    int ii = iy - 1;
    int iln = (ii * 12) + 1 + (im - 1);
    int i = iln - 16104;

    int julianDate;
    final int minI = 1;
    final int maxI = _kDateCollection.length;

    if (i >= minI && i <= maxI) {
      int mcjdn = id + _kDateCollection[i - 1] - 1;
      julianDate = mcjdn + 2400000;
    } else {
      // Astronomical fallback
      const double iYear = 10631.0 / 30.0;
      int cyc = iy ~/ 30;
      int j = iy - 30 * cyc;
      int z = cyc * 10631 +
          (j * iYear + 0.1335).floor() +
          (29.5001 * im - 29).floor() +
          id; // <-- id directly, not id-1
      julianDate = z + 1948084;
    }

    int z = (julianDate + 0.5).floor();
    int a = ((z - 1867216.25) / 36524.25).floor();
    a = z + 1 + a - (a / 4).floor();
    int b = a + 1524;
    int c = ((b - 122.1) / 365.25).floor();
    int d = (365.25 * c).floor();
    int e = ((b - d) / 30.6001).floor();
    int gDay = b - d - (e * 30.6001).floor();
    int gMonth = e - (e > 13.5 ? 13 : 1);
    int gYear = c - (gMonth > 2.5 ? 4716 : 4715);
    /* istanbul ignore next */
    if (gYear <= 0) {
      gMonth--;
    } // No year zero
    return HijriDateTime(gYear, gMonth, gDay);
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
  static HijriDateTime fromDatetime(DateTime date) {
    return HijriDateTime.fromMicrosecondsSinceEpoch(
        date.microsecondsSinceEpoch);
  }

  /// Constructs a new [HijriDateTime] instance based on [formattedString].
  ///
  /// Throws a [FormatException] if the input string cannot be parsed.
  ///
  /// The function parses Hijri dates in a format similar to ISO 8601.
  ///
  /// The accepted inputs are currently:
  ///
  /// * A date: A four digit Hijri year, two digit month and two digit day,
  ///   optionally separated by `-` characters.
  ///   Examples: "14460815", "1446-08-15".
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
  /// Examples of accepted strings:
  ///
  /// * `"1446-08-15"` - Hijri date only
  /// * `"1446-08-15 13:27:00"` - Hijri date with time
  /// * `"1446-08-15T13:27:00"` - Hijri date with time (ISO format)
  /// * `"14460815"` - Hijri date without separators
  /// * `"1446-08-15 13:27:00.123456789z"` - Hijri date with time and timezone
  /// * `"1446-08-15T14Z"` - Hijri date with hour and UTC timezone
  /// * `"1446-08-15T14+00:00"` - Hijri date with hour and timezone offset
  ///
  /// The date part is interpreted as a Hijri date (year, month, day),
  /// which is then converted to the corresponding Gregorian date.
  /// The time and timezone parts follow the same rules as [DateTime.parse].
  ///
  /// **Accuracy Note:** Dates are most accurate within the Hijri year range
  /// 1343-1500 (Gregorian 1924-2077). Dates outside this range may be less accurate.
  static HijriDateTime parse(String formattedString) {
    // Regular expression matching ISO 8601 format for Hijri dates
    final RegExp parseFormat = RegExp(
      r'^(?:'
      r'([+-]?\d{4,6})-?(\d\d)-?(\d\d)|' // Pattern 1: YYYY-MM-DD
      r'(\d\d)-?(\d\d)-?([+-]?\d{4,6})' // Pattern 2: DD-MM-YYYY
      r')'
      r'(?:[ T](\d\d)(?::?(\d\d)(?::?(\d\d)(?:[.,](\d+))?)?)?' // Time part (starts at group 7)
      r'( ?[zZ]| ?([-+])(\d\d)(?::?(\d\d))?)?)?$', // Timezone part
    );

    Match? match = parseFormat.firstMatch(formattedString);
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

    // Parse Hijri date components
    int hYear, hMonth, hDay;

    // Check which date pattern matched
    if (match[1] != null) {
      // It matched YYYY-MM-DD
      hYear = int.parse(match[1]!);
      hMonth = int.parse(match[2]!);
      hDay = int.parse(match[3]!);
    } else {
      // It matched DD-MM-YYYY
      hDay = int.parse(match[4]!);
      hMonth = int.parse(match[5]!);
      hYear = int.parse(match[6]!);
    }

    // Parse time components
    int hour = parseIntOrZero(match[7]);
    int minute = parseIntOrZero(match[8]);
    int second = parseIntOrZero(match[9]);
    int milliAndMicroseconds = parseMilliAndMicroseconds(match[10]);
    int millisecond = milliAndMicroseconds ~/ 1000;
    int microsecond = milliAndMicroseconds.remainder(1000);

    // Parse timezone
    bool isUtc = false;
    if (match[11] != null) {
      isUtc = true;
      String? tzSign = match[12];
      if (tzSign != null) {
        int sign = (tzSign == '-') ? -1 : 1;
        int hourDifference = int.parse(match[13]!);
        int minuteDifference =
            parseIntOrZero(match[14]) + (60 * hourDifference);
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
        result = DateTime.utc(gYear, gMonth, gDay, hour, minute, second,
            millisecond, microsecond);
      } else {
        result = DateTime(gYear, gMonth, gDay, hour, minute, second,
            millisecond, microsecond);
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
  /// The [formattedString] should represent a Hijri date in ISO-like format.
  /// See [parse] for accepted formats.
  static HijriDateTime? tryParse(String formattedString) {
    try {
      return parse(formattedString);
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
    int day = super.day;
    int month = super.month;
    int year = super.year;
    int tMonth = month;
    int tYear = year;
    if (tMonth < 3) {
      tYear -= 1;
      tMonth += 12;
    }
    int yPrefix = (tYear / 100).floor();
    int julianOffset = yPrefix - (yPrefix / 4.0).floor() - 2;
    int julianNumber = (365.25 * (tYear + 4716)).floor() +
        (30.6001 * (tMonth + 1)).floor() +
        day -
        julianOffset -
        1524;
    yPrefix = ((julianNumber - 1867216.25) / 36524.25).floor();
    julianOffset = yPrefix - (yPrefix / 4.0).floor() + 1;
    int b = julianNumber + julianOffset + 1524;
    int c = ((b - 122.1) / 365.25).floor();
    int d = (365.25 * c).floor();
    int tempMonth = ((b - d) / 30.6001).floor();
    day = (b - d) - (30.6001 * tempMonth).floor();
    month = ((b - d) / 20.6001).floor();
    if (month > 13) {
      c += 1;
      month -= 12;
    }
    month -= 1;
    year = c - 4716;
    int modifiedJulianDate = julianNumber - 2400000;
    // date calculation for year after 2077
    const double iYear = 10631.0 / 30.0;
    int z = julianNumber - 1948084;
    int cyc = (z / 10631.0).floor();
    z = z - 10631 * cyc;
    int j = ((z - 0.1335) / iYear).floor();
    int iy = 30 * cyc + j;
    z = z - (j * iYear + 0.1335).floor();
    int im = ((z + 28.5001) / 29.5).floor();
    /* istanbul ignore next */
    if (im == 13) {
      im = 12;
    }

    int tempDay = z - (29.5001 * im - 29).floor();
    int i = 0;
    for (; i < _kDateCollection.length; i++) {
      if (_kDateCollection[i] > modifiedJulianDate) {
        break;
      }
    }
    if (i == 0) i = 1;
    int iln = i + 16104;
    int ii = ((iln - 1) / 12).floor();
    int hYear = ii + 1;
    int hMonth = iln - 12 * ii;

    int hDate = modifiedJulianDate - _kDateCollection[i - 1] + 1;
    if ('$hDate'.length > 2) {
      hDate = tempDay;
      hMonth = im;
      hYear = iy;
    }
    this.hYear = hYear;
    this.hMonth = hMonth;
    hDay = hDate;
    int wd = (((julianNumber + 1) % 7) + 7) % 7;
    hWeekday = wd == 0 ? 7 : wd;
  }

  /// Formats the Hijri date according to the given [format] string.
  ///
  /// The [format] string can contain the following tokens:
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
  /// (defaults to 'en' for English). Use 'ar' for Arabic.
  ///
  /// If [useArabicNumerals] is true, the output will use Arabic (Eastern Arabic)
  /// numerals. Otherwise, Western numerals are used.
  ///
  /// Example:
  /// ```dart
  /// final hijriDate = HijriDateTime.fromHijri(1446, 8, 15);
  /// print(hijriDate.formatHijri('dd MMMM yyyy', 'en', false)); // "15 Sha'ban 1446"
  /// print(hijriDate.formatHijri('dd MMMM yyyy', 'ar', true));  // "١٥ شعبان ١٤٤٦"
  /// ```
  String formatHijri(String format, String locale, bool useArabicNumerals) {
    _HijriLocalization localization = locale == 'ar'
        ? _HijriLocalizationArabic()
        : _HijriLocalizationEnglish();
    String newFormat = format;

    String dayString;
    String monthString;
    String yearString;

    if (useArabicNumerals) {
      dayString = _convertWesternNumberToEastern(hDay);
      monthString = _convertWesternNumberToEastern(hMonth);
      yearString = _convertWesternNumberToEastern(hYear);
    } else {
      dayString = hDay.toString();
      monthString = hMonth.toString();
      yearString = hYear.toString();
    }

    if (newFormat.contains("dd")) {
      newFormat = newFormat.replaceFirst("dd", dayString);
    } else {
      if (newFormat.contains("d")) {
        newFormat = newFormat.replaceFirst("d", hDay.toString());
      }
    }

    //=========== Day Name =============//
    // Friday
    if (newFormat.contains("DDDD")) {
      newFormat = newFormat.replaceFirst(
          "DDDD", localization.getLongDay(hWeekday) ?? dayString);

      // Fri
    } else if (newFormat.contains("DD")) {
      newFormat = newFormat.replaceFirst(
          "DD", localization.getShortDay(hWeekday) ?? dayString);
    }

    //============== Month ========================//
    // 1
    if (newFormat.contains("mm")) {
      newFormat = newFormat.replaceFirst("mm", monthString);
    } else {
      newFormat = newFormat.replaceFirst("m", monthString);
    }

    // Muharram
    if (newFormat.contains("MMMM")) {
      newFormat = newFormat.replaceFirst(
          "MMMM", localization.getLongMonth(hMonth) ?? monthString);
    } else {
      if (newFormat.contains("MM")) {
        newFormat = newFormat.replaceFirst(
            "MM", localization.getShortMonth(hMonth) ?? monthString);
      }
    }

    //================= Year ========================//
    if (newFormat.contains("yyyy")) {
      newFormat = newFormat.replaceFirst("yyyy", yearString);
    } else {
      newFormat = newFormat.replaceFirst("yy", yearString.substring(2, 4));
    }
    return newFormat;
  }
}

abstract class _HijriLocalization {
  Map<int, String> get longMonths;
  Map<int, String> get shortMonths;
  Map<int, String> get longDays;
  Map<int, String> get shortDays;

  String? getShortMonth(int index) => shortMonths[index];
  String? getLongMonth(int index) => longMonths[index];
  String? getShortDay(int index) => shortDays[index];
  String? getLongDay(int index) => longDays[index];
}

// cSpell: disable
class _HijriLocalizationEnglish extends _HijriLocalization {
  @override
  Map<int, String> get longMonths => const <int, String>{
        1: 'Muharram',
        2: 'Safar',
        3: 'Rabi\' Al-Awwal',
        4: 'Rabi\' Al-Thani',
        5: 'Jumada Al-Awwal',
        6: 'Jumada Al-Thani',
        7: 'Rajab',
        8: 'Sha\'aban',
        9: 'Ramadan',
        10: 'Shawwal',
        11: 'Dhu Al-Qi\'dah',
        12: 'Dhu Al-Hijjah'
      };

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
        12: 'DhuH'
      };
  @override
  Map<int, String> get longDays => const <int, String>{
        7: "Sunday",
        1: "Monday",
        2: "Tuesday",
        3: "Wednesday",
        4: "Thursday",
        5: "Friday",
        6: "Saturday"
      };

  @override
  Map<int, String> get shortDays => const <int, String>{
        7: "Sun",
        1: "Mon",
        2: "Tue",
        3: "Wed",
        4: "Thu",
        5: "Fri",
        6: "Sat"
      };
}

class _HijriLocalizationArabic extends _HijriLocalization {
  @override
  Map<int, String> get longMonths => const <int, String>{
        1: 'محرم',
        2: 'صفر',
        3: 'ربيع الاول',
        4: 'ربيع الثاني',
        5: 'جمادى الأول',
        6: 'جمادى الثاني',
        7: 'رجب',
        8: 'شعبان',
        9: 'رمضان',
        10: 'شوال',
        11: 'ذو القعدة',
        12: 'ذو الحجة'
      };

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
        12: 'الحجة'
      };
  @override
  Map<int, String> get longDays => const <int, String>{
        7: "الأحد",
        1: "الإثنين",
        2: "الثلاثاء",
        3: "الأربعاء",
        4: "الخميس",
        5: "الجمعة",
        6: "السبت"
      };

  @override
  Map<int, String> get shortDays => const <int, String>{
        7: "أحد",
        1: "إثنين",
        2: "ثلاثاء",
        3: "أربعاء",
        4: "خميس",
        5: "جمعة",
        6: "سبت"
      };
}
