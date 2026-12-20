import 'package:flutter/services.dart';
import 'package:sdga_design_system/src/shared/digits.dart';

/// A [TextInputFormatter] that turns the digits Arabic keyboards type into
/// Western digits as they're typed or pasted: Eastern Arabic (`٠`-`٩`),
/// Persian (`۰`-`۹`) and fullwidth (`０`-`９`) digits become `0`-`9`, and the
/// Arabic decimal separator `٫` becomes `.`. Everything else is kept.
///
/// Put it before filters that allow only ASCII digits, such as
/// [FilteringTextInputFormatter.digitsOnly], which would otherwise drop
/// what an Arabic number pad types:
///
/// ```dart
/// SDGATextFormField(
///   keyboardType: TextInputType.number,
///   inputFormatters: [
///     const SDGAWesternDigitsFormatter(),
///     FilteringTextInputFormatter.digitsOnly,
///     LengthLimitingTextInputFormatter(10),
///   ],
/// )
/// ```
///
/// Each character is replaced by exactly one character, so the selection and
/// the composing range stay where they were.
///
/// To convert a string that didn't come from a field, such as a pasted
/// value, a deep link parameter or a server response, use [convert].
class SDGAWesternDigitsFormatter extends TextInputFormatter {
  /// Creates a formatter that converts typed digits to Western digits.
  const SDGAWesternDigitsFormatter();

  static int _convert(int unit) {
    if (unit == 0x066B) return 0x2E; // ARABIC DECIMAL SEPARATOR
    return asciiDigitOf(unit, fullwidth: true) ?? unit;
  }

  /// Returns [text] with Western digits, converted the way the formatter
  /// converts typed text: Eastern Arabic (`٠`-`٩`), Persian (`۰`-`۹`) and
  /// fullwidth (`０`-`９`) digits become `0`-`9`, and the Arabic decimal
  /// separator `٫` becomes `.`. Everything else is kept, including the
  /// Arabic thousands separator `٬`: remove it before parsing a grouped
  /// number.
  ///
  /// The result has the same length as [text].
  ///
  /// ```dart
  /// SDGAWesternDigitsFormatter.convert('١٢٣٫٥'); // '123.5'
  /// int.parse(SDGAWesternDigitsFormatter.convert(nationalId));
  /// ```
  static String convert(String text) =>
      String.fromCharCodes(text.codeUnits.map(_convert));

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String text = convert(newValue.text);
    return text == newValue.text ? newValue : newValue.copyWith(text: text);
  }
}
