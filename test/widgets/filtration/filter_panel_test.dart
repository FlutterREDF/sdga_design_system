import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

const _phone = Size(390, 844);
const _desktop = Size(1280, 800);

const List<SDGAFilterOption<String>> _cities = [
  SDGAFilterOption(value: 'ruh', label: 'Riyadh', count: 22),
  SDGAFilterOption(value: 'jed', label: 'Jeddah', count: 12),
  SDGAFilterOption(value: 'mak', label: 'Makkah'),
  SDGAFilterOption(value: 'dmm', label: 'Dammam'),
  SDGAFilterOption(value: 'ahb', label: 'Abha', enabled: false),
];

/// A panel with every kind of section, driven by its own state.
class _AllSections extends StatefulWidget {
  const _AllSections({this.onApply, this.footer = true});

  final VoidCallback? onApply;
  final bool footer;

  @override
  State<_AllSections> createState() => _AllSectionsState();
}

class _AllSectionsState extends State<_AllSections> {
  Set<String> checked = {'ruh'};
  String? radio;
  String? single = 'ruh';
  Set<String> chips = {};
  RangeValues range = const RangeValues(20, 70);
  String start = '';
  String end = '';
  DateTime? date;
  DateTimeRange? dateRange;

  void clear() => setState(() {
    checked = {};
    radio = null;
    single = null;
    chips = {};
    range = const RangeValues(0, 100);
    start = '';
    end = '';
    date = null;
    dateRange = null;
  });

  @override
  Widget build(BuildContext context) {
    return SDGAFilterPanel(
      title: const Text('Filters'),
      applyLabel: widget.footer ? const Text('Apply') : null,
      onApply: widget.footer ? widget.onApply ?? () {} : null,
      clearLabel: widget.footer ? const Text('Clear') : null,
      onClear: widget.footer ? clear : null,
      sections: [
        SDGAFilterSection<String>.checkboxes(
          title: 'Checkboxes',
          summary: '(${checked.length} selections)',
          options: _cities,
          values: checked,
          onChanged: (v) => setState(() => checked = v),
          searchHintText: 'Search',
          collapsedCount: 3,
          showMoreLabel: (n) => Text('Show $n more'),
          showLessLabel: const Text('Show less'),
        ),
        SDGAFilterSection<String>.singleSelect(
          title: 'Single',
          options: _cities.take(2).toList(),
          value: single,
          onChanged: (v) => setState(() => single = v),
          toggleable: true,
        ),
        SDGAFilterSection<String>.radio(
          title: 'Radio',
          options: _cities.take(3).toList(),
          value: radio,
          onChanged: (v) => setState(() => radio = v),
        ),
        SDGAFilterSection<String>.chips(
          title: 'Chips',
          options: _cities.take(3).toList(),
          values: chips,
          onChanged: (v) => setState(() => chips = v),
        ),
        SDGAFilterSection.rangeSlider(
          title: 'Slider',
          values: range,
          min: 0,
          max: 100,
          onChanged: (v) => setState(() => range = v),
        ),
        SDGAFilterSection.textRange(
          title: 'Price',
          start: start,
          end: end,
          startLabel: 'Min',
          endLabel: 'Max',
          suffixText: 'SAR',
          onStartChanged: (v) => setState(() => start = v),
          onEndChanged: (v) => setState(() => end = v),
        ),
        SDGAFilterSection.date(
          title: 'Date',
          value: date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: (v) => setState(() => date = v),
        ),
        SDGAFilterSection.dateRange(
          title: 'Period',
          value: dateRange,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: (v) => setState(() => dateRange = v),
        ),
        SDGAFilterSection(
          title: 'Rating',
          child: SDGARatingBar(value: 3, onChanged: (_) {}),
        ),
      ],
    );
  }
}

_AllSectionsState _state(WidgetTester tester) =>
    tester.state<_AllSectionsState>(find.byType(_AllSections));

Future<void> _pumpPanel(
  WidgetTester tester, {
  Widget panel = const _AllSections(),
  Brightness brightness = Brightness.light,
  TextDirection textDirection = TextDirection.ltr,
  double height = 4000,
}) => pumpSDGA(
  tester,
  Align(
    alignment: Alignment.topCenter,
    child: SizedBox(width: 320, height: height, child: panel),
  ),
  brightness: brightness,
  textDirection: textDirection,
  surfaceSize: Size(390, height),
);

