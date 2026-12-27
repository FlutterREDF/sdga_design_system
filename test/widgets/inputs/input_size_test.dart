// SDGAInputSize: every input built on SDGAInputDecorator renders the DGA
// Figma measurements of its Large (40px) and Medium (32px) sizes, and the
// default is unchanged (large).
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

// Figma measurements per size: container height, input text style, affix
// horizontal padding, affix icon size and dropdown affix chevron size.
class _Spec {
  const _Spec(
    this.height,
    this.fontSize,
    this.lineHeight,
    this.affixPadding,
    this.affixIcon,
    this.chevron,
  );

  final double height;
  final double fontSize;
  final double lineHeight;
  final double affixPadding;
  final double affixIcon;
  final double chevron;
}

const Map<SDGAInputSize, _Spec> _specs = {
  SDGAInputSize.large: _Spec(40, 16, 24, 16, 24, 20),
  SDGAInputSize.medium: _Spec(32, 14, 20, 12, 20, 16),
};

const _items = <SDGADropdownItem<int>>[
  SDGADropdownItem(value: 1, label: 'One'),
  SDGADropdownItem(value: 2, label: 'Two'),
];

Widget _box(Widget child) => Padding(
  padding: const EdgeInsets.all(16),
  child: Align(
    alignment: Alignment.topCenter,
    child: SizedBox(width: 320, child: child),
  ),
);

void _expectTextStyle(TextStyle? style, _Spec spec) {
  expect(style?.fontSize, spec.fontSize);
  expect(style!.fontSize! * style.height!, closeTo(spec.lineHeight, 0.001));
}

TextStyle _editableStyle(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText).first).style;

