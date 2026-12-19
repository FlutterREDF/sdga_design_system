import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/shared/digits.dart';

/// Validators for Saudi values typed in a form: the national ID or Iqama
/// number, the mobile number and the IBAN, and for an e-mail address.
///
/// Each factory returns a [FormFieldValidator] for the `validator` of
/// [SDGATextFormField] (or any `FormField<String>`), with a localized
/// message from [SDGALocalizations] that names the expected format:
///
/// ```dart
/// SDGATextFormField(
///   keyboardType: TextInputType.number,
///   inputFormatters: SDGAInputFormatters.digits(maxLength: 10),
///   decoration: const SDGAInputDecoration(
///     label: SDGALabel('رقم الهوية الوطنية', required: true),
///   ),
///   validator: SDGAValidators.nationalId(
///     context,
///     errorRequiredText: 'الرجاء إدخال رقم الهوية الوطنية',
///   ),
/// )
/// ```
///
/// An empty value passes, like the range check of
/// [SDGADatePickerFormField], unless `errorRequiredText` is given: the
/// "missing value" message should use the field's own label ("الرجاء
/// إدخال رقم الهوية الوطنية"), which only the app knows. `errorInvalidText`
/// replaces the localized message for a value in the wrong format.
///
/// The values may be typed with Eastern Arabic digits (`٠`-`٩`), and with
/// spaces (`SA03 8000 …`, `050 123 4567`). The `is…` checks take a plain
/// string, for values that don't come from a field.
abstract final class SDGAValidators {
  /// Validates a Saudi national ID or Iqama (resident ID) number: 10 digits,
  /// starting with 1 (citizens) or 2 (residents), whose last digit is the
  /// check digit (see [isNationalId]).
  ///
  /// [type] narrows it to one of them: [SDGASaudiIdType.citizen] for a
  /// service that only citizens can use (the number must start with 1),
  /// [SDGASaudiIdType.resident] for an Iqama only (it must start with 2).
  ///
  /// The message is [SDGALocalizations.nationalIdErrorText] ("Enter a valid
  /// ID number: 10 digits starting with 1 or 2."),
  /// [SDGALocalizations.citizenIdErrorText] or
  /// [SDGALocalizations.iqamaErrorText] depending on [type], or
  /// [errorInvalidText]. An empty value fails with [errorRequiredText] when
  /// given, and passes otherwise.
  ///
  /// [context] gives the localizations; call it in `build`.
  ///
  /// Since 2.0.0.
  static FormFieldValidator<String> nationalId(
    BuildContext context, {
    SDGASaudiIdType type = SDGASaudiIdType.any,
    String? errorInvalidText,
    String? errorRequiredText,
  }) {
    final SDGALocalizations localizations = SDGALocalizations.of(context);
    return (String? value) => sdgaValidateText(
      value,
      isValid: (String value) => isNationalId(value, type: type),
      errorInvalidText:
          errorInvalidText ??
          switch (type) {
            SDGASaudiIdType.any => localizations.nationalIdErrorText,
            SDGASaudiIdType.citizen => localizations.citizenIdErrorText,
            SDGASaudiIdType.resident => localizations.iqamaErrorText,
          },
      errorRequiredText: errorRequiredText,
    );
  }

  /// Validates a Saudi mobile number: `05XXXXXXXX`, `5XXXXXXXX` (after a
  /// `+966` prefix, as in [SDGASaudiMobileFormField]), `+9665XXXXXXXX`,
  /// `9665XXXXXXXX` or `009665XXXXXXXX`, also with the `0` kept after the
  /// country code (`+966 05…`; see [isSaudiMobile]).
  ///
  /// The message is [SDGALocalizations.saudiMobileErrorText] with the
  /// example `0512345678` ("Enter a valid mobile number, for example
  /// 0512345678."), or [errorInvalidText]. An empty value fails with
  /// [errorRequiredText] when given, and passes otherwise.
  ///
  /// [context] gives the localizations; call it in `build`.
  ///
  /// Since 2.0.0.
  static FormFieldValidator<String> saudiMobile(
    BuildContext context, {
    String? errorInvalidText,
    String? errorRequiredText,
  }) {
    final SDGALocalizations localizations = SDGALocalizations.of(context);
    return (String? value) => sdgaValidateText(
      value,
      isValid: isSaudiMobile,
      errorInvalidText:
          errorInvalidText ?? localizations.saudiMobileErrorText('0512345678'),
      errorRequiredText: errorRequiredText,
    );
  }

