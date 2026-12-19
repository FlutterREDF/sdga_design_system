import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

final Finder _toast = find.byType(SDGANotificationToast);
final Finder _featured = find.byType(SDGAFeaturedIcon);
final Finder _close = find.widgetWithIcon(SDGAButton, SDGAIconsStroke.cancel01);

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(of: _toast, matching: find.byType(DecoratedBox))
                  .first,
            )
            .decoration
        as BoxDecoration;

Color? _textColor(WidgetTester tester, String text) => tester
    .widget<RichText>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style
    ?.color;

List<Widget> _actions() => [
  SDGAButton(
    style: SDGAButtonStyle.subtle,
    size: SDGAWidgetSize.small,
    onPressed: () {},
    child: const Text('One'),
  ),
  SDGAButton(
    style: SDGAButtonStyle.subtle,
    size: SDGAWidgetSize.small,
    onPressed: () {},
    child: const Text('Two'),
  ),
];

Widget _toastWidget({
  SDGAAlertType type = SDGAAlertType.info,
  bool? compact,
  bool helper = true,
  bool actions = true,
  bool dismiss = true,
}) => SDGANotificationToast(
  type: type,
  compact: compact,
  icon: const Icon(SDGAIconsStroke.informationCircle),
  title: const Text('Title'),
  helperText: helper ? const Text('Helper') : null,
  onDismissPressed: dismiss ? () {} : null,
  actions: actions ? _actions() : null,
);

Future<void> _pump(
  WidgetTester tester,
  Widget toast, {
  Brightness brightness = Brightness.light,
  TextDirection? textDirection,
  Size surfaceSize = const Size(1280, 800),
  MediaQueryData Function(MediaQueryData)? mediaQuery,
}) => pumpSDGA(
  tester,
  Align(
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: surfaceSize.width < 600 ? surfaceSize.width - 32 : 484,
      child: toast,
    ),
  ),
  brightness: brightness,
  textDirection: textDirection,
  surfaceSize: surfaceSize,
  mediaQuery: mediaQuery,
);

const Map<TextDirection, String> _closeLabels = {
  TextDirection.ltr: 'Close',
  TextDirection.rtl: 'إغلاق',
};

