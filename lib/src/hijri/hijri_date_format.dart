/// Provides formatting for Hijri (Islamic) dates.
///
/// This file contains utilities for formatting dates in the Hijri
/// calendar system. It works in conjunction with [HijriDateTime] to provide
/// a complete Hijri date handling solution.
///
/// ## Implementation Notes
///
/// Since [HijriDateTime] extends [DateTime] and overrides the `.year`, `.month`,
/// and `.day` getters to return Hijri values instead of Gregorian values, this
/// file carefully handles the distinction between Hijri and Gregorian date
/// components:
///
/// - When formatting dates, Hijri values (`.year`, `.month`, `.day`) are used
///   for display purposes.
/// - The day of year (`D`) counts days from 1 Muharram of the Hijri year.
///
/// ## Usage Example
///
/// ```dart
/// final format = HijriDateFormat('dd/MM/yyyy');
/// final hijriDate = HijriDateTime.fromHijri(1446, 8, 15);
/// print(format.format(hijriDate)); // "15/08/1446"
/// ```
library;

import 'package:intl/date_symbols.dart';

import 'hijri.dart';

import 'package:sdga_design_system/src/hijri/hijri_month_names.dart';
import 'package:sdga_design_system/src/shared/digits.dart';

final RegExp _asciiDigitMatcher = RegExp(r'^\d+');
final int _asciiZeroCodeUnit = '0'.codeUnitAt(0);

// cSpell: disable
abstract class _DateFormatField {
  final String pattern;
  HijriDateFormat parent;
  _DateFormatField(this.pattern, this.parent);

  bool get forDate => true;
  int get width => pattern.length;

  String fullPattern() => pattern;

  @override
  String toString() => pattern;

  String format(HijriDateTime date) {
    return pattern;
  }
}

class _DateFormatLiteralField extends _DateFormatField {
  _DateFormatLiteralField(super.pattern, super.parent);
}

class _DateFormatQuotedField extends _DateFormatField {
  final String _fullPattern;

  @override
  String fullPattern() => _fullPattern;

  _DateFormatQuotedField(String pattern, HijriDateFormat parent)
    : _fullPattern = pattern,
      super(_patchQuotes(pattern), parent);

  static final RegExp _twoEscapedQuotes = RegExp(r"''");

  static String _patchQuotes(String pattern) {
    if (pattern == "''") {
      return "'";
    } else {
      return pattern
          .substring(1, pattern.length - 1)
          .replaceAll(_twoEscapedQuotes, "'");
    }
  }
}

class _DateFormatPatternField extends _DateFormatField {
  _DateFormatPatternField(super.pattern, super.parent);

  @override
  String format(HijriDateTime date) {
    return formatField(date);
  }

  bool? _forDate;

  @override
  bool get forDate => _forDate ??= 'cdDEGLMQvyZz'.contains(pattern[0]);

  String formatField(HijriDateTime date) {
    switch (pattern[0]) {
      case 'a':
        return formatAmPm(date);
      case 'c':
        return formatStandaloneDay(date);
      case 'd':
        return formatDayOfMonth(date);
      case 'D':
        return formatDayOfYear(date);
      case 'E':
        return formatDayOfWeek(date);
      case 'G':
        return formatEra(date);
      case 'h':
        return format1To12Hours(date);
      case 'H':
        return format0To23Hours(date);
      case 'K':
        return format0To11Hours(date);
      case 'k':
        return format24Hours(date);
      case 'L':
        return formatStandaloneMonth(date);
      case 'M':
        return formatMonth(date);
      case 'm':
        return formatMinutes(date);
      case 'Q':
        return formatQuarter(date);
      case 'S':
        return formatFractionalSeconds(date);
      case 's':
        return formatSeconds(date);
      case 'v':
        return formatTimeZoneId(date);
      case 'y':
        return formatYear(date);
      case 'z':
        return formatTimeZone(date);
      case 'Z':
        return formatTimeZoneRFC(date);
      default:
        return '';
    }
  }

  DateSymbols get symbols => parent.dateSymbols;

  String formatEra(HijriDateTime date) {
    int era = date.hYear > 0 ? 1 : 0;
    return width >= 4 ? symbols.ERANAMES[era] : symbols.ERAS[era];
  }

  String formatYear(HijriDateTime date) {
    int year = date.hYear;
    if (year < 0) {
      year = -year;
    }
    return width == 2 ? padTo(2, year % 100) : padTo(width, year);
  }