void main() {
  group('layout', () {
    testWidgets('draws a divider between sections and marks titles as '
        'headers', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpPanel(tester);
      expect(find.byType(SDGADivider), findsNWidgets(8));
      expect(
        tester.getSemantics(find.text('Radio')),
        matchesSemantics(label: 'Radio', isHeader: true),
      );
      // The summary follows the title in the secondary color.
      final RichText title = tester.widget<RichText>(
        find
            .descendant(
              of: find.byType(SDGAFilterSection<String>).first,
              matching: find.byType(RichText),
            )
            .first,
      );
      final TextSpan span =
          (title.text as TextSpan).children!.single as TextSpan;
      expect(span.text, 'Checkboxes');
      final TextSpan summary = span.children!.single as TextSpan;
      expect(summary.text, ' (1 selections)');
      expect(summary.style!.color, colorsOf(tester).texts.secondaryParagraph);
      handle.dispose();
    });

    testWidgets('has the DGA border, radius and background', (tester) async {
      await _pumpPanel(tester, brightness: Brightness.dark);
      final colors = colorsOf(tester);
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: find.byType(SDGAFilterPanel),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(decoration.color, colors.backgrounds.white);
      expect(
        decoration.border,
        Border.all(color: colors.borders.neutralPrimary),
      );
      expect(
        decoration.borderRadius,
        BorderRadius.circular(SDGANumbers.radiusSmall),
      );
      expect(decoration.boxShadow, isNull);
    });

    testWidgets('elevated adds the shadow-xl shadow', (tester) async {
      await _pumpPanel(
        tester,
        panel: const SDGAFilterPanel(elevated: true, sections: []),
        height: 200,
      );
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: find.byType(SDGAFilterPanel),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(decoration.boxShadow, SDGAShadows.shadowXL);
    });

    testWidgets('scrolls the sections and keeps the footer visible when '
        'short', (tester) async {
      await _pumpPanel(tester, height: 400);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(SDGAFilterPanel)).height, 400);
      final Rect apply = tester.getRect(find.text('Apply'));
      expect(apply.bottom, lessThanOrEqualTo(400));
      await tester.drag(find.text('Single'), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.text('Apply'), findsOneWidget);
      expect(tester.getRect(find.text('Apply')), apply);
    });

    testWidgets('takes its content height in an unbounded parent', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const SingleChildScrollView(child: _AllSections()),
        surfaceSize: _phone,
      );
      expect(tester.takeException(), isNull);
      final double height = tester.getSize(find.byType(SDGAFilterPanel)).height;
      expect(height, greaterThan(844));
      expect(height, lessThan(10000));
    });

    testWidgets('answers intrinsic size queries', (tester) async {
      await pumpSDGA(
        tester,
        CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: IntrinsicHeight(
                  child: SDGAFilterPanel(
                    applyLabel: const Text('Apply'),
                    onApply: () {},
                    sections: [
                      SDGAFilterSection<String>.chips(
                        title: 'Chips',
                        options: _cities,
                        values: const {},
                        onChanged: (_) {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        surfaceSize: _phone,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('shrinks footer buttons whose label is wider than the panel', (
      tester,
    ) async {
      await _pumpPanel(
        tester,
        height: 300,
        panel: SDGAFilterPanel(
          applyLabel: const Text('Apply all the selected filters now'),
          onApply: () {},
          clearLabel: const Text('Clear'),
          onClear: () {},
          sections: const [],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.widgetWithText(SDGAButton, 'Clear')).width,
        lessThan(320),
      );
    });

    testWidgets('has no footer without button labels', (tester) async {
      await _pumpPanel(tester, panel: const _AllSections(footer: false));
      expect(find.byType(SDGAButton), findsNWidgets(3)); // Show more + dates.
    });

    for (final c in SDGATestConfig.all) {
      testWidgets('lays out at 2x text in a phone sheet width [$c]', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          const SingleChildScrollView(child: _AllSections()),
          brightness: c.brightness,
          textDirection: c.textDirection,
          surfaceSize: const Size(320, 844),
          mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('sections', () {
    testWidgets('checkboxes toggle values and skip disabled options', (
      tester,
    ) async {
      await _pumpPanel(tester);
      await tester.tap(find.text('Jeddah (12)').first);
      await tester.pump();
      expect(_state(tester).checked, {'ruh', 'jed'});
      await tester.tap(find.text('Riyadh (22)').first);
      await tester.pump();
      expect(_state(tester).checked, {'jed'});
    });

    testWidgets('checkboxes collapse after collapsedCount and expand', (
      tester,
    ) async {
      await _pumpPanel(tester);
      final Finder checkboxes = find.descendant(
        of: find.byType(SDGAFilterSection<String>).first,
        matching: find.byType(SDGACheckbox),
      );
      expect(checkboxes, findsNWidgets(3));
      expect(find.text('Show 2 more'), findsOneWidget);
      await tester.tap(find.text('Show 2 more'));
      await tester.pump();
      expect(checkboxes, findsNWidgets(5));
      expect(find.text('Show less'), findsOneWidget);
      await tester.tap(find.text('Show less'));
      await tester.pump();
      expect(checkboxes, findsNWidgets(3));
    });

    testWidgets('the search field filters the checkboxes', (tester) async {
      await _pumpPanel(tester);
      await tester.enterText(find.byType(SDGATextField).first, 'dam');
      await tester.pump();
      final Finder checkboxes = find.descendant(
        of: find.byType(SDGAFilterSection<String>).first,
        matching: find.byType(SDGACheckbox),
      );
      expect(checkboxes, findsOneWidget);
      expect(find.text('Show 2 more'), findsNothing);
    });

    testWidgets('a disabled checkbox option cannot be checked', (tester) async {
      await _pumpPanel(tester);
      await tester.tap(find.text('Show 2 more'));
      await tester.pump();
      await tester.tap(find.text('Abha'));
      await tester.pump();
      expect(_state(tester).checked, {'ruh'});
    });

    testWidgets('option counts use the secondary color', (tester) async {
      await _pumpPanel(tester);
      final Finder jeddah = find.descendant(
        of: find.byType(SDGACheckbox),
        matching: find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText() == 'Jeddah (12)',
        ),
      );
      expect(jeddah, findsOneWidget);
      final span = tester.widget<RichText>(jeddah).text as TextSpan;
      final count = (span.children!.single as TextSpan).children!.single;
      expect(
        (count as TextSpan).style!.color,
        colorsOf(tester).texts.secondaryParagraph,
      );
    });

    testWidgets('single select marks the selected item and toggles', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpPanel(tester);
      final Finder section = find.byType(SDGAFilterSection<String>).at(1);
      expect(
        find.descendant(
          of: section,
          matching: find.byIcon(SDGAIconsStroke.tick02),
        ),
        findsOneWidget,
      );
      final Finder jeddah = find.descendant(
        of: section,
        matching: find.byType(SDGAListTile),
      );
      expect(
        tester.getSemantics(jeddah.at(1)),
        matchesSemantics(
          label: 'Jeddah (12)',
          hasCheckedState: true,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await tester.tap(jeddah.at(1));
      await tester.pump();
      expect(_state(tester).single, 'jed');
      await tester.tap(jeddah.at(1));
      await tester.pump();
      expect(_state(tester).single, isNull);
      handle.dispose();
    });

    testWidgets('radio buttons pick one value', (tester) async {
      await _pumpPanel(tester);
      final Finder section = find.byType(SDGAFilterSection<String>).at(2);
      await tester.tap(
        find.descendant(of: section, matching: find.text('Makkah')),
      );
      await tester.pump();
      expect(_state(tester).radio, 'mak');
    });

    testWidgets('chips toggle and swap their trailing icon', (tester) async {
      await _pumpPanel(tester);
      final Finder section = find.byType(SDGAFilterSection<String>).at(3);
      Finder icon(IconData data) =>
          find.descendant(of: section, matching: find.byIcon(data));
      expect(icon(SDGAIconsStroke.add01), findsNWidgets(3));
      await tester.tap(
        find.descendant(of: section, matching: find.byType(SDGAChip)).first,
      );
      await tester.pump();
      expect(_state(tester).chips, {'ruh'});
      expect(icon(SDGAIconsStroke.cancel01), findsOneWidget);
      expect(icon(SDGAIconsStroke.add01), findsNWidgets(2));
      final SDGAChip chip = tester.widget(
        find.descendant(of: section, matching: find.byType(SDGAChip)).first,
      );
      expect(chip.selected, isTrue);
      expect(chip.size, SDGAWidgetSize.medium);
    });

    testWidgets('the range slider is a medium SDGARangeSlider', (tester) async {
      await _pumpPanel(tester);
      final SDGARangeSlider slider = tester.widget(
        find.byType(SDGARangeSlider),
      );
      expect(slider.size, SDGAWidgetSize.medium);
      expect(slider.values, const RangeValues(20, 70));
    });

    testWidgets('the range slider values are announced with the title', (
      tester,
    ) async {
      await _pumpPanel(tester);
      final SDGARangeSlider slider = tester.widget(
        find.byType(SDGARangeSlider),
      );
      // The default formatter shows 0 decimals for a 0-100 range.
      expect(slider.semanticFormatterCallback!(20), 'Slider: 20');
    });

    testWidgets('the text range converts Arabic and Persian digits', (
      tester,
    ) async {
      await _pumpPanel(tester);
      final Finder min = find.ancestor(
        of: find.text('Min'),
        matching: find.byType(SDGATextField),
      );
      await tester.enterText(min, '١٢٫٥');
      await tester.pump();
      expect(_state(tester).start, '12.5');
      await tester.enterText(min, '۳۰');
      await tester.pump();
      expect(_state(tester).start, '30');
    });

    testWidgets('the text range reports edits and follows the parent', (
      tester,
    ) async {
      await _pumpPanel(tester);
      final Finder min = find.ancestor(
        of: find.text('Min'),
        matching: find.byType(SDGATextField),
      );
      await tester.enterText(min, '100');
      await tester.pump();
      expect(_state(tester).start, '100');
      expect(find.text('SAR'), findsNWidgets(2));
      final Finder minText = find.descendant(
        of: min,
        matching: find.byType(EditableText),
      );
      expect(tester.widget<EditableText>(minText).controller.text, '100');
      _state(tester).clear();
      await tester.pump();
      expect(tester.widget<EditableText>(minText).controller.text, isEmpty);
    });

    testWidgets('the text range shows a prefix at the start of both fields', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SingleChildScrollView(
          child: SDGAFilterSection.textRange(
            title: 'Fee',
            start: '',
            end: '',
            startLabel: 'Min',
            endLabel: 'Max',
            prefixText: '#',
            onStartChanged: (_) {},
            onEndChanged: (_) {},
          ),
        ),
      );
      expect(find.text('#'), findsNWidgets(2));
      final Finder min = find.ancestor(
        of: find.text('Min'),
        matching: find.byType(SDGATextField),
      );
      final Finder prefix = find.descendant(of: min, matching: find.text('#'));
      final Finder input = find.descendant(
        of: min,
        matching: find.byType(EditableText),
      );
      expect(
        tester.getCenter(prefix).dx,
        lessThan(tester.getTopLeft(input).dx),
      );
    });

    testWidgets('the date field opens the date picker', (tester) async {
      await _pumpPanel(tester);
      final Finder dateSection = find.byType(SDGAFilterSection<dynamic>).at(2);
      await tester.tap(
        find.descendant(of: dateSection, matching: find.byType(SDGAButton)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SDGADatePickerDialog), findsOneWidget);
      // Pick the 15th of the shown month and confirm.
      await tester.tap(find.text('15'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      final DateTime? date = _state(tester).date;
      expect(date?.day, 15);
      expect(
        find.text(
          const SDGAGregorianCalendarDelegate().formatCompactDate(
            date!,
            MaterialLocalizations.of(tester.element(dateSection)),
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the date range field opens the range picker', (tester) async {
      await _pumpPanel(tester);
      final Finder section = find.byType(SDGAFilterSection<dynamic>).at(3);
      await tester.tap(
        find.descendant(of: section, matching: find.byType(SDGATextField)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SDGADateRangePickerDialog), findsOneWidget);
    });

    testWidgets('footer buttons call back', (tester) async {
      int applied = 0;
      await _pumpPanel(tester, panel: _AllSections(onApply: () => applied++));
      await tester.tap(find.text('Apply'));
      expect(applied, 1);
      await tester.tap(find.text('Clear'));
      await tester.pump();
      expect(_state(tester).checked, isEmpty);
      expect(_state(tester).single, isNull);
    });
  });

  group('showSDGAFilterPanel', () {
    Future<void> pumpTrigger(
      WidgetTester tester, {
      required Size size,
      SDGAFilterPlacement placement = SDGAFilterPlacement.start,
      TextDirection textDirection = TextDirection.ltr,
      Alignment alignment = Alignment.topCenter,
    }) async {
      Set<String> draft = {};
      await pumpSDGA(
        tester,
        Align(
          alignment: alignment,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Builder(
              builder: (buttonContext) => SDGAFilterButton(
                label: const Text('Filter'),
                onPressed: () => showSDGAFilterPanel<String>(
                  context: buttonContext,
                  placement: placement,
                  builder: (context, setState) => SDGAFilterPanel(
                    title: const Text('Filters'),
                    sections: [
                      SDGAFilterSection<String>.chips(
                        title: 'Chips',
                        options: _cities,
                        values: draft,
                        onChanged: (v) => setState(() => draft = v),
                      ),
                    ],
                    applyLabel: Text('Apply (${draft.length})'),
                    onApply: () => Navigator.pop(context, 'applied'),
                  ),
                ),
              ),
            ),
          ),
        ),
        surfaceSize: size,
        textDirection: textDirection,
      );
    }

    testWidgets('uses a bottom sheet on phones', (tester) async {
      await pumpTrigger(tester, size: _phone);
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      expect(find.byType(SDGAModal), findsOneWidget);
      expect(find.text('Filters'), findsOneWidget);
      // The route rebuilds through the StatefulBuilder.
      await tester.tap(find.text('Riyadh (22)'));
      await tester.pump();
      expect(find.text('Apply (1)'), findsOneWidget);
      // The footer is at the bottom of the screen.
      expect(tester.getRect(find.text('Apply (1)')).bottom, greaterThan(780));
      await tester.tap(find.text('Apply (1)'));
      await tester.pumpAndSettle();
      expect(find.byType(SDGAFilterPanel), findsNothing);
    });

    for (final c in SDGATestConfig.all) {
      for (final sheet in [true, false]) {
        testWidgets('shows every section with semantics on '
            '[${sheet ? 'sheet' : 'anchored'} $c]', (tester) async {
          final handle = tester.ensureSemantics();
          await pumpSDGA(
            tester,
            Builder(
              builder: (context) => SDGAButton(
                onPressed: () => showSDGAFilterPanel<void>(
                  context: context,
                  asBottomSheet: sheet,
                  builder: (context, setState) => const _AllSections(),
                ),
                child: const Text('Open'),
              ),
            ),
            brightness: c.brightness,
            textDirection: c.textDirection,
            surfaceSize: sheet ? _phone : _desktop,
          );
          await tester.tap(find.text('Open'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final Rect apply = tester.getRect(find.text('Apply'));
          expect(
            apply.bottom,
            lessThanOrEqualTo(sheet ? _phone.height : _desktop.height),
          );
          // The sections scroll under a fixed footer.
          await tester.drag(find.text('Single'), const Offset(0, -300));
          await tester.pumpAndSettle();
          expect(tester.getRect(find.text('Apply')), apply);
          expect(tester.takeException(), isNull);
          handle.dispose();
        });
      }
    }

    testWidgets('anchors an elevated panel to the button on desktop', (
      tester,
    ) async {
      await pumpTrigger(tester, size: _desktop);
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      expect(find.byType(SDGAModal), findsNothing);
      final Rect button = tester.getRect(find.byType(SDGAFilterButton));
      final Rect panel = tester.getRect(find.byType(SDGAFilterPanel));
      expect(panel.width, 320);
      expect(panel.top, button.bottom + SDGANumbers.spacingMD);
      expect(panel.left, button.left);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(SDGAFilterPanel), findsNothing);
    });

    testWidgets('the anchored panel is a named route for screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpTrigger(tester, size: _desktop);
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.label == 'Filters' &&
              node.hasFlag(SemanticsFlag.scopesRoute) &&
              node.hasFlag(SemanticsFlag.namesRoute),
        ),
        findsOne,
      );
      handle.dispose();
    });

    testWidgets('a bottom sheet without a title is named for screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        Builder(
          builder: (context) => SDGAButton(
            onPressed: () => showSDGAFilterPanel<void>(
              context: context,
              builder: (context, setState) =>
                  const SDGAFilterPanel(sections: [Text('Body')]),
            ),
            child: const Text('Open'),
          ),
        ),
        surfaceSize: _phone,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(SDGAModal), findsOneWidget);
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.label == 'Filters' &&
              node.hasFlag(SemanticsFlag.scopesRoute) &&
              node.hasFlag(SemanticsFlag.namesRoute),
        ),
        findsOne,
      );
      handle.dispose();
    });

    testWidgets('a bottom sheet with a title is not named twice', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpTrigger(tester, size: _phone);
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.label == 'Filters' && node.hasFlag(SemanticsFlag.namesRoute),
        ),
        findsNothing,
      );
      expect(find.text('Filters'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('falls back to the bottom sheet without a box to anchor to', (
      tester,
    ) async {
      late BuildContext sliverContext;
      await pumpSDGA(
        tester,
        CustomScrollView(
          slivers: [
            Builder(
              builder: (context) {
                sliverContext = context;
                return const SliverToBoxAdapter(child: Text('Content'));
              },
            ),
          ],
        ),
        surfaceSize: _desktop,
      );
      expect(sliverContext.findRenderObject(), isNot(isA<RenderBox>()));
      showSDGAFilterPanel<void>(
        context: sliverContext,
        asBottomSheet: false,
        builder: (context, setState) =>
            const SDGAFilterPanel(sections: [Text('Body')]),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(SDGAModal), findsOneWidget);
      expect(find.text('Body'), findsOneWidget);
    });

    testWidgets('closes when tapping outside', (tester) async {
      await pumpTrigger(tester, size: _desktop);
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(1200, 700));
      await tester.pumpAndSettle();
      expect(find.byType(SDGAFilterPanel), findsNothing);
    });

    testWidgets('start placement follows RTL, end placement is opposite', (
      tester,
    ) async {
      await pumpTrigger(
        tester,
        size: _desktop,
        textDirection: TextDirection.rtl,
      );
      await tester.tap(find.byType(SDGAFilterButton));
      await tester.pumpAndSettle();
      Rect button = tester.getRect(find.byType(SDGAFilterButton));
      Rect panel = tester.getRect(find.byType(SDGAFilterPanel));
      expect(panel.right, button.right);
      Navigator.pop(tester.element(find.byType(SDGAFilterPanel)));
      await tester.pumpAndSettle();

      await pumpTrigger(
        tester,
        size: _desktop,
        placement: SDGAFilterPlacement.end,
      );
      await tester.tap(find.byType(SDGAFilterButton));
      await tester.pumpAndSettle();
      button = tester.getRect(find.byType(SDGAFilterButton));
      panel = tester.getRect(find.byType(SDGAFilterPanel));
      expect(panel.right, button.right);
    });

    testWidgets('opens above the button when there is more room there', (
      tester,
    ) async {
      await pumpTrigger(
        tester,
        size: _desktop,
        alignment: Alignment.bottomCenter,
        placement: SDGAFilterPlacement.center,
      );
      await tester.tap(find.byType(SDGAFilterButton));
      await tester.pumpAndSettle();
      final Rect button = tester.getRect(find.byType(SDGAFilterButton));
      final Rect panel = tester.getRect(find.byType(SDGAFilterPanel));
      expect(panel.bottom, button.top - SDGANumbers.spacingMD);
      expect(panel.center.dx, closeTo(button.center.dx, 0.01));
    });

    group('follows its button', () {
      /// A filter button moved by [offset] and removed when [shown] is false.
      /// The panel's results are added to [result].
      Future<void> pumpMovable(
        WidgetTester tester, {
        required ValueNotifier<double> offset,
        ValueNotifier<bool>? shown,
        bool? asBottomSheet,
        required List<Object?> result,
      }) async {
        await pumpSDGA(
          tester,
          ListenableBuilder(
            listenable: Listenable.merge([offset, shown]),
            builder: (context, _) => Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: 40, left: offset.value),
                child: (shown?.value ?? true)
                    ? Builder(
                        builder: (buttonContext) => SDGAFilterButton(
                          label: const Text('Filter'),
                          onPressed: () async {
                            result.add(
                              await showSDGAFilterPanel<String>(
                                context: buttonContext,
                                asBottomSheet: asBottomSheet,
                                builder: (context, setState) =>
                                    const SDGAFilterPanel(
                                      sections: [Text('Body')],
                                    ),
                              ),
                            );
                          },
                        ),
                      )
                    : const SizedBox(width: 100, height: 40),
              ),
            ),
          ),
          surfaceSize: _desktop,
        );
        await tester.tap(find.text('Filter'));
        await tester.pumpAndSettle();
      }

      void expectAnchored(WidgetTester tester) {
        final Rect button = tester.getRect(find.byType(SDGAFilterButton));
        final Rect panel = tester.getRect(find.byType(SDGAFilterPanel));
        expect(panel.left, button.left);
        expect(panel.top, button.bottom + SDGANumbers.spacingMD);
      }

      testWidgets('repositions after the window is resized', (tester) async {
        final offset = ValueNotifier<double>(0);
        addTearDown(offset.dispose);
        await pumpMovable(tester, offset: offset, result: []);
        expectAnchored(tester);
        final double before = tester.getRect(find.byType(SDGAFilterPanel)).left;

        // The button is centred, so it moves with the window width.
        tester.view.physicalSize = const Size(1000, 700);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expectAnchored(tester);
        expect(tester.getRect(find.byType(SDGAFilterPanel)).left, before - 140);
      });

      testWidgets('repositions when the page lays out again', (tester) async {
        final offset = ValueNotifier<double>(0);
        addTearDown(offset.dispose);
        await pumpMovable(tester, offset: offset, result: []);
        offset.value = 200;
        await tester.pumpAndSettle();
        expectAnchored(tester);
      });

      testWidgets('closes when the window gets too narrow for it', (
        tester,
      ) async {
        final offset = ValueNotifier<double>(0);
        addTearDown(offset.dispose);
        final List<Object?> result = [];
        await pumpMovable(tester, offset: offset, result: result);
        tester.view.physicalSize = const Size(599, 800);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(SDGAFilterPanel), findsNothing);
        // It completes as if dismissed by tapping outside.
        expect(result, [null]);
      });

      testWidgets('stays anchored when narrow if asBottomSheet is false', (
        tester,
      ) async {
        final offset = ValueNotifier<double>(0);
        addTearDown(offset.dispose);
        await pumpMovable(
          tester,
          offset: offset,
          asBottomSheet: false,
          result: [],
        );
        tester.view.physicalSize = const Size(500, 800);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(SDGAFilterPanel), findsOneWidget);
        expectAnchored(tester);
      });

      testWidgets('closes when its button is removed', (tester) async {
        final offset = ValueNotifier<double>(0);
        final shown = ValueNotifier<bool>(true);
        addTearDown(offset.dispose);
        addTearDown(shown.dispose);
        final List<Object?> result = [];
        await pumpMovable(tester, offset: offset, shown: shown, result: result);
        shown.value = false;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(SDGAFilterPanel), findsNothing);
        expect(result, [null]);
      });

      testWidgets('closes under a route opened from the panel', (tester) async {
        final offset = ValueNotifier<double>(0);
        addTearDown(offset.dispose);
        final List<Object?> result = [];
        await pumpMovable(tester, offset: offset, result: result);
        showSDGADialog<void>(
          context: tester.element(find.text('Body')),
          builder: (context) => const Text('Dialog'),
        );
        await tester.pumpAndSettle();
        tester.view.physicalSize = const Size(500, 800);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(SDGAFilterPanel), findsNothing);
        expect(find.text('Dialog'), findsOneWidget);
        expect(result, [null]);
      });
    });

    testWidgets('skips the fade when animations are disabled', (tester) async {
      await pumpSDGA(
        tester,
        Builder(
          builder: (context) => SDGAButton(
            onPressed: () => showSDGAFilterPanel<void>(
              context: context,
              asBottomSheet: false,
              builder: (context, setState) =>
                  const SDGAFilterPanel(sections: []),
            ),
            child: const Text('Open'),
          ),
        ),
        surfaceSize: _desktop,
        mediaQuery: (m) => m.copyWith(disableAnimations: true),
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
      expect(
        find.ancestor(
          of: find.byType(SDGAFilterPanel),
          matching: find.byType(FadeTransition),
        ),
        findsNothing,
      );
    });
  });

  group('SDGAFilterButton', () {
    testWidgets('shows the active count and the filter icon', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        Center(
          child: SDGAFilterButton(
            label: const Text('Filter'),
            activeCount: 3,
            onPressed: () {},
          ),
        ),
      );
      expect(find.text(' (3)'), findsOneWidget);
      expect(find.byIcon(SDGAIconsStroke.filter), findsOneWidget);
      expect(find.byIcon(SDGAIconsStroke.arrowDown01), findsOneWidget);
      final SemanticsData data = tester
          .getSemantics(find.text('Filter'))
          .getSemanticsData();
      expect(data.label, 'Filter\n (3)');
      expect(data.hasFlag(SemanticsFlag.isLiveRegion), isTrue);
      expect(data.hasFlag(SemanticsFlag.isButton), isTrue);
      handle.dispose();
    });

    testWidgets('hides a zero count and formats the count for the locale', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        Center(
          child: SDGAFilterButton(
            label: const Text('تصفية'),
            activeCount: 0,
            onPressed: () {},
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      expect(find.textContaining('('), findsNothing);
      await pumpSDGA(
        tester,
        Center(
          child: SDGAFilterButton(
            label: const Text('تصفية'),
            activeCount: 3,
            onPressed: () {},
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      final String three = MaterialLocalizations.of(
        tester.element(find.byType(SDGAFilterButton)),
      ).formatDecimal(3);
      expect(find.text(' ($three)'), findsOneWidget);
    });
  });

  group('SDGAFilterBar', () {
    testWidgets('shows applied filters as removable selected chips', (
      tester,
    ) async {
      final List<String> applied = ['Riyadh', 'Jeddah'];
      await pumpSDGA(
        tester,
        StatefulBuilder(
          builder: (context, setState) => SDGAFilterBar(
            button: SDGAFilterButton(
              label: const Text('Filter'),
              activeCount: applied.length,
              onPressed: () {},
            ),
            appliedFilters: [
              for (final city in applied)
                SDGAAppliedFilter(
                  key: ValueKey(city),
                  label: Text(city),
                  deleteButtonTooltipMessage: 'Remove $city',
                  onDeleted: () => setState(() => applied.remove(city)),
                ),
            ],
          ),
        ),
      );
      final SDGAChip chip = tester.widget(find.byType(SDGAChip).first);
      expect(chip.selected, isTrue);
      expect(chip.rounded, isFalse);
      expect(chip.size, SDGAWidgetSize.large);
      expect(
        tester.getTopLeft(find.byType(SDGAChip).first).dy -
            tester.getBottomLeft(find.byType(SDGAFilterButton)).dy,
        SDGANumbers.spacingXL,
      );
      await tester.tap(find.bySemanticsLabel('Remove Riyadh'));
      await tester.pump();
      expect(applied, ['Jeddah']);
      expect(find.text(' (1)'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Remove Jeddah'));
      await tester.pump();
      expect(find.byType(SDGAChip), findsNothing);
      expect(find.byType(Wrap), findsNothing);
    });

    testWidgets('placement aligns the button and the chips', (tester) async {
      await pumpSDGA(
        tester,
        SizedBox(
          width: 390,
          child: SDGAFilterBar(
            placement: SDGAFilterPlacement.end,
            button: SDGAFilterButton(
              label: const Text('Filter'),
              onPressed: () {},
            ),
            appliedFilters: [
              SDGAAppliedFilter(label: const Text('Riyadh'), onDeleted: () {}),
            ],
          ),
        ),
        surfaceSize: _phone,
      );
      expect(tester.getTopRight(find.byType(SDGAFilterButton)).dx, 390);
      expect(tester.getTopRight(find.byType(SDGAChip)).dx, 390);
    });
    testWidgets('resultCount shows the total below the chips as a live '
        'region, formatted, and hides when null', (tester) async {
      final handle = tester.ensureSemantics();
      Widget bar(int? count) => SDGAFilterBar(
        button: SDGAFilterButton(label: const Text('Filter'), onPressed: () {}),
        appliedFilters: [
          SDGAAppliedFilter(label: const Text('Riyadh'), onDeleted: () {}),
        ],
        resultCount: count,
      );
      await pumpSDGA(tester, bar(1250));
      expect(find.text('1,250 results'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('1,250 results')).dy -
            tester.getBottomLeft(find.byType(SDGAChip)).dy,
        SDGANumbers.spacingXL,
      );
      expect(
        tester.getSemantics(find.text('1,250 results')),
        containsSemantics(label: '1,250 results', isLiveRegion: true),
      );
      await pumpSDGA(tester, bar(0));
      expect(find.text('No results'), findsOneWidget);
      await pumpSDGA(tester, bar(null));
      expect(find.textContaining('result'), findsNothing);
      await pumpSDGA(tester, bar(3), locale: const Locale('ar'));
      expect(find.text('3 نتائج'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('resultRange shows the page as a live region', (tester) async {
      final handle = tester.ensureSemantics();
      Widget bar(({int first, int last, int total})? range) => SDGAFilterBar(
        button: SDGAFilterButton(label: const Text('Filter'), onPressed: () {}),
        resultRange: range,
      );
      await pumpSDGA(tester, bar((first: 1, last: 20, total: 1250)));
      expect(find.text('Showing 1–20 of 1,250'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Showing 1–20 of 1,250')),
        containsSemantics(isLiveRegion: true),
      );
      await pumpSDGA(tester, bar((first: 0, last: 0, total: 0)));
      expect(find.text('No results'), findsOneWidget);
      await pumpSDGA(
        tester,
        bar((first: 21, last: 40, total: 120)),
        locale: const Locale('ar'),
      );
      expect(find.text('عرض 21–40 من 120'), findsOneWidget);
      handle.dispose();
    });
  });

  group('SDGAFilterSection.dateFromTo', () {
    testWidgets('two labelled fields, either may be empty, and each picker '
        'stops at the other date', (tester) async {
      DateTime? picked;
      await pumpSDGA(
        tester,
        SDGAFilterSection.dateFromTo(
          title: 'Date',
          start: null,
          end: DateTime(2026, 3, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onStartChanged: (v) => picked = v,
          onEndChanged: (_) {},
        ),
        surfaceSize: _phone,
      );
      expect(find.text('Start Date'), findsOneWidget);
      expect(find.text('End Date'), findsOneWidget);
      expect(find.text('15/03/2026'), findsOneWidget);
      // Stacked, the start above the end.
      expect(
        tester.getTopLeft(find.text('Start Date')).dy,
        lessThan(tester.getTopLeft(find.text('End Date')).dy),
      );
      await tester.tap(find.byType(SDGATextField).first);
      await tester.pumpAndSettle();
      final SDGADatePickerDialog dialog = tester.widget(
        find.byType(SDGADatePickerDialog),
      );
      expect(dialog.lastDate, DateTime(2026, 3, 15));
      expect(dialog.firstDate, DateTime(2020));
      expect(picked, isNull);
    });
  });

  group('SDGAFilterPanel resultCount', () {
    testWidgets('the default apply label shows the count', (tester) async {
      await pumpSDGA(
        tester,
        SDGAFilterPanel(sections: const [], onApply: () {}, resultCount: 1250),
      );
      expect(find.text('Show results (1,250)'), findsOneWidget);
    });

    testWidgets('applyLabel wins over the count', (tester) async {
      await pumpSDGA(
        tester,
        SDGAFilterPanel(
          sections: const [],
          applyLabel: const Text('Apply'),
          onApply: () {},
          resultCount: 12,
        ),
      );
      expect(find.text('Apply'), findsOneWidget);
      expect(find.textContaining('12'), findsNothing);
    });
  });
}
