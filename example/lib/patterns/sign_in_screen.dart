import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// The two steps of signing in.
enum SignInStep { credentials, verification }

/// Sign in with a national ID and password, then a one-time code.
///
/// Pattern: a single-column form at most 480 wide, field errors in the
/// fields, a server error in an inline alert above them, one primary action,
/// and the privacy policy linked from the screen (DGA checklist #41).
///
/// The actions end the content ([SDGAPageBody.actions]): at the bottom of a
/// phone screen, in thumb reach and above the keyboard, and right under the
/// fields from 600 wide.
class SignInScreen extends StatefulWidget {
  const SignInScreen({
    super.key,
    this.initialStep = SignInStep.credentials,
    this.showServerError = false,
  });

  final SignInStep initialStep;

  /// Whether the first attempt fails, to show the server error.
  final bool showServerError;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late SignInStep _step = widget.initialStep;
  late bool _failNextAttempt = widget.showServerError;
  bool _showError = false;
  bool _obscure = true;
  bool _remember = false;

  void _signIn() {
    if (!_formKey.currentState!.validateAndReveal()) return;
    if (_failNextAttempt) {
      // The sample fails once with a server error, then lets the user in.
      setState(() {
        _failNextAttempt = false;
        _showError = true;
      });
      return;
    }
    setState(() {
      _showError = false;
      _step = SignInStep.verification;
    });
  }

  void _verify() {
    if (!_formKey.currentState!.validateAndReveal()) return;
    Navigator.of(context).pushReplacement(patternHomeRoute());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SDGAScaffold(
      appBar: SDGAAppBar(title: Text(l10n.patternSignInTitle)),
      body: Form(
        key: _formKey,
        child: _step == SignInStep.credentials
            ? SDGAPageBody(
                maxWidth: SDGAPageBody.compactWidth,
                actions: [
                  SDGAButton(
                    style: SDGAButtonStyle.secondaryOutline,
                    onPressed: () {},
                    child: Text(l10n.patternCreateAccount),
                  ),
                  SDGAButton(
                    onPressed: _signIn,
                    child: Text(l10n.patternSignInButton),
                  ),
                ],
                children: _buildCredentials(context),
              )
            : SDGAPageBody(
                maxWidth: SDGAPageBody.compactWidth,
                actions: [
                  SDGAButton(
                    style: SDGAButtonStyle.secondaryOutline,
                    onPressed: () =>
                        setState(() => _step = SignInStep.credentials),
                    child: Text(l10n.patternCodeChangeAccount),
                  ),
                  SDGAButton(
                    onPressed: _verify,
                    child: Text(l10n.patternCodeVerify),
                  ),
                ],
                children: _buildVerification(context),
              ),
      ),
    );
  }

