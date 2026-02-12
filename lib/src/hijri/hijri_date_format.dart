/// Provides formatting and parsing capabilities for Hijri (Islamic) dates.
///
/// This file contains utilities for formatting and parsing dates in the Hijri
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
/// - When performing calendar calculations (day of year, leap years), Gregorian
///   values (`.gYear`, `.gMonth`, `.gDay`) are used since these calculations
///   follow Gregorian calendar logic.
/// - When constructing dates from parsed input, Hijri values are converted to
///   Gregorian before creating the [HijriDateTime] instance.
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
  _DateFormatLiteralField(String pattern, HijriDateFormat parent)
      : super(pattern, parent);
}

class _DateFormatQuotedField extends _DateFormatField {
  final String _fullPattern;

  @override
  String fullPattern() => _fullPattern;

  _DateFormatQuotedField(String pattern, HijriDateFormat parent)
      : _fullPattern = pattern,
        super(_patchQuotes(pattern), parent);

  static final _twoEscapedQuotes = RegExp(r"''");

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
  _DateFormatPatternField(pattern, parent) : super(pattern, parent);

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
    var era = date.hYear > 0 ? 1 : 0;
    return width >= 4 ? symbols.ERANAMES[era] : symbols.ERAS[era];
  }

  String formatYear(HijriDateTime date) {
    var year = date.hYear;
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
    var hour = date.hour == 0 ? 24 : date.hour;
    return padTo(width, hour);
  }

  String formatFractionalSeconds(HijriDateTime date) {
    // Always print at least 3 digits. If the width is greater, append 0s
    var basic = padTo(3, date.millisecond);
    if (width - 3 > 0) {
      var extra = padTo(width - 3, 0);
      return basic + extra;
    } else {
      return basic;
    }
  }

  String formatAmPm(HijriDateTime date) {
    var hours = date.hour;
    var index = (hours >= 12) && (hours < 24) ? 1 : 0;
    var ampm = symbols.AMPMS;
    return ampm[index];
  }

  String format1To12Hours(HijriDateTime date) {
    var hours = date.hour;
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
    var quarter = ((date.hMonth - 1) / 3).truncate();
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
      // Use Gregorian values since _dayOfYear uses Gregorian calendar logic
      padTo(width, _dayOfYear(date.gMonth, date.gDay, _isLeapYear(date)));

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
    throw UnimplementedError();
  }

  String formatTimeZone(HijriDateTime date) {
    throw UnimplementedError();
  }

  String formatTimeZoneRFC(HijriDateTime date) {
    throw UnimplementedError();
  }

  String padTo(int width, Object toBePrinted) =>
      parent._localizeDigits('$toBePrinted'.padLeft(width, '0'));
}