  /// Validates a Saudi IBAN: `SA`, 2 check digits, a 2-digit bank code and
  /// an 18-character account number, 24 characters in all, with a valid
  /// ISO 13616 checksum (see [isSaudiIban]). Spaces and lower case are
  /// accepted.
  ///
  /// The message is [SDGALocalizations.saudiIbanErrorText] ("Enter a valid
  /// IBAN: SA followed by 22 digits."), or [errorInvalidText]. An empty
  /// value fails with [errorRequiredText] when given, and passes otherwise.
  ///
  /// With [digitsOnly], an account number with letters fails too (see
  /// [isSaudiIban]).
  ///
  /// [context] gives the localizations; call it in `build`.
  ///
  /// Since 2.0.0.
  static FormFieldValidator<String> saudiIban(
    BuildContext context, {
    String? errorInvalidText,
    String? errorRequiredText,
    bool digitsOnly = false,
  }) {
    final SDGALocalizations localizations = SDGALocalizations.of(context);
    return (String? value) => sdgaValidateText(
      value,
      isValid: (String value) => isSaudiIban(value, digitsOnly: digitsOnly),
      errorInvalidText: errorInvalidText ?? localizations.saudiIbanErrorText,
      errorRequiredText: errorRequiredText,
    );
  }

  /// Validates an e-mail address (see [isEmail]). Surrounding spaces are
  /// ignored.
  ///
  /// The message is [SDGALocalizations.emailErrorText] ("Enter a valid
  /// email address, for example name@example.com."), or [errorInvalidText].
  /// An empty value fails with [errorRequiredText] when given, and passes
  /// otherwise.
  ///
  /// Use it with `keyboardType: TextInputType.emailAddress`,
  /// `autofillHints: [AutofillHints.email]` and
  /// `textDirection: TextDirection.ltr`.
  ///
  /// [context] gives the localizations; call it in `build`.
  ///
  /// Since 2.0.0.
  static FormFieldValidator<String> email(
    BuildContext context, {
    String? errorInvalidText,
    String? errorRequiredText,
  }) {
    final SDGALocalizations localizations = SDGALocalizations.of(context);
    return (String? value) => sdgaValidateText(
      value,
      isValid: isEmail,
      errorInvalidText: errorInvalidText ?? localizations.emailErrorText,
      errorRequiredText: errorRequiredText,
    );
  }

  /// Whether [value] is a valid Saudi national ID or Iqama number.
  ///
  /// It must be 10 digits (Western or Eastern Arabic; surrounding and
  /// inner spaces are ignored), start with 1 (a citizen's national ID) or 2
  /// (a resident's Iqama), and end with a correct check digit. With [type]
  /// [SDGASaudiIdType.citizen] it must start with 1, with
  /// [SDGASaudiIdType.resident] with 2.
  ///
  /// The check digit is the Luhn (mod 10) check digit of ISO/IEC 7812-1,
  /// Annex B, which the Saudi national ID and Iqama numbers use (see, for
  /// example, the widely used reference implementation
  /// <https://github.com/alhazmy13/Saudi-ID-Validator>): from the left,
  /// the digits in odd positions (1st, 3rd, …, 9th) are doubled and the
  /// two digits of each product added (`7 × 2 = 14` counts `1 + 4`), the
  /// other digits are added as they are, and the total, check digit
  /// included, must be a multiple of 10. With 10 digits this is the usual
  /// Luhn rule of doubling every second digit from the right, starting
  /// next to the check digit.
  ///
  /// Since 2.0.0.
  static bool isNationalId(
    String value, {
    SDGASaudiIdType type = SDGASaudiIdType.any,
  }) {
    final String digits = _compact(value);
    if (digits.length != 10) return false;
    final int first = digits.codeUnitAt(0);
    final bool firstOk = switch (type) {
      SDGASaudiIdType.any => first == 0x31 || first == 0x32, // '1' or '2'
      SDGASaudiIdType.citizen => first == 0x31,
      SDGASaudiIdType.resident => first == 0x32,
    };
    if (!firstOk) return false;
    int sum = 0;
    for (int i = 0; i < 10; i++) {
      final int digit = digits.codeUnitAt(i) - 0x30;
      if (digit < 0 || digit > 9) return false;
      if (i.isEven) {
        final int doubled = digit * 2;
        sum += doubled ~/ 10 + doubled % 10;
      } else {
        sum += digit;
      }
    }
    return sum % 10 == 0;
  }

