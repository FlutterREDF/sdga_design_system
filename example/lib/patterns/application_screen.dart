import 'dart:async';

import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// The steps of an application.
enum ApplicationStep {
  details,
  documents,
  review;

  String title(AppLocalizations l10n) => switch (this) {
    ApplicationStep.details => l10n.patternStepDetails,
    ApplicationStep.documents => l10n.patternStepDocuments,
    ApplicationStep.review => l10n.patternStepReview,
  };
}

/// A multi-step application form: details, documents, review and submit.
///
/// Pattern: a stepper above the step (a radial stepper on phones, the full
/// stepper from 600), one validated form per step, Back and Next fixed to
/// the bottom, a review step with an edit link per section and a consent
/// checkbox above Submit in the bottom bar, and a confirmation before leaving with unsaved answers. Every
/// value lives in the screen's state, so moving between steps keeps it.
class ApplicationScreen extends StatefulWidget {
  const ApplicationScreen({
    super.key,
    this.kind = ServiceKind.buildingPermit,
    this.initialStep = ApplicationStep.details,
  });

  final ServiceKind kind;
  final ApplicationStep initialStep;

  @override
  State<ApplicationScreen> createState() => _ApplicationScreenState();
}

class _ApplicationScreenState extends State<ApplicationScreen> {
  late ApplicationStep _step = widget.initialStep;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController _scroll = ScrollController();

  final TextEditingController _mobile = TextEditingController();
  final TextEditingController _details = TextEditingController();
  City? _city;
  bool _prefillDetails = false;

  /// Whether the application is being sent.
  bool _submitting = false;

  /// The attached files by name, with their upload progress (null when
  /// uploaded).
  final Map<String, double?> _files = {};
  Timer? _uploadTimer;
  String? _filesError;

  static const List<String> _sampleFiles = [
    'national-id.pdf',
    'site-plan.pdf',
    'photo-1.jpg',
    'photo-2.jpg',
  ];

  bool get _dirty =>
      _mobile.text.isNotEmpty ||
      _details.text.isNotEmpty ||
      _city != null ||
      _files.isNotEmpty;

  @override
  void initState() {
    super.initState();
    // Typing doesn't rebuild the screen, but PopScope.canPop must follow it.
    _mobile.addListener(_updateDirty);
    _details.addListener(_updateDirty);
    // Later steps show sample answers, as if the user had filled them in.
    if (_step.index > ApplicationStep.details.index) {
      _mobile.text = SDGASaudiMobileFormatter.format('512345678');
      _city = City.riyadh;
      _prefillDetails = true;
    }
    if (_step == ApplicationStep.review) {
      _files.addAll({_sampleFiles[0]: null, _sampleFiles[1]: null});
    }
  }

  bool _wasDirty = false;

  void _updateDirty() {
    if (_dirty != _wasDirty) setState(() => _wasDirty = _dirty);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The sample text is localized, so it waits for the localizations.
    if (_prefillDetails) {
      _prefillDetails = false;
      _details.text = context.l10n.patternDetailsSample;
    }
  }

  @override
  void dispose() {
    _uploadTimer?.cancel();
    _scroll.dispose();
    _mobile.dispose();
    _details.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- files

  void _addFile() {
    final String name = _sampleFiles.firstWhere(
      (f) => !_files.containsKey(f),
      orElse: () => 'document-${_files.length + 1}.pdf',
    );
    setState(() {
      _files[name] = 0;
      _filesError = null;
    });
    _uploadTimer ??= Timer.periodic(const Duration(milliseconds: 150), (_) {
      setState(() {
        for (final name in _files.keys) {
          final double? progress = _files[name];
          if (progress == null) continue;
          _files[name] = progress >= 0.9 ? null : progress + 0.15;
        }
      });
      if (_files.values.every((p) => p == null)) {
        _uploadTimer?.cancel();
        _uploadTimer = null;
      }
    });
  }

  void _removeFile(SDGAFile<String> file) {
    setState(() => _files.remove(file.file));
  }

  // ----------------------------------------------------------- navigation

  void _goTo(ApplicationStep step) {
    setState(() => _step = step);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  bool _validateStep() {
    final l10n = context.l10n;
    if (_step == ApplicationStep.documents) {
      final String? error = _files.isEmpty
          ? l10n.patternAttachmentsRequired
          : _files.values.any((p) => p != null)
          ? l10n.patternAttachmentsUploading
          : null;
      setState(() => _filesError = error);
      return error == null;
    }
    // Scrolls to the first invalid field of the step and focuses it.
    return _formKey.currentState!.validateAndReveal();
  }

  void _next() {
    if (!_validateStep()) return;
    if (_step != ApplicationStep.review) {
      _goTo(ApplicationStep.values[_step.index + 1]);
      return;
    }
    _submit();
  }

  /// Shows the submit button loading while the (simulated) request runs,
  /// then replaces the form with the result, so back doesn't reopen it.
  Future<void> _submit() async {
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => ResultScreen(kind: widget.kind),
      ),
    );
  }

