import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

TextEditingValue _format(String text, {TextSelection? selection}) =>
    const SDGAWesternDigitsFormatter().formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(
        text: text,
        selection: selection ?? TextSelection.collapsed(offset: text.length),
      ),
    );

void main() {
  test('converts Eastern Arabic, Persian and fullwidth digits', () {
    expect(_format('١٢٣٤٥٦٧٨٩٠').text, '1234567890');
    expect(_format('۱۲۳۴').text, '1234');
    expect(_format('１２３').text, '123');
    expect(_format('١٢٫٥').text, '12.5');
  });

  test('keeps other text, the selection and the same value when unchanged', () {
    final TextEditingValue value = _format(
      'رقم ١٢',
      selection: const TextSelection(baseOffset: 1, extentOffset: 3),
    );
    expect(value.text, 'رقم 12');
    expect(
      value.selection,
      const TextSelection(baseOffset: 1, extentOffset: 3),
    );
    const TextEditingValue ascii = TextEditingValue(text: '42');
    expect(
      const SDGAWesternDigitsFormatter().formatEditUpdate(
        TextEditingValue.empty,
        ascii,
      ),
      same(ascii),
    );
  });

  test('lets digitsOnly keep what an Arabic number pad types', () {
    TextEditingValue value = const TextEditingValue(text: '١٠٢٣');
    for (final TextInputFormatter formatter in [
      const SDGAWesternDigitsFormatter(),
      FilteringTextInputFormatter.digitsOnly,
    ]) {
      value = formatter.formatEditUpdate(TextEditingValue.empty, value);
    }
    expect(value.text, '1023');
  });

  group('convert', () {
    test('converts digits and the decimal separator like the formatter', () {
      expect(SDGAWesternDigitsFormatter.convert('٠١٢٣٤٥٦٧٨٩'), '0123456789');
      expect(SDGAWesternDigitsFormatter.convert('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
      expect(SDGAWesternDigitsFormatter.convert('０１２'), '012');
      expect(SDGAWesternDigitsFormatter.convert('١٢٣٫٥'), '123.5');
      for (final String text in ['رقم ١٢ و ۳٫۴', '١٬٢٣٤', 'abc 42']) {
        expect(SDGAWesternDigitsFormatter.convert(text), _format(text).text);
      }
    });

    test('keeps everything else, including the thousands separator', () {
      expect(SDGAWesternDigitsFormatter.convert(''), '');
      expect(SDGAWesternDigitsFormatter.convert('abc 42'), 'abc 42');
      expect(SDGAWesternDigitsFormatter.convert('١٬٢٣٤'), '1٬234');
      expect(SDGAWesternDigitsFormatter.convert('رقم ١٢'), 'رقم 12');
    });
  });
}