  List<Widget> _buildCredentials(BuildContext context) {
    final l10n = context.l10n;
    return [
      SDGAPageHeading(
        title: Text(l10n.patternSignInHeading),
        description: Text(l10n.patternSignInIntro),
      ),
      const SizedBox(height: SDGANumbers.spacing3XL),
      if (_showError) ...[
        SDGAInlineAlert(
          type: SDGAAlertType.error,
          title: Text(l10n.patternSignInErrorTitle),
          helperText: Text(l10n.patternSignInErrorMessage),
          onDismissPressed: () => setState(() => _showError = false),
        ),
        const SizedBox(height: SDGANumbers.spacing3XL),
      ],
      SDGATextFormField(
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.username],
        // Converts the ٠-٩ an Arabic keypad types, digits only, 10 at most.
        inputFormatters: SDGAInputFormatters.digits(maxLength: 10),
        decoration: SDGAInputDecoration(
          label: SDGALabel(l10n.patternNationalIdLabel, required: true),
          hintText: l10n.patternNationalIdHint,
          prefixIcon: const Icon(SDGAIconsStroke.userIdVerification),
        ),
        // 10 digits, starting with 1 or 2, with a valid check digit.
        validator: SDGAValidators.nationalId(
          context,
          errorRequiredText: l10n.patternNationalIdRequired,
          errorInvalidText: l10n.patternNationalIdInvalid,
        ),
      ),
      const SizedBox(height: SDGANumbers.spacingXL),
      SDGATextFormField(
        obscureText: _obscure,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.password],
        onFieldSubmitted: (_) => _signIn(),
        decoration: SDGAInputDecoration(
          label: SDGALabel(l10n.patternPasswordLabel, required: true),
          prefixIcon: const Icon(SDGAIconsStroke.lockPassword),
          suffixIcon: SDGAButton.icon(
            style: SDGAButtonStyle.transparent,
            size: SDGAWidgetSize.small,
            tooltip: _obscure
                ? l10n.patternPasswordShow
                : l10n.patternPasswordHide,
            icon: Icon(
              _obscure ? SDGAIconsStroke.view : SDGAIconsStroke.viewOff,
            ),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
        validator: (value) => (value == null || value.isEmpty)
            ? l10n.patternPasswordRequired
            : null,
      ),
      const SizedBox(height: SDGANumbers.spacingXL),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: SDGANumbers.spacingXL,
        runSpacing: SDGANumbers.spacingMD,
        children: [
          SDGACheckbox.layout(
            value: _remember,
            labelText: l10n.patternRememberMe,
            onChanged: (value) => setState(() => _remember = value ?? false),
          ),
          SDGALink(onPressed: () {}, child: Text(l10n.patternForgotPassword)),
        ],
      ),
      const SizedBox(height: SDGANumbers.spacing3XL),
      Center(
        child: SDGALink(
          style: SDGAWidgetStyle.neutral,
          size: SDGALinkSize.small,
          icon: const Icon(SDGAIconsStroke.linkSquare01),
          onPressed: () {},
          child: Text(
            l10n.patternPrivacyPolicy,
            semanticsLabel: l10n.patternOpensOutsideApp(
              l10n.patternPrivacyPolicy,
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildVerification(BuildContext context) {
    final l10n = context.l10n;
    return [
      SDGAPageHeading(
        title: Text(l10n.patternCodeHeading),
        description: Text(l10n.patternCodeIntro('0123')),
        textAlign: TextAlign.center,
        // Announced as the step replaces the sign in form.
        liveRegion: true,
      ),
      const SizedBox(height: SDGANumbers.spacing3XL),
      // One cell per digit over one text field: SMS autofill, paste and
      // Eastern Arabic digits work, and the digits always run left to right.
      SDGAOtpFormField(
        autofocus: true,
        onCompleted: (_) => _verify(),
        decoration: SDGAInputDecoration(
          label: SDGALabel(l10n.patternCodeLabel, required: true),
          errorMaxLines: 2,
        ),
        validator: (value) => (value == null || value.length != 6)
            ? l10n.patternCodeRequired
            : null,
      ),
      const SizedBox(height: SDGANumbers.spacingXL),
      // "Resend code in 0:59", then a link; the countdown starts when the
      // step is shown (the code was just sent) and again after a resend.
      SDGAOtpResend(
        onResend: () {
          showPatternToast(
            context,
            type: SDGAAlertType.success,
            title: l10n.patternCodeResent,
          );
          return true; // sent: count down again
        },
      ),
    ];
  }
}

class SignInPatternPage extends BasePatternPage {
  const SignInPatternPage({super.key});

  @override
  State<SignInPatternPage> createState() => _SignInPatternPageState();
}

class _SignInPatternPageState extends BasePatternPageState<SignInPatternPage> {
  SignInStep _step = SignInStep.credentials;
  bool _serverError = false;

  @override
  List<Object?> get screenConfig => [_step, _serverError];

  @override
  Widget buildScreen(BuildContext context) =>
      SignInScreen(initialStep: _step, showServerError: _serverError);

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.patternPropStep,
        value: _stepLabel(_step),
        values: SignInStep.values,
        getText: _stepLabel,
        onSelected: (step) => setState(() => _step = step),
      ),
      buildSwitchProperty(
        title: l10n.patternPropServerError,
        subtitle: l10n.patternPropServerErrorHint,
        value: _serverError,
        onChanged: (value) => setState(() => _serverError = value),
      ),
    ];
  }

  String _stepLabel(SignInStep step) => switch (step) {
    SignInStep.credentials => l10n.patternStepCredentials,
    SignInStep.verification => l10n.patternStepVerification,
  };
}