  Future<void> _confirmDiscard() async {
    final l10n = context.l10n;
    final bool? discard = await showSDGADialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => SDGAAlertDialog(
        icon: const SDGAFeaturedIcon(
          icon: Icon(SDGAIconsStroke.alert02),
          color: SDGAWidgetColor.warning,
          size: SDGAFeaturedIconSizes.small,
        ),
        title: Text(l10n.patternDiscardTitle),
        content: Text(l10n.patternDiscardMessage),
        constraints: const BoxConstraints(maxWidth: 400),
        actions: [
          SDGAButton.destructive(
            size: SDGAWidgetSize.medium,
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.patternDiscard),
          ),
          SDGAButton(
            style: SDGAButtonStyle.secondaryOutline,
            size: SDGAWidgetSize.medium,
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.patternKeepEditing),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      // The Form wraps the bar too: the review step's consent is in it.
      child: Form(
        key: _formKey,
        child: SDGAScaffold(
          appBar: SDGAAppBar(
            title: Text(widget.kind.title(l10n)),
            subtitle: Text(l10n.patternNewApplication),
          ),
          body: SDGAPageBody(
            controller: _scroll,
            // The progress stays on screen while the step scrolls.
            header: _buildProgress(context),
            padding: SDGAPageBody.defaultPadding(context)
                .copyWith(top: SDGANumbers.spacing4XL),
            children: [
              ...switch (_step) {
                ApplicationStep.details => _buildDetails(context),
                ApplicationStep.documents => _buildDocuments(context),
                ApplicationStep.review => _buildReview(context),
              },
            ],
          ),
          bottomNavigationBar: SDGABottomActionBar(
            // Right above Submit, which shows why it can't submit yet.
            header: _step == ApplicationStep.review
                ? SDGACheckboxFormField(
                    labelText: l10n.patternConsent,
                    validator: (value) =>
                        value == true ? null : l10n.patternConsentRequired,
                  )
                : null,
            children: [
              if (_step != ApplicationStep.details)
                SDGAButton(
                  style: SDGAButtonStyle.secondaryOutline,
                  onPressed: _submitting
                      ? null
                      : () => _goTo(ApplicationStep.values[_step.index - 1]),
                  child: Text(l10n.patternBack),
                ),
              SDGAButton(
                // Ignores taps while sending, so it can't be sent twice.
                loading: _submitting,
                loadingLabel: l10n.patternSubmitting,
                onPressed: _next,
                child: Text(
                  _step == ApplicationStep.review
                      ? l10n.patternSubmit
                      : l10n.patternNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The radial stepper on phones; the full stepper, which lets the user go
  /// back to a completed step, from 600.
  Widget _buildProgress(BuildContext context) {
    final l10n = context.l10n;
    const int count = 3;
    final ApplicationStep? next = _step == ApplicationStep.review
        ? null
        : ApplicationStep.values[_step.index + 1];
    if (isCompactWidth(context)) {
      return SDGARadialStepper(
        currentStepIndex: _step.index,
        stepCount: count,
        title: Text(_step.title(l10n)),
        nextStep: next == null
            ? null
            : Text(l10n.patternNextStep(next.title(l10n))),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SDGAStepper(
            currentStepIndex: _step.index,
            onStepSelected: (index) => _goTo(ApplicationStep.values[index]),
            steps: [
              for (final step in ApplicationStep.values)
                SDGAStep(title: step.title(l10n)),
            ],
          ),
        ),
        // The stepper doesn't announce the step; this line does.
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.patternStepOf(_step.index + 1, count, _step.title(l10n)),
            style: SDGATextStyles.textSmallRegular.copyWith(
              color: SDGAColorScheme.of(context).texts.secondaryParagraph,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildDetails(BuildContext context) {
    final l10n = context.l10n;
    return [
      SDGASectionHeading(title: Text(l10n.patternApplicantDetails)),
      SDGATextFormField(
        initialValue: l10n.patternUserName,
        readOnly: true,
        decoration: SDGAInputDecoration(
          label: SDGALabel(l10n.patternFullName),
          helperText: l10n.patternFullNameHelper,
        ),
      ),
      const SizedBox(height: SDGANumbers.spacingXL),
      // '+966' on the left, '5X XXX XXXX' while typing, left to right in
      // Arabic too, and the mobile number check.
      SDGASaudiMobileFormField(
        controller: _mobile,
        textInputAction: TextInputAction.next,
        decoration: SDGAInputDecoration(
          label: SDGALabel(l10n.patternMobileLabel, required: true),
        ),
        errorRequiredText: l10n.patternMobileRequired,
        errorInvalidText: l10n.patternMobileInvalid,
      ),
      const SizedBox(height: SDGANumbers.spacingXL),
      SDGADropdownFormField<City>(
        initialValue: _city,
        label: SDGALabel(l10n.patternCityLabel, required: true),
        hintText: l10n.patternCityHint,
        items: [
          for (final city in City.values)
            SDGADropdownItem(value: city, label: city.label(l10n)),
        ],
        validator: (value) => value == null ? l10n.patternCityRequired : null,
        onSelected: (city) => setState(() => _city = city),
      ),
      const SizedBox(height: SDGANumbers.spacingXL),
      SDGATextFormField(
        controller: _details,
        minLines: 3,
        maxLines: 6,
        keyboardType: TextInputType.multiline,
        decoration: SDGAInputDecoration(
          label: SDGALabel(l10n.patternDetailsLabel, required: true),
          hintText: l10n.patternDetailsHint,
        ),
        validator: (value) => (value == null || value.trim().isEmpty)
            ? l10n.patternDetailsRequired
            : null,
      ),
    ];
  }

  List<Widget> _buildDocuments(BuildContext context) {
    final l10n = context.l10n;
    return [
      SDGASectionHeading(
        title: Text(l10n.patternStepDocuments),
        description: Text(l10n.patternDocumentsIntro),
      ),
      SDGAFileInput<String>.multiple(
        label: SDGALabel(l10n.patternAttachments, required: true),
        helperText: _filesError == null
            ? Text(l10n.patternAttachmentsHelper)
            : SDGAInputHelper(_filesError!, error: true),
        files: [
          for (final MapEntry(key: name, value: progress) in _files.entries)
            SDGAFile(
              file: name,
              filename: name,
              isUploading: progress != null,
              uploadProgress: progress,
            ),
        ],
        onBrowseFile: _addFile,
        onRemoveFile: _removeFile,
      ),
    ];
  }

  List<Widget> _buildReview(BuildContext context) {
    final l10n = context.l10n;
    Widget editButton(ApplicationStep step) => SDGAButton(
      style: SDGAButtonStyle.secondaryOutline,
      size: SDGAWidgetSize.medium,
      leadingIcon: const Icon(SDGAIconsStroke.edit02),
      onPressed: () => _goTo(step),
      child: Text(l10n.patternEdit),
    );
    return [
      SDGAPageHeading(
        title: Text(l10n.patternReviewHeading),
        description: Text(l10n.patternReviewIntro),
      ),
      const SizedBox(height: SDGANumbers.spacing3XL),
      SDGACard(
        effect: SDGACardEffect.stroke,
        title: Text(l10n.patternApplicantDetails),
        primaryAction: editButton(ApplicationStep.details),
        child: Padding(
          padding: const EdgeInsets.only(top: SDGANumbers.spacingMD),
          child: SDGADescriptionList(
            children: [
              SDGADescriptionItem.text(
                icon: const Icon(SDGAIconsStroke.userCircle),
                label: l10n.patternFullName,
                value: l10n.patternUserName,
              ),
              SDGADescriptionItem.text(
                icon: const Icon(SDGAIconsStroke.smartPhone01),
                label: l10n.patternMobileLabel,
                value: '+966 ${_mobile.text}',
              ),
              SDGADescriptionItem.text(
                icon: const Icon(SDGAIconsStroke.location01),
                label: l10n.patternCityLabel,
                value: _city?.label(l10n) ?? '',
              ),
              SDGADescriptionItem.text(
                icon: const Icon(SDGAIconsStroke.note01),
                label: l10n.patternDetailsLabel,
                value: _details.text,
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: SDGANumbers.spacingXL),
      SDGACard(
        effect: SDGACardEffect.stroke,
        title: Text(l10n.patternStepDocuments),
        primaryAction: editButton(ApplicationStep.documents),
        child: Padding(
          padding: const EdgeInsets.only(top: SDGANumbers.spacingMD),
          child: SDGADescriptionList(
            children: [
              for (final name in _files.keys)
                SDGADescriptionItem.text(
                  icon: const Icon(SDGAIconsStroke.fileAttachment),
                  label: l10n.patternAttachments,
                  value: name,
                ),
            ],
          ),
        ),
      ),
      // A row on its own has 12 above and below.
      const SizedBox(height: SDGANumbers.spacingXS),
      SDGADescriptionItem(
        icon: const Icon(SDGAIconsStroke.money01),
        label: Text(l10n.patternFee),
        value: widget.kind.feeValue(l10n),
      ),
    ];
  }
}

class ApplicationPatternPage extends BasePatternPage {
  const ApplicationPatternPage({super.key});

  @override
  State<ApplicationPatternPage> createState() => _ApplicationPatternPageState();
}

class _ApplicationPatternPageState
    extends BasePatternPageState<ApplicationPatternPage> {
  ApplicationStep _step = ApplicationStep.details;

  @override
  List<Object?> get screenConfig => [_step];

  @override
  Widget buildScreen(BuildContext context) =>
      ApplicationScreen(initialStep: _step);

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.patternPropStep,
        value: _step.title(l10n),
        values: ApplicationStep.values,
        getText: (step) => step.title(l10n),
        onSelected: (step) => setState(() => _step = step),
      ),
    ];
  }
}