/// A formatter and parser for Hijri (Islamic) calendar dates.
///
/// This class provides locale-aware formatting and parsing of [HijriDateTime]
/// instances. It supports various date and time patterns similar to
/// [DateFormat] from the `intl` package, but specifically designed for the
/// Hijri calendar system.
///
/// ## Supported Format Patterns
///
/// - `yyyy` - 4-digit year (e.g., "1446")
/// - `yy` - 2-digit year (e.g., "46")
/// - `MM` or `MMMM` - Month name
/// - `M` or `mm` - Month number
/// - `dd` - Day of month with leading zero
/// - `d` - Day of month without leading zero
/// - `HH` - Hour (24-hour format)
/// - `mm` - Minutes
/// - `ss` - Seconds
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
///
/// // Parse a date string
/// final parsed = formatter.parse('20/09/1446');
/// ```
class HijriDateFormat {
  /// Creates a Hijri date format with the specified [pattern] and optional [locale].
  ///
  /// The [pattern] defines how dates should be formatted or parsed.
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
    var result = StringBuffer();
    for (var field in _formatFields) {
      result.write(field.format(date));
    }
    return result.toString();
  }

  /// Returns true if this format only includes date fields (no time fields).
  ///
  /// This is useful for determining whether a format pattern includes time
  /// components like hours, minutes, or seconds.
  bool get dateOnly => _dateOnly ??= _checkDateOnly;
  bool? _dateOnly;
  bool get _checkDateOnly => _formatFields.every((each) => each.forDate);

  /// The locale code used for formatting (e.g., "en" or "ar").
  ///
  /// This determines the language for month names, day names, and other
  /// locale-specific formatting.
  String get locale => _locale;

  final String _locale;

  /// The pattern string used for formatting dates.
  ///
  /// This is the pattern provided in the constructor that defines how
  /// dates should be formatted or parsed.
  final String pattern;
  late final List<_DateFormatField> _formatFields;

  static final List<RegExp> _matchers = [
    RegExp('^\'(?:[^\']|\'\')*\''),
    RegExp('^(?:G+|y+|M+|k+|S+|E+|a+|h+|K+|H+|c+|L+|Q+|d+|D+|m+|s+|v+|z+|Z+)'),
    RegExp('^[^\'GyMkSEahKHcLQdDmsvzZ]+')
  ];

  /// Returns the date symbols (month names, day names, etc.) for the current locale.
  ///
  /// Provides localized strings for formatting dates, including month names,
  /// weekday names, era names, and other locale-specific symbols.
  DateSymbols get dateSymbols {
    if (_locale == "ar") {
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

  static final Map<String, RegExp> _digitMatchers = {};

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
    var newDigits = List<int>.filled(numberString.length, 0);
    var oldDigits = numberString.codeUnits;
    for (var i = 0; i < numberString.length; i++) {
      newDigits[i] = oldDigits[i] + localeZeroCodeUnit - _asciiZeroCodeUnit;
    }
    return String.fromCharCodes(newDigits);
  }

  RegExp _initDigitMatcher() {
    if (usesAsciiDigits) return _asciiDigitMatcher;
    var localeDigits = Iterable.generate(10, (i) => i)
        .map((i) => localeZeroCodeUnit + i)
        .toList();
    var localeDigitsString = String.fromCharCodes(localeDigits);
    return RegExp('^[$localeDigitsString]+');
  }

  static List<_DateFormatField Function(String, HijriDateFormat)>
      get _fieldConstructors => [
            _DateFormatQuotedField.new,
            _DateFormatPatternField.new,
            _DateFormatLiteralField.new
          ];

  List<_DateFormatField> _parsePattern(String pattern) {
    return _parsePatternHelper(pattern).reversed.toList();
  }

  List<_DateFormatField> _parsePatternHelper(String pattern) {
    if (pattern.isEmpty) return [];

    var matched = _match(pattern);
    if (matched == null) return [];

    var parsed =
        _parsePatternHelper(pattern.substring(matched.fullPattern().length));
    parsed.add(matched);
    return parsed;
  }

  _DateFormatField? _match(String pattern) {
    for (var i = 0; i < _matchers.length; i++) {
      var regex = _matchers[i];
      var match = regex.firstMatch(pattern);
      if (match != null) {
        return _fieldConstructors[i](match.group(0)!, this);
      }
    }
    return null;
  }
}

final _hijriEnSymbols = DateSymbols(
    NAME: 'en_US',
    ERAS: const ['BC', 'AD'],
    ERANAMES: const ['Before Christ', 'Anno Domini'],
    NARROWMONTHS: const [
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
      'D'
    ],
    STANDALONENARROWMONTHS: const [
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
      'D'
    ],
    MONTHS: const [
      'Muharram',
      'Safar',
      'Rabi\' al-awwal',
      'Rabi\' al-thani',
      'Jumada al-awwal',
      'Jumada al-thani',
      'Rajab',
      'Sha\'aban',
      'Ramadan',
      'Shawwal',
      'Dhu al-Qi\'dah',
      'Dhu al-Hijjah'
    ],
    STANDALONEMONTHS: const [
      'Muharram',
      'Safar',
      'Rabi\' al-awwal',
      'Rabi\' al-thani',
      'Jumada al-awwal',
      'Jumada al-thani',
      'Rajab',
      'Sha\'aban',
      'Ramadan',
      'Shawwal',
      'Dhu al-Qi\'dah',
      'Dhu al-Hijjah'
    ],
    SHORTMONTHS: const [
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
      'Dhu\'l-H'
    ],
    STANDALONESHORTMONTHS: const [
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
      'Dhu\'l-H'
    ],
    WEEKDAYS: const [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday'
    ],
    STANDALONEWEEKDAYS: const [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday'
    ],
    SHORTWEEKDAYS: const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
    STANDALONESHORTWEEKDAYS: const [
      'Sun',
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat'
    ],
    NARROWWEEKDAYS: const ['S', 'M', 'T', 'W', 'T', 'F', 'S'],
    STANDALONENARROWWEEKDAYS: const ['S', 'M', 'T', 'W', 'T', 'F', 'S'],
    SHORTQUARTERS: const ['Q1', 'Q2', 'Q3', 'Q4'],
    QUARTERS: const [
      '1st quarter',
      '2nd quarter',
      '3rd quarter',
      '4th quarter'
    ],
    AMPMS: const ['AM', 'PM'],
    DATEFORMATS: const ['EEEE, MMMM d, y', 'MMMM d, y', 'MMM d, y', 'M/d/yy'],
    TIMEFORMATS: const ['h:mm:ss a zzzz', 'h:mm:ss a z', 'h:mm:ss a', 'h:mm a'],
    FIRSTDAYOFWEEK: 6,
    WEEKENDRANGE: const [5, 6],
    FIRSTWEEKCUTOFFDAY: 5,
    DATETIMEFORMATS: const [
      '{1} \'at\' {0}',
      '{1} \'at\' {0}',
      '{1}, {0}',
      '{1}, {0}'
    ]);