  String formatMonth(HijriDateTime date) {
    switch (width) {
      case 5:
        return symbols.NARROWMONTHS[date.hMonth - 1];
      case 4:
        return symbols.MONTHS[date.hMonth - 1];
      case 3:
        return symbols.SHORTMONTHS[date.hMonth - 1];
      default:
        return padTo(width, date.hMonth);
    }
  }

  String format24Hours(HijriDateTime date) {
    int hour = date.hour == 0 ? 24 : date.hour;
    return padTo(width, hour);
  }

  String formatFractionalSeconds(HijriDateTime date) {
    // Always print at least 3 digits. If the width is greater, append 0s
    String basic = padTo(3, date.millisecond);
    if (width - 3 > 0) {
      String extra = padTo(width - 3, 0);
      return basic + extra;
    } else {
      return basic;
    }
  }

  String formatAmPm(HijriDateTime date) {
    int hours = date.hour;
    int index = (hours >= 12) && (hours < 24) ? 1 : 0;
    List<String> ampm = symbols.AMPMS;
    return ampm[index];
  }

  String format1To12Hours(HijriDateTime date) {
    int hours = date.hour;
    if (date.hour > 12) hours = hours - 12;
    if (hours == 0) hours = 12;
    return padTo(width, hours);
  }

  String format0To11Hours(HijriDateTime date) {
    return padTo(width, date.hour % 12);
  }

  String format0To23Hours(HijriDateTime date) {
    return padTo(width, date.hour);
  }

  String formatStandaloneDay(HijriDateTime date) {
    switch (width) {
      case 5:
        return symbols.STANDALONENARROWWEEKDAYS[date.hWeekday % 7];
      case 4:
        return symbols.STANDALONEWEEKDAYS[date.hWeekday % 7];
      case 3:
        return symbols.STANDALONESHORTWEEKDAYS[date.hWeekday % 7];
      default:
        return padTo(1, date.hDay);
    }
  }

  String formatStandaloneMonth(HijriDateTime date) {
    switch (width) {
      case 5:
        return symbols.STANDALONENARROWMONTHS[date.hMonth - 1];
      case 4:
        return symbols.STANDALONEMONTHS[date.hMonth - 1];
      case 3:
        return symbols.STANDALONESHORTMONTHS[date.hMonth - 1];
      default:
        return padTo(width, date.hMonth);
    }
  }

  String formatQuarter(HijriDateTime date) {
    int quarter = ((date.hMonth - 1) / 3).truncate();
    switch (width) {
      case 4:
        return symbols.QUARTERS[quarter];
      case 3:
        return symbols.SHORTQUARTERS[quarter];
      default:
        return padTo(width, quarter + 1);
    }
  }

  String formatDayOfMonth(HijriDateTime date) {
    return padTo(width, date.hDay);
  }

  String formatDayOfYear(HijriDateTime date) =>
      padTo(width, _hijriDayOfYear(date));

  String formatDayOfWeek(HijriDateTime date) {
    // Note that Dart's weekday returns 1 for Monday and 7 for Sunday.
    return (width >= 4
        ? symbols.WEEKDAYS
        : symbols.SHORTWEEKDAYS)[(date.hWeekday) % 7];
  }

  String formatMinutes(HijriDateTime date) {
    return padTo(width, date.minute);
  }

  String formatSeconds(HijriDateTime date) {
    return padTo(width, date.second);
  }

  String formatTimeZoneId(HijriDateTime date) {
    return date.timeZoneName;
  }

  String formatTimeZone(HijriDateTime date) {
    return date.timeZoneName;
  }

  /// RFC 822 offset, such as `+0300`.
  String formatTimeZoneRFC(HijriDateTime date) {
    final int minutes = date.timeZoneOffset.inMinutes;
    final String sign = minutes < 0 ? '-' : '+';
    final int abs = minutes.abs();
    return '$sign${padTo(2, abs ~/ 60)}${padTo(2, abs % 60)}';
  }

  String padTo(int width, Object toBePrinted) =>
      parent._localizeDigits('$toBePrinted'.padLeft(width, '0'));

  /// Whether the field is written as a number.
  bool get isNumeric {
    switch (pattern[0]) {
      case 'd':
      case 'D':
      case 'h':
      case 'H':
      case 'K':
      case 'k':
      case 'm':
      case 's':
      case 'S':
      case 'y':
        return true;
      case 'M':
      case 'L':
      case 'c':
      case 'Q':
        return width <= 2;
    }
    return false;
  }

