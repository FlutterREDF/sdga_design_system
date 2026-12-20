import 'package:example/example.dart';
import 'package:example/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import 'app_tester.dart';

/// The package's own texts (the OTP resend link) in the app's language.
SDGALocalizations _sdga(WidgetTester tester) =>
    SDGALocalizations.of(tester.element(find.byType(SDGAScaffold).first));

/// The screen patterns' behaviour: validation, the flows between screens,
/// their states, dialogs and filters. [pages_test.dart] already checks every
/// pattern page builds in every theme, language and text size.
void main() {
  group('sign in', () {
    testWidgets('validates, shows the server error, then verifies', (
      tester,
    ) async {
      await pumpScreen(tester, const SignInScreen(showServerError: true));
      final l10n = l10nIn(tester);

      await tapText(tester, l10n.patternSignInButton);
      expect(find.text(l10n.patternNationalIdRequired), findsOneWidget);
      expect(find.text(l10n.patternPasswordRequired), findsOneWidget);

      await tester.enterText(field(l10n.patternNationalIdLabel), '123');
      await tester.enterText(field(l10n.patternPasswordLabel), 'secret');
      await tapText(tester, l10n.patternSignInButton);
      expect(find.text(l10n.patternNationalIdInvalid), findsOneWidget);

      await tester.enterText(field(l10n.patternNationalIdLabel), '1234567897');
      await tapText(tester, l10n.patternSignInButton);
      expect(find.text(l10n.patternSignInErrorTitle), findsOneWidget);

      // The sample fails once, then goes on to the code.
      await tapText(tester, l10n.patternSignInButton);
      expect(find.text(l10n.patternCodeHeading), findsOneWidget);
      // The resend link waits for its countdown.
      expect(find.text(_sdga(tester).otpResendLabel), findsNothing);

      await tapText(tester, l10n.patternCodeVerify);
      expect(find.text(l10n.patternCodeRequired), findsOneWidget);
      // The last digit verifies on its own (onCompleted).
      await tester.enterText(
        find.descendant(
          of: find.byType(SDGAOtpFormField),
          matching: find.byType(EditableText),
        ),
        '123456',
      );
      await tester.pumpAndSettle();
      expect(find.byType(ServicesHomeScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('accepts a national ID typed in Eastern Arabic digits', (
      tester,
    ) async {
      await pumpScreen(tester, const SignInScreen(), arabic: true);
      final l10n = l10nIn(tester);
      await tester.enterText(field(l10n.patternNationalIdLabel), '١٢٣٤٥٦٧٨٩٧');
      await tester.pump();
      final EditableText input = tester.widget(
        find.descendant(
          of: field(l10n.patternNationalIdLabel),
          matching: find.byType(EditableText),
        ),
      );
      expect(input.controller.text, '1234567897');
      await tester.enterText(field(l10n.patternPasswordLabel), 'secret');
      await tapText(tester, l10n.patternSignInButton);
      expect(find.text(l10n.patternNationalIdInvalid), findsNothing);
      expect(find.text(l10n.patternNationalIdRequired), findsNothing);
    });

    testWidgets('offers to resend the code after a minute', (tester) async {
      await pumpScreen(
        tester,
        const SignInScreen(initialStep: SignInStep.verification),
      );
      final l10n = l10nIn(tester);
      expect(find.text(_sdga(tester).otpResendLabel), findsNothing);
      await tester.pump(const Duration(seconds: 61));
      await tapText(tester, _sdga(tester).otpResendLabel);
      expect(find.text(l10n.patternCodeResent), findsOneWidget);
      expect(find.text(_sdga(tester).otpResendLabel), findsNothing);
      await closeToasts(tester);
    });

    testWidgets('puts the code actions at the bottom of a phone, under the '
        'field on a desktop', (tester) async {
      await pumpScreen(
        tester,
        const SignInScreen(initialStep: SignInStep.verification),
      );
      final l10n = l10nIn(tester);
      Rect verify() => tester.getRect(
        find.ancestor(
          of: find.text(l10n.patternCodeVerify),
          matching: find.byType(SDGAButton),
        ),
      );
      Rect change() => tester.getRect(
        find.ancestor(
          of: find.text(l10n.patternCodeChangeAccount),
          matching: find.byType(SDGAButton),
        ),
      );
      // Phone: at the bottom, Verify at the end of the row or on top when
      // the labels don't fit side by side (as with the test font).
      expect(
        verify().bottom > change().bottom ? verify().bottom : change().bottom,
        kViewports['phone']!.height - 16,
      );
      expect(verify().top, lessThanOrEqualTo(change().top));

      await pumpScreen(
        tester,
        const SignInScreen(initialStep: SignInStep.verification),
        viewport: 'desktop',
      );
      final double resendBottom = tester
          .getRect(find.text(_sdga(tester).otpResendCountdown('1:00')))
          .bottom;
      expect(
        verify().top < change().top ? verify().top : change().top,
        resendBottom + SDGANumbers.spacing3XL,
      );
      expect(
        (verify().right > change().right ? verify().right : change().right) -
            (verify().left < change().left ? verify().left : change().left),
        480,
      );
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('services home', () {
    testWidgets('switches destinations from the navigation bar', (
      tester,
    ) async {
      await pumpScreen(tester, const ServicesHomeScreen());
      final l10n = l10nIn(tester);
      expect(find.byType(SDGANavigationBar), findsOneWidget);
      expect(find.byType(SDGADrawer), findsNothing);
      await tapText(tester, l10n.patternTabRequests, last: true);
      expect(find.byType(RequestListView).hitTestable(), findsOneWidget);
      await tapText(tester, l10n.patternTabAccount, last: true);
      expect(find.byType(AccountView).hitTestable(), findsOneWidget);
    });

    testWidgets('uses a side drawer on desktops', (tester) async {
      await pumpScreen(tester, const ServicesHomeScreen(), viewport: 'desktop');
      expect(find.byType(SDGADrawer), findsOneWidget);
      expect(find.byType(SDGANavigationBar), findsNothing);
    });

    testWidgets('searches and opens services', (tester) async {
      await pumpScreen(tester, const ServicesHomeScreen(), arabic: true);
      final l10n = l10nIn(tester);
      await tester.enterText(find.byType(SDGATextField), 'zz');
      await pumpFrames(tester, count: 2);
      expect(find.text(l10n.patternNoServices('zz')), findsOneWidget);

      await tester.enterText(
        find.byType(SDGATextField),
        l10n.patternServiceEventPermit,
      );
      await pumpFrames(tester, count: 2);
      // The last match: the first is the search field's text.
      await tapText(tester, l10n.patternServiceEventPermit, last: true);
      expect(find.byType(ServicePageScreen), findsOneWidget);
    });

    testWidgets('"View all" opens the requests', (tester) async {
      await pumpScreen(tester, const ServicesHomeScreen());
      final l10n = l10nIn(tester);
      await tapText(tester, l10n.patternViewAll);
      expect(find.byType(RequestListView).hitTestable(), findsOneWidget);
    });
  });

  group('service page', () {
    testWidgets('rates, sends feedback and starts the service', (tester) async {
      await pumpScreen(tester, const ServicePageScreen());
      final l10n = l10nIn(tester);
      expect(find.text(l10n.patternFeedbackSend), findsNothing);
      final Finder stars = find.byType(SDGARatingBar);
      await tester.ensureVisible(stars);
      await tester.pump();
      await tester.tap(stars);
      await pumpFrames(tester, count: 2);
      await tapText(tester, l10n.patternFeedbackSend);
      expect(find.text(l10n.patternFeedbackSent), findsNWidgets(2));
      await closeToasts(tester);

      await tapText(tester, l10n.patternStartService);
      expect(find.byType(ApplicationScreen), findsOneWidget);
    });

    testWidgets('shows the fee with the Riyal sign on its left in Arabic', (
      tester,
    ) async {
      await pumpScreen(tester, const ServicePageScreen(), arabic: true);
      // The tag and the description item.
      final Finder amounts = find.byType(SDGAAmount);
      expect(amounts, findsNWidgets(2));
      for (final element in amounts.evaluate()) {
        final RenderParagraph paragraph = tester.renderObject(
          find.descendant(
            of: find.byWidget(element.widget),
            matching: find.byType(RichText),
          ),
        );
        final String text = paragraph.text.toPlainText(
          includeSemanticsLabels: false,
        );
        expect(text, '${SDGARiyal.symbol}\u00A0300');
        double centerOf(int index) {
          final TextBox box = paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: index, extentOffset: index + 1),
              )
              .first;
          return (box.left + box.right) / 2;
        }

        expect(centerOf(0), lessThan(centerOf(text.indexOf('3'))));
      }
    });
  });

  group('application', () {
    testWidgets('validates each step and submits', (tester) async {
      await pumpScreen(tester, const ApplicationScreen());
      final l10n = l10nIn(tester);

      // Details.
      await tapText(tester, l10n.patternNext);
      expect(find.text(l10n.patternMobileRequired), findsOneWidget);
      expect(find.text(l10n.patternCityRequired), findsOneWidget);
      expect(find.text(l10n.patternDetailsRequired), findsOneWidget);
      await tester.enterText(field(l10n.patternMobileLabel), '412345678');
      await tapText(tester, l10n.patternNext);
      expect(find.text(l10n.patternMobileInvalid), findsOneWidget);
      await tester.enterText(field(l10n.patternMobileLabel), '512345678');
      await tester.enterText(field(l10n.patternDetailsLabel), 'A garage');
      await tapText(tester, l10n.patternCityHint);
      await tapText(tester, l10n.patternCityJeddah, last: true);
      await tapText(tester, l10n.patternNext);

      // Documents.
      expect(find.text(l10n.patternDocumentsIntro), findsOneWidget);
      await tapText(tester, l10n.patternNext);
      expect(find.text(l10n.patternAttachmentsRequired), findsOneWidget);
      await tapText(tester, 'Browse Files');
      await tapText(tester, l10n.patternNext);
      expect(find.text(l10n.patternAttachmentsUploading), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tapText(tester, l10n.patternNext);

      // Review: the answers, then consent.
      expect(find.text(l10n.patternReviewHeading), findsOneWidget);
      expect(find.text('+966 51 234 5678'), findsOneWidget);
      expect(find.text(l10n.patternCityJeddah), findsOneWidget);
      expect(find.text('national-id.pdf'), findsOneWidget);
      await tapText(tester, l10n.patternSubmit);
      expect(find.text(l10n.patternConsentRequired), findsOneWidget);
      await tapText(tester, l10n.patternConsent);
      await tapText(tester, l10n.patternSubmit);
      // Sending: the button loads and ignores another tap.
      final Finder submit = find.widgetWithText(SDGAButton, l10n.patternSubmit);
      expect(tester.widget<SDGAButton>(submit).loading, isTrue);
      await tester.tap(submit);
      await tester.pump(const Duration(seconds: 1));
      await pumpFrames(tester, count: 10);
      expect(find.byType(ResultScreen), findsOneWidget);
      expect(find.text(l10n.patternResultSuccessTitle), findsOneWidget);
    });

    testWidgets('goes back to an earlier step with its answers', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const ApplicationScreen(initialStep: ApplicationStep.review),
      );
      final l10n = l10nIn(tester);
      await tapText(tester, l10n.patternEdit);
      expect(find.text('51 234 5678'), findsOneWidget);
      await tapText(tester, l10n.patternNext);
      await tapText(tester, l10n.patternBack);
      expect(find.text(l10n.patternApplicantDetails), findsOneWidget);
    });

    testWidgets('shows the full stepper from 600 wide', (tester) async {
      await pumpScreen(tester, const ApplicationScreen(), viewport: 'desktop');
      final l10n = l10nIn(tester);
      expect(find.byType(SDGAStepper), findsOneWidget);
      expect(find.byType(SDGARadialStepper), findsNothing);
      // The stepper announces the step itself: no extra step line.
      expect(
        find.text(l10n.patternStepOf(1, 3, l10n.patternStepDetails)),
        findsNothing,
      );
    });

    testWidgets('asks before discarding answers', (tester) async {
      await pumpScreen(tester, const _Opener(ApplicationScreen()));
      final l10n = l10nIn(tester);
      await tester.enterText(field(l10n.patternMobileLabel), '5');
      await pumpFrames(tester, count: 2);
      // The system back button.
      await tester.binding.handlePopRoute();
      await pumpFrames(tester, count: 4);
      expect(find.text(l10n.patternDiscardTitle), findsOneWidget);
      await tapText(tester, l10n.patternKeepEditing);
      expect(find.byType(ApplicationScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await pumpFrames(tester, count: 4);
      await tapText(tester, l10n.patternDiscard);
      expect(find.byType(ApplicationScreen), findsNothing);
    });
  });

  group('result', () {
    testWidgets('copies the number and goes home', (tester) async {
      await pumpScreen(tester, const ResultScreen());
      final l10n = l10nIn(tester);
      await tester.tap(find.byIcon(SDGAIconsStroke.copy01));
      await pumpFrames(tester, count: 2);
      expect(find.text(l10n.patternNumberCopied), findsOneWidget);
      await closeToasts(tester);
      // The test font's wide glyphs push the actions below the fold.
      await tester.scrollUntilVisible(find.text(l10n.patternBackToHome), 200);
      await tapText(tester, l10n.patternBackToHome);
      expect(find.byType(ServicesHomeScreen), findsOneWidget);
    });

    testWidgets('rates the service and thanks the user', (tester) async {
      await pumpScreen(tester, const ResultScreen());
      final l10n = l10nIn(tester);
      await tapText(tester, l10n.patternRateService);
      expect(find.byType(SDGARatingSheet), findsOneWidget);
      final Rect stars = tester.getRect(find.byType(SDGARatingBar));
      await tester.tapAt(stars.centerRight - const Offset(8, 0));
      await pumpFrames(tester, count: 2);
      await tapText(tester, 'Submit rating');
      expect(find.byType(SDGARatingSheet), findsNothing);
      // A toast and an inline alert in place of the invite.
      expect(find.text(l10n.patternRated), findsNWidgets(2));
      expect(find.text(l10n.patternRateService), findsNothing);
      await closeToasts(tester);
    });

    testWidgets('offers to try again after a failure', (tester) async {
      await pumpScreen(
        tester,
        const ResultScreen(outcome: ResultOutcome.failure),
      );
      final l10n = l10nIn(tester);
      expect(find.text(l10n.patternResultFailureTitle), findsOneWidget);
      await tapText(tester, l10n.patternTryAgain);
      expect(find.byType(ApplicationScreen), findsOneWidget);
      expect(find.text(l10n.patternReviewHeading), findsOneWidget);
    });
  });

  group('request list', () {
    testWidgets('searches, switches scope and filters', (tester) async {
      await pumpScreen(tester, const RequestListScreen());
      final l10n = l10nIn(tester);
      expect(find.byType(RequestCard), findsNWidgets(sampleRequests.length));
      expect(
        find.text(
          _sdga(tester).filterResultCountLabel(
            '${sampleRequests.length}',
            sampleRequests.length,
          ),
        ),
        findsOneWidget,
      );

      await tapText(tester, l10n.patternScopeOpen);
      expect(find.byType(RequestCard), findsNWidgets(2));
      await tapText(tester, l10n.patternScopeAll);

      await tester.enterText(find.byType(SDGATextField), '04702');
      await pumpFrames(tester, count: 2);
      expect(find.byType(RequestCard), findsOneWidget);
      await tester.enterText(find.byType(SDGATextField), 'nothing');
      await pumpFrames(tester, count: 2);
      expect(find.text(l10n.patternNoMatchTitle), findsOneWidget);
      await tapText(tester, l10n.patternClearAll);
      expect(find.byType(RequestCard), findsNWidgets(sampleRequests.length));

      // The filter panel is a bottom sheet on a phone.
      await tester.tap(find.byType(SDGAFilterButton));
      await pumpFrames(tester, count: 4);
      await tapText(tester, l10n.patternServiceEventPermit, last: true);
      await tapText(tester, _sdga(tester).filterShowResultsLabel('2', 2));
      expect(find.byType(RequestCard), findsNWidgets(2));
      expect(
        find.descendant(
          of: find.byType(SDGAFilterBar),
          matching: find.text(l10n.patternServiceEventPermit),
        ),
        findsOneWidget,
      );
      // The applied filter's delete button.
      await tester.tap(
        find.descendant(
          of: find.byType(SDGAFilterBar),
          matching: find.byIcon(SDGAIconsStroke.cancel01),
        ),
      );

      await pumpFrames(tester, count: 2);
      expect(find.byType(RequestCard), findsNWidgets(sampleRequests.length));
    });

    testWidgets('shows the loading, empty and error states', (tester) async {
      await pumpScreen(
        tester,
        const RequestListScreen(initialState: RequestListState.loading),
      );
      expect(find.byType(SDGASkeleton), findsOneWidget);
      expect(find.byType(RequestCard), findsNothing);

      await pumpScreen(
        tester,
        const RequestListScreen(initialState: RequestListState.empty),
      );
      final l10n = l10nIn(tester);
      expect(find.text(l10n.patternNoRequestsTitle), findsOneWidget);
      expect(find.text(l10n.patternBrowseServices), findsOneWidget);

      await pumpScreen(
        tester,
        const RequestListScreen(initialState: RequestListState.error),
      );
      expect(find.text(l10n.patternLoadErrorTitle), findsOneWidget);
      await tapText(tester, _sdga(tester).emptyStateRetryLabel);
      expect(find.byType(SDGASkeleton), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(RequestCard), findsNWidgets(sampleRequests.length));
    });

    testWidgets('reloads when pulled down', (tester) async {
      await pumpScreen(
        tester,
        const RequestListScreen(initialState: RequestListState.error),
      );
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byType(RequestCard), findsNWidgets(sampleRequests.length));
    });

    testWidgets('opens a request', (tester) async {
      await pumpScreen(tester, const RequestListScreen());
      await tester.tap(find.byType(RequestCard).first);
      await pumpFrames(tester, count: 5);
      expect(find.byType(RequestDetailsScreen), findsOneWidget);
    });
  });

  group('request details', () {
    for (final status in RequestStatus.values) {
      testWidgets('opens at the top (${status.name})', (tester) async {
        await pumpScreen(
          tester,
          RequestDetailsScreen(request: sampleRequestWith(status)),
        );
        final l10n = l10nIn(tester);
        expect(find.text(status.label(l10n)), findsWidgets);
        // The timeline's stepper doesn't scroll the page to itself.
        final ScrollableState page = tester.state(
          find.byType(Scrollable).first,
        );
        expect(page.position.pixels, 0);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('uploads the missing document', (tester) async {
      await pumpScreen(
        tester,
        RequestDetailsScreen(
          request: sampleRequestWith(RequestStatus.actionRequired),
        ),
      );
      final l10n = l10nIn(tester);
      await tapText(tester, l10n.patternUpload);
      expect(find.text(l10n.patternUploaded), findsOneWidget);
      expect(find.text(l10n.patternActionTitle), findsNothing);
      await closeToasts(tester);
    });

    testWidgets('cancels after confirming', (tester) async {
      await pumpScreen(
        tester,
        RequestDetailsScreen(
          request: sampleRequestWith(RequestStatus.inReview),
        ),
      );
      final l10n = l10nIn(tester);
      await tapText(tester, l10n.patternCancelRequest);
      expect(find.text(l10n.patternCancelTitle), findsOneWidget);
      await tapText(tester, l10n.patternKeepRequest);
      expect(find.text(l10n.patternCancelledTitle), findsNothing);

      await tapText(tester, l10n.patternCancelRequest);
      await tapText(tester, l10n.patternCancelRequest, last: true);
      expect(find.text(l10n.patternCancelledTitle), findsOneWidget);
      expect(find.text(l10n.patternCancelRequest), findsNothing);
      await closeToasts(tester);
    });
  });

  group('account', () {
    testWidgets('changes the app language and theme', (tester) async {
      setViewport(tester, kViewports['phone']!);
      await tester.pumpWidget(const MainApp(initialPage: 'patternSettings'));
      await pumpFrames(tester, count: 2);
      final l10n = l10nOf(tester);

      await tapText(tester, l10n.patternLanguage);
      // The option in the sheet (the app bar has an "العربية" button too).
      await tester.tap(
        find.descendant(
          of: find.byType(SDGAModal),
          matching: find.text('العربية'),
        ),
      );
      await pumpFrames(tester, count: 10);
      expect(
        Directionality.of(tester.element(find.byType(HomePage))),
        TextDirection.rtl,
      );

      final l10nAr = l10nOf(tester);
      await tapText(tester, l10nAr.patternDarkMode);
      expect(
        Theme.of(tester.element(find.byType(HomePage))).brightness,
        Brightness.dark,
      );
    });

    testWidgets('deletes the account after confirming', (tester) async {
      await pumpScreen(tester, const SettingsScreen());
      final l10n = l10nIn(tester);
      await tapText(tester, l10n.patternDeleteAccount);
      expect(find.text(l10n.patternDeleteTitle), findsOneWidget);
      await tapText(tester, l10n.patternDeleteAccount, last: true);
      expect(find.byType(SignInScreen), findsOneWidget);
      await closeToasts(tester);
    });

    testWidgets('signs out after confirming', (tester) async {
      await pumpScreen(tester, const SettingsScreen());
      final l10n = l10nIn(tester);
      await tapText(tester, l10n.patternSignOut);
      await tapText(tester, l10n.patternSignOut, last: true);
      expect(find.byType(SignInScreen), findsOneWidget);
    });
  });

  group('pattern page', () {
    testWidgets('opens its screen full screen and back', (tester) async {
      setViewport(tester, kViewports['desktop']!);
      await tester.pumpWidget(const MainApp(initialPage: 'patternResult'));
      await pumpFrames(tester, count: 2);
      final l10n = l10nOf(tester);
      // The framed screen.
      expect(find.byType(ResultScreen), findsOneWidget);

      await tapText(tester, l10n.patternOpenFullScreen);
      expect(find.byType(ResultScreen), findsNWidgets(1));
      expect(find.byType(HomePage), findsNothing);

      await tapText(tester, l10n.patternBackToHome);
      expect(find.byType(ServicesHomeScreen), findsOneWidget);
      // Below it, the catalog.
      Navigator.of(tester.element(find.byType(ServicesHomeScreen))).pop();
      await pumpFrames(tester, count: 5);
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('restarts the framed screen when a property changes', (
      tester,
    ) async {
      setViewport(tester, kViewports['desktop']!);
      await tester.pumpWidget(const MainApp(initialPage: 'patternResult'));
      await pumpFrames(tester, count: 2);
      final l10n = l10nOf(tester);
      await tapText(tester, l10n.patternOutcomeFailure);
      expect(find.text(l10n.patternResultFailureTitle), findsOneWidget);
    });
  });
}

/// Pumps [screen] as the home of an app set up like the example's, at the
/// size of [viewport].
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  bool arabic = false,
  String viewport = 'phone',
}) async {
  setViewport(tester, kViewports[viewport]!);
  // A new app each time, so no state carries over.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(arabic ? 'ar' : 'en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData.light().applySDGATheme(),
      home: screen,
    ),
  );
  await pumpFrames(tester, count: 2);
}

AppLocalizations l10nIn(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;

/// The text field whose label contains [label].
Finder field(String label) => find
    .ancestor(
      of: find.textContaining(label),
      // Subclasses too, such as SDGASaudiMobileFormField.
      matching: find.byWidgetPredicate((w) => w is SDGATextFormField),
    )
    .first;

/// Scrolls [text] into view and taps it.
Future<void> tapText(
  WidgetTester tester,
  String text, {
  bool last = false,
}) async {
  Finder finder = find.text(text);
  finder = last ? finder.last : finder.first;
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  // Long enough for a page transition.
  await pumpFrames(tester, count: 10);
}

/// Lets any toast time out and slide away.
Future<void> closeToasts(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 11));
  await pumpFrames(tester);
}

/// A page that opens [screen] on start, so it has a back button.
class _Opener extends StatefulWidget {
  const _Opener(this.screen);

  final Widget screen;

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (context) => widget.screen));
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
