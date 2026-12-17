import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// What happened to a submission.
enum ResultOutcome { success, failure }

/// The screen after a submission: it says what happened and what comes
/// next.
///
/// Pattern: a centred focal point (a featured icon in the status colour,
/// with the status also in words), a summary the user can keep (the request
/// number, with a copy button at its end), and the next steps as one primary and one
/// secondary action. It confirms the submission, as the DGA asks (checklist
/// #40), and never leaves the user at a dead end. After a successful
/// transaction it also offers the satisfaction rating the DGA asks for
/// (`showSDGARatingSheet`).
class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    this.kind = ServiceKind.buildingPermit,
    this.outcome = ResultOutcome.success,
    this.requestNumber = 'REQ-2026-04911',
  });

  final ServiceKind kind;
  final ResultOutcome outcome;
  final String requestNumber;

  bool get _success => outcome == ResultOutcome.success;

  void _copyNumber(BuildContext context) {
    Clipboard.setData(ClipboardData(text: requestNumber));
    showPatternToast(
      context,
      type: SDGAAlertType.success,
      icon: SDGAIconsStroke.checkmarkCircle02,
      title: context.l10n.patternNumberCopied,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final String days = l10n.patternWorkingDays(kind.days);
    return SDGAScaffold(
      appBar: SDGAAppBar(
        // A result can't be undone by going back.
        automaticallyImplyLeading: false,
        title: Text(kind.title(l10n)),
      ),
      body: SDGAPageBody(
        maxWidth: SDGAPageBody.compactWidth,
        actions: _buildActions(context),
        children: [
          const SizedBox(height: SDGANumbers.spacing3XL),
          SDGAPageHeading(
            leading: SDGAFeaturedIcon(
              icon: Icon(
                _success
                    ? SDGAIconsStroke.checkmarkCircle02
                    : SDGAIconsStroke.cancelCircle,
              ),
              circular: true,
              size: SDGAFeaturedIconSizes.extraLarge,
              style: SDGAFeaturedIconStyle.light,
              color: _success ? SDGAWidgetColor.success : SDGAWidgetColor.error,
            ),
            textAlign: TextAlign.center,
            liveRegion: true,
            title: Text(
              _success
                  ? l10n.patternResultSuccessTitle
                  : l10n.patternResultFailureTitle,
            ),
            description: Text(
              _success
                  ? l10n.patternResultSuccessMessage(days)
                  : l10n.patternResultFailureMessage,
            ),
          ),
          const SizedBox(height: SDGANumbers.spacing4XL),
          SDGACard(
            effect: SDGACardEffect.stroke,
            child: SDGADescriptionList(
              children: _success
                  ? [
                      SDGADescriptionItem(
                        icon: const Icon(SDGAIconsStroke.fileValidation),
                        label: Text(l10n.patternRequestNumber),
                        // The number with a copy button at its end.
                        value: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: SDGANumbers.spacingXS,
                          children: [
                            Flexible(
                              child: Text(
                                requestNumber,
                                textDirection: TextDirection.ltr,
                              ),
                            ),
                            SDGAButton.icon(
                              style: SDGAButtonStyle.transparent,
                              size: SDGAWidgetSize.small,
                              tooltip: l10n.patternCopyNumber,
                              icon: const Icon(SDGAIconsStroke.copy01),
                              onPressed: () => _copyNumber(context),
                            ),
                          ],
                        ),
                      ),
                      SDGADescriptionItem.text(
                        icon: Icon(kind.icon),
                        label: l10n.patternService,
                        value: kind.title(l10n),
                      ),
                      SDGADescriptionItem.text(
                        icon: const Icon(SDGAIconsStroke.calendar03),
                        label: l10n.patternSubmittedDate,
                        value: MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(kPatternToday),
                      ),
                      SDGADescriptionItem.text(
                        icon: const Icon(SDGAIconsStroke.clock01),
                        label: l10n.patternExpectedDecision,
                        value: l10n.patternWithin(days),
                      ),
                    ]
                  : [
                      SDGADescriptionItem.text(
                        icon: Icon(kind.icon),
                        label: l10n.patternService,
                        value: kind.title(l10n),
                      ),
                      SDGADescriptionItem.text(
                        icon: const Icon(SDGAIconsStroke.alertCircle),
                        label: l10n.patternErrorCode,
                        value: 'E-503',
                      ),
                    ],
            ),
          ),
          if (_success) ...[
            const SizedBox(height: SDGANumbers.spacingXL),
            const _RateServicePrompt(),
          ],
        ],
      ),
    );
  }

  /// The next steps, the primary one last.
  List<Widget> _buildActions(BuildContext context) {
    final l10n = context.l10n;
    return _success
        ? [
            SDGAButton(
              style: SDGAButtonStyle.secondaryOutline,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => RequestDetailsScreen(
                    request: ServiceRequest(
                      number: requestNumber,
                      kind: kind,
                      status: RequestStatus.inReview,
                      submitted: kPatternToday,
                    ),
                  ),
                ),
              ),
              child: Text(l10n.patternViewRequest),
            ),
            SDGAButton(
              onPressed: () => openPatternHome(context),
              child: Text(l10n.patternBackToHome),
            ),
          ]
        : [
            SDGAButton(
              style: SDGAButtonStyle.secondaryOutline,
              onPressed: () => openPatternHome(context),
              child: Text(l10n.patternBackToHome),
            ),
            SDGAButton(
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (context) => ApplicationScreen(
                    kind: kind,
                    initialStep: ApplicationStep.review,
                  ),
                ),
              ),
              child: Text(l10n.patternTryAgain),
            ),
          ];
  }
}