  /// Whether [value] is a Saudi mobile number: 9 digits starting with 5,
  /// optionally after `0`, `+966`, `966` or `00966`. The trunk `0` people
  /// often keep after the country code is accepted too: `+966 050 123 4567`
  /// and `00966 0501234567` pass, as the formatter of
  /// [SDGASaudiMobileFormField] reads them.
  ///
  /// Eastern Arabic digits, spaces, hyphens, brackets and bidi marks are
  /// accepted, so `+966 50 123 4567`, `(050) 123-4567` and `٠٥٠١٢٣٤٥٦٧`
  /// all pass.
  ///
  /// Any second digit is accepted (`50` to `59`): the numbering plan grows,
  /// and a number refused by mistake blocks the user, while one that
  /// doesn't exist fails at the verification code anyway.
  ///
  /// Since 2.0.0.
  static bool isSaudiMobile(String value) =>
      sdgaSaudiMobileNationalNumber(value) != null;

  /// Whether [value] is a valid Saudi IBAN.
  ///
  /// It must be `SA` followed by 22 characters, ignoring spaces and case:
  /// 2 check digits, a 2-digit bank code and an 18-character account number
  /// (the IBAN registry's `SA2!n2!n18!c`; in practice all digits), and pass
  /// the ISO 13616 / ISO 7064 MOD 97-10 check: with the first four
  /// characters moved to the end and each letter replaced by two digits
  /// (`A` = 10 … `Z` = 35), the number leaves a remainder of 1 when
  /// divided by 97.
  ///
  /// Saudi banks issue all-digit account numbers, but the registry allows
  /// letters, so they pass by default. Pass [digitsOnly] to refuse them, as
  /// a service whose old check allowed digits only may want.
  ///
  /// Since 2.0.0.
  static bool isSaudiIban(String value, {bool digitsOnly = false}) {
    final String iban = _compact(value).toUpperCase();
    if (!_saudiIban.hasMatch(iban)) return false;
    if (digitsOnly && !_allDigits.hasMatch(iban.substring(2))) return false;
    final String rearranged = iban.substring(4) + iban.substring(0, 4);
    int remainder = 0;
    for (final int unit in rearranged.codeUnits) {
      if (unit >= 0x41) {
        // A letter: two digits, 10 to 35.
        final int number = unit - 0x41 + 10;
        remainder = (remainder * 100 + number) % 97;
      } else {
        remainder = (remainder * 10 + unit - 0x30) % 97;
      }
    }
    return remainder == 1;
  }