  /// Reads this field from [input] into [fields]. A number reads at most
  /// [maxDigits] digits when given.
  void parse(_ParseInput input, _ParsedFields fields, int? maxDigits) {
    int number() => input.readInt(maxDigits);
    switch (pattern[0]) {
      case 'a':
        fields.pm = input.readName(symbols.AMPMS) == 1;
      case 'c':
        switch (width) {
          case 5:
            input.readName(symbols.STANDALONENARROWWEEKDAYS);
          case 4:
            input.readName(symbols.STANDALONEWEEKDAYS);
          case 3:
            input.readName(symbols.STANDALONESHORTWEEKDAYS);
          default:
            number();
        }
      case 'd':
        fields.day = number();
      case 'D':
        fields.dayOfYear = number();
      case 'E':
        input.readName(width >= 4 ? symbols.WEEKDAYS : symbols.SHORTWEEKDAYS);
      case 'G':
        input.readName(width >= 4 ? symbols.ERANAMES : symbols.ERAS);
      case 'h':
        final int hour = number();
        fields.hour = hour == 12 ? 0 : hour;
      case 'H':
      case 'K':
        fields.hour = number();
      case 'k':
        final int hour = number();
        fields.hour = hour == 24 ? 0 : hour;
      case 'L':
        fields.month = _parseMonth(
          input,
          number,
          symbols.STANDALONENARROWMONTHS,
          symbols.STANDALONEMONTHS,
          symbols.STANDALONESHORTMONTHS,
        );
      case 'M':
        fields.month = _parseMonth(
          input,
          number,
          symbols.NARROWMONTHS,
          symbols.MONTHS,
          symbols.SHORTMONTHS,
        );
      case 'm':
        fields.minute = number();
      case 'Q':
        switch (width) {
          case 4:
            input.readName(symbols.QUARTERS);
          case 3:
            input.readName(symbols.SHORTQUARTERS);
          default:
            number();
        }
      case 'S':
        // A fraction of a second: "5" is 500 ms, "123456" is 123 ms.
        final String digits = input.readDigits(maxDigits);
        fields.millisecond = int.parse(digits.padRight(3, '0').substring(0, 3));
      case 's':
        fields.second = number();
      case 'y':
        final String digits = input.readDigits(maxDigits);
        fields.year = int.parse(digits);
        fields.ambiguousCentury = width == 2 && digits.length <= 2;
      case 'Z':
        final int sign = input.readName(const <String>['+', '-']) == 0 ? 1 : -1;
        final int hours = input.readInt(2);
        input.readName(const <String>[':', '']);
        final int minutes = input.readInt(2);
        fields.offsetMinutes = sign * (hours * 60 + minutes);
      default:
        // 'z' and 'v' (time zone names) are not read, like DateFormat.
        break;
    }
  }

  int _parseMonth(
    _ParseInput input,
    int Function() number,
    List<String> narrow,
    List<String> long,
    List<String> short,
  ) {
    switch (width) {
      case 5:
        return input.readName(narrow) + 1;
      case 4:
        return input.readName(long) + 1;
      case 3:
        return input.readName(short) + 1;
      default:
        return number();
    }
  }
}

// The text HijriDateFormat.parse reads, with a position.
class _ParseInput {
  _ParseInput(this.text, this.original);

  final String text;
  final String original;
  int position = 0;

  bool get atEnd => position >= text.length;

  Never fail(String message) =>
      throw FormatException(message, original, position);

  void readLiteral(String literal) {
    if (!text.startsWith(literal, position)) {
      fail('Expected "$literal"');
    }
    position += literal.length;
  }

  // The digits at the position, at most [maxDigits] of them.
  String readDigits(int? maxDigits) {
    int end = position;
    while (end < text.length &&
        (maxDigits == null || end - position < maxDigits)) {
      final int unit = text.codeUnitAt(end);
      if (unit < 0x30 || unit > 0x39) break;
      end++;
    }
    if (end == position) fail('Expected a number');
    final String digits = text.substring(position, end);
    position = end;
    return digits;
  }

  int readInt(int? maxDigits) => int.parse(readDigits(maxDigits));

  // The index of the longest of [names] at the position.
  int readName(List<String> names) {
    int found = -1;
    for (int i = 0; i < names.length; i++) {
      final String name = normalizeDigits(names[i]);
      if (text.startsWith(name, position) &&
          (found == -1 || name.length > normalizeDigits(names[found]).length)) {
        found = i;
      }
    }
    if (found == -1) fail('Expected one of $names');
    position += normalizeDigits(names[found]).length;
    return found;
  }
}

