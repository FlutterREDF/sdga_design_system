import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

final Finder _chip = find.byType(SDGAChip);

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(of: _chip, matching: find.byType(DecoratedBox))
                  .first,
            )
            .decoration
        as BoxDecoration;

Color? _labelColor(WidgetTester tester, [String text = 'Chip']) => tester
    .widget<RichText>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style
    ?.color;

Future<void> _pump(
  WidgetTester tester,
  Widget chip, {
  Brightness brightness = Brightness.light,
}) => pumpSDGA(tester, Center(child: chip), brightness: brightness);

void main() {
  group('size', () {
    for (final (size, height, iconSize, fontSize) in [
      (SDGAWidgetSize.large, 32.0, 18.0, 16.0),
      (SDGAWidgetSize.medium, 24.0, 14.0, 12.0),
      (SDGAWidgetSize.small, 20.0, 10.0, 10.0),
    ]) {
      testWidgets('${size.name} is ${height}px high', (tester) async {
        await _pump(
          tester,
          SDGAChip(
            size: size,
            leadingIcon: const Icon(SDGAIconsStroke.home01),
            label: const Text('Chip'),
            onPressed: () {},
          ),
        );
        expect(tester.getSize(_chip).height, height);
        expect(tester.getSize(find.byType(Icon)), Size.square(iconSize));
        final style = tester
            .widget<RichText>(
              find.descendant(
                of: find.text('Chip'),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!;
        expect(style.fontSize, fontSize);
      });
    }

    testWidgets('has 12px horizontal padding', (tester) async {
      await _pump(
        tester,
        SDGAChip(label: const Text('Chip'), onPressed: () {}),
      );
      final chip = tester.getRect(_chip);
      final label = tester.getRect(find.text('Chip'));
      expect(label.left - chip.left, 12);
      expect(chip.right - label.right, 12);
    });

    testWidgets('grows with the text scale instead of clipping', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        Center(
          child: SDGAChip(label: const Text('Chip'), onPressed: () {}),
        ),
        mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
      );
      expect(tester.getSize(_chip).height, greaterThan(32));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a long label ends with an ellipsis without overflowing', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width: 120,
          child: SDGAChip(
            label: Text('A very long chip label ' * 4),
            onDeleted: () {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_chip).width, lessThanOrEqualTo(120));
    });
  });

  group('shape', () {
    testWidgets('is pill-shaped by default', (tester) async {
      await _pump(
        tester,
        SDGAChip(label: const Text('Chip'), onPressed: () {}),
      );
      expect(
        _decoration(tester).borderRadius,
        BorderRadius.circular(SDGANumbers.radiusFull),
      );
    });

    testWidgets('rounded: false has 4px corners', (tester) async {
      await _pump(
        tester,
        SDGAChip(rounded: false, label: const Text('Chip'), onPressed: () {}),
      );
      expect(_decoration(tester).borderRadius, BorderRadius.circular(4));
    });
  });

  group('colors', () {
    for (final brightness in Brightness.values) {
      testWidgets('brand chip default, selected and disabled ($brightness)', (
        tester,
      ) async {
        await _pump(
          tester,
          SDGAChip(label: const Text('Chip'), onSelected: (_) {}),
          brightness: brightness,
        );
        final colors = colorsOf(tester);
        expect(_decoration(tester).color, colors.backgrounds.primary50);
        expect(_labelColor(tester), colors.texts.primarySaFlag);

        await _pump(
          tester,
          SDGAChip(
            selected: true,
            label: const Text('Chip'),
            onSelected: (_) {},
          ),
          brightness: brightness,
        );
        await tester.pumpAndSettle();
        expect(_decoration(tester).color, colors.backgrounds.primary);
        expect(_labelColor(tester), colors.texts.onColorPrimary);

        await _pump(
          tester,
          const SDGAChip(enabled: false, label: Text('Chip')),
          brightness: brightness,
        );
        await tester.pumpAndSettle();
        expect(_decoration(tester).color, colors.globals.backgroundDisabled);
        expect(_labelColor(tester), colors.globals.textDefaultDisabled);
      });

      testWidgets('neutral chip default and selected ($brightness)', (
        tester,
      ) async {
        await _pump(
          tester,
          SDGAChip(
            style: SDGAWidgetStyle.neutral,
            label: const Text('Chip'),
            onSelected: (_) {},
          ),
          brightness: brightness,
        );
        final colors = colorsOf(tester);
        expect(
          _decoration(tester).color,
          colors.chips.backgroundNeutralDefault,
        );
        expect(_labelColor(tester), colors.texts.defaultColor);

        await _pump(
          tester,
          SDGAChip(
            style: SDGAWidgetStyle.neutral,
            selected: true,
            label: const Text('Chip'),
            onSelected: (_) {},
          ),
          brightness: brightness,
        );
        await tester.pumpAndSettle();
        expect(
          _decoration(tester).color,
          colors.chips.backgroundNeutralSelected,
        );
        expect(_labelColor(tester), colors.texts.onColorPrimary);
      });

      testWidgets('onColor chip default and disabled ($brightness)', (
        tester,
      ) async {
        await _pump(
          tester,
          SDGAChip(
            style: SDGAWidgetStyle.onColor,
            label: const Text('Chip'),
            onPressed: () {},
          ),
          brightness: brightness,
        );
        final colors = colorsOf(tester);
        expect(
          _decoration(tester).color,
          colors.chips.backgroundOnColorDefault,
        );
        expect(_labelColor(tester), colors.texts.defaultColor);

        await _pump(
          tester,
          const SDGAChip(
            enabled: false,
            style: SDGAWidgetStyle.onColor,
            label: Text('Chip'),
          ),
          brightness: brightness,
        );
        expect(
          _decoration(tester).color,
          colors.chips.backgroundOnColorDisabled,
        );
        expect(_labelColor(tester), colors.globals.textDefaultOnColorDisabled);
      });
    }

    testWidgets('hover and press change the brand background', (tester) async {
      await _pump(
        tester,
        SDGAChip(label: const Text('Chip'), onSelected: (_) {}),
      );
      final colors = colorsOf(tester);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(_chip));
      await tester.pumpAndSettle();
      expect(_decoration(tester).color, colors.backgrounds.primary200);

      final touch = await tester.startGesture(tester.getCenter(_chip));
      await tester.pumpAndSettle();
      expect(_decoration(tester).color, colors.backgrounds.primary400);
      expect(_labelColor(tester), colors.buttons.backgroundPrimaryPressed);
      await touch.cancel();
    });

    testWidgets('a selected chip keeps its selected color when hovered', (
      tester,
    ) async {
      await _pump(
        tester,
        SDGAChip(selected: true, label: const Text('Chip'), onSelected: (_) {}),
      );
      final colors = colorsOf(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(_chip));
      await tester.pumpAndSettle();
      expect(_decoration(tester).color, colors.backgrounds.primary);
    });

    testWidgets('icons take the label color', (tester) async {
      await _pump(
        tester,
        SDGAChip(
          leadingIcon: const Icon(SDGAIconsStroke.home01),
          label: const Text('Chip'),
          onPressed: () {},
        ),
      );
      final iconColor = IconTheme.of(tester.element(find.byType(Icon))).color;
      expect(iconColor, _labelColor(tester));
    });
  });

  group('interaction', () {
    testWidgets('onSelected reports the toggled value', (tester) async {
      final values = <bool>[];
      await _pump(
        tester,
        SDGAChip(label: const Text('Chip'), onSelected: values.add),
      );
      await tester.tap(_chip);
      await _pump(
        tester,
        SDGAChip(
          selected: true,
          label: const Text('Chip'),
          onSelected: values.add,
        ),
      );
      await tester.tap(_chip);
      expect(values, [true, false]);
    });

    testWidgets('onPressed is called on tap', (tester) async {
      var pressed = 0;
      await _pump(
        tester,
        SDGAChip(label: const Text('Chip'), onPressed: () => pressed++),
      );
      await tester.tap(_chip);
      expect(pressed, 1);
    });

    testWidgets('the delete button calls onDeleted, not onPressed', (
      tester,
    ) async {
      var pressed = 0;
      var deleted = 0;
      await _pump(
        tester,
        SDGAChip(
          label: const Text('Chip'),
          onPressed: () => pressed++,
          onDeleted: () => deleted++,
        ),
      );
      await tester.tap(find.byIcon(SDGAIconsStroke.cancel01));
      expect(deleted, 1);
      expect(pressed, 0);
    });

    for (final size in SDGAWidgetSize.values) {
      testWidgets('${size.name}: the delete tap area covers the end padding '
          'and the full height', (tester) async {
        var deleted = 0;
        var pressed = 0;
        await _pump(
          tester,
          SDGAChip(
            size: size,
            label: const Text('Chip'),
            onPressed: () => pressed++,
            onDeleted: () => deleted++,
          ),
        );
        final chip = tester.getRect(_chip);
        final icon = tester.getRect(find.byIcon(SDGAIconsStroke.cancel01));
        // Between the icon and the chip's end edge, and at its top and
        // bottom edges, all outside the icon itself.
        for (final point in [
          Offset(chip.right - 2, chip.center.dy),
          Offset(icon.center.dx, chip.top + 1),
          Offset(icon.center.dx, chip.bottom - 1),
          Offset(icon.left - 2, chip.center.dy),
        ]) {
          await tester.tapAt(point);
        }
        expect(deleted, 4);
        expect(pressed, 0);
      });
    }

    testWidgets('the delete button shows its tooltip on long press', (
      tester,
    ) async {
      await _pump(
        tester,
        SDGAChip(
          label: const Text('Chip'),
          deleteButtonTooltipMessage: 'Remove Riyadh',
          onDeleted: () {},
        ),
      );
      expect(find.text('Remove Riyadh'), findsNothing);
      await tester.longPress(find.byIcon(SDGAIconsStroke.cancel01));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Remove Riyadh'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 3));
    });

    testWidgets('a chip with only onDeleted is not styled as disabled', (
      tester,
    ) async {
      await _pump(
        tester,
        SDGAChip(label: const Text('Chip'), onDeleted: () {}),
      );
      final colors = colorsOf(tester);
      expect(_decoration(tester).color, colors.backgrounds.primary50);
    });

    testWidgets('deleteIcon replaces the default delete icon', (tester) async {
      await _pump(
        tester,
        SDGAChip(
          label: const Text('Chip'),
          deleteIcon: const Icon(SDGAIconsStroke.delete02),
          onDeleted: () {},
        ),
      );
      expect(find.byIcon(SDGAIconsStroke.delete02), findsOneWidget);
      expect(find.byIcon(SDGAIconsStroke.cancel01), findsNothing);
    });

    testWidgets('a disabled chip ignores taps, on the delete button too', (
      tester,
    ) async {
      var pressed = 0;
      var deleted = 0;
      await _pump(
        tester,
        SDGAChip(
          enabled: false,
          label: const Text('Chip'),
          onPressed: () => pressed++,
          onDeleted: () => deleted++,
        ),
      );
      await tester.tap(find.text('Chip'), warnIfMissed: false);
      await tester.tap(
        find.byIcon(SDGAIconsStroke.cancel01),
        warnIfMissed: false,
      );
      expect(pressed, 0);
      expect(deleted, 0);
    });

    testWidgets('a chip without callbacks only displays its label', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await _pump(tester, SDGAChip(focusNode: node, label: const Text('Chip')));
      final colors = colorsOf(tester);
      expect(_decoration(tester).color, colors.backgrounds.primary50);
      expect(_labelColor(tester), colors.texts.primarySaFlag);
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isFalse);
    });

    testWidgets('with only onDeleted, tapping the label does nothing', (
      tester,
    ) async {
      var deleted = 0;
      await _pump(
        tester,
        SDGAChip(label: const Text('Chip'), onDeleted: () => deleted++),
      );
      await tester.tap(find.text('Chip'));
      expect(deleted, 0);
      expect(
        tester.getSemantics(_chip),
        isNot(matchesSemantics(isButton: true)),
      );
    });

    test('onSelected and onPressed are mutually exclusive', () {
      expect(
        () => SDGAChip(
          label: const Text('Chip'),
          onSelected: (_) {},
          onPressed: () {},
        ),
        throwsAssertionError,
      );
    });

    test('trailingIcon and onDeleted are mutually exclusive', () {
      expect(
        () => SDGAChip(
          label: const Text('Chip'),
          trailingIcon: const Icon(SDGAIconsStroke.home01),
          onDeleted: () {},
        ),
        throwsAssertionError,
      );
    });
  });

  group('focus', () {
    testWidgets('draws a 3px ring outside the chip when focused', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await _pump(
        tester,
        SDGAChip(focusNode: node, label: const Text('Chip'), onPressed: () {}),
      );
      final paint = find
          .ancestor(
            of: find.byType(SDGAAction),
            matching: find.byType(CustomPaint),
          )
          .first;
      expect(
        tester.renderObject(paint),
        isNot(
          paints
            ..rrect()
            ..rrect(style: PaintingStyle.stroke),
        ),
      );

      node.requestFocus();
      await tester.pumpAndSettle();
      final colors = colorsOf(tester);
      final size = tester.getSize(_chip);
      expect(
        tester.renderObject(paint),
        paints
          // The chip's background, then the ring on top.
          ..rrect(color: colors.backgrounds.primary50)
          ..rrect(
            style: PaintingStyle.stroke,
            strokeWidth: 3,
            color: colors.icons.defaultColor,
            rrect: BorderRadius.circular(SDGANumbers.radiusFull)
                .toRRect(Offset.zero & size)
                .inflate(2.5),
          ),
      );
    });

    testWidgets('a disabled chip can\'t be focused', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await _pump(
        tester,
        SDGAChip(
          enabled: false,
          focusNode: node,
          label: const Text('Chip'),
          onPressed: () {},
        ),
      );
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isFalse);
    });

    Finder ringPaint(Finder of) =>
        find.ancestor(of: of, matching: find.byType(CustomPaint)).first;
    final Finder deleteIcon = find.byIcon(SDGAIconsStroke.cancel01);

    testWidgets('the delete button is focusable and Enter activates it', (
      tester,
    ) async {
      var deleted = 0;
      await _pump(
        tester,
        SDGAChip(label: const Text('Chip'), onDeleted: () => deleted++),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        tester.renderObject(ringPaint(deleteIcon)),
        paints..rrect(
          style: PaintingStyle.stroke,
          strokeWidth: 3,
          color: colorsOf(tester).icons.defaultColor,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(deleted, 1);
    });

    testWidgets('focusing the delete button doesn\'t draw the chip\'s ring', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await _pump(
        tester,
        SDGAChip(
          focusNode: node,
          label: const Text('Chip'),
          onPressed: () {},
          onDeleted: () {},
        ),
      );
      // Tab once to the chip, then once more to its delete button.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(node.hasFocus, isTrue, reason: 'a descendant has focus');
      expect(node.hasPrimaryFocus, isFalse);
      final chipPaint = find
          .ancestor(of: find.text('Chip'), matching: find.byType(CustomPaint))
          .first;
      // The chip's background and the delete button's ring. A chip ring
      // would be a third rounded rectangle.
      expect(
        tester.renderObject(chipPaint),
        paintsExactlyCountTimes(#drawRRect, 2),
      );
      expect(
        tester.renderObject(ringPaint(deleteIcon)),
        paints..rrect(style: PaintingStyle.stroke),
      );
    });

    testWidgets('a disabled chip\'s delete button can\'t be focused', (
      tester,
    ) async {
      await _pump(
        tester,
        SDGAChip(enabled: false, label: const Text('Chip'), onDeleted: () {}),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        tester.renderObject(ringPaint(deleteIcon)),
        isNot(paints..rrect(style: PaintingStyle.stroke)),
      );
    });
  });

  group('semantics', () {
    testWidgets('a selectable chip is a button with a selected state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        SDGAChip(selected: true, label: const Text('Chip'), onSelected: (_) {}),
      );
      expect(
        tester.getSemantics(_chip),
        matchesSemantics(
          label: 'Chip',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasSelectedState: true,
          isSelected: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('the delete button has its own labelled button node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var deleted = 0;
      await _pump(
        tester,
        SDGAChip(label: const Text('Chip'), onDeleted: () => deleted++),
      );
      final delete = find.bySemanticsLabel('Delete');
      expect(delete, findsOneWidget);
      tester.semantics.tap(find.semantics.byLabel('Delete'));
      expect(deleted, 1);
      handle.dispose();
    });
  });

  group('ChipColorScheme', () {
    test('light and dark schemes carry the chip tokens', () {
      final light = SDGAColorScheme.light().chips;
      final dark = SDGAColorScheme.dark().chips;
      expect(light.backgroundNeutralDefault, SDGAColors.neutral.shade100);
      expect(light.backgroundOnColorDefault, SDGAColors.white);
      expect(dark.backgroundNeutralDefault, SDGAColors.neutral.shade800);
      expect(dark.backgroundOnColorDefault, SDGAColors.black);
    });

    test('the unnamed constructor falls back to the default chips', () {
      SDGAColorScheme copy(SDGAColorScheme s) => SDGAColorScheme(
        alphas: s.alphas,
        backgrounds: s.backgrounds,
        borders: s.borders,
        buttons: s.buttons,
        controls: s.controls,
        forms: s.forms,
        globals: s.globals,
        icons: s.icons,
        links: s.links,
        steppers: s.steppers,
        tables: s.tables,
        tags: s.tags,
        texts: s.texts,
        tooltips: s.tooltips,
        isDark: s.isDark,
      );
      expect(copy(SDGAColorScheme.light()), SDGAColorScheme.light());
      expect(copy(SDGAColorScheme.dark()), SDGAColorScheme.dark());
    });

    test('lerp and equality include chips', () {
      final light = SDGAColorScheme.light();
      final dark = SDGAColorScheme.dark();
      final mid = light.lerp(dark, 0.5);
      expect(
        mid.chips.backgroundNeutralDefault,
        Color.lerp(
          light.chips.backgroundNeutralDefault,
          dark.chips.backgroundNeutralDefault,
          0.5,
        ),
      );
      expect(light.chips, ChipColorScheme.light());
      expect(light.chips.hashCode, ChipColorScheme.light().hashCode);
      expect(light.chips, isNot(dark.chips));
    });
  });
}
