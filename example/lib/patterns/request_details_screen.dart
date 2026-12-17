import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// One request: its status, what the user has to do, its progress, its
/// details and its attachments.
///
/// Pattern: the status as a tag next to the title, then an inline alert
/// that states what happened and the one action that moves the request on,
/// a vertical stepper as the timeline (with the step in words for screen
/// readers), and the destructive action last, behind a confirmation.
class RequestDetailsScreen extends StatefulWidget {
  RequestDetailsScreen({super.key, ServiceRequest? request})
    : request = request ?? sampleRequests.first;

  final ServiceRequest request;

  @override
  State<RequestDetailsScreen> createState() => _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends State<RequestDetailsScreen> {
  late RequestStatus _status = widget.request.status;

  ServiceRequest get _request => widget.request;

  Future<void> _cancel() async {
    final l10n = context.l10n;
    final bool? confirmed = await showSDGADialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => SDGAAlertDialog(
        icon: const SDGAFeaturedIcon(
          icon: Icon(SDGAIconsStroke.delete02),
          color: SDGAWidgetColor.error,
          size: SDGAFeaturedIconSizes.small,
        ),
        title: Text(l10n.patternCancelTitle),
        content: Text(l10n.patternCancelMessage),
        constraints: const BoxConstraints(maxWidth: 400),
        actions: [
          SDGAButton.destructive(
            size: SDGAWidgetSize.medium,
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.patternCancelRequest),
          ),
          SDGAButton(
            style: SDGAButtonStyle.secondaryOutline,
            size: SDGAWidgetSize.medium,
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.patternKeepRequest),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _status = RequestStatus.cancelled);
    showPatternToast(
      context,
      type: SDGAAlertType.success,
      icon: SDGAIconsStroke.checkmarkCircle02,
      title: l10n.patternRequestCancelled,
    );
  }

  void _upload() {
    final l10n = context.l10n;
    setState(() => _status = RequestStatus.inReview);
    showPatternToast(
      context,
      type: SDGAAlertType.success,
      icon: SDGAIconsStroke.checkmarkCircle02,
      title: l10n.patternUploaded,
      message: l10n.patternUploadedMessage,
    );
  }

  void _download() {
    showPatternToast(
      context,
      type: SDGAAlertType.info,
      icon: SDGAIconsStroke.download01,
      title: context.l10n.patternDownloadStarted,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = SDGAColorScheme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final String submitted = localizations.formatMediumDate(_request.submitted);
    final Widget? alert = _buildAlert(context);
    return SDGAScaffold(
      appBar: SDGAAppBar(
        title: Text(l10n.patternRequestDetailsTitle),
        subtitle: Text(_request.number),
      ),
      body: SDGAPageBody(
        children: [
          SDGAPageHeading(title: Text(_request.kind.title(l10n))),
          const SizedBox(height: SDGANumbers.spacingMD),
          Wrap(
            spacing: SDGANumbers.spacingMD,
            runSpacing: SDGANumbers.spacingSM,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RequestStatusTag(_status),
              Text(
                l10n.patternSubmittedOn(submitted),
                style: SDGATextStyles.textSmallRegular.copyWith(
                  color: colors.texts.secondaryParagraph,
                ),
              ),
            ],
          ),
          if (alert != null) ...[
            const SizedBox(height: SDGANumbers.spacing3XL),
            alert,
          ],
          const SizedBox(height: SDGANumbers.spacing4XL),
          SectionTitle(l10n.patternProgress),
          const SizedBox(height: SDGANumbers.spacingXL),
          _Timeline(status: _status, submitted: submitted),
          const SizedBox(height: SDGANumbers.spacing4XL),
          SDGACard(
            effect: SDGACardEffect.stroke,
            title: Text(l10n.patternRequestDetailsTitle),
            child: Padding(
              padding: const EdgeInsets.only(top: SDGANumbers.spacingMD),
              child: SDGADescriptionList(
                children: [
                  SDGADescriptionItem.text(
                    icon: const Icon(SDGAIconsStroke.fileValidation),
                    label: l10n.patternRequestNumber,
                    value: _request.number,
                  ),
                  SDGADescriptionItem.text(
                    icon: Icon(_request.kind.icon),
                    label: l10n.patternService,
                    value: _request.kind.title(l10n),
                  ),
                  SDGADescriptionItem.text(
                    icon: const Icon(SDGAIconsStroke.calendar03),
                    label: l10n.patternSubmittedDate,
                    value: submitted,
                  ),
                  SDGADescriptionItem(
                    icon: const Icon(SDGAIconsStroke.money01),
                    label: Text(l10n.patternFee),
                    value: _request.kind.feeValue(l10n),
                  ),
                  SDGADescriptionItem.text(
                    icon: const Icon(SDGAIconsStroke.location01),
                    label: l10n.patternCityLabel,
                    value: City.riyadh.label(l10n),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: SDGANumbers.spacing4XL),
          SectionTitle(l10n.patternAttachments),
          const SizedBox(height: SDGANumbers.spacingMD),
          for (final (name, size) in [
            ('national-id.pdf', l10n.patternFileSizeKB('240')),
            ('site-plan.pdf', l10n.patternFileSizeMB('1.2')),
          ])
            SDGAListTile(
              leading: const Icon(SDGAIconsStroke.pdf01),
              title: Text(name),
              subtitle: Text(size),
              trailing: SDGAButton.icon(
                style: SDGAButtonStyle.transparent,
                size: SDGAWidgetSize.medium,
                tooltip: l10n.patternDownloadFile(name),
                icon: const Icon(SDGAIconsStroke.download01),
                onPressed: _download,
              ),
            ),
          if (_status.isOpen) ...[
            const SizedBox(height: SDGANumbers.spacing4XL),
            const SDGADivider(),
            const SizedBox(height: SDGANumbers.spacing3XL),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SDGAButton.destructive(
                style: SDGADestructiveButtonStyle.secondaryOutline,
                leadingIcon: const Icon(SDGAIconsStroke.delete02),
                onPressed: _cancel,
                child: Text(l10n.patternCancelRequest),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// What the user needs to know or do now, if anything.
  Widget? _buildAlert(BuildContext context) {
    final l10n = context.l10n;
    return switch (_status) {
      RequestStatus.inReview => null,
      RequestStatus.actionRequired => SDGAInlineAlert(
        type: SDGAAlertType.warning,
        icon: const Icon(SDGAIconsStroke.alert02),
        title: Text(l10n.patternActionTitle),
        helperText: Text(l10n.patternActionMessage),
        actions: [
          SDGAButton(
            style: SDGAButtonStyle.subtle,
            size: SDGAWidgetSize.small,
            leadingIcon: const Icon(SDGAIconsStroke.upload01),
            onPressed: _upload,
            child: Text(l10n.patternUpload),
          ),
        ],
      ),
      RequestStatus.completed => SDGAInlineAlert(
        type: SDGAAlertType.success,
        icon: const Icon(SDGAIconsStroke.checkmarkCircle02),
        title: Text(l10n.patternCompletedTitle),
        helperText: Text(l10n.patternCompletedMessage),
        actions: [
          SDGAButton(
            style: SDGAButtonStyle.subtle,
            size: SDGAWidgetSize.small,
            leadingIcon: const Icon(SDGAIconsStroke.download01),
            onPressed: _download,
            child: Text(l10n.patternDownload),
          ),
        ],
      ),
      RequestStatus.rejected => SDGAInlineAlert(
        type: SDGAAlertType.error,
        icon: const Icon(SDGAIconsStroke.cancelCircle),
        title: Text(l10n.patternRejectedTitle),
        helperText: Text(l10n.patternRejectedMessage),
        actions: [
          SDGAButton(
            style: SDGAButtonStyle.subtle,
            size: SDGAWidgetSize.small,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => ApplicationScreen(kind: _request.kind),
              ),
            ),
            child: Text(l10n.patternApplyAgain),
          ),
        ],
      ),
      RequestStatus.cancelled => SDGAInlineAlert(
        icon: const Icon(SDGAIconsStroke.informationCircle),
        title: Text(l10n.patternCancelledTitle),
        helperText: Text(l10n.patternCancelledMessage),
      ),
    };
  }
}

/// The request's progress as a vertical stepper.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.status, required this.submitted});

  final RequestStatus status;
  final String submitted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = SDGAColorScheme.of(context);
    final bool ended = !status.isOpen && status != RequestStatus.completed;
    final steps = [
      SDGAStep(title: l10n.patternTimelineSubmitted, description: submitted),
      SDGAStep(
        title: l10n.patternStatusInReview,
        description: status == RequestStatus.actionRequired
            ? l10n.patternTimelineWaiting
            : null,
      ),
      if (ended)
        SDGAStep(title: status.label(l10n))
      else ...[
        SDGAStep(title: l10n.patternTimelineDecision),
        SDGAStep(title: l10n.patternStatusCompleted),
      ],
    ];
    final int current = switch (status) {
      RequestStatus.inReview || RequestStatus.actionRequired => 1,
      _ => steps.length,
    };
    final int shown = current.clamp(0, steps.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The stepper doesn't announce the step; this line does.
        Text(
          l10n.patternStepOf(shown + 1, steps.length, steps[shown].title!),
          style: SDGATextStyles.textSmallRegular.copyWith(
            color: colors.texts.secondaryParagraph,
          ),
        ),
        const SizedBox(height: SDGANumbers.spacingLG),
        SDGAStepper(
          direction: Axis.vertical,
          style: SDGAStepperStyle.dot,
          currentStepIndex: current,
          steps: steps,
        ),
      ],
    );
  }
}

class RequestDetailsPatternPage extends BasePatternPage {
  const RequestDetailsPatternPage({super.key});

  @override
  State<RequestDetailsPatternPage> createState() =>
      _RequestDetailsPatternPageState();
}

class _RequestDetailsPatternPageState
    extends BasePatternPageState<RequestDetailsPatternPage> {
  RequestStatus _status = RequestStatus.actionRequired;

  @override
  List<Object?> get screenConfig => [_status];

  @override
  Widget buildScreen(BuildContext context) =>
      RequestDetailsScreen(request: sampleRequestWith(_status));

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.patternPropStatus,
        value: _status.label(l10n),
        values: RequestStatus.values,
        getText: (status) => status.label(l10n),
        onSelected: (status) => setState(() => _status = status),
      ),
    ];
  }
}