/// Invites the user to rate the service (`showSDGARatingSheet`), then
/// thanks them with a toast and an inline alert in place of the invite.
///
/// The app, not the sheet, confirms the rating: it is only received once the
/// app has sent it to its backend.
class _RateServicePrompt extends StatefulWidget {
  const _RateServicePrompt();

  @override
  State<_RateServicePrompt> createState() => _RateServicePromptState();
}

class _RateServicePromptState extends State<_RateServicePrompt> {
  bool _rated = false;

  Future<void> _rate() async {
    final SDGAServiceRating? rating = await showSDGARatingSheet(
      context: context,
      maxCommentLength: 500,
    );
    if (rating == null || !mounted) return;
    // Here a real app sends rating.stars and rating.comment to its backend,
    // and shows an error toast instead if that fails.
    setState(() => _rated = true);
    showPatternToast(
      context,
      type: SDGAAlertType.success,
      icon: SDGAIconsStroke.checkmarkCircle02,
      title: context.l10n.patternRated,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_rated) {
      return SDGAInlineAlert(
        type: SDGAAlertType.success,
        icon: const Icon(SDGAIconsStroke.checkmarkCircle02),
        title: Text(l10n.patternRated),
      );
    }
    // One compact line, so the screen's actions stay in view.
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: SDGANumbers.spacingSM,
      runSpacing: SDGANumbers.spacingXS,
      children: [
        Text(
          l10n.patternRatePrompt,
          textAlign: TextAlign.center,
          style: SDGATextStyles.textMediumRegular.copyWith(
            color: SDGAColorScheme.of(context).texts.secondaryParagraph,
          ),
        ),
        SDGALink(
          icon: const Icon(SDGAIconsStroke.star),
          onPressed: _rate,
          child: Text(l10n.patternRateService),
        ),
      ],
    );
  }
}

class ResultPatternPage extends BasePatternPage {
  const ResultPatternPage({super.key});

  @override
  State<ResultPatternPage> createState() => _ResultPatternPageState();
}

class _ResultPatternPageState extends BasePatternPageState<ResultPatternPage> {
  ResultOutcome _outcome = ResultOutcome.success;

  @override
  List<Object?> get screenConfig => [_outcome];

  @override
  Widget buildScreen(BuildContext context) => ResultScreen(outcome: _outcome);

  @override
  List<Widget> buildProperties() {
    String label(ResultOutcome outcome) => switch (outcome) {
      ResultOutcome.success => l10n.patternOutcomeSuccess,
      ResultOutcome.failure => l10n.patternOutcomeFailure,
    };
    return [
      buildSelectionProperty(
        title: l10n.patternPropOutcome,
        value: label(_outcome),
        values: ResultOutcome.values,
        getText: label,
        onSelected: (outcome) => setState(() => _outcome = outcome),
      ),
    ];
  }
}
