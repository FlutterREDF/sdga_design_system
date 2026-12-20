// SDGAInputFormatters, SDGAValidators, SDGASaudiMobileFormatter,
// SDGASaudiIbanFormatter, SDGASaudiMobileFormField and
// SDGASaudiIbanFormField.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

/// Runs [formatters] over an edit from [oldValue] to [newValue].
TextEditingValue _apply(
  List<TextInputFormatter> formatters,
  TextEditingValue oldValue,
  TextEditingValue newValue,
) {
  TextEditingValue value = newValue;
  for (final TextInputFormatter formatter in formatters) {
    value = formatter.formatEditUpdate(oldValue, value);
  }
  return value;
}

/// Types [text] one character at a time at the cursor, starting from
/// [start], and returns every value the formatter produced.
List<TextEditingValue> _type(
  TextInputFormatter formatter,
  String text, {
  TextEditingValue start = TextEditingValue.empty,
}) {
  final List<TextEditingValue> values = <TextEditingValue>[];
  TextEditingValue value = start;
  for (final String char in text.split('')) {
    final int cursor = value.selection.isValid
        ? value.selection.baseOffset
        : value.text.length;
    final TextEditingValue typed = TextEditingValue(
      text:
          value.text.substring(0, cursor) + char + value.text.substring(cursor),
      selection: TextSelection.collapsed(offset: cursor + 1),
    );
    value = formatter.formatEditUpdate(value, typed);
    values.add(value);
  }
  return values;
}

/// Pastes [text] into an empty field.
TextEditingValue _paste(TextInputFormatter formatter, String text) =>
    formatter.formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );

/// A backspace at [offset] of [text].
TextEditingValue _backspace(
  TextInputFormatter formatter,
  String text,
  int offset,
) => formatter.formatEditUpdate(
  TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: offset),
  ),
  TextEditingValue(
    text: text.substring(0, offset - 1) + text.substring(offset),
    selection: TextSelection.collapsed(offset: offset - 1),
  ),
);

/// The Luhn check digit of [payload], computed the textbook way: from the
/// right, every second digit starting with the last one is doubled.
int _luhnCheckDigit(String payload) {
  int sum = 0;
  bool double = true;
  for (int i = payload.length - 1; i >= 0; i--) {
    int digit = int.parse(payload[i]);
    if (double) {
      digit *= 2;
      if (digit > 9) digit -= 9;
    }
    sum += digit;
    double = !double;
  }
  return (10 - sum % 10) % 10;
}

/// The IBAN check digits of the Saudi BBAN [bban], computed with
/// arbitrary-precision integers.
String _ibanCheckDigits(String bban) {
  final String numeric = '${bban}SA00'.split('').map((String c) {
    final int unit = c.codeUnitAt(0);
    return unit >= 0x41 ? '${unit - 0x41 + 10}' : c;
  }).join();
  final int check = 98 - (BigInt.parse(numeric) % BigInt.from(97)).toInt();
  return check.toString().padLeft(2, '0');
}

const String _iban = 'SA0380000000608010167519';

Widget _form(GlobalKey<FormState> key, Widget field) => Padding(
  padding: const EdgeInsets.all(16),
  child: Form(key: key, child: field),
);