final _hijriArSymbols = DateSymbols(
  NAME: "ar",
  ERAS: ["ق.م", "م"],
  ERANAMES: ["قبل الميلاد", "ميلادي"],
  NARROWMONTHS: ["ي", "ف", "م", "أ", "و", "ن", "ل", "غ", "س", "ك", "ب", "د"],
  STANDALONENARROWMONTHS: [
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
    "ذ"
  ],
  MONTHS: [
    "محرم",
    "صفر",
    "ربيع الأول",
    "ربيع الثاني",
    "جمادى الاول",
    "جمادى الثانية",
    "رجب",
    "شعبان",
    "رمضان",
    "شوال",
    "ذو القعدة",
    "ذو الحجة"
  ],
  STANDALONEMONTHS: [
    "محرم",
    "صفر",
    "ربيع الأول",
    "ربيع الثاني",
    "جمادى الاول",
    "جمادى الثانية",
    "رجب",
    "شعبان",
    "رمضان",
    "شوال",
    "ذو القعدة",
    "ذو الحجة"
  ],
  SHORTMONTHS: [
    "محرم",
    "صفر",
    "ربيع الأول",
    "ربيع الثاني",
    "جمادى الاول",
    "جمادى الثانية",
    "رجب",
    "شعبان",
    "رمضان",
    "شوال",
    "ذو القعدة",
    "ذو الحجة"
  ],
  STANDALONESHORTMONTHS: [
    "محرم",
    "صفر",
    "ربيع الأول",
    "ربيع الثاني",
    "جمادى الاول",
    "جمادى الثانية",
    "رجب",
    "شعبان",
    "رمضان",
    "شوال",
    "ذو القعدة",
    "ذو الحجة"
  ],
  WEEKDAYS: [
    "الأحد",
    "الاثنين",
    "الثلاثاء",
    "الأربعاء",
    "الخميس",
    "الجمعة",
    "السبت"
  ],
  STANDALONEWEEKDAYS: [
    "الأحد",
    "الاثنين",
    "الثلاثاء",
    "الأربعاء",
    "الخميس",
    "الجمعة",
    "السبت"
  ],
  SHORTWEEKDAYS: [
    "الأحد",
    "الاثنين",
    "الثلاثاء",
    "الأربعاء",
    "الخميس",
    "الجمعة",
    "السبت"
  ],
  STANDALONESHORTWEEKDAYS: [
    "الأحد",
    "الاثنين",
    "الثلاثاء",
    "الأربعاء",
    "الخميس",
    "الجمعة",
    "السبت"
  ],
  NARROWWEEKDAYS: ["ح", "ن", "ث", "ر", "خ", "ج", "س"],
  STANDALONENARROWWEEKDAYS: ["ح", "ن", "ث", "ر", "خ", "ج", "س"],
  SHORTQUARTERS: [
    "الربع الأول",
    "الربع الثاني",
    "الربع الثالث",
    "الربع الرابع"
  ],
  QUARTERS: ["الربع الأول", "الربع الثاني", "الربع الثالث", "الربع الرابع"],
  AMPMS: ["ص", "م"],
  DATEFORMATS: ["EEEE، d MMMM y", "d MMMM y", "dd‏/MM‏/y", "d‏/M‏/y"],
  TIMEFORMATS: ["h:mm:ss a zzzz", "h:mm:ss a z", "h:mm:ss a", "h:mm a"],
  AVAILABLEFORMATS: null,
  FIRSTDAYOFWEEK: 5,
  WEEKENDRANGE: [4, 5],
  FIRSTWEEKCUTOFFDAY: 4,
  DATETIMEFORMATS: ["{1} {0}", "{1} {0}", "{1} {0}", "{1} {0}"],
  ZERODIGIT: "٠",
);

int _dayOfYear(int month, int day, bool leapYear) {
  if (month == 1) return day;
  if (month == 2) return day + 31;
  return _ordinalDayFromMarchFirst(month, day) + 59 + (leapYear ? 1 : 0);
}

bool _isLeapYear(DateTime date) {
  // Use Gregorian year for leap year calculation
  final int gregorianYear = date is HijriDateTime ? date.gYear : date.year;
  var feb29 = DateTime(gregorianYear, 2, 29);
  return feb29.month == 2;
}

int _ordinalDayFromMarchFirst(int month, int day) =>
    ((30.6 * month) - 91.4).floor() + day;