// The values HijriDateFormat.parse has read.
class _ParsedFields {
  int? year;
  bool ambiguousCentury = false;
  int? month;
  int? day;
  int? dayOfYear;
  int hour = 0;
  bool pm = false;
  int minute = 0;
  int second = 0;
  int millisecond = 0;
  int? offsetMinutes;

  HijriDateTime build(
    _ParseInput input, {
    required bool utc,
    required bool strict,
  }) {
    final int hour24 = pm ? hour + 12 : hour;
    if (strict) {
      _check(input, month, 1, 12, 'month');
      _check(input, hour24, 0, 23, 'hour');
      _check(input, minute, 0, 59, 'minute');
      _check(input, second, 0, 59, 'second');
    }
    final bool hasDate =
        year != null || month != null || day != null || dayOfYear != null;
    int gYear = 1970, gMonth = 1, gDay = 1;
    if (hasDate) {
      int hYear = year ?? 1390;
      if (ambiguousCentury) {
        final int now = HijriDateTime.now().hYear;
        hYear += now - now % 100;
        if (hYear > now + 20) hYear -= 100;
        if (hYear <= now - 80) hYear += 100;
      }
      final int hMonth = month ?? 1;
      if (hYear == 0 || hMonth < 1) input.fail('Invalid Hijri date');
      HijriDateTime date;
      if (dayOfYear != null && day == null && month == null) {
        final HijriDateTime start = HijriDateTime.fromHijri(hYear);
        date = HijriDateTime.fromDatetime(
          DateTime.utc(
            start.gYear,
            start.gMonth,
            start.gDay,
          ).add(Duration(days: dayOfYear! - 1)),
        );
        if (strict && date.hYear != hYear) {
          input.fail('Day of year out of range');
        }
      } else {
        final int hDay = day ?? 1;
        if (strict && hDay < 1) input.fail('Day out of range');
        date = HijriDateTime.fromHijri(hYear, hMonth, hDay);
        if (strict && date.hDay != hDay) input.fail('Day out of range');
      }
      (gYear, gMonth, gDay) = (date.gYear, date.gMonth, date.gDay);
    }
    final bool inUtc = utc || offsetMinutes != null;
    final int minutes = minute - (offsetMinutes ?? 0);
    final DateTime result = inUtc
        ? DateTime.utc(
            gYear,
            gMonth,
            gDay,
            hour24,
            minutes,
            second,
            millisecond,
          )
        : DateTime(gYear, gMonth, gDay, hour24, minutes, second, millisecond);
    return HijriDateTime.fromDatetime(result);
  }

  static void _check(
    _ParseInput input,
    int? value,
    int min,
    int max,
    String name,
  ) {
    if (value != null && (value < min || value > max)) {
      input.fail('The $name is out of range');
    }
  }
}

/// A formatter for Hijri (Islamic) calendar dates.
///
/// This class provides locale-aware formatting of [HijriDateTime]
/// instances. It supports various date and time patterns similar to
/// [DateFormat] from the `intl` package, but specifically designed for the
/// Hijri calendar system.
///
/// ## Supported Format Patterns
///
/// The pattern letters follow `DateFormat` from the `intl` package, with
/// Hijri values for the date fields:
///
/// - `y` / `yyyy` - Hijri year (e.g., "1446"); `yy` - 2-digit year ("46")
/// - `M` / `MM` - Month number (e.g., "8" / "08")
/// - `MMM` / `MMMM` / `MMMMM` - Short, full and narrow month name
/// - `d` / `dd` - Day of month, without / with leading zero
/// - `D` - Day of the Hijri year
/// - `E` / `EEEE` - Short and full weekday name
/// - `G` - Era ("AH" / "هـ")
/// - `Q` - Quarter of the Hijri year
/// - `H` / `h` / `K` / `k`, `m`, `s`, `S`, `a` - Time fields
/// - `z` / `v` - Time zone name; `Z` - RFC 822 offset (e.g., "+0300")
/// - Text in single quotes is copied as-is
///
/// The locale `ar`, or any regional Arabic locale such as `ar_SA`, uses
/// Arabic names. Every other locale uses English names.
///
/// ## Example Usage
///
/// ```dart
/// // Create a formatter
/// final formatter = HijriDateFormat('dd/MM/yyyy', 'ar');
///
/// // Format a date
/// final date = HijriDateTime.fromHijri(1446, 8, 15);
/// print(formatter.format(date)); // "15/08/1446"
/// ```
///
/// To read a Hijri date string written with a pattern, use [parse] (or
/// [tryParse], [parseStrict]) with the same pattern, as with `DateFormat`.
/// For ISO-like strings ("1446-08-15", "15/08/1446"), [HijriDateTime.parse]
/// needs no pattern.
class HijriDateFormat {
  /// Creates a Hijri date format with the specified [pattern] and optional [locale].
  ///
  /// The [pattern] defines how dates should be formatted.
  /// The [locale] determines the language for month and day names (defaults to "en").
  ///
  /// Example:
  /// ```dart
  /// final format = HijriDateFormat('dd MMMM yyyy', 'ar');
  /// ```
  HijriDateFormat(this.pattern, [String? locale]) : _locale = locale ?? "en" {
    _formatFields = _parsePattern(pattern);
  }