  /// Whether [value] is an email address: `local@domain`, ignoring
  /// surrounding spaces and bidi marks.
  ///
  /// The local part (at most 64 characters) takes Latin letters, digits and
  /// the symbols RFC 5322 allows without quotes (such as `+`, `-`, `_` and
  /// `'`), with dots between them (not at either end, not two in a row), so
  /// `name+tag@example.com` and `o'neil@example.com` pass. The domain has
  /// at least two labels of letters, digits and inner hyphens, the last one
  /// of at least two letters (`example.com.sa`) or an ASCII (punycode)
  /// internationalized one (`xn--mgberp4a5d4ar`, .السعودية). The whole
  /// address is at most 254 characters. Quoted local parts, IP address
  /// domains and addresses typed in non-Latin letters are refused: they are
  /// mostly typos.
  ///
  /// Since 2.0.0.
  static bool isEmail(String value) {
    final String email = String.fromCharCodes(
      value.codeUnits.where(
        (int unit) =>
            !isBidiMark(unit) &&
            !(unit >= 0x202A && unit <= 0x202E) &&
            !(unit >= 0x2066 && unit <= 0x2069),
      ),
    ).trim();
    if (email.length > 254) return false;
    final Match? match = _email.firstMatch(email);
    return match != null && match.group(1)!.length <= 64;
  }

  static final RegExp _email = RegExp(
    r"^([A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+)*)"
    r'@(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+'
    r'(?:[A-Za-z]{2,63}|[Xx][Nn]--[A-Za-z0-9-]{1,59})$',
  );

  // `SA`, 4 digits (check digits and bank code) and 18 letters or digits.
  static final RegExp _saudiIban = RegExp(r'^SA[0-9]{4}[0-9A-Z]{18}$');
  static final RegExp _allDigits = RegExp(r'^[0-9]+$');

  static String _compact(String value) => sdgaCompactValue(value);
}

/// [value] with Western digits and without spaces or bidi marks.
///
/// Not exported.
String sdgaCompactValue(String value) {
  final StringBuffer buffer = StringBuffer();
  for (final int unit in value.codeUnits) {
    final int ascii = asciiDigitOf(unit, fullwidth: true) ?? unit;
    if (ascii == 0x20 || ascii == 0xA0 || isBidiMark(ascii)) continue;
    buffer.writeCharCode(ascii);
  }
  return buffer.toString();
}

/// The [FormFieldValidator] body shared by [SDGAValidators] and the Saudi
/// form fields: null when [value] is empty (or [errorRequiredText] when
/// given) or passes [isValid], and [errorInvalidText] otherwise.
///
/// Not exported.
String? sdgaValidateText(
  String? value, {
  required bool Function(String value) isValid,
  required String errorInvalidText,
  String? errorRequiredText,
}) {
  if (value == null || sdgaCompactValue(value).isEmpty) {
    return errorRequiredText;
  }
  return isValid(value) ? null : errorInvalidText;
}

/// The 9-digit national number (`5XXXXXXXX`) of the Saudi mobile number
/// [value], or null when [value] isn't one (see
/// [SDGAValidators.isSaudiMobile]).
///
/// Not exported.
String? sdgaSaudiMobileNationalNumber(String value) {
  final StringBuffer buffer = StringBuffer();
  for (final int unit in value.codeUnits) {
    final int ascii = asciiDigitOf(unit, fullwidth: true) ?? unit;
    if (_mobileSeparators.contains(ascii) || isBidiMark(ascii)) continue;
    buffer.writeCharCode(ascii);
  }
  return _saudiMobile.firstMatch(buffer.toString())?.group(1);
}

// An optional country code (`+966`, `00966`, `966`), an optional trunk `0`,
// and the 9-digit national number.
final RegExp _saudiMobile = RegExp(r'^(?:(?:\+|00)?966)?0?(5[0-9]{8})$');

// Space, no-break space, hyphen-minus, en dash, brackets and the dot.
const Set<int> _mobileSeparators = <int>{
  0x20,
  0xA0,
  0x2D,
  0x2013,
  0x28,
  0x29,
  0x2E,
};

/// Which Saudi identity numbers [SDGAValidators.nationalId] accepts.
///
/// Since 2.0.0.
enum SDGASaudiIdType {
  /// A citizen's national ID (starts with 1) or a resident's Iqama (starts
  /// with 2).
  any,

  /// A citizen's national ID only: it starts with 1.
  citizen,

  /// A resident's Iqama only: it starts with 2.
  resident,
}
