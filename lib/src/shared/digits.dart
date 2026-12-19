// Internal helpers that turn the digits Arabic users type into ASCII digits.
//
// Not exported from the package: `shared.dart` doesn't export this file, so
// import it by its path.

/// The ASCII digit (`0`-`9`) that [unit] stands for when it is an Eastern
/// Arabic (`٠`-`٩`, U+0660-U+0669) or Persian (`۰`-`۹`, U+06F0-U+06F9)
/// digit, or null for any other code unit (ASCII digits included).
///
/// With [fullwidth], the fullwidth digits (`０`-`９`, U+FF10-U+FF19) are
/// converted too.
int? asciiDigitOf(int unit, {bool fullwidth = false}) {
  if (unit >= 0x0660 && unit <= 0x0669) return unit - 0x0660 + 0x30;
  if (unit >= 0x06F0 && unit <= 0x06F9) return unit - 0x06F0 + 0x30;
  if (fullwidth && unit >= 0xFF10 && unit <= 0xFF19) {
    return unit - 0xFF10 + 0x30;
  }
  return null;
}

/// Returns [text] with every digit written as a Western digit (`0`-`9`), or
/// as an Eastern Arabic digit (`٠`-`٩`) when [eastern] is true.
///
/// Eastern Arabic, Persian and fullwidth digits are converted, like
/// `SDGAWesternDigitsFormatter.convert`. Everything else, bidi marks
/// included, is kept, so the result has the same length as [text].
///
/// Used by the Gregorian pickers, whose text comes from the locale's
/// localizations with whatever digits the locale writes.
String dateDigits(String text, {required bool eastern}) {
  return String.fromCharCodes(
    text.codeUnits.map((int unit) {
      final int ascii = asciiDigitOf(unit, fullwidth: true) ?? unit;
      return eastern && ascii >= 0x30 && ascii <= 0x39
          ? ascii - 0x30 + 0x0660
          : ascii;
    }),
  );
}

/// Whether [unit] is an invisible bidirectional mark that Arabic text often
/// carries around numbers: LEFT-TO-RIGHT MARK, RIGHT-TO-LEFT MARK or
/// ARABIC LETTER MARK.
bool isBidiMark(int unit) => unit == 0x200E || unit == 0x200F || unit == 0x061C;

/// Returns [text] with its Eastern Arabic and Persian digits replaced by
/// ASCII digits and its bidi marks (see [isBidiMark]) removed. Everything
/// else is kept as it is.
///
/// Used to parse dates typed with an Arabic keyboard.
String normalizeDigits(String text) {
  final StringBuffer buffer = StringBuffer();
  for (final int unit in text.codeUnits) {
    final int? digit = asciiDigitOf(unit);
    if (digit != null) {
      buffer.writeCharCode(digit);
    } else if (!isBidiMark(unit)) {
      buffer.writeCharCode(unit);
    }
  }
  return buffer.toString();
}

/// Returns the ASCII character that the code unit [unit] of a typed number
/// stands for, -1 when it should be dropped, or [unit] itself otherwise.
///
/// - Eastern Arabic, Persian and fullwidth digits become ASCII digits.
/// - The Arabic decimal separator `٫` becomes `.`.
/// - `,` becomes `.`, or is dropped when [commaGroupsDigits] is true. Use
///   [numberCommasGroupDigits] to tell which one a typed number means.
/// - The minus sign, hyphens, the en dash and the small and fullwidth
///   hyphen-minus become `-`.
/// - The Arabic thousands separator `٬`, bidi marks (see [isBidiMark]) and
///   spaces, including the no-break and narrow no-break spaces, are dropped.
int normalizeNumberCodeUnit(int unit, {bool commaGroupsDigits = false}) {
  final int? digit = asciiDigitOf(unit, fullwidth: true);
  if (digit != null) return digit;
  if (isBidiMark(unit)) return -1;
  switch (unit) {
    case 0x2C: // ,
      return commaGroupsDigits ? -1 : 0x2E; // .
    case 0x066B: // ARABIC DECIMAL SEPARATOR
      return 0x2E; // .
    case 0x2212: // MINUS SIGN
    case 0x2010: // HYPHEN
    case 0x2013: // EN DASH
    case 0xFE63: // SMALL HYPHEN-MINUS
    case 0xFF0D: // FULLWIDTH HYPHEN-MINUS
      return 0x2D; // -
    case 0x066C: // ARABIC THOUSANDS SEPARATOR
    case 0x20: // space
    case 0xA0: // no-break space
    case 0x202F: // narrow no-break space
      return -1;
  }
  return unit;
}

// A number whose commas all separate groups of three digits, like
// "-1,234,567", once normalized with the commas kept.
final RegExp _groupedNumber = RegExp(r'^-?[0-9]{1,3}(,[0-9]{3})+$');

/// Whether the `,`s in the typed number [text] separate groups of digits
/// (thousands separators, to drop) rather than stand for the decimal point.
///
/// A `,` is a decimal separator on Arabic and many European keyboards, so a
/// single `,` the user types is one. The commas group digits when:
///
/// - the number also has a decimal separator (`.` or `٫`), like
///   "1,234.5"; or
/// - [inserted] (how many characters the edit added, for example by a
///   paste) is more than one and every comma is followed by exactly three
///   digits, like "1,234" or "12,345,678".
///
/// So typing "1", "," and "5" gives 1.5, but pasting "1,234" gives 1234.
bool numberCommasGroupDigits(String text, {required int inserted}) {
  final StringBuffer buffer = StringBuffer();
  bool hasComma = false;
  bool hasDecimalSeparator = false;
  for (final int unit in text.codeUnits) {
    if (unit == 0x2C) {
      hasComma = true;
      buffer.writeCharCode(unit);
      continue;
    }
    final int normalized = normalizeNumberCodeUnit(unit);
    if (normalized == -1) continue;
    if (normalized == 0x2E) hasDecimalSeparator = true;
    buffer.writeCharCode(normalized);
  }
  if (!hasComma) return false;
  if (hasDecimalSeparator) return true;
  return inserted > 1 && _groupedNumber.hasMatch(buffer.toString());
}