  /// Formats a [HijriDateTime] according to this format's pattern.
  ///
  /// Returns a string representation of [date] formatted according to the
  /// pattern specified in the constructor.
  ///
  /// Example:
  /// ```dart
  /// final format = HijriDateFormat('dd/MM/yyyy');
  /// final date = HijriDateTime.fromHijri(1446, 8, 15);
  /// print(format.format(date)); // "15/08/1446"
  /// ```
  String format(HijriDateTime date) {
    StringBuffer result = StringBuffer();
    for (_DateFormatField field in _formatFields) {
      result.write(field.format(date));
    }
    return result.toString();
  }

  /// Reads [inputString], written with this format's pattern, as a Hijri
  /// date, like `DateFormat.parse` reads a Gregorian one. The result is in
  /// local time, or in UTC when [utc] is true.
  ///
  /// ```dart
  /// HijriDateFormat('dd/MM/yyyy').parse('15/08/1446'); // 15 Sha'aban 1446
  /// HijriDateFormat('d MMMM y', 'ar').parse('15 شعبان 1446');
  /// ```
  ///
  /// Like `DateFormat.parse`:
  ///
  /// - Literal text and names (months, weekdays, AM/PM, eras) must match
  ///   the pattern and [locale] exactly, case included. Weekday, era and
  ///   quarter fields are read and then ignored, as are the time-zone names
  ///   `z` and `v`, which are not read at all.
  /// - Numbers can have more or fewer digits than the pattern ("5/8/1446"
  ///   for `dd/MM/yyyy`). Two numeric fields with nothing between them
  ///   (`yyyyMMdd`) read the pattern's number of digits each.
  /// - A `yy` year of two digits is put in the century that makes it at
  ///   most 80 years before and 20 years after the current Hijri year.
  /// - Values out of range roll over (day 30 of a 29-day month is the 1st
  ///   of the next), and text after the date is ignored. Use [parseStrict]
  ///   to reject both.
  ///
  /// Also, as the formatter writes them: Eastern Arabic (`٠`-`٩`) and
  /// Persian digits are read like Western ones whatever [useNativeDigits]
  /// is, bidi marks are ignored, `Z` reads an RFC 822 offset ("+0300", and
  /// the result is then in UTC), and `S` reads a fraction of a second.
  ///
  /// A pattern without a year reads the year as 1390 (1970); one without
  /// any date field gives 1 January 1970 (22 Shawwal 1389), the default of
  /// `DateFormat`. Throws a [FormatException] when [inputString] doesn't
  /// match the pattern.
  HijriDateTime parse(String inputString, [bool utc = false]) =>
      _parse(inputString, utc: utc, strict: false);

  /// Like [parse], but rejects text after the date and values out of range:
  /// a month outside 1-12, a day past the end of its month (day 30 of a
  /// 29-day month), an hour outside 0-23, minutes or seconds outside 0-59.
  ///
  /// Use it to validate user input: `parseStrict('30/01/1446')` throws when
  /// Muharram 1446 has 29 days.
  HijriDateTime parseStrict(String inputString, [bool utc = false]) =>
      _parse(inputString, utc: utc, strict: true);

  /// Like [parse], with the result in UTC.
  HijriDateTime parseUtc(String inputString) => parse(inputString, true);

  /// Like [parse], but returns null where [parse] would throw a
  /// [FormatException].
  HijriDateTime? tryParse(String inputString, [bool utc = false]) {
    try {
      return parse(inputString, utc);
    } on FormatException {
      return null;
    }
  }

  /// Like [parseStrict], but returns null where [parseStrict] would throw a
  /// [FormatException].
  HijriDateTime? tryParseStrict(String inputString, [bool utc = false]) {
    try {
      return parseStrict(inputString, utc);
    } on FormatException {
      return null;
    }
  }