void main() {
  group('desktop layout', () {
    testWidgets('matches the Figma measurements', (tester) async {
      await _pump(tester, _toastWidget());
      final toast = tester.getRect(_toast);
      final icon = tester.getRect(_featured);
      final title = tester.getRect(find.text('Title'));
      final helper = tester.getRect(find.text('Helper'));
      final close = tester.getRect(_close);
      final one = tester.getRect(find.widgetWithText(SDGAButton, 'One'));
      final two = tester.getRect(find.widgetWithText(SDGAButton, 'Two'));

      // Featured icon: Medium (40).
      expect(icon.size, const Size.square(40));
      // Padding: 16 vertical, 24 horizontal.
      expect(icon.left - toast.left, 24);
      expect(icon.top - toast.top, 16);
      expect(toast.right - close.right, 24);
      // 12 between the icon and the text, and between the text and close.
      expect(title.left - icon.right, 12);
      expect(close.left - helper.right, 12);
      expect(close.size, const Size.square(32));
      // 4 between the title and the helper text.
      expect(helper.top - title.bottom, 4);
      // Actions: 16 below the body, inset 40 from the content's start,
      // 8 apart, 32 high (Figma's Medium button is SDGAWidgetSize.small).
      expect(one.top - helper.bottom, 16);
      expect(one.left - toast.left, 24 + 40);
      expect(two.left - one.right, 8);
      expect(one.height, 32);
      expect(toast.bottom - one.bottom, 16);
      // Figma: 16 + 68 + 16 + 32 + 16 = 148 with two helper lines; one line
      // here.
      expect(toast.height, 16 + 24 + 4 + 20 + 16 + 32 + 16);
    });

    testWidgets('mirrors in RTL', (tester) async {
      await _pump(tester, _toastWidget(), textDirection: TextDirection.rtl);
      final toast = tester.getRect(_toast);
      final icon = tester.getRect(_featured);
      final close = tester.getRect(_close);
      final one = tester.getRect(find.widgetWithText(SDGAButton, 'One'));
      final two = tester.getRect(find.widgetWithText(SDGAButton, 'Two'));
      expect(toast.right - icon.right, 24);
      expect(close.left - toast.left, 24);
      expect(toast.right - one.right, 24 + 40);
      expect(one.left - two.right, 8);
      final border = _decoration(tester).border! as BorderDirectional;
      expect(border.start.width, 8);
    });

    testWidgets('centres the icon on a title without helper text', (
      tester,
    ) async {
      await _pump(tester, _toastWidget(helper: false, actions: false));
      expect(
        tester.getCenter(_featured).dy,
        tester.getCenter(find.text('Title')).dy,
      );
    });

    testWidgets('wraps actions that do not fit', (tester) async {
      await _pump(
        tester,
        SDGANotificationToast(
          compact: false,
          icon: const Icon(SDGAIconsStroke.informationCircle),
          title: const Text('Title'),
          actions: [
            for (int i = 0; i < 6; i++)
              SDGAButton(
                style: SDGAButtonStyle.subtle,
                size: SDGAWidgetSize.medium,
                onPressed: () {},
                child: Text('Action number $i'),
              ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      final first = tester.getRect(find.text('Action number 0'));
      final last = tester.getRect(find.text('Action number 5'));
      expect(last.top, greaterThan(first.bottom));
    });

    testWidgets('omits the close button and actions when not given', (
      tester,
    ) async {
      await _pump(tester, _toastWidget(dismiss: false, actions: false));
      expect(find.byType(SDGAButton), findsNothing);
    });
  });

  group('compact layout', () {
    testWidgets('is used below 600px wide', (tester) async {
      await _pump(tester, _toastWidget(), surfaceSize: const Size(390, 844));
      final toast = tester.getRect(_toast);
      final icon = tester.getRect(_featured);
      final close = tester.getRect(_close);
      final title = tester.getRect(find.text('Title'));
      final helper = tester.getRect(find.text('Helper'));
      final one = tester.getRect(find.widgetWithText(SDGAButton, 'One'));
      final two = tester.getRect(find.widgetWithText(SDGAButton, 'Two'));

      // Padding: 16 all round.
      expect(icon.topLeft - toast.topLeft, const Offset(16, 16));
      expect(toast.right - close.right, 16);
      // Icon and close share a row, centred on each other.
      expect(close.center.dy, icon.center.dy);
      // Text below the icon row, full width.
      expect(title.top - icon.bottom, 16);
      expect(title.left - toast.left, 16);
      expect(helper.top - title.bottom, 4);
      // Actions: stacked, full width, 8 apart.
      expect(one.top - helper.bottom, 16);
      expect(one.left - toast.left, 16);
      expect(toast.right - one.right, 16);
      expect(two.top - one.bottom, 8);
      expect(two.width, one.width);
      expect(toast.bottom - two.bottom, 16);
      // The coloured line runs along the top.
      final border = _decoration(tester).border! as Border;
      expect(border.top.width, 8);
      expect(border.left, BorderSide.none);
    });

    testWidgets('mirrors in RTL', (tester) async {
      await _pump(
        tester,
        _toastWidget(),
        surfaceSize: const Size(390, 844),
        textDirection: TextDirection.rtl,
      );
      final toast = tester.getRect(_toast);
      expect(toast.right - tester.getRect(_featured).right, 16);
      expect(tester.getRect(_close).left - toast.left, 16);
      expect(toast.right - tester.getRect(find.text('Title')).right, 16);
    });

    testWidgets('can be forced on a wide screen and off on a narrow one', (
      tester,
    ) async {
      await _pump(tester, _toastWidget(compact: true));
      expect(_decoration(tester).border, isA<Border>());
      await _pump(
        tester,
        _toastWidget(compact: false),
        surfaceSize: const Size(390, 844),
      );
      expect(_decoration(tester).border, isA<BorderDirectional>());
    });
  });

  group('colours', () {
    for (final brightness in Brightness.values) {
      testWidgets('follow the Figma tokens (${brightness.name})', (
        tester,
      ) async {
        await _pump(tester, _toastWidget(), brightness: brightness);
        final colors = colorsOf(tester);
        final decoration = _decoration(tester);
        expect(decoration.color, colors.backgrounds.notificationWhite);
        expect(decoration.boxShadow, SDGAShadows.shadow3XL);
        expect(
          decoration.borderRadius,
          const BorderRadius.all(Radius.circular(8)),
        );
        expect(
          (decoration.border! as BorderDirectional).start.color,
          colors.backgrounds.info.withValues(alpha: 0.7),
        );
        expect(_textColor(tester, 'Title'), colors.texts.display);
        expect(_textColor(tester, 'Helper'), colors.texts.primaryParagraph);
        final featured = tester.widget<SDGAFeaturedIcon>(_featured);
        expect(featured.size, SDGAFeaturedIconSizes.medium);
        expect(featured.style, SDGAFeaturedIconStyle.light);
        expect(featured.circular, isTrue);
      });
    }

    for (final (type, line) in [
      (SDGAAlertType.neutral, (SDGAColorScheme c) => c.backgrounds.neutral200),
      (SDGAAlertType.success, (SDGAColorScheme c) => c.backgrounds.success),
      (SDGAAlertType.warning, (SDGAColorScheme c) => c.backgrounds.warning),
      (SDGAAlertType.error, (SDGAColorScheme c) => c.backgrounds.error),
    ]) {
      testWidgets('${type.name} line colour', (tester) async {
        await _pump(tester, _toastWidget(type: type));
        expect(
          (_decoration(tester).border! as BorderDirectional).start.color,
          line(colorsOf(tester)).withValues(alpha: 0.7),
        );
        expect(tester.widget<SDGAFeaturedIcon>(_featured).color, type.color);
      });
    }
  });

  group('text scaling', () {
    for (final size in const [Size(390, 844), Size(1280, 800)]) {
      testWidgets('does not overflow at 2x (${size.width.toInt()} wide)', (
        tester,
      ) async {
        await _pump(
          tester,
          _toastWidget(),
          surfaceSize: size,
          mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
        );
        expect(tester.takeException(), isNull);
        final toast = tester.getRect(_toast);
        final two = tester.getRect(find.widgetWithText(SDGAButton, 'Two'));
        expect(two.bottom, lessThanOrEqualTo(toast.bottom));
      });
    }
  });

  testWidgets('works under IntrinsicHeight', (tester) async {
    await _pump(tester, IntrinsicHeight(child: _toastWidget()));
    expect(tester.takeException(), isNull);
  });

  testWidgets('is a live region', (tester) async {
    await _pump(tester, _toastWidget());
    final semantics = tester.widget<Semantics>(
      find.descendant(of: _toast, matching: find.byType(Semantics)).first,
    );
    expect(semantics.properties.liveRegion, isTrue);
  });

  testWidgets('close button fires onDismissPressed', (tester) async {
    var dismissed = false;
    await _pump(
      tester,
      SDGANotificationToast(
        icon: const Icon(SDGAIconsStroke.informationCircle),
        title: const Text('Title'),
        onDismissPressed: () => dismissed = true,
      ),
    );
    await tester.tap(_close);
    expect(dismissed, isTrue);
  });

  for (final MapEntry(key: direction, value: close) in _closeLabels.entries) {
    testWidgets('the dismiss button is announced as "$close" '
        '(${direction.name})', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(tester, _toastWidget(), textDirection: direction);
      expect(
        tester.getSemantics(find.bySemanticsLabel(close)),
        containsSemantics(isButton: true, label: close, hasTapAction: true),
      );
      handle.dispose();
    });
  }
}
