import 'package:flutter/services.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/shared/digits.dart';
import 'package:sdga_design_system/src/widgets/inputs/sdga_validators.dart'
    show sdgaSaudiMobileNationalNumber;

/// Ready-made lists of [TextInputFormatter]s for the `inputFormatters` of
/// [SDGATextField] and [SDGATextFormField].
///
/// See also [SDGASaudiMobileFormatter] and [SDGASaudiIbanFormatter], and the
/// fields built on them, [SDGASaudiMobileFormField] and
/// [SDGASaudiIbanFormField].
abstract final class SDGAInputFormatters {
  /// Digits only, at most [maxLength] of them: for a national ID, an
  /// account or request number, a postal code.
  ///
  /// Returns [SDGAWesternDigitsFormatter] (so the `٠`-`٩` an Arabic number
  /// pad types become `0`-`9` instead of being dropped),
  /// [FilteringTextInputFormatter.digitsOnly] and, when [maxLength] isn't
  /// null, a [LengthLimitingTextInputFormatter], in that order:
  ///
  /// ```dart
  /// SDGATextFormField(
  ///   keyboardType: TextInputType.number,
  ///   inputFormatters: SDGAInputFormatters.digits(maxLength: 10),
  ///   validator: SDGAValidators.nationalId(context),
  /// )
  /// ```
  ///
  /// Since 2.0.0.
  static List<TextInputFormatter> digits({int? maxLength}) {
    assert(maxLength == null || maxLength > 0);
    return <TextInputFormatter>[
      const SDGAWesternDigitsFormatter(),
      FilteringTextInputFormatter.digitsOnly,
      if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
    ];
  }
}

/// Formats a Saudi mobile number typed after a `+966` prefix as
/// `5X XXX XXXX` while the user types or pastes it.
///
/// It keeps the 9 digits of the national number:
///
/// - Eastern Arabic (`٠`-`٩`), Persian and fullwidth digits become `0`-`9`;
///   everything else that isn't a digit is dropped.
/// - A leading `0` is dropped, so typing `05…` out of habit gives `5…`.
/// - A pasted or autofilled `+966 5…`, `00966 5…` or `966 5…` loses its
///   country code.
/// - Digits beyond the ninth are refused.
///
/// The field's text is then, for example, `50 123 4567`. Read the number
/// with [canonical] (`+966501234567`). Use it in a field whose text
/// direction is left to right, with `+966` as its prefix, as
/// [SDGASaudiMobileFormField] does.
///
/// Since 2.0.0.
class SDGASaudiMobileFormatter extends TextInputFormatter {
  /// Creates a formatter for a Saudi mobile number after `+966`.
  const SDGASaudiMobileFormatter();

  /// The number of digits of a Saudi mobile number after `+966`.
  static const int length = 9;

  /// Returns [text] formatted the way the formatter shows it, for example
  /// `50 123 4567` for `0501234567` or `+966501234567`.
  ///
  /// Use it to put a number from the server into a field's controller,
  /// since formatters only run on what the user types.
  static String format(String text) => _group(_nationalDigits(text));

  /// The Saudi mobile number in [text] in E.164 form, `+9665XXXXXXXX`, or
  /// null when [text] isn't a complete Saudi mobile number (see
  /// [SDGAValidators.isSaudiMobile]).
  ///
  /// Accepts the field's text (`50 123 4567`) and any form the validator
  /// accepts (`0501234567`, `+966 50 123 4567`, Eastern Arabic digits).
  /// For the local form, use [local].
  static String? canonical(String text) {
    final String? number = sdgaSaudiMobileNationalNumber(text);
    return number == null ? null : '+966$number';
  }

  /// The Saudi mobile number in [text] in its local form, `05XXXXXXXX`, or
  /// null when [text] isn't a complete Saudi mobile number.
  ///
  /// Accepts what [canonical] accepts. For the 9 digits without the `0`,
  /// use `local(text)?.substring(1)`.
  ///
  /// Since 2.0.0.
  static String? local(String text) {
    final String? number = sdgaSaudiMobileNationalNumber(text);
    return number == null ? null : '0$number';
  }

  /// The Saudi mobile number in [text] as the field shows it, with the
  /// country code: `+966 50 123 4567`. When [text] isn't a complete Saudi
  /// mobile number, it is returned as it is.
  ///
  /// For read-only rows (a review step, profile details), so the number
  /// looks the same as in the field the user typed it in. Accepts what
  /// [canonical] accepts.
  ///
  /// The text has no bidi marks. In right-to-left text show it with
  /// [SDGALtrText] (or `SDGALtrText.isolate` inside a sentence), or its
  /// groups are drawn in reverse order:
  ///
  /// ```dart
  /// SDGADescriptionItem(
  ///   label: const Text('رقم الجوال'),
  ///   value: SDGALtrText(SDGASaudiMobileFormatter.display(mobile)),
  /// )
  /// ```
  ///
  /// Since 2.0.2.
  static String display(String text) {
    final String? number = sdgaSaudiMobileNationalNumber(text);
    return number == null ? text : '+966 ${_group(number)}';
  }