  HijriDateTime _parse(
    String inputString, {
    required bool utc,
    required bool strict,
  }) {
    final _ParseInput input = _ParseInput(
      normalizeDigits(inputString),
      inputString,
    );
    final _ParsedFields fields = _ParsedFields();
    for (int i = 0; i < _formatFields.length; i++) {
      final _DateFormatField field = _formatFields[i];
      if (field is _DateFormatPatternField) {
        // Numeric fields next to each other read their own width each.
        final _DateFormatField? next = i + 1 < _formatFields.length
            ? _formatFields[i + 1]
            : null;
        final int? maxDigits = next is _DateFormatPatternField && next.isNumeric
            ? field.width
            : null;
        field.parse(input, fields, maxDigits);
      } else {
        input.readLiteral(normalizeDigits(field.pattern));
      }
    }
    if (strict && !input.atEnd) {
      input.fail('Characters remaining after the date');
    }
    return fields.build(input, utc: utc, strict: strict);
  }

  /// Returns true if this format only includes date fields (no time fields).
  ///
  /// This is useful for determining whether a format pattern includes time
  /// components like hours, minutes, or seconds.
  bool get dateOnly => _dateOnly ??= _checkDateOnly;
  bool? _dateOnly;
  bool get _checkDateOnly =>
      _formatFields.every((_DateFormatField each) => each.forDate);

  /// The locale code used for formatting (e.g., "en" or "ar").
  ///
  /// This determines the language for month names, day names, and other
  /// locale-specific formatting.
  String get locale => _locale;

  final String _locale;

  /// The pattern string used for formatting dates.
  ///
  /// This is the pattern provided in the constructor that defines how
  /// dates should be formatted.
  final String pattern;
  late final List<_DateFormatField> _formatFields;

  static final List<RegExp> _matchers = <RegExp>[
    RegExp('^\'(?:[^\']|\'\')*\''),
    RegExp('^(?:G+|y+|M+|k+|S+|E+|a+|h+|K+|H+|c+|L+|Q+|d+|D+|m+|s+|v+|z+|Z+)'),
    RegExp('^[^\'GyMkSEahKHcLQdDmsvzZ]+'),
  ];

  /// Returns the date symbols (month names, day names, etc.) for the current locale.
  ///
  /// Provides localized strings for formatting dates, including month names,
  /// weekday names, era names, and other locale-specific symbols.
  DateSymbols get dateSymbols {
    if (_locale == 'ar' ||
        _locale.startsWith('ar_') ||
        _locale.startsWith('ar-')) {
      return _hijriArSymbols;
    } else {
      return _hijriEnSymbols;
    }
  }

  bool? _useNativeDigits;

  /// Whether to use native digits (e.g., Arabic-Indic digits ٠-٩) for formatting.
  ///
  /// When true, numbers in formatted output will use the locale's native
  /// digit system instead of ASCII digits (0-9).
  bool get useNativeDigits => _useNativeDigits ?? false;

  /// Sets whether to use native digits for formatting.
  ///
  /// Setting this clears cached digit-related values to ensure consistency.
  set useNativeDigits(bool native) {
    _useNativeDigits = native;
    _digitMatcher = null;
    _localeZeroCodeUnit = null;
    _localeZero = null;
  }

  static final Map<String, RegExp> _digitMatchers = <String, RegExp>{};

  RegExp? _digitMatcher;

  /// Regular expression for matching digits in the current locale.
  ///
  /// Returns a regex that matches either ASCII digits (0-9) or native
  /// locale digits, depending on the [useNativeDigits] setting.
  RegExp get digitMatcher {
    if (_digitMatcher != null) return _digitMatcher!;
    _digitMatcher = _digitMatchers.putIfAbsent(localeZero, _initDigitMatcher);
    return _digitMatcher!;
  }

  int? _localeZeroCodeUnit;

  /// The Unicode code unit for the zero digit in the current locale.
  ///
  /// This is used for converting between ASCII digits and locale-specific
  /// digits when [useNativeDigits] is enabled.
  int get localeZeroCodeUnit => _localeZeroCodeUnit == null
      ? _localeZeroCodeUnit = localeZero.codeUnitAt(0)
      : _localeZeroCodeUnit!;

  String? _localeZero;

  /// The string representation of the zero digit in the current locale.
  ///
  /// Returns the native zero digit (e.g., "٠" for Arabic) if [useNativeDigits]
  /// is enabled, otherwise returns "0".
  String get localeZero => _localeZero == null
      ? _localeZero = useNativeDigits ? dateSymbols.ZERODIGIT ?? '0' : '0'
      : _localeZero!;

