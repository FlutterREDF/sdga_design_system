import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const _action = Key('action');
const _longTitle = 'طلباتي الحالية والسابقة في جميع الخدمات';

Widget _heading({
  Widget? description,
  bool action = true,
  double width = 400,
}) => Align(
  alignment: Alignment.topCenter,
  child: SizedBox(
    width: width,
    child: SDGASectionHeading(
      title: const Text('My requests'),
      description: description,
      action: action
          ? SDGALink(
              key: _action,
              onPressed: () {},
              child: const Text('View all'),
            )
          : null,
    ),
  ),
);

TextStyle _style(WidgetTester tester, String text) => tester
    .widget<RichText>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style!;

void main() {
  group('SDGASectionHeading', () {
    for (final config in SDGATestConfig.all) {
      testWidgets('styles the text and puts the action at the end ($config)', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          _heading(description: const Text('Your latest requests')),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        expect(tester.takeException(), isNull);
        final colors = colorsOf(tester);
        final TextStyle title = _style(tester, 'My requests');
        expect(title.fontSize, SDGATextStyles.textLargeSemiBold.fontSize);
        expect(title.fontWeight, FontWeight.w600);
        expect(title.color, colors.texts.display);
        final TextStyle description = _style(tester, 'Your latest requests');
        expect(description.fontSize, SDGATextStyles.textMediumRegular.fontSize);
        expect(description.color, colors.texts.secondaryParagraph);

        final Rect box = tester.getRect(find.byType(SDGASectionHeading));
        final Rect titleRect = tester.getRect(find.text('My requests'));
        final Rect action = tester.getRect(find.byKey(_action));
        if (config.textDirection == TextDirection.ltr) {
          expect(titleRect.left, box.left);
          expect(action.right, box.right);
        } else {
          expect(titleRect.right, box.right);
          expect(action.left, box.left);
        }
        // Centered on the title's line.
        expect(action.center.dy, closeTo(titleRect.center.dy, 0.5));
        // The description below the title, 4 apart; 12 below the heading.
        final Rect descriptionRect = tester.getRect(
          find.text('Your latest requests'),
        );
        expect(descriptionRect.top, titleRect.bottom + 4);
        expect(box.bottom, descriptionRect.bottom + SDGANumbers.spacingLG);
      });
    }

    testWidgets('the title is a heading, the action stays a link', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(tester, _heading());
      expect(
        tester.getSemantics(find.text('My requests')),
        matchesSemantics(label: 'My requests', isHeader: true),
      );
      expect(
        tester.getSemantics(find.byKey(_action)).getSemanticsData().label,
        'View all',
      );
      handle.dispose();
    });

    testWidgets('without an action or description', (tester) async {
      await pumpSDGA(tester, _heading(action: false));
      final Rect box = tester.getRect(find.byType(SDGASectionHeading));
      final Rect title = tester.getRect(find.text('My requests'));
      expect(box.bottom, title.bottom + SDGANumbers.spacingLG);
      expect(box.width, 400);
    });

    testWidgets('a custom padding', (tester) async {
      await pumpSDGA(
        tester,
        const SizedBox(
          width: 300,
          child: SDGASectionHeading(title: Text('T'), padding: EdgeInsets.zero),
        ),
      );
      expect(
        tester.getSize(find.byType(SDGASectionHeading)).height,
        tester.getSize(find.text('T')).height,
      );
    });

    testWidgets('a long title wraps at 2x text without overflow', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 320,
            child: SDGASectionHeading(
              title: Text(_longTitle),
              action: Text('عرض الكل'),
            ),
          ),
        ),
        textDirection: TextDirection.rtl,
        mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
      );
      expect(tester.takeException(), isNull);
      // The action goes below the title, at the start (right) edge.
      final Rect action = tester.getRect(find.text('عرض الكل'));
      final Rect box = tester.getRect(find.byType(SDGASectionHeading));
      expect(action.right, box.right);
      expect(
        action.top,
        greaterThan(tester.getRect(find.text(_longTitle)).bottom),
      );
    });
  });

  group('SDGASectionHeading.icon', () {
    Widget iconHeading() => const Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: 400,
        child: SDGASectionHeading(
          icon: Icon(Icons.info, key: Key('icon')),
          title: Text('Service requirements'),
          description: Text('Read before you apply'),
        ),
      ),
    );

    for (final direction in TextDirection.values) {
      testWidgets('sits before the title, with the description lined up '
          '(${direction.name})', (tester) async {
        await pumpSDGA(tester, iconHeading(), textDirection: direction);
        final Rect icon = tester.getRect(find.byKey(const Key('icon')));
        final Rect title = tester.getRect(find.text('Service requirements'));
        final Rect description = tester.getRect(
          find.text('Read before you apply'),
        );
        expect(icon.size, const Size(24, 24));
        if (direction == TextDirection.ltr) {
          expect(icon.right, lessThanOrEqualTo(title.left));
          expect(description.left, title.left);
        } else {
          expect(icon.left, greaterThanOrEqualTo(title.right));
          expect(description.right, title.right);
        }
        // Centered on the title's first line.
        expect(icon.center.dy, closeTo(title.center.dy, 1));
      });
    }

    testWidgets('is decorative: the heading reads only the title', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(tester, iconHeading());
      expect(
        tester.getSemantics(find.text('Service requirements')),
        isSemantics(label: 'Service requirements', isHeader: true),
      );
      handle.dispose();
    });
  });
}
