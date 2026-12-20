import 'dart:ui' show Tristate;
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

List<Object?> _recordAnnouncements(WidgetTester tester) {
  final calls = <Object?>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
    SystemChannels.accessibility,
    (msg) async {
      calls.add(msg);
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<dynamic>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return calls;
}

List<String> _announced(List<Object?> calls) => [
  for (final call in calls)
    if (call is Map && call['type'] == 'announce')
      (call['data'] as Map)['message'] as String,
];

void main() {
  group('SDGAOtpResend.formatTime', () {
    test('m:ss with Western digits', () {
      expect(SDGAOtpResend.formatTime(const Duration(seconds: 45)), '0:45');
      expect(SDGAOtpResend.formatTime(const Duration(seconds: 65)), '1:05');
      expect(SDGAOtpResend.formatTime(const Duration(minutes: 12)), '12:00');
      expect(SDGAOtpResend.formatTime(Duration.zero), '0:00');
    });
  });

  group('SDGAOtpResendController', () {
    testWidgets('counts down and can be restarted or stopped', (tester) async {
      final controller = SDGAOtpResendController(
        duration: const Duration(seconds: 3),
      );
      addTearDown(controller.dispose);
      int notified = 0;
      controller.addListener(() => notified++);
      expect(controller.remaining, const Duration(seconds: 3));
      expect(controller.canResend, isFalse);
      await tester.pump(const Duration(seconds: 1));
      expect(controller.remaining, const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      expect(controller.canResend, isTrue);
      expect(notified, 3);

      controller.restart(const Duration(milliseconds: 1500));
      expect(controller.remaining, const Duration(seconds: 2));
      controller.stop();
      expect(controller.canResend, isTrue);
      await tester.pump(const Duration(seconds: 5));
      expect(controller.canResend, isTrue);
    });

    testWidgets('start: false starts ready', (tester) async {
      final controller = SDGAOtpResendController(start: false);
      addTearDown(controller.dispose);
      expect(controller.canResend, isTrue);
      controller.restart();
      expect(controller.remaining, const Duration(seconds: 60));
    });
  });

  group('SDGAOtpResend', () {
    testWidgets('shows the countdown, then the link, in English', (
      tester,
    ) async {
      int resent = 0;
      await pumpSDGA(
        tester,
        SDGAOtpResend(
          duration: const Duration(seconds: 65),
          onResend: () {
            resent++;
            return true;
          },
        ),
      );
      expect(find.text('Resend code in 1:05'), findsOneWidget);
      expect(find.byType(SDGALink), findsNothing);
      await tester.pump(const Duration(seconds: 20));
      expect(find.text('Resend code in 0:45'), findsOneWidget);
      await tester.pump(const Duration(seconds: 45));
      expect(find.byType(SDGALink), findsOneWidget);
      expect(find.text('Resend code'), findsOneWidget);

      await tester.tap(find.byType(SDGALink));
      await tester.pump();
      expect(resent, 1);
      expect(find.text('Resend code in 1:05'), findsOneWidget);
    });

    testWidgets('Arabic texts with Western digits', (tester) async {
      await pumpSDGA(
        tester,
        SDGAOtpResend(
          duration: const Duration(seconds: 45),
          onResend: () => true,
        ),
        textDirection: TextDirection.rtl,
      );
      expect(find.text('إعادة إرسال الرمز بعد 0:45'), findsOneWidget);
      await tester.pump(const Duration(seconds: 45));
      expect(find.text('إعادة إرسال الرمز'), findsOneWidget);
    });

    testWidgets('custom labels', (tester) async {
      await pumpSDGA(
        tester,
        SDGAOtpResend(
          duration: const Duration(seconds: 2),
          countdownLabel: (time) => 'Wait $time',
          resendLabel: 'Send again',
          onResend: () => true,
        ),
      );
      expect(find.text('Wait 0:02'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Send again'), findsOneWidget);
    });

    testWidgets('a failed resend keeps the link; a pending one disables it', (
      tester,
    ) async {
      final controller = SDGAOtpResendController(start: false);
      addTearDown(controller.dispose);
      Completer<bool> completer = Completer<bool>();
      int calls = 0;
      await pumpSDGA(
        tester,
        SDGAOtpResend(
          controller: controller,
          onResend: () {
            calls++;
            return completer.future;
          },
        ),
      );
      await tester.tap(find.byType(SDGALink));
      await tester.pump();
      // Pending: disabled, so a second tap doesn't send again.
      await tester.tap(find.byType(SDGALink));
      await tester.pump();
      expect(calls, 1);
      completer.complete(false);
      await tester.pump();
      expect(controller.canResend, isTrue);

      completer = Completer<bool>();
      await tester.tap(find.byType(SDGALink));
      await tester.pump();
      expect(calls, 2);
      completer.complete(true);
      await tester.pump();
      expect(controller.canResend, isFalse);
      expect(find.text('Resend code in 1:00'), findsOneWidget);
    });

    testWidgets('a null onResend disables the link', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGAOtpResend(duration: Duration.zero, onResend: null),
      );
      final data = tester
          .getSemantics(find.byType(SDGALink))
          .getSemanticsData();
      expect(data.flagsCollection.isEnabled, Tristate.isFalse);
      handle.dispose();
    });

    testWidgets('the controller restarts the countdown from outside', (
      tester,
    ) async {
      final controller = SDGAOtpResendController(
        duration: const Duration(seconds: 10),
        start: false,
      );
      addTearDown(controller.dispose);
      await pumpSDGA(
        tester,
        SDGAOtpResend(controller: controller, onResend: () => true),
      );
      expect(find.byType(SDGALink), findsOneWidget);
      controller.restart(const Duration(seconds: 90));
      await tester.pump();
      expect(find.text('Resend code in 1:30'), findsOneWidget);
    });

    testWidgets('announces once when the link becomes available', (
      tester,
    ) async {
      final calls = _recordAnnouncements(tester);
      await pumpSDGA(
        tester,
        SDGAOtpResend(
          duration: const Duration(seconds: 2),
          onResend: () => true,
        ),
        mediaQuery: (m) => m.copyWith(supportsAnnounce: true),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(_announced(calls), isEmpty);
      await tester.pump(const Duration(seconds: 1));
      expect(_announced(calls), ['You can resend the code now']);
      await tester.pump(const Duration(seconds: 5));
      expect(_announced(calls), hasLength(1));
    });

    testWidgets('a polite live region where announcements are unsupported', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final calls = _recordAnnouncements(tester);
      await pumpSDGA(
        tester,
        SDGAOtpResend(
          duration: const Duration(seconds: 1),
          onResend: () => true,
        ),
        mediaQuery: (m) => m.copyWith(supportsAnnounce: false),
      );
      // The countdown itself isn't a live region.
      expect(
        tester
            .getSemantics(find.text('Resend code in 0:01'))
            .getSemanticsData()
            .flagsCollection
            .isLiveRegion,
        isFalse,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(_announced(calls), isEmpty);
      final Finder region = find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.liveRegion == true,
      );
      expect(region, findsOneWidget);
      expect(
        find.descendant(of: region, matching: find.byType(SDGALink)),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('a built-ready link is not announced', (tester) async {
      final calls = _recordAnnouncements(tester);
      await pumpSDGA(
        tester,
        SDGAOtpResend(duration: Duration.zero, onResend: () => true),
        mediaQuery: (m) => m.copyWith(supportsAnnounce: true),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(_announced(calls), isEmpty);
    });

    testWidgets('textAlign centers the text and the link', (tester) async {
      await pumpSDGA(
        tester,
        SDGAOtpResend(
          duration: const Duration(seconds: 1),
          textAlign: TextAlign.center,
          onResend: () => true,
        ),
        surfaceSize: const Size(400, 400),
      );
      expect(tester.getCenter(find.byType(Text)).dx, closeTo(200, 1));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getCenter(find.byType(SDGALink)).dx, closeTo(200, 1));
    });

    testWidgets('start is the right edge in RTL', (tester) async {
      await pumpSDGA(
        tester,
        SDGAOtpResend(duration: Duration.zero, onResend: () => true),
        textDirection: TextDirection.rtl,
        surfaceSize: const Size(400, 400),
      );
      expect(tester.getTopRight(find.byType(SDGALink)).dx, closeTo(400, 1));
    });
  });
}