  /// Returns true if native digits are enabled and differ from ASCII digits.
  ///
  /// This indicates whether digit localization is actually active.
  bool get usesNativeDigits =>
      useNativeDigits && _localeZeroCodeUnit != _asciiZeroCodeUnit;

  /// Returns true if ASCII digits (0-9) are being used for formatting.
  ///
  /// This is the inverse of [usesNativeDigits].
  bool get usesAsciiDigits => !usesNativeDigits;

  String _localizeDigits(String numberString) {
    if (usesAsciiDigits) return numberString;
    List<int> newDigits = List<int>.filled(numberString.length, 0);
    List<int> oldDigits = numberString.codeUnits;
    for (int i = 0; i < numberString.length; i++) {
      newDigits[i] = oldDigits[i] + localeZeroCodeUnit - _asciiZeroCodeUnit;
    }
    return String.fromCharCodes(newDigits);
  }

  RegExp _initDigitMatcher() {
    if (usesAsciiDigits) return _asciiDigitMatcher;
    List<int> localeDigits = Iterable<int>.generate(
      10,
      (int i) => i,
    ).map((int i) => localeZeroCodeUnit + i).toList();
    String localeDigitsString = String.fromCharCodes(localeDigits);
    return RegExp('^[$localeDigitsString]+');
  }

  static List<_DateFormatField Function(String, HijriDateFormat)>
  get _fieldConstructors =>
      <_DateFormatField Function(String, HijriDateFormat)>[
        _DateFormatQuotedField.new,
        _DateFormatPatternField.new,
        _DateFormatLiteralField.new,
      ];

  List<_DateFormatField> _parsePattern(String pattern) {
    return _parsePatternHelper(pattern).reversed.toList();
  }

  List<_DateFormatField> _parsePatternHelper(String pattern) {
    if (pattern.isEmpty) return <_DateFormatField>[];

    _DateFormatField? matched = _match(pattern);
    if (matched == null) return <_DateFormatField>[];

    List<_DateFormatField> parsed = _parsePatternHelper(
      pattern.substring(matched.fullPattern().length),
    );
    parsed.add(matched);
    return parsed;
  }

  _DateFormatField? _match(String pattern) {
    for (int i = 0; i < _matchers.length; i++) {
      RegExp regex = _matchers[i];
      RegExpMatch? match = regex.firstMatch(pattern);
      if (match != null) {
        return _fieldConstructors[i](match.group(0)!, this);
      }
    }
    return null;
  }
}