void main() {
  test('SDGAInputSize exposes the height and text style', () {
    expect(SDGAInputSize.large.height, 40);
    expect(SDGAInputSize.medium.height, 32);
    expect(SDGAInputSize.large.textStyle, SDGATextStyles.textMediumRegular);
    expect(SDGAInputSize.medium.textStyle, SDGATextStyles.textSmallRegular);
  });

  test('SDGAInputDecoration.size defaults to large and is copied', () {
    const decoration = SDGAInputDecoration();
    expect(decoration.size, SDGAInputSize.large);
    final medium = decoration.copyWith(size: SDGAInputSize.medium);
    expect(medium.size, SDGAInputSize.medium);
    expect(medium, isNot(decoration));
    expect(medium.copyWith(hintText: 'x').size, SDGAInputSize.medium);
    expect(medium, const SDGAInputDecoration(size: SDGAInputSize.medium));
    expect(
      medium.hashCode,
      const SDGAInputDecoration(size: SDGAInputSize.medium).hashCode,
    );
  });

  testWidgets('the default SDGATextField is 40px with 16/24 text', (
    tester,
  ) async {
    await pumpSDGA(tester, _box(const SDGATextField()));
    expect(tester.getSize(find.byType(SDGATextField)).height, 40);
    _expectTextStyle(_editableStyle(tester), _specs[SDGAInputSize.large]!);
  });

  for (final MapEntry<SDGAInputSize, _Spec> entry in _specs.entries) {
    final SDGAInputSize size = entry.key;
    final _Spec spec = entry.value;

    group('${size.name}:', () {
      testWidgets('SDGATextField height, text, hint and icon', (tester) async {
        await pumpSDGA(
          tester,
          _box(
            SDGATextField(
              decoration: SDGAInputDecoration(
                size: size,
                hintText: 'Hint',
                prefixIcon: const Icon(SDGAIconsStroke.search01),
              ),
            ),
          ),
        );
        expect(tester.getSize(find.byType(SDGATextField)).height, spec.height);
        _expectTextStyle(_editableStyle(tester), spec);
        _expectTextStyle(tester.widget<Text>(find.text('Hint')).style, spec);
        // Icons are 20px in both sizes.
        expect(
          tester.getSize(find.byIcon(SDGAIconsStroke.search01)),
          const Size.square(20),
        );
        // The text is centered in the container.
        final Rect field = tester.getRect(find.byType(SDGATextField));
        final Rect text = tester.getRect(find.byType(EditableText));
        expect(text.height, spec.lineHeight);
        expect(text.top - field.top, (spec.height - spec.lineHeight) / 2);
      });

      testWidgets('the label and helper keep their size', (tester) async {
        await pumpSDGA(
          tester,
          _box(
            SDGATextField(
              decoration: SDGAInputDecoration(
                size: size,
                labelText: 'Label',
                helperText: 'Help',
              ),
            ),
          ),
        );
        final Rect field = tester.getRect(find.byType(SDGATextField));
        final Rect label = tester.getRect(find.text('Label'));
        final Rect text = tester.getRect(find.byType(EditableText));
        // The label, an 8px gap, then the container.
        expect(
          text.top - field.top,
          label.height + 8 + (spec.height - spec.lineHeight) / 2,
        );
        expect(tester.getSize(find.text('Help')).height, 20);
      });

      testWidgets('SDGATextFormField passes the size on', (tester) async {
        await pumpSDGA(
          tester,
          _box(SDGATextFormField(decoration: SDGAInputDecoration(size: size))),
        );
        expect(
          tester.getSize(find.byType(SDGATextFormField)).height,
          spec.height,
        );
        _expectTextStyle(_editableStyle(tester), spec);
      });

      testWidgets('text affix padding, height and text style', (tester) async {
        await pumpSDGA(
          tester,
          _box(
            SDGATextField(
              decoration: SDGAInputDecoration(
                size: size,
                prefix: const SDGAInputTextAffix('SAR'),
              ),
            ),
          ),
        );
        final Finder affix = find.byType(SDGAInputTextAffix);
        expect(tester.getSize(affix).height, spec.height);
        final Size text = tester.getSize(find.text('SAR'));
        expect(tester.getSize(affix).width, text.width + spec.affixPadding * 2);
        _expectTextStyle(
          DefaultTextStyle.of(tester.element(find.text('SAR'))).style,
          spec,
        );
      });

      testWidgets('dropdown affix padding, icon and chevron', (tester) async {
        await pumpSDGA(
          tester,
          _box(
            SDGATextField(
              decoration: SDGAInputDecoration(
                size: size,
                prefix: SDGAInputDropdownAffix<int>(
                  hint: 'Code',
                  icon: const Icon(SDGAIconsStroke.award05),
                  items: _items,
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
        );
        final Finder affix = find.byType(SDGAInputDropdownAffix<int>);
        expect(tester.getSize(affix).height, spec.height);
        expect(
          tester.getSize(find.byIcon(SDGAIconsStroke.award05)),
          Size.square(spec.affixIcon),
        );
        expect(
          tester.getSize(find.byType(SDGAExpandIcon)),
          Size.square(spec.chevron),
        );
        final double content =
            spec.affixIcon +
            4 +
            tester.getSize(find.text('Code')).width +
            4 +
            spec.chevron;
        expect(tester.getSize(affix).width, content + spec.affixPadding * 2);
        _expectTextStyle(
          DefaultTextStyle.of(tester.element(find.text('Code'))).style,
          spec,
        );
      });

      testWidgets('SDGANumberInput buttons shrink with the field', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          _box(
            SDGANumberInput(
              value: 5,
              decoration: SDGAInputDecoration(size: size),
            ),
          ),
        );
        expect(
          tester.getSize(find.byType(SDGANumberInput)).height,
          spec.height,
        );
        final Finder plus = find.byIcon(SDGAIconsStroke.plusSign);
        final Finder button = find
            .ancestor(of: plus, matching: find.byType(SDGAAction))
            .first;
        // Large: 56x40 with a 24px icon; medium: 44x32 with a 20px icon.
        expect(
          tester.getSize(button),
          Size(spec.affixIcon + spec.affixPadding * 2, spec.height),
        );
        expect(tester.getSize(plus), Size.square(spec.affixIcon));
        expect(
          tester.getSize(find.byIcon(SDGAIconsStroke.minusSign)),
          Size.square(spec.affixIcon),
        );
        _expectTextStyle(_editableStyle(tester), spec);
      });

      testWidgets('SDGANumberFormField passes the size on', (tester) async {
        await pumpSDGA(
          tester,
          _box(
            SDGANumberFormField(
              initialValue: 1,
              decoration: SDGAInputDecoration(size: size),
            ),
          ),
        );
        expect(
          tester.getSize(find.byType(SDGANumberFormField)).height,
          spec.height,
        );
      });

      testWidgets('SDGADropdownInput height and text', (tester) async {
        await pumpSDGA(
          tester,
          _box(
            SDGADropdownInput<int>(
              size: size,
              value: 1,
              items: _items,
              onSelected: (_) {},
            ),
          ),
        );
        expect(
          tester.getSize(find.byType(SDGADropdownInput<int>)).height,
          spec.height,
        );
        _expectTextStyle(tester.widget<Text>(find.text('One')).style, spec);
        // The chevron is 20px in both sizes.
        expect(
          tester.getSize(find.byType(SDGAExpandIcon)),
          const Size.square(20),
        );
      });

      testWidgets('searchable SDGADropdownInput height and text', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          _box(
            SDGADropdownInput<int>(
              size: size,
              items: _items,
              onSelected: (_) {},
              onFilter: (_) => _items,
            ),
          ),
        );
        expect(
          tester.getSize(find.byType(SDGADropdownInput<int>)).height,
          spec.height,
        );
        _expectTextStyle(_editableStyle(tester), spec);
      });

      testWidgets('SDGAAutocomplete passes the size on', (tester) async {
        await pumpSDGA(
          tester,
          _box(
            SDGAAutocomplete<String>(
              decoration: SDGAInputDecoration(size: size),
              optionsBuilder: (_) => const ['Riyadh'],
            ),
          ),
        );
        expect(tester.getSize(find.byType(SDGATextField)).height, spec.height);
        _expectTextStyle(_editableStyle(tester), spec);
      });

      testWidgets('SDGAInputDatePickerFormField passes the size on', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          _box(
            SDGAInputDatePickerFormField(
              size: size,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
              fieldLabelText: 'Date',
            ),
          ),
        );
        final Rect field = tester.getRect(find.byType(SDGATextField));
        // The label and an 8px gap above the container.
        final double label = tester.getSize(find.text('Date')).height;
        expect(field.height, label + 8 + spec.height);
        _expectTextStyle(_editableStyle(tester), spec);
      });

      testWidgets('no overflow at 2x text scale, label and helper', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          _box(
            Column(
              children: [
                SDGATextField(
                  decoration: SDGAInputDecoration(
                    size: size,
                    labelText: 'Label',
                    helperText: 'Help text',
                    prefix: const SDGAInputTextAffix('SAR'),
                  ),
                ),
                SDGANumberInput(
                  value: 5,
                  decoration: SDGAInputDecoration(size: size),
                ),
                SDGADropdownInput<int>(
                  size: size,
                  value: 1,
                  items: _items,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
          mediaQuery: (data) =>
              data.copyWith(textScaler: const TextScaler.linear(2)),
        );
        expect(tester.takeException(), isNull);
        // The field grows with the text instead of clipping it.
        expect(
          tester.getSize(find.byType(SDGANumberInput)).height,
          greaterThan(spec.height),
        );
      });

      testWidgets('works under IntrinsicHeight and SliverFillRemaining', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      SDGATextField(
                        decoration: SDGAInputDecoration(
                          size: size,
                          suffix: const SDGAInputTextAffix('SAR'),
                        ),
                      ),
                      SDGANumberInput(
                        value: 1,
                        decoration: SDGAInputDecoration(size: size),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(SDGATextField).first).height,
          spec.height,
        );
      });
    });
  }

  group('filtration', () {
    testWidgets('the text range uses medium (32px) fields', (tester) async {
      await pumpSDGA(
        tester,
        _box(
          SDGAFilterSection.textRange(
            title: 'Price',
            start: '',
            end: '',
            startLabel: 'Min',
            endLabel: 'Max',
            suffixText: 'SAR',
            onStartChanged: (_) {},
            onEndChanged: (_) {},
          ),
        ),
      );
      final Finder fields = find.byType(SDGATextField);
      expect(fields, findsNWidgets(2));
      for (final Element field in fields.evaluate()) {
        final SDGATextField widget = field.widget as SDGATextField;
        expect(widget.decoration.size, SDGAInputSize.medium);
      }
      _expectTextStyle(_editableStyle(tester), _specs[SDGAInputSize.medium]!);
      // The label, an 8px gap and the 32px field.
      final double label = tester.getSize(find.text('Min')).height;
      expect(tester.getSize(fields.first).height, label + 8 + 32);
      // The dash is centered on the 32px field box.
      final Rect dash = tester.getRect(find.byIcon(SDGAIconsStroke.remove01));
      final Rect field = tester.getRect(fields.first);
      expect(dash.center.dy, field.bottom - 16);
    });

    testWidgets('the date field keeps the DGA date field size (large)', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _box(
          SDGAFilterSection.date(
            title: 'Date',
            value: null,
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
            onChanged: (_) {},
          ),
        ),
      );
      expect(tester.getSize(find.byType(SDGATextField)).height, 40);
    });
  });
}
