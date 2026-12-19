import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../helpers/helpers.dart';

final Finder _toast = find.byType(SDGANotificationToast);

SDGANotificationToast _toastWidget(String title) => SDGANotificationToast(
  type: SDGAAlertType.success,
  icon: const Icon(SDGAIconsStroke.checkmarkCircle02),
  title: Text(title),
);

void main() {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  Widget app({
    required GlobalKey<SDGAMessengerState> messengerKey,
    Locale locale = const Locale('en'),
    TransitionBuilder? inner,
  }) => MaterialApp(
    navigatorKey: navigatorKey,
    theme: sdgaTheme(),
    locale: locale,
    supportedLocales: kTestLocales,
    localizationsDelegates: kTestLocalizationsDelegates,
    builder: (context, child) => SDGAMessenger(
      key: messengerKey,
      child: inner == null ? child! : inner(context, child),
    ),
    home: const Scaffold(body: Text('Home')),
  );

  testWidgets('a global key shows toasts that stay across route changes and '
      'above a dialog opened later', (tester) async {
    final messengerKey = GlobalKey<SDGAMessengerState>();
    await tester.pumpWidget(app(messengerKey: messengerKey));
    final controller = messengerKey.currentState!.showNotificationToast(
      toast: _toastWidget('Saved'),
      persistent: true,
    );
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Details')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);

    showDialog<void>(
      context: navigatorKey.currentContext!,
      builder: (_) => const AlertDialog(content: Text('Dialog')),
    );
    await tester.pumpAndSettle();
    // The toast is above the dialog's barrier, so it can be hit.
    expect(find.text('Saved').hitTestable(), findsOneWidget);

    controller.close();
    await tester.pumpAndSettle();
    expect(_toast, findsNothing);
    expect(await controller.closed, SDGAToastClosedReason.hide);
  });

  testWidgets('a context below the messenger, above the Navigator, works '
      'with the functions and with SDGAMessenger.of', (tester) async {
    final messengerKey = GlobalKey<SDGAMessengerState>();
    late BuildContext hostContext;
    await tester.pumpWidget(
      app(
        messengerKey: messengerKey,
        inner: (context, child) => Builder(
          builder: (context) {
            hostContext = context;
            return child!;
          },
        ),
      ),
    );
    expect(SDGAMessenger.of(hostContext), messengerKey.currentState);
    final controller = showSDGANotificationToast(
      context: hostContext,
      toast: _toastWidget('From the host'),
    );
    await tester.pump();
    expect(find.text('From the host'), findsOneWidget);
    controller.close();
    await tester.pumpAndSettle();

    final banner = showSDGABanner(
      context: hostContext,
      banner: const SDGABanner(
        type: SDGAAlertType.info,
        title: 'Important:',
        content: 'Maintenance tonight.',
      ),
    );
    await tester.pump();
    expect(find.byType(SDGABanner), findsOneWidget);
    banner.close();
    await tester.pumpAndSettle();
    expect(find.byType(SDGABanner), findsNothing);
  });

  testWidgets('pages and the key share one queue', (tester) async {
    final messengerKey = GlobalKey<SDGAMessengerState>();
    await tester.pumpWidget(app(messengerKey: messengerKey));
    final first = showSDGANotificationToast(
      context: tester.element(find.text('Home')),
      toast: _toastWidget('From the page'),
    );
    final second = messengerKey.currentState!.showNotificationToast(
      toast: _toastWidget('From the key'),
    );
    await tester.pump();
    expect(find.text('From the page'), findsOneWidget);
    expect(find.text('From the key'), findsNothing);
    first.close();
    await tester.pumpAndSettle();
    expect(find.text('From the key'), findsOneWidget);
    second.close();
    await tester.pumpAndSettle();
  });

  testWidgets('its own toasts use the app theme and direction', (tester) async {
    final messengerKey = GlobalKey<SDGAMessengerState>();
    await tester.pumpWidget(
      app(messengerKey: messengerKey, locale: const Locale('ar')),
    );
    final controller = messengerKey.currentState!.showBanner(
      banner: const SDGABanner(
        type: SDGAAlertType.info,
        title: 'مهم:',
        content: 'صيانة الليلة.',
      ),
    );
    await tester.pump();
    final BuildContext bannerContext = tester.element(find.byType(SDGABanner));
    expect(Directionality.of(bannerContext), TextDirection.rtl);
    expect(SDGAColorScheme.of(bannerContext), isNotNull);
    controller.close();
    await tester.pumpAndSettle();
  });

  testWidgets('SDGAMessenger.of throws a clear error without a messenger', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    final BuildContext context = tester.element(find.byType(SizedBox));
    expect(SDGAMessenger.maybeOf(context), isNull);
    expect(
      () => SDGAMessenger.of(context),
      throwsA(
        isA<FlutterError>().having(
          (e) => e.toString(),
          'message',
          contains('MaterialApp.builder'),
        ),
      ),
    );
  });

  testWidgets('can be removed with a toast on the screen', (tester) async {
    final messengerKey = GlobalKey<SDGAMessengerState>();
    await tester.pumpWidget(app(messengerKey: messengerKey));
    final controller = messengerKey.currentState!.showNotificationToast(
      toast: _toastWidget('Saved'),
    );
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
    expect(await controller.closed, SDGAToastClosedReason.hide);
  });

  testWidgets('the error above the Navigator names SDGAMessenger', (
    tester,
  ) async {
    late BuildContext appContext;
    await tester.pumpWidget(
      MaterialApp(
        theme: sdgaTheme(),
        builder: (context, child) {
          appContext = context;
          return child!;
        },
        home: const SizedBox(),
      ),
    );
    Object? error;
    try {
      showSDGANotificationToast(context: appContext, toast: _toastWidget('x'));
    } catch (e) {
      error = e;
    }
    expect(error.toString(), contains('SDGAMessenger'));
  });
}