final DateSymbols _hijriEnSymbols = DateSymbols(
  NAME: 'en_US',
  ERAS: const <String>['BH', 'AH'],
  ERANAMES: const <String>['Before Hijrah', 'Anno Hegirae'],
  NARROWMONTHS: const <String>[
    'M',
    'S',
    'R',
    'R',
    'J',
    'J',
    'R',
    'S',
    'R',
    'S',
    'D',
    'D',
  ],
  STANDALONENARROWMONTHS: const <String>[
    'M',
    'S',
    'R',
    'R',
    'J',
    'J',
    'R',
    'S',
    'R',
    'S',
    'D',
    'D',
  ],
  MONTHS: hijriMonthNamesEn,
  STANDALONEMONTHS: hijriMonthNamesEn,
  SHORTMONTHS: const <String>[
    'Muh.',
    'Saf.',
    'Rabi. I',
    'Rabi. II',
    'Jum. I',
    'Jum. II',
    'Raj.',
    'Sha.',
    'Ram.',
    'Shaw.',
    'Dhu\'l-Q',
    'Dhu\'l-H',
  ],
  STANDALONESHORTMONTHS: const <String>[
    'Muh.',
    'Saf.',
    'Rabi. I',
    'Rabi. II',
    'Jum. I',
    'Jum. II',
    'Raj.',
    'Sha.',
    'Ram.',
    'Shaw.',
    'Dhu\'l-Q',
    'Dhu\'l-H',
  ],
  WEEKDAYS: const <String>[
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ],
  STANDALONEWEEKDAYS: const <String>[
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ],
  SHORTWEEKDAYS: const <String>[
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ],
  STANDALONESHORTWEEKDAYS: const <String>[
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ],
  NARROWWEEKDAYS: const <String>['S', 'M', 'T', 'W', 'T', 'F', 'S'],
  STANDALONENARROWWEEKDAYS: const <String>['S', 'M', 'T', 'W', 'T', 'F', 'S'],
  SHORTQUARTERS: const <String>['Q1', 'Q2', 'Q3', 'Q4'],
  QUARTERS: const <String>[
    '1st quarter',
    '2nd quarter',
    '3rd quarter',
    '4th quarter',
  ],
  AMPMS: const <String>['AM', 'PM'],
  DATEFORMATS: const <String>[
    'EEEE, MMMM d, y',
    'MMMM d, y',
    'MMM d, y',
    'M/d/yy',
  ],
  TIMEFORMATS: const <String>[
    'h:mm:ss a zzzz',
    'h:mm:ss a z',
    'h:mm:ss a',
    'h:mm a',
  ],
  FIRSTDAYOFWEEK: 6,
  WEEKENDRANGE: const <int>[5, 6],
  FIRSTWEEKCUTOFFDAY: 5,
  DATETIMEFORMATS: const <String>[
    '{1} \'at\' {0}',
    '{1} \'at\' {0}',
    '{1}, {0}',
    '{1}, {0}',
  ],
);
final DateSymbols _hijriArSymbols = DateSymbols(
  NAME: "ar",
  ERAS: <String>["ق.هـ", "هـ"],
  ERANAMES: <String>["قبل الهجرة", "هجري"],
  NARROWMONTHS: <String>[
    "م",
    "ص",
    "ر",
    "ر",
    "ج",
    "ج",
    "ر",
    "ش",
    "ر",
    "ش",
    "ذ",
    "ذ",
  ],
  STANDALONENARROWMONTHS: <String>[
    "م",
    "ص",
    "ر",
    "ر",
    "ج",
    "ج",
    "ر",
    "ش",
    "ر",
    "ش",
    "ذ",
    "ذ",
  ],
  MONTHS: hijriMonthNamesAr,
  STANDALONEMONTHS: hijriMonthNamesAr,
  SHORTMONTHS: hijriMonthNamesAr,
  STANDALONESHORTMONTHS: hijriMonthNamesAr,
  WEEKDAYS: <String>[
    "الأحد",
    "الاثنين",
    "الثلاثاء",
    "الأربعاء",
    "الخميس",
    "الجمعة",
    "السبت",
  ],
  STANDALONEWEEKDAYS: <String>[
    "الأحد",
    "الاثنين",
    "الثلاثاء",
    "الأربعاء",
    "الخميس",
    "الجمعة",
    "السبت",
  ],
  SHORTWEEKDAYS: <String>[
    "الأحد",
    "الاثنين",
    "الثلاثاء",
    "الأربعاء",
    "الخميس",
    "الجمعة",
    "السبت",
  ],
  STANDALONESHORTWEEKDAYS: <String>[
    "الأحد",
    "الاثنين",
    "الثلاثاء",
    "الأربعاء",
    "الخميس",
    "الجمعة",
    "السبت",
  ],
  NARROWWEEKDAYS: <String>["ح", "ن", "ث", "ر", "خ", "ج", "س"],
  STANDALONENARROWWEEKDAYS: <String>["ح", "ن", "ث", "ر", "خ", "ج", "س"],
  SHORTQUARTERS: <String>[
    "الربع الأول",
    "الربع الثاني",
    "الربع الثالث",
    "الربع الرابع",
  ],
  QUARTERS: <String>[
    "الربع الأول",
    "الربع الثاني",
    "الربع الثالث",
    "الربع الرابع",
  ],
  AMPMS: <String>["ص", "م"],
  DATEFORMATS: <String>["EEEE، d MMMM y", "d MMMM y", "dd‏/MM‏/y", "d‏/M‏/y"],
  TIMEFORMATS: <String>["h:mm:ss a zzzz", "h:mm:ss a z", "h:mm:ss a", "h:mm a"],
  AVAILABLEFORMATS: null,
  FIRSTDAYOFWEEK: 5,
  WEEKENDRANGE: <int>[4, 5],
  FIRSTWEEKCUTOFFDAY: 4,
  DATETIMEFORMATS: <String>["{1} {0}", "{1} {0}", "{1} {0}", "{1} {0}"],
  ZERODIGIT: "٠",
);

/// The day of the Hijri year of [date], counting 1 Muharram as day 1.
int _hijriDayOfYear(HijriDateTime date) {
  final HijriDateTime start = HijriDateTime.fromHijri(date.hYear, 1, 1);
  return DateTime.utc(
        date.gYear,
        date.gMonth,
        date.gDay,
      ).difference(DateTime.utc(start.gYear, start.gMonth, start.gDay)).inDays +
      1;
}