  // The digits of the national number in [text], at most [length] of them.
  static String _nationalDigits(String text, {bool truncate = true}) {
    final StringBuffer buffer = StringBuffer();
    for (final int unit in text.codeUnits) {
      final int ascii = asciiDigitOf(unit, fullwidth: true) ?? unit;
      if (ascii >= 0x30 && ascii <= 0x39) buffer.writeCharCode(ascii);
    }
    String digits = buffer.toString();
    if (digits.startsWith('00966')) {
      digits = digits.substring(5);
    } else if (digits.startsWith('966') && digits.length > length) {
      digits = digits.substring(3);
    }
    int zeros = 0;
    while (zeros < digits.length && digits.codeUnitAt(zeros) == 0x30) {
      zeros++;
    }
    digits = digits.substring(zeros);
    if (truncate && digits.length > length) {
      digits = digits.substring(0, length);
    }
    return digits;
  }

  // `5X XXX XXXX`: groups of 2, 3 and 4.
  static String _group(String digits) {
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 2 || i == 5) buffer.write(' ');
      buffer.writeCharCode(digits.codeUnitAt(i));
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final TextEditingValue value = _skipSeparatorDeletion(oldValue, newValue);
    if (_nationalDigits(value.text, truncate: false).length > length &&
        _nationalDigits(oldValue.text).length == length) {
      // Full already: refuse the extra digit rather than drop another one.
      return oldValue;
    }
    return _reformat(value, format);
  }
}

/// Formats a Saudi IBAN while the user types or pastes it: upper case,
/// Western digits, `SA` at the start and groups of 4, for example
/// `SA03 8000 0000 6080 1016 7519`.
///
/// - Eastern Arabic (`٠`-`٩`), Persian and fullwidth digits become `0`-`9`,
///   and letters become upper case. Spaces and other characters are
///   dropped.
/// - The IBAN always starts with `SA`: typing or pasting the digits alone
///   adds it.
/// - The 2 check digits and the 2-digit bank code after `SA` take digits
///   only; the 18-character account number also takes letters (the IBAN
///   registry allows them, though Saudi banks use digits).
/// - Characters beyond the 24th are refused.
///
/// Read the IBAN without spaces with [canonical]. Use it in a field whose
/// text direction is left to right, as [SDGASaudiIbanFormField] does.
///
/// Since 2.0.0.
class SDGASaudiIbanFormatter extends TextInputFormatter {
  /// Creates a formatter for a Saudi IBAN.
  const SDGASaudiIbanFormatter();

  /// The number of characters of a Saudi IBAN, `SA` included, without
  /// spaces.
  static const int length = 24;

  /// Returns [text] formatted the way the formatter shows it, for example
  /// `SA03 8000 0000 6080 1016 7519` for `sa0380000000608010167519`.
  ///
  /// Use it to put an IBAN from the server into a field's controller,
  /// since formatters only run on what the user types.
  static String format(String text) => _group(_characters(text));

  /// The Saudi IBAN in [text] without spaces, in upper case and with Western
  /// digits, for example `SA0380000000608010167519`, or null when [text]
  /// isn't a valid Saudi IBAN (see [SDGAValidators.isSaudiIban]).
  static String? canonical(String text) {
    if (!SDGAValidators.isSaudiIban(text)) return null;
    return _characters(text);
  }

  /// The 2-digit bank code of the Saudi IBAN in [text] (the 5th and 6th
  /// characters, after `SA` and the check digits), or null when [text] has
  /// fewer than 6 characters or is another country's IBAN (`GB29 NWBK…`).
  ///
  /// [text] may be incomplete and formatted (`SA03 80…` gives `80`), so
  /// call it from `onChanged` to show the bank under the field as soon as
  /// its code is typed. The code is SAMA's bank identifier: `80` is Al
  /// Rajhi Bank, `10` the Saudi National Bank. Look it up in the list of
  /// banks your service already has, since banks merge and new ones open.
  /// The IBAN isn't checked: use [SDGAValidators.isSaudiIban] for that.
  ///
  /// Since 2.0.0.
  static String? bankCode(String text) {
    // Letters with no `SA` before a digit: another country's IBAN. Digits
    // alone, or a label such as `IBAN:` before `SA`, are read as Saudi.
    final String upper = text.toUpperCase();
    if (upper.contains(_letter) && !upper.contains(_saudiStart)) return null;
    final String characters = _characters(text);
    return characters.length < 6 ? null : characters.substring(4, 6);
  }

