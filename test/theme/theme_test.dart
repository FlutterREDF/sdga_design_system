import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

void main() {
  test('applySDGATheme picks light or dark tokens from brightness', () {
    expect(
      sdgaTheme(Brightness.light).extension<SDGATheme>()!.colorScheme.isDark,
      isFalse,
    );
    expect(
      sdgaTheme(Brightness.dark).extension<SDGATheme>()!.colorScheme.isDark,
      isTrue,
    );
  });

  test('applySDGATheme keeps existing extensions', () {
    final t = ThemeData(extensions: const [_Other()]).applySDGATheme();
    expect(t.extension<_Other>(), isNotNull);
    expect(t.extension<SDGATheme>(), isNotNull);
  });

  test('SDGATheme.lerp endpoints and midpoint', () {
    final a = SDGATheme.light(), b = SDGATheme.dark();
    expect(identical(a.lerp(b, 0), a), isTrue);
    expect(identical(a.lerp(b, 1), b), isTrue);
    expect(identical(a.lerp(null, 0.5), a), isTrue);
    final mid = a.lerp(b, 0.5);
    expect(
      mid.colorScheme.backgrounds.white,
      isNot(a.colorScheme.backgrounds.white),
    );
  });

  testWidgets('SDGATheme.of / maybeOf / SDGAColorScheme.of', (tester) async {
    await pumpSDGA(tester, const SizedBox(), brightness: Brightness.dark);
    final ctx = scaffoldContext(tester);
    expect(SDGATheme.of(ctx).colorScheme.isDark, isTrue);
    expect(SDGATheme.maybeOf(ctx), isNotNull);
    expect(SDGAColorScheme.of(ctx).isDark, isTrue);
  });

  testWidgets('SDGATheme.maybeOf is null without the extension', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(SDGATheme.maybeOf(ctx), isNull);
    expect(SDGAColorScheme.maybeOf(ctx), isNull);
  });

  reviewTest('Foundations F4: equal SDGA themes compare equal', () {
    expect(SDGATheme.light(), SDGATheme.light());
    expect(SDGATheme.light().hashCode, SDGATheme.light().hashCode);
    expect(SDGAColorScheme.dark(), SDGAColorScheme.dark());
    expect(sdgaTheme(Brightness.light), sdgaTheme(Brightness.light));
    expect(SDGATheme.light(), isNot(SDGATheme.dark()));
  });

  reviewTest('Foundations F5: SDGATheme.copyWith() does not throw', () {
    final t = SDGATheme.dark();
    final copy = t.copyWith();
    expect(copy, isA<SDGATheme>());
    expect(copy.colorScheme.isDark, isTrue);
    expect(copy, t);
    final light = SDGAColorScheme.light();
    expect(t.copyWith(colorScheme: light).colorScheme, same(light));
  });

  reviewTest(
    'Foundations F6: pubspec flutter lower bound is at least 3.27',
    () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final env = RegExp(
        r'^environment:\s*\n((?:[ \t]+.*\n?)*)',
        multiLine: true,
      ).firstMatch(pubspec)!.group(1)!;
      final m = RegExp(r'''flutter:\s*["']?>=\s*(\d+)\.(\d+)''')
          .firstMatch(env);
      expect(m, isNotNull, reason: 'environment.flutter has a >= lower bound');
      final major = int.parse(m!.group(1)!), minor = int.parse(m.group(2)!);
      // WidgetState needs 3.22, Color.withValues 3.27, CalendarDelegate newer.
      expect(
        major > 3 || (major == 3 && minor >= 27),
        isTrue,
        reason: 'flutter lower bound is $major.$minor',
      );
    },
  );
}

class _Other extends ThemeExtension<_Other> {
  const _Other();
  @override
  _Other copyWith() => this;
  @override
  _Other lerp(_Other? other, double t) => this;
}
