import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/src/shared/digits.dart';

String _number(String text) {
  final StringBuffer buffer = StringBuffer();
  for (final int unit in text.codeUnits) {
    final int normalized = normalizeNumberCodeUnit(unit);
    if (normalized != -1) buffer.writeCharCode(normalized);
  }
  return buffer.toString();
}

void main() {
  group('asciiDigitOf', () {
    test('converts Eastern Arabic and Persian digits', () {
      for (int i = 0; i < 10; i++) {
        expect(asciiDigitOf(0x0660 + i), 0x30 + i);
        expect(asciiDigitOf(0x06F0 + i), 0x30 + i);
      }
    });

    test('returns null for other code units, ASCII digits included', () {
      for (final String c in ['0', '9', 'a', '/', '-', '٫', '‏']) {
        expect(asciiDigitOf(c.codeUnitAt(0)), isNull, reason: c);
      }
    });

    test('converts fullwidth digits only when asked', () {
      expect(asciiDigitOf(0xFF15), isNull);
      expect(asciiDigitOf(0xFF15, fullwidth: true), 0x35);
      expect(asciiDigitOf(0xFF10, fullwidth: true), 0x30);
      expect(asciiDigitOf(0xFF19, fullwidth: true), 0x39);
    });
  });

  test('isBidiMark', () {
    expect(isBidiMark(0x200E), isTrue);
    expect(isBidiMark(0x200F), isTrue);
    expect(isBidiMark(0x061C), isTrue);
    expect(isBidiMark(0x20), isFalse);
    expect(isBidiMark(0x0660), isFalse);
  });

  group('normalizeDigits', () {
    test('converts digits and drops bidi marks only', () {
      expect(normalizeDigits('١٤/٠٩/١٤٤٦'), '14/09/1446');
      expect(normalizeDigits('۱۴-۰۹-۱۴۴۶'), '14-09-1446');
      expect(normalizeDigits('‏١٤‏/؜٠٩/‎1446'), '14/09/1446');
      expect(normalizeDigits('12 / 3'), '12 / 3');
      expect(normalizeDigits('٫,'), '٫,');
      expect(normalizeDigits(''), '');
    });

    test('keeps fullwidth digits, like the Hijri parser always did', () {
      expect(normalizeDigits('１２'), '１２');
    });
  });

  group('normalizeNumberCodeUnit', () {
    test('converts Eastern Arabic, Persian and fullwidth digits', () {
      expect(_number('٠١٢٣٤٥٦٧٨٩'), '0123456789');
      expect(_number('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
      expect(_number('０１２３４５６７８９'), '0123456789');
    });

    test('reads , and the Arabic decimal separator as the decimal point', () {
      expect(_number('١٢٫٥'), '12.5');
      expect(_number('12,5'), '12.5');
    });

    test('reads the minus variants as -', () {
      for (final String minus in ['−', '‐', '–', '﹣', '－']) {
        expect(_number('${minus}5'), '-5', reason: minus);
      }
    });

    test('drops bidi marks and spaces', () {
      expect(_number('‏-‎1 000 000 5؜'), '-10000005');
    });

    test('keeps everything else', () {
      expect(_number('12a/b'), '12a/b');
      expect(normalizeNumberCodeUnit(0x2E), 0x2E);
      expect(normalizeNumberCodeUnit(0x2D), 0x2D);
    });

    test('drops the Arabic thousands separator', () {
      expect(_number('١٬٠٠٠'), '1000');
    });

    test('drops , when it groups digits', () {
      expect(normalizeNumberCodeUnit(0x2C, commaGroupsDigits: true), -1);
      expect(normalizeNumberCodeUnit(0x2C), 0x2E);
    });
  });

  group('numberCommasGroupDigits', () {
    test('a single typed , is a decimal separator', () {
      expect(numberCommasGroupDigits('1,234', inserted: 1), isFalse);
      expect(numberCommasGroupDigits('12,5', inserted: 1), isFalse);
    });

    test('pasted commas before groups of three digits group them', () {
      expect(numberCommasGroupDigits('1,234', inserted: 5), isTrue);
      expect(numberCommasGroupDigits('-12,345,678', inserted: 11), isTrue);
      expect(numberCommasGroupDigits('١,٢٣٤', inserted: 5), isTrue);
    });

    test('other pasted commas are decimal separators', () {
      expect(numberCommasGroupDigits('1,5', inserted: 3), isFalse);
      expect(numberCommasGroupDigits('1,2345', inserted: 6), isFalse);
      expect(numberCommasGroupDigits('1234,567', inserted: 8), isFalse);
    });

    test('commas next to a decimal separator group digits', () {
      expect(numberCommasGroupDigits('1,234.5', inserted: 7), isTrue);
      expect(numberCommasGroupDigits('1,234٫5', inserted: 7), isTrue);
      expect(numberCommasGroupDigits('1.5,', inserted: 1), isTrue);
    });

    test('without a comma, nothing to group', () {
      expect(numberCommasGroupDigits('1234', inserted: 4), isFalse);
    });
  });
}