  static final RegExp _letter = RegExp('[A-Z]');
  static final RegExp _saudiStart = RegExp(r'SA[^A-Z]*[0-9]');

  // `SA` and the characters after it that the IBAN allows, at most
  // [length] in all; empty when there are none.
  static String _characters(String text, {bool truncate = true}) {
    final StringBuffer letters = StringBuffer();
    for (final int unit in text.codeUnits) {
      int ascii = asciiDigitOf(unit, fullwidth: true) ?? unit;
      if (ascii >= 0x61 && ascii <= 0x7A) ascii -= 0x20; // to upper case
      final bool digit = ascii >= 0x30 && ascii <= 0x39;
      final bool letter = ascii >= 0x41 && ascii <= 0x5A;
      if (digit || letter) letters.writeCharCode(ascii);
    }
    String characters = letters.toString();
    if (characters == 'S') return characters;
    if (characters.startsWith('SA')) {
      characters = characters.substring(2);
    } else {
      // Another country code, or a stray letter: keep what follows it.
      int start = 0;
      while (start < characters.length &&
          characters.codeUnitAt(start) >= 0x41) {
        start++;
      }
      characters = characters.substring(start);
      if (characters.isEmpty) return '';
    }
    final StringBuffer buffer = StringBuffer('SA');
    int count = 0;
    for (final int unit in characters.codeUnits) {
      // Check digits and bank code: digits only.
      if (count < 4 && unit >= 0x41) continue;
      if (truncate && count == length - 2) break;
      buffer.writeCharCode(unit);
      count++;
    }
    return buffer.toString();
  }

  // Groups of 4.
  static String _group(String characters) {
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < characters.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.writeCharCode(characters.codeUnitAt(i));
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final TextEditingValue value = _skipSeparatorDeletion(oldValue, newValue);
    if (_characters(value.text, truncate: false).length > length &&
        _characters(oldValue.text).length == length) {
      return oldValue;
    }
    return _reformat(value, format);
  }
}

/// When the edit from [oldValue] to [newValue] deleted only a space between
/// groups (backspace after it, or delete before it), also deletes the
/// character on the other side of it, so the key isn't swallowed by the
/// space coming back.
TextEditingValue _skipSeparatorDeletion(
  TextEditingValue oldValue,
  TextEditingValue newValue,
) {
  final String oldText = oldValue.text;
  final String newText = newValue.text;
  if (newText.length != oldText.length - 1 ||
      !oldValue.selection.isCollapsed ||
      !newValue.selection.isCollapsed) {
    return newValue;
  }
  final int offset = newValue.selection.baseOffset;
  if (offset < 0 ||
      offset >= oldText.length ||
      oldText.codeUnitAt(offset) != 0x20 ||
      oldText.substring(0, offset) + oldText.substring(offset + 1) != newText) {
    return newValue;
  }
  if (oldValue.selection.baseOffset == offset + 1) {
    // Backspace after the space: delete the character before it.
    if (offset == 0) return newValue;
    return TextEditingValue(
      text: newText.substring(0, offset - 1) + newText.substring(offset),
      selection: TextSelection.collapsed(offset: offset - 1),
    );
  }
  if (oldValue.selection.baseOffset == offset && offset < newText.length) {
    // Delete before the space: delete the character after it.
    return TextEditingValue(
      text: newText.substring(0, offset) + newText.substring(offset + 1),
      selection: TextSelection.collapsed(offset: offset),
    );
  }
  return newValue;
}

/// [value] with its text passed through [format], and its selection moved
/// to the same characters: each end goes after the formatted text of what
/// was before it.
TextEditingValue _reformat(
  TextEditingValue value,
  String Function(String text) format,
) {
  final String text = format(value.text);
  final TextSelection selection = value.selection;
  int map(int offset) {
    if (offset < 0) return text.length;
    final int end = offset.clamp(0, value.text.length);
    return format(value.text.substring(0, end)).length.clamp(0, text.length);
  }

  final TextSelection mapped = selection.isValid
      ? selection.copyWith(
          baseOffset: map(selection.baseOffset),
          extentOffset: map(selection.extentOffset),
        )
      : TextSelection.collapsed(offset: text.length);
  if (text == value.text && mapped == selection) return value;
  return TextEditingValue(text: text, selection: mapped);
}
