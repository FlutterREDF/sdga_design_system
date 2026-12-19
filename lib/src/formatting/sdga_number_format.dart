import 'package:intl/intl.dart' show NumberFormat;
import 'package:sdga_design_system/src/shared/digits.dart';

/// Numbers and percentages as text, with Western digits under every locale.
///
/// `NumberFormat` follows the locale, so the same app can show "6.95%",
/// "٦٫٩٥٪" or, after a hand-made fix, "6,95%" on different screens. These
/// helpers give one convention, the one [SDGAAmount] uses for amounts:
/// Western digits (`0`-`9`), `.` as the decimal point and `,` between the
/// thousands, in Arabic and English alike. Set `useArabicNumerals` for
/// Eastern Arabic digits and separators instead, as on the date delegates.
///
/// For amounts of money, use [SDGAAmount] (it adds the Riyal sign); for
/// dates, [SDGADateFormat].
abstract final class SDGANumberFormat {
  /// [value] with its thousands grouped: `1,234,567.5`.
  ///
  /// With [decimalDigits], exactly that many decimals are shown
  /// (`decimal(3, decimalDigits: 2)` is `3.00`). Otherwise up to two are,
  /// without trailing zeros: `3`, `3.5`, `3.14` for 3.14159.
  ///
  /// Set [grouping] to false to leave out the thousands separators
  /// (`1234567.5`), and [useArabicNumerals] for Eastern Arabic digits and
  /// separators (`١٬٢٣٤٬٥٦٧٫٥`).
  static String decimal(
    num value, {
    int? decimalDigits,
    bool grouping = true,
    bool useArabicNumerals = false,
  }) {
    assert(decimalDigits == null || decimalDigits >= 0);
    final NumberFormat format = NumberFormat.decimalPattern('en')
      ..minimumFractionDigits = decimalDigits ?? 0
      ..maximumFractionDigits = decimalDigits ?? 2;
    if (!grouping) format.turnOffGrouping();
    final String text = format.format(value);
    return useArabicNumerals ? _eastern(text) : text;
  }

  /// [value], a percentage, followed by the percent sign: `percent(6.95)`
  /// is `6.95%`.
  ///
  /// [value] is already in percent: pass `6.95` for 6.95 %, not `0.0695`.
  /// Decimals, grouping and digits work as in [decimal]:
  /// `percent(15, decimalDigits: 1)` is `15.0%`, and with
  /// [useArabicNumerals] `percent(6.95)` is `٦٫٩٥٪`.
  ///
  /// The sign follows the number in Arabic too, as Saudi government
  /// services write it. A negative value starts with a minus sign, which
  /// right-to-left text moves to the other end of the number: show it with
  /// [SDGALtrText] (or [SDGALtrText.isolate] in a string) in Arabic text.
  static String percent(
    num value, {
    int? decimalDigits,
    bool grouping = true,
    bool useArabicNumerals = false,
  }) {
    final String number = decimal(
      value,
      decimalDigits: decimalDigits,
      grouping: grouping,
      useArabicNumerals: useArabicNumerals,
    );
    return '$number${useArabicNumerals ? '٪' : '%'}';
  }

  /// The number written in [text], or null when [text] isn't one: for
  /// values that come as text from a server, a deep link or the clipboard,
  /// such as "1,234.50" or "١٬٢٣٤٫٥".
  ///
  /// - Eastern Arabic, Persian and fullwidth digits are read as `0`-`9`,
  ///   and `٫` as the decimal point.
  /// - Thousands separators (`,` and `٬`) must separate groups of three
  ///   digits before the decimal point, as in what [decimal] writes
  ///   (`'1,234.5'`); a `,` anywhere else (`'1,5'`, `',5'`) gives null.
  ///   To read what a user types, where `,` may be the decimal point, use
  ///   [SDGANumberInput].
  /// - Spaces, bidi marks and the Riyal sign (`⃁`, or the older `﷼`) are
  ///   ignored: `tryParse('⃁ 3,000')` is 3000.
  /// - A leading minus sign (`-` or `−`) makes the number negative; a
  ///   leading `+` is allowed.
  ///
  /// Returns an [int] for a whole number written without a decimal point
  /// (`'1,500'` gives 1500), unless it is too large for an [int], and a
  /// [double] otherwise (`'1,500.00'` gives 1500.0). Anything else, such as
  /// letters or two decimal points, gives null.
  ///
  /// Since 2.0.0.
  static num? tryParse(String text) {
    final StringBuffer buffer = StringBuffer();
    for (final int unit in text.codeUnits) {
      switch (unit) {
        case 0x20C1: // the Riyal sign
        case 0xFDFC: // the older Riyal sign
        case >= 0x202A && <= 0x202E: // bidi embeddings and overrides
        case >= 0x2066 && <= 0x2069: // bidi isolates
          continue;
        case 0x2C: // ,
        case 0x066C: // ARABIC THOUSANDS SEPARATOR
          buffer.write(','); // kept to check the grouping below
          continue;
      }
      final int normalized = normalizeNumberCodeUnit(unit);
      if (normalized != -1) buffer.writeCharCode(normalized);
    }
    String number = buffer.toString().trim();
    if (number.startsWith('+')) number = number.substring(1);
    if (number.contains(',')) {
      if (!_grouped.hasMatch(number)) return null;
      number = number.replaceAll(',', '');
    }
    if (!_number.hasMatch(number)) return null;
    if (number.contains('.')) return double.parse(number);
    return int.tryParse(number) ?? double.parse(number);
  }

  static final RegExp _number = RegExp(r'^-?(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)$');

  // Commas between groups of three digits, before any decimal point.
  static final RegExp _grouped = RegExp(
    r'^-?[0-9]{1,3}(?:,[0-9]{3})+(?:\.[0-9]*)?$',
  );

  // [text] with Eastern Arabic digits, decimal separator (U+066B) and
  // thousands separator (U+066C).
  static String _eastern(String text) => String.fromCharCodes(
    text.codeUnits.map((int unit) {
      if (unit >= 0x30 && unit <= 0x39) return unit - 0x30 + 0x0660;
      if (unit == 0x2E) return 0x066B; // .
      if (unit == 0x2C) return 0x066C; // ,
      return unit;
    }),
  );
}