void main() {
  group('SDGAInputFormatters.digits', () {
    test('converts Arabic digits, drops the rest and caps the length', () {
      final List<TextInputFormatter> formatters = SDGAInputFormatters.digits(
        maxLength: 10,
      );
      expect(formatters, hasLength(3));
      expect(formatters.first, isA<SDGAWesternDigitsFormatter>());
      final TextEditingValue value = _apply(
        formatters,
        TextEditingValue.empty,
        const TextEditingValue(
          text: '١٠٢٣-45 ab ٦٧٨٩١٢',
          selection: TextSelection.collapsed(offset: 18),
        ),
      );
      expect(value.text, '1023456789');
    });

    test('without a maxLength only converts and filters', () {
      final List<TextInputFormatter> formatters = SDGAInputFormatters.digits();
      expect(formatters, hasLength(2));
      final TextEditingValue value = _apply(
        formatters,
        TextEditingValue.empty,
        const TextEditingValue(text: '۱۲۳۴۵۶۷۸۹۰۱۲'),
      );
      expect(value.text, '123456789012');
    });
  });

  group('SDGAValidators.isNationalId', () {
    test('the check digit is the Luhn check digit', () {
      for (final String payload in <String>[
        '123456789',
        '100000000',
        '200000000',
        '109876543',
        '254321098',
        '111111111',
        '299999999',
      ]) {
        final int check = _luhnCheckDigit(payload);
        expect(
          SDGAValidators.isNationalId('$payload$check'),
          isTrue,
          reason: '$payload$check',
        );
        for (int other = 0; other < 10; other++) {
          if (other == check) continue;
          expect(
            SDGAValidators.isNationalId('$payload$other'),
            isFalse,
            reason: '$payload$other',
          );
        }
      }
      expect(SDGAValidators.isNationalId('1234567897'), isTrue);
      expect(SDGAValidators.isNationalId('1000000008'), isTrue);
      expect(SDGAValidators.isNationalId('2000000006'), isTrue);
    });

    test('needs 10 digits starting with 1 or 2', () {
      // Valid Luhn numbers that start with another digit.
      expect(SDGAValidators.isNationalId('3000000004'), isFalse);
      expect(SDGAValidators.isNationalId('0000000000'), isFalse);
      expect(SDGAValidators.isNationalId('123456789'), isFalse);
      expect(SDGAValidators.isNationalId('12345678970'), isFalse);
      expect(SDGAValidators.isNationalId('12345678a7'), isFalse);
      expect(SDGAValidators.isNationalId(''), isFalse);
    });

    test('accepts Eastern Arabic digits and spaces', () {
      expect(SDGAValidators.isNationalId('١٢٣٤٥٦٧٨٩٧'), isTrue);
      expect(SDGAValidators.isNationalId(' 1234 567 897 '), isTrue);
    });

    test('type narrows it to citizens or residents', () {
      // Several Tawakkalna services accept a citizen's ID only.
      const SDGASaudiIdType citizen = SDGASaudiIdType.citizen;
      const SDGASaudiIdType resident = SDGASaudiIdType.resident;
      expect(SDGAValidators.isNationalId('1000000008', type: citizen), isTrue);
      expect(SDGAValidators.isNationalId('2000000006', type: citizen), isFalse);
      expect(SDGAValidators.isNationalId('2000000006', type: resident), isTrue);
      expect(
        SDGAValidators.isNationalId('1000000008', type: resident),
        isFalse,
      );
      // The check digit still counts.
      expect(SDGAValidators.isNationalId('1000000009', type: citizen), isFalse);
    });
  });

  group('SDGAValidators.isSaudiMobile', () {
    test('accepts the usual forms', () {
      for (final String value in <String>[
        '0501234567',
        '501234567',
        '+966501234567',
        '966501234567',
        '00966501234567',
        '+966 50 123 4567',
        '050-123-4567',
        '(050) 123 4567',
        '٠٥٠١٢٣٤٥٦٧',
        '‎+966 50 123 4567',
        '50 123 4567',
        // The trunk 0 kept after the country code, as people often write
        // it; the formatter already read these.
        '+9660501234567',
        '+966 050 123 4567',
        '00966 0501234567',
        '9660501234567',
        // Any second digit: the numbering plan grows.
        '0521234567',
      ]) {
        expect(SDGAValidators.isSaudiMobile(value), isTrue, reason: value);
      }
    });

    test('refuses other numbers', () {
      for (final String value in <String>[
        '',
        '0401234567', // a landline-like prefix
        '05012345678', // too long
        '050123456', // too short
        '+971501234567', // another country
        '+96600501234567', // two zeros
        '0966501234567',
        '+0501234567',
        '0501234567x',
        '5012345678',
      ]) {
        expect(SDGAValidators.isSaudiMobile(value), isFalse, reason: value);
      }
    });
  });

  group('SDGAValidators.isSaudiIban', () {
    test('accepts a valid IBAN with spaces, lower case or Arabic digits', () {
      expect(SDGAValidators.isSaudiIban(_iban), isTrue);
      expect(
        SDGAValidators.isSaudiIban('SA03 8000 0000 6080 1016 7519'),
        isTrue,
      );
      expect(SDGAValidators.isSaudiIban('sa0380000000608010167519'), isTrue);
      expect(SDGAValidators.isSaudiIban('SA٠٣٨٠٠٠٠٠٠٠٦٠٨٠١٠١٦٧٥١٩'), isTrue);
    });

    test('allows letters in the account number unless digitsOnly', () {
      const String withLetters = 'SA1580000000608010ABC519';
      expect(SDGAValidators.isSaudiIban(withLetters), isTrue);
      expect(
        SDGAValidators.isSaudiIban(withLetters, digitsOnly: true),
        isFalse,
      );
      expect(SDGAValidators.isSaudiIban(_iban, digitsOnly: true), isTrue);
    });

    test('runs the MOD 97-10 check', () {
      // Any one changed digit breaks the checksum.
      for (int i = 2; i < _iban.length; i++) {
        final int digit = int.parse(_iban[i]);
        final String changed =
            '${_iban.substring(0, i)}${(digit + 1) % 10}'
            '${_iban.substring(i + 1)}';
        expect(SDGAValidators.isSaudiIban(changed), isFalse, reason: changed);
      }
      // Swapped neighbours too.
      expect(SDGAValidators.isSaudiIban('SA0380000000608010167591'), isFalse);
      // Check digits computed independently, also with letters in the
      // account number.
      for (final String bban in <String>[
        '45000000123456789012',
        '10000000000000000001',
        '60ABCDEF000000123456',
      ]) {
        final String iban = 'SA${_ibanCheckDigits(bban)}$bban';
        expect(SDGAValidators.isSaudiIban(iban), isTrue, reason: iban);
      }
    });

    test('needs SA and 22 characters, digits after SA', () {
      expect(SDGAValidators.isSaudiIban('SA038000000060801016751'), isFalse);
      expect(SDGAValidators.isSaudiIban('SA03800000006080101675190'), isFalse);
      expect(SDGAValidators.isSaudiIban('GB0380000000608010167519'), isFalse);
      expect(SDGAValidators.isSaudiIban('SAX380000000608010167519'), isFalse);
      // A valid GB IBAN is not a Saudi one.
      expect(SDGAValidators.isSaudiIban('GB29NWBK60161331926819'), isFalse);
      expect(SDGAValidators.isSaudiIban(''), isFalse);
    });
  });

  group('SDGAValidators.isEmail', () {
    test('accepts usual addresses', () {
      for (final String value in <String>[
        'name@example.com',
        ' name@example.com.sa ',
        'first.last@sub.example.gov.sa',
        'name+tag@example.com', // refused by one app's hand-written regex
        "o'neil@example.com",
        'a_b-c@ex-ample.co',
        'NAME@EXAMPLE.COM',
        '\u200Ename@example.com', // pasted into a right-to-left field
        '\u202Bname@example.com\u202C',
        'a@xn--mgbaam7a8h.xn--mgberp4a5d4ar', // an .السعودية domain
      ]) {
        expect(SDGAValidators.isEmail(value), isTrue, reason: value);
      }
    });

    test('refuses malformed addresses', () {
      for (final String value in <String>[
        '',
        'name',
        'name@',
        '@example.com',
        'name@example',
        'name@example.c',
        'name@example.123',
        'name@@example.com',
        'na me@example.com',
        '.name@example.com',
        'name.@example.com',
        'na..me@example.com',
        'name@-example.com',
        'name@example-.com',
        'name@example..com',
        'اسم@example.com',
        '${'a' * 65}@example.com',
      ]) {
        expect(SDGAValidators.isEmail(value), isFalse, reason: value);
      }
      expect(SDGAValidators.isEmail('${'a' * 64}@example.com'), isTrue);
    });
  });

  group('SDGAValidators factories', () {
    testWidgets('localized messages, empty values and overrides', (
      WidgetTester tester,
    ) async {
      late BuildContext arabic;
      await pumpSDGA(
        tester,
        Builder(
          builder: (BuildContext context) {
            arabic = context;
            return const SizedBox();
          },
        ),
        locale: const Locale('ar'),
      );
      final FormFieldValidator<String> id = SDGAValidators.nationalId(arabic);
      expect(id(null), isNull);
      expect(id(''), isNull);
      expect(id('  '), isNull);
      expect(id('1234567897'), isNull);
      expect(id('1234567890'), const SDGALocalizationsAr().nationalIdErrorText);
      expect(
        SDGAValidators.saudiMobile(arabic)('12'),
        'الرجاء إدخال رقم جوال صحيح، مثال: 0512345678.',
      );
      expect(SDGAValidators.saudiMobile(arabic)('0501234567'), isNull);
      expect(
        SDGAValidators.saudiIban(arabic)('SA00'),
        const SDGALocalizationsAr().saudiIbanErrorText,
      );
      expect(SDGAValidators.saudiIban(arabic)(_iban), isNull);
      expect(
        SDGAValidators.saudiIban(arabic, digitsOnly: true)(
          'SA1580000000608010ABC519',
        ),
        isNotNull,
      );

      final FormFieldValidator<String> required = SDGAValidators.nationalId(
        arabic,
        errorRequiredText: 'Required',
        errorInvalidText: 'Wrong',
      );
      expect(required(null), 'Required');
      expect(required(''), 'Required');
      expect(required('1'), 'Wrong');
      expect(required('1234567897'), isNull);

      final FormFieldValidator<String> citizen = SDGAValidators.nationalId(
        arabic,
        type: SDGASaudiIdType.citizen,
      );
      expect(citizen('1000000008'), isNull);
      expect(
        citizen('2000000006'),
        'الرجاء إدخال رقم هوية وطنية صحيح من 10 أرقام يبدأ بـ 1.',
      );
      expect(
        SDGAValidators.nationalId(arabic, type: SDGASaudiIdType.resident)(
          '1000000008',
        ),
        'الرجاء إدخال رقم إقامة صحيح من 10 أرقام يبدأ بـ 2.',
      );
      final FormFieldValidator<String> email = SDGAValidators.email(arabic);
      expect(email(''), isNull);
      expect(email('name@example.com'), isNull);
      expect(
        email('name@example'),
        'الرجاء إدخال بريد إلكتروني صحيح، مثال: name@example.com.',
      );

      late BuildContext english;
      await pumpSDGA(
        tester,
        Builder(
          builder: (BuildContext context) {
            english = context;
            return const SizedBox();
          },
        ),
        locale: const Locale('en'),
      );
      expect(
        SDGAValidators.nationalId(english)('2'),
        'Enter a valid ID number: 10 digits starting with 1 or 2.',
      );
      expect(
        SDGAValidators.saudiMobile(english)('2'),
        'Enter a valid mobile number, for example 0512345678.',
      );
      expect(
        SDGAValidators.saudiIban(english)('2'),
        'Enter a valid IBAN: SA followed by 22 digits.',
      );
    });
  });

  group('SDGALocalizations', () {
    test('Saudi input errors in English and Arabic', () {
      const en = SDGALocalizationsEn();
      expect(
        en.nationalIdErrorText,
        'Enter a valid ID number: 10 digits starting with 1 or 2.',
      );
      expect(
        en.saudiMobileErrorText('512345678'),
        'Enter a valid mobile number, for example 512345678.',
      );
      expect(
        en.saudiIbanErrorText,
        'Enter a valid IBAN: SA followed by 22 digits.',
      );
      const ar = SDGALocalizationsAr();
      expect(
        ar.nationalIdErrorText,
        'الرجاء إدخال رقم هوية صحيح من 10 أرقام يبدأ بـ 1 أو 2.',
      );
      expect(
        ar.saudiMobileErrorText('512345678'),
        'الرجاء إدخال رقم جوال صحيح، مثال: 512345678.',
      );
      expect(
        ar.saudiIbanErrorText,
        'الرجاء إدخال رقم آيبان صحيح يبدأ بـ SA ويليه 22 رقمًا.',
      );
      expect(
        en.citizenIdErrorText,
        'Enter a valid national ID number: 10 digits starting with 1.',
      );
      expect(
        en.iqamaErrorText,
        'Enter a valid Iqama number: 10 digits starting with 2.',
      );
      expect(
        en.emailErrorText,
        'Enter a valid email address, for example name@example.com.',
      );
    });

    test('an older translation gets the English texts', () {
      const SDGALocalizations l = _OldLocalizations();
      expect(
        l.nationalIdErrorText,
        const SDGALocalizationsEn().nationalIdErrorText,
      );
      expect(
        l.saudiMobileErrorText('1'),
        const SDGALocalizationsEn().saudiMobileErrorText('1'),
      );
      expect(
        l.saudiIbanErrorText,
        const SDGALocalizationsEn().saudiIbanErrorText,
      );
      expect(l.emailErrorText, const SDGALocalizationsEn().emailErrorText);
      expect(
        l.citizenIdErrorText,
        const SDGALocalizationsEn().citizenIdErrorText,
      );
      expect(l.iqamaErrorText, const SDGALocalizationsEn().iqamaErrorText);
    });
  });

  group('SDGASaudiMobileFormatter', () {
    const SDGASaudiMobileFormatter formatter = SDGASaudiMobileFormatter();

    test('groups the digits as 5X XXX XXXX while typing', () {
      final List<TextEditingValue> values = _type(formatter, '501234567');
      expect(values.map((TextEditingValue v) => v.text), <String>[
        '5',
        '50',
        '50 1',
        '50 12',
        '50 123',
        '50 123 4',
        '50 123 45',
        '50 123 456',
        '50 123 4567',
      ]);
      for (final TextEditingValue value in values) {
        expect(value.selection.baseOffset, value.text.length);
      }
    });

    test('drops a typed leading 0 and refuses a tenth digit', () {
      final List<TextEditingValue> values = _type(formatter, '05012345678');
      expect(values.first.text, '');
      expect(values.last.text, '50 123 4567');
    });

    test('converts Arabic digits and drops other characters', () {
      expect(_type(formatter, '٥٠١٢').last.text, '50 12');
      expect(_type(formatter, '5a-0+').last.text, '50');
    });

    test('a pasted number loses its country code or leading 0', () {
      for (final String pasted in <String>[
        '+966501234567',
        '+966 50 123 4567',
        '00966501234567',
        '966501234567',
        '0501234567',
        '050 123 4567',
        '٠٥٠١٢٣٤٥٦٧',
      ]) {
        final TextEditingValue value = _paste(formatter, pasted);
        expect(value.text, '50 123 4567', reason: pasted);
        expect(value.selection, const TextSelection.collapsed(offset: 11));
      }
    });

    test('keeps the cursor on the same digit when editing in the middle', () {
      // Insert "9" after "50 1".
      final TextEditingValue value = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '50 123 45',
          selection: TextSelection.collapsed(offset: 4),
        ),
        const TextEditingValue(
          text: '50 1923 45',
          selection: TextSelection.collapsed(offset: 5),
        ),
      );
      expect(value.text, '50 192 345');
      expect(value.selection, const TextSelection.collapsed(offset: 5));
    });

    test('backspace after a space deletes the digit before it', () {
      final TextEditingValue value = _backspace(formatter, '50 123 4567', 3);
      expect(value.text, '51 234 567');
      expect(value.selection, const TextSelection.collapsed(offset: 1));
      expect(_backspace(formatter, '50 123', 6).text, '50 12');
    });

    test('format and canonical', () {
      expect(SDGASaudiMobileFormatter.format('+966501234567'), '50 123 4567');
      expect(SDGASaudiMobileFormatter.format('05012'), '50 12');
      expect(SDGASaudiMobileFormatter.format(''), '');
      expect(
        SDGASaudiMobileFormatter.canonical('50 123 4567'),
        '+966501234567',
      );
      expect(SDGASaudiMobileFormatter.canonical('٠٥٠١٢٣٤٥٦٧'), '+966501234567');
      expect(SDGASaudiMobileFormatter.canonical('50 123 456'), isNull);
      expect(SDGASaudiMobileFormatter.canonical(''), isNull);
      expect(
        SDGASaudiMobileFormatter.canonical('+966 050 123 4567'),
        '+966501234567',
      );
    });

    test('display gives +966 and the field grouping, or the text as is', () {
      expect(
        SDGASaudiMobileFormatter.display('0501234567'),
        '+966 50 123 4567',
      );
      expect(
        SDGASaudiMobileFormatter.display('٠٠٩٦٦٥٠١٢٣٤٥٦٧'),
        '+966 50 123 4567',
      );
      expect(SDGASaudiMobileFormatter.display('12345'), '12345');
      expect(SDGASaudiMobileFormatter.display(''), '');
    });

    test('local gives 05XXXXXXXX', () {
      expect(SDGASaudiMobileFormatter.local('50 123 4567'), '0501234567');
      expect(SDGASaudiMobileFormatter.local('+966501234567'), '0501234567');
      expect(SDGASaudiMobileFormatter.local('٠٠٩٦٦٥٠١٢٣٤٥٦٧'), '0501234567');
      expect(SDGASaudiMobileFormatter.local('50 123 456'), isNull);
      expect(SDGASaudiMobileFormatter.local(''), isNull);
    });

    test('a pasted number with the trunk 0 after +966', () {
      expect(_paste(formatter, '+966 0501234567').text, '50 123 4567');
      expect(_paste(formatter, '00966 050 123 4567').text, '50 123 4567');
    });
  });

  group('SDGASaudiIbanFormatter', () {
    const SDGASaudiIbanFormatter formatter = SDGASaudiIbanFormatter();

    test('upper case and groups of 4 while typing', () {
      final List<TextEditingValue> values = _type(
        formatter,
        'sa0380000000608010167519',
      );
      expect(values[0].text, 'S');
      expect(values[1].text, 'SA');
      expect(values[2].text, 'SA0');
      expect(values[4].text, 'SA03 8');
      expect(values.last.text, 'SA03 8000 0000 6080 1016 7519');
      for (final TextEditingValue value in values) {
        expect(value.selection.baseOffset, value.text.length);
      }
    });

    test('adds SA when the digits are typed alone', () {
      final List<TextEditingValue> values = _type(formatter, '0380');
      expect(values.first.text, 'SA0');
      expect(values.first.selection.baseOffset, 3);
      expect(values.last.text, 'SA03 80');
    });

    test('a pasted IBAN in any form', () {
      for (final String pasted in <String>[
        _iban,
        'sa03 8000 0000 6080 1016 7519',
        'SA03-8000-0000-6080-1016-7519',
        'SA٠٣٨٠٠٠٠٠٠٠٦٠٨٠١٠١٦٧٥١٩',
        '0380000000608010167519',
        // Copied from a banking app with its label or bidi marks.
        'IBAN: SA03 8000 0000 6080 1016 7519',
        'IBAN SA0380000000608010167519',
        '\u200eSA03 8000 0000 6080 1016 7519\u200e',
      ]) {
        expect(
          _paste(formatter, pasted).text,
          'SA03 8000 0000 6080 1016 7519',
          reason: pasted,
        );
      }
    });

    test('digits only in the check digits and bank code, 24 at most', () {
      expect(_type(formatter, 'SAX0A3').last.text, 'SA03');
      expect(_type(formatter, 'SA0380a1').last.text, 'SA03 80A1');
      final List<TextEditingValue> values = _type(
        formatter,
        'SA03800000006080101675199',
      );
      expect(values.last.text, 'SA03 8000 0000 6080 1016 7519');
      expect(_type(formatter, 'x').last.text, '');
      expect(_type(formatter, 'سا').last.text, '');
    });

    test('backspace after a space deletes the character before it', () {
      final TextEditingValue value = _backspace(formatter, 'SA03 8000', 5);
      expect(value.text, 'SA08 000');
      expect(value.selection, const TextSelection.collapsed(offset: 3));
    });

    test('format and canonical', () {
      expect(
        SDGASaudiIbanFormatter.format('sa0380000000608010167519'),
        'SA03 8000 0000 6080 1016 7519',
      );
      expect(
        SDGASaudiIbanFormatter.canonical('sa03 8000 0000 6080 1016 7519'),
        _iban,
      );
      expect(
        SDGASaudiIbanFormatter.canonical('SA03 8000 0000 6080 1016 7518'),
        isNull,
      );
      expect(SDGASaudiIbanFormatter.canonical(''), isNull);
    });

    test('a digit typed in the middle keeps the cursor after it', () {
      final TextEditingValue value = formatter.formatEditUpdate(
        const TextEditingValue(
          text: 'SA03 8000',
          selection: TextSelection.collapsed(offset: 4),
        ),
        const TextEditingValue(
          text: 'SA039 8000',
          selection: TextSelection.collapsed(offset: 5),
        ),
      );
      expect(value.text, 'SA03 9800 0');
      expect(value.selection, const TextSelection.collapsed(offset: 6));
    });

    test('bankCode reads the bank of a partial IBAN', () {
      expect(SDGASaudiIbanFormatter.bankCode(_iban), '80');
      expect(SDGASaudiIbanFormatter.bankCode('SA03 80'), '80');
      expect(SDGASaudiIbanFormatter.bankCode('sa44 ٢٠'), '20');
      expect(SDGASaudiIbanFormatter.bankCode('SA03 8'), isNull);
      expect(SDGASaudiIbanFormatter.bankCode(''), isNull);
      expect(SDGASaudiIbanFormatter.bankCode('IBAN: SA03 80'), '80');
      expect(SDGASaudiIbanFormatter.bankCode('0380 0000'), '80');
      // Another country's IBAN.
      expect(
        SDGASaudiIbanFormatter.bankCode('GB29 NWBK 6016 1331 9268 19'),
        isNull,
      );
    });
  });

  group('SDGASaudiMobileFormField', () {
    testWidgets('left to right with +966 on its left in Arabic', (
      WidgetTester tester,
    ) async {
      await pumpSDGA(
        tester,
        _form(
          GlobalKey<FormState>(),
          SDGASaudiMobileFormField(
            decoration: const SDGAInputDecoration(labelText: 'رقم الجوال'),
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      final EditableText editable = tester.widget(find.byType(EditableText));
      expect(editable.textDirection, TextDirection.ltr);
      expect(editable.keyboardType, TextInputType.phone);
      expect(
        tester.widget<SDGATextField>(find.byType(SDGATextField)).autofillHints,
        <String>[AutofillHints.telephoneNumber],
      );
      expect(editable.autocorrect, isFalse);
      expect(find.text('+966'), findsOneWidget);
      expect(find.text('5X XXX XXXX'), findsOneWidget);
      expect(
        tester.getRect(find.text('+966')).right,
        lessThanOrEqualTo(tester.getRect(find.byType(EditableText)).left),
      );

      await tester.enterText(find.byType(EditableText), '٠٥٠١٢٣٤٥٦٧');
      await tester.pump();
      expect(find.text('50 123 4567'), findsOneWidget);
    });

    testWidgets('validates, then runs the validator; saves the canonical '
        'number', (WidgetTester tester) async {
      final GlobalKey<FormState> key = GlobalKey<FormState>();
      String? saved;
      final List<String?> seen = <String?>[];
      await pumpSDGA(
        tester,
        _form(
          key,
          SDGASaudiMobileFormField(
            errorRequiredText: 'الرجاء إدخال رقم الجوال',
            validator: (String? value) {
              seen.add(value);
              return value == '55 555 5555' ? 'Blocked' : null;
            },
            onSaved: (String? value) =>
                saved = SDGASaudiMobileFormatter.canonical(value ?? ''),
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('الرجاء إدخال رقم الجوال'), findsOneWidget);
      expect(seen, isEmpty);

      await tester.enterText(find.byType(EditableText), '5012');
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(
        find.text('الرجاء إدخال رقم جوال صحيح، مثال: 512345678.'),
        findsOneWidget,
      );
      expect(seen, isEmpty);

      await tester.enterText(find.byType(EditableText), '555555555');
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Blocked'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), '+966501234567');
      expect(key.currentState!.validate(), isTrue);
      key.currentState!.save();
      expect(saved, '+966501234567');
    });

    testWidgets('an optional empty field passes; errorInvalidText', (
      WidgetTester tester,
    ) async {
      final GlobalKey<FormState> key = GlobalKey<FormState>();
      await pumpSDGA(
        tester,
        _form(key, SDGASaudiMobileFormField(errorInvalidText: 'Wrong number')),
      );
      expect(key.currentState!.validate(), isTrue);
      await tester.enterText(find.byType(EditableText), '4');
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Wrong number'), findsOneWidget);
    });

    testWidgets('formats initialValue; keeps a given prefix and hint; the '
        'first automatic validation is localized', (WidgetTester tester) async {
      await pumpSDGA(
        tester,
        _form(
          GlobalKey<FormState>(),
          SDGASaudiMobileFormField(
            initialValue: '05012',
            autovalidateMode: AutovalidateMode.always,
            decoration: const SDGAInputDecoration(
              prefixText: '00966',
              hintText: 'Mobile',
            ),
          ),
        ),
        locale: const Locale('ar'),
      );
      expect(find.text('50 12'), findsOneWidget);
      expect(find.text('00966'), findsOneWidget);
      expect(find.text('+966'), findsNothing);
      expect(
        find.text('الرجاء إدخال رقم جوال صحيح، مثال: 512345678.'),
        findsOneWidget,
      );
    });
  });

  group('SDGASaudiIbanFormField', () {
    testWidgets('formats, validates and gives the canonical IBAN', (
      WidgetTester tester,
    ) async {
      final GlobalKey<FormState> key = GlobalKey<FormState>();
      String? saved;
      await pumpSDGA(
        tester,
        _form(
          key,
          SDGASaudiIbanFormField(
            decoration: const SDGAInputDecoration(labelText: 'IBAN'),
            onSaved: (String? value) =>
                saved = SDGASaudiIbanFormatter.canonical(value ?? ''),
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      final EditableText editable = tester.widget(find.byType(EditableText));
      expect(editable.textDirection, TextDirection.ltr);
      expect(editable.autocorrect, isFalse);
      expect(editable.enableSuggestions, isFalse);
      expect(editable.textCapitalization, TextCapitalization.characters);
      expect(editable.hintLocales, const <Locale>[Locale('en')]);
      expect(find.text('SA00 0000 0000 0000 0000 0000'), findsOneWidget);

      // Empty and optional: valid.
      expect(key.currentState!.validate(), isTrue);

      await tester.enterText(
        find.byType(EditableText),
        'sa03 8000 0000 6080 1016 7518',
      );
      await tester.pump();
      expect(find.text('SA03 8000 0000 6080 1016 7518'), findsOneWidget);
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(
        find.text('الرجاء إدخال رقم آيبان صحيح يبدأ بـ SA ويليه 22 رقمًا.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byType(EditableText),
        '0380000000608010167519',
      );
      await tester.pump();
      expect(find.text('SA03 8000 0000 6080 1016 7519'), findsOneWidget);
      expect(key.currentState!.validate(), isTrue);
      key.currentState!.save();
      expect(saved, _iban);
    });

    testWidgets('errorRequiredText, initialValue and the English message', (
      WidgetTester tester,
    ) async {
      final GlobalKey<FormState> key = GlobalKey<FormState>();
      await pumpSDGA(
        tester,
        _form(
          key,
          SDGASaudiIbanFormField(
            initialValue: 'SA0380000000608010167518',
            errorRequiredText: 'Enter the IBAN',
          ),
        ),
        locale: const Locale('en'),
      );
      expect(find.text('SA03 8000 0000 6080 1016 7518'), findsOneWidget);
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(
        find.text('Enter a valid IBAN: SA followed by 22 digits.'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(EditableText), '');
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Enter the IBAN'), findsOneWidget);
    });

    testWidgets('digitsOnly refuses letters in the account number', (
      WidgetTester tester,
    ) async {
      // A valid IBAN (checksum included) with letters after the bank code.
      const String withLetters = 'SA1580000000608010ABC519';
      expect(SDGAValidators.isSaudiIban(withLetters), isTrue);
      for (final bool digitsOnly in [false, true]) {
        final GlobalKey<FormState> key = GlobalKey<FormState>();
        await pumpSDGA(
          tester,
          _form(
            key,
            SDGASaudiIbanFormField(
              initialValue: withLetters,
              digitsOnly: digitsOnly,
            ),
          ),
          locale: const Locale('en'),
        );
        expect(key.currentState!.validate(), !digitsOnly);
      }
    });

    testWidgets('passes scrollPadding to the text field', (
      WidgetTester tester,
    ) async {
      const EdgeInsets padding = EdgeInsets.fromLTRB(20, 20, 20, 108);
      await pumpSDGA(
        tester,
        Column(
          children: [
            SDGASaudiIbanFormField(scrollPadding: padding),
            SDGASaudiMobileFormField(scrollPadding: padding),
            SDGANumberFormField.amount(scrollPadding: padding),
            SDGANumberFormField(scrollPadding: padding),
          ],
        ),
      );
      for (final EditableText editable in tester.widgetList<EditableText>(
        find.byType(EditableText),
      )) {
        expect(editable.scrollPadding, padding);
      }
      expect(find.byType(EditableText), findsNWidgets(4));
    });
  });
}

/// A translation written before 2.0.0, without the Saudi input texts.
class _OldLocalizations extends SDGALocalizations {
  const _OldLocalizations();

  @override
  String get increaseButtonLabel => '+';
  @override
  String get decreaseButtonLabel => '-';
  @override
  String stepCount(int step, int stepCount) => '';
  @override
  String stepSemanticLabel(int step, int stepCount) => '';
  @override
  String carouselSlideLabel(int slide, int count) => '';
  @override
  String carouselPageLabel(int page, int count) => '';
  @override
  String get carouselPreviousButtonLabel => '';
  @override
  String get carouselNextButtonLabel => '';
  @override
  String dateRangeSemanticLabel(String start, String end) => '';
  @override
  String get filterPanelLabel => '';
  @override
  String get filterButtonLabel => '';
  @override
  String get filterApplyButtonLabel => '';
  @override
  String get filterClearButtonLabel => '';
  @override
  String filterShowMoreLabel(int hiddenCount) => '';
  @override
  String get filterShowLessLabel => '';
  @override
  String get fileInputBrowseButtonLabel => '';
  @override
  String get fileInputReuploadButtonLabel => '';
}
