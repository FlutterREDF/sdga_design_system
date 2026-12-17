import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// The user's account as a screen of its own.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SDGAScaffold(
      appBar: SDGAAppBar(title: Text(context.l10n.patternTabAccount)),
      body: const AccountView(),
    );
  }
}

/// The user's profile and settings.
///
/// Pattern: a profile card, then grouped list tiles (switch tiles for
/// settings that apply at once, tiles with a chevron for ones that open a
/// choice, the external-link icon on links that leave the app), sign out,
/// and account deletion last, behind a destructive confirmation. Language
/// and dark mode here change the example app itself.
class AccountView extends StatefulWidget {
  const AccountView({super.key});

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> {
  bool _notifications = true;
  bool _biometrics = false;

  Future<void> _chooseLanguage() async {
    final l10n = context.l10n;
    final AppSettings? settings = AppSettings.maybeOf(context);
    final String current = Localizations.localeOf(context).languageCode;
    final String? chosen = await showSDGAModal<String>(
      context: context,
      builder: (context, controller) => SingleChildScrollView(
        controller: controller,
        child: SDGAModal(
          title: Text(l10n.patternLanguage),
          padChildHorizontally: false,
          child: RadioGroup<String>(
            groupValue: current,
            onChanged: (code) => Navigator.pop(context, code),
            // Each language is named in its own language.
            child: const Column(
              children: [
                SDGARadioListTile<String>(value: 'ar', title: Text('العربية')),
                SDGARadioListTile<String>(value: 'en', title: Text('English')),
              ],
            ),
          ),
        ),
      ),
    );
    if (chosen != null && chosen != current) {
      settings?.changeLocale(Locale(chosen));
    }
  }

  Future<void> _signOut() async {
    final l10n = context.l10n;
    final bool? confirmed = await showSDGADialog<bool>(
      context: context,
      builder: (dialogContext) => SDGAAlertDialog(
        title: Text(l10n.patternSignOutTitle),
        content: Text(l10n.patternSignOutMessage),
        showCloseButton: false,
        constraints: const BoxConstraints(maxWidth: 400),
        actions: [
          SDGAButton(
            size: SDGAWidgetSize.medium,
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.patternSignOut),
          ),
          SDGAButton(
            style: SDGAButtonStyle.secondaryOutline,
            size: SDGAWidgetSize.medium,
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.patternCancel),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) _openSignIn();
  }

  Future<void> _deleteAccount() async {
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
        title: Text(l10n.patternDeleteTitle),
        content: Text(l10n.patternDeleteMessage),
        constraints: const BoxConstraints(maxWidth: 400),
        actions: [
          SDGAButton.destructive(
            size: SDGAWidgetSize.medium,
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.patternDeleteAccount),
          ),
          SDGAButton(
            style: SDGAButtonStyle.secondaryOutline,
            size: SDGAWidgetSize.medium,
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.patternCancel),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    showPatternToast(
      context,
      type: SDGAAlertType.success,
      icon: SDGAIconsStroke.checkmarkCircle02,
      title: l10n.patternAccountDeleted,
    );
    _openSignIn();
  }

  void _openSignIn() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (context) => const SignInScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = SDGAColorScheme.of(context);
    final AppSettings? settings = AppSettings.maybeOf(context);
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    const Widget chevron = Icon(SDGAIconsStroke.arrowRight01);

    return SDGAPageBody(
      children: [
        SDGACard(
          effect: SDGACardEffect.stroke,
          primaryAction: SDGAButton(
            style: SDGAButtonStyle.secondaryOutline,
            size: SDGAWidgetSize.medium,
            leadingIcon: const Icon(SDGAIconsStroke.userEdit01),
            onPressed: () {},
            child: Text(l10n.patternEditProfile),
          ),
          child: Row(
            children: [
              SDGAAvatar.initials(
                initials: l10n.patternUserInitials,
                size: SDGAAvatarSizes.large,
              ),
              const SizedBox(width: SDGANumbers.spacingXL),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.patternUserName,
                      style: SDGATextStyles.textLargeSemiBold.copyWith(
                        color: colors.texts.display,
                      ),
                    ),
                    const SizedBox(height: SDGANumbers.spacingXS),
                    Text(
                      ltr('1•••••••89'),
                      semanticsLabel: l10n.patternNationalIdEndingIn('89'),
                      style: SDGATextStyles.textSmallRegular.copyWith(
                        color: colors.texts.secondaryParagraph,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _Section(
          title: l10n.patternPreferences,
          children: [
            SDGASwitchListTile(
              leading: const Icon(SDGAIconsStroke.notification01),
              title: Text(l10n.patternNotifications),
              subtitle: Text(l10n.patternNotificationsSubtitle),
              value: _notifications,
              onChanged: (value) => setState(() => _notifications = value),
            ),
            SDGAListTile(
              leading: const Icon(SDGAIconsStroke.globe02),
              title: Text(l10n.patternLanguage),
              subtitle: Text(arabic ? 'العربية' : 'English'),
              trailing: chevron,
              onTap: _chooseLanguage,
            ),
            SDGASwitchListTile(
              leading: const Icon(SDGAIconsStroke.moon02),
              title: Text(l10n.patternDarkMode),
              value: dark,
              onChanged: settings == null
                  ? null
                  : (value) => settings.changeThemeMode(
                      value ? ThemeMode.dark : ThemeMode.light,
                    ),
            ),
          ],
        ),
        _Section(
          title: l10n.patternSecurity,
          children: [
            SDGAListTile(
              leading: const Icon(SDGAIconsStroke.lockPassword),
              title: Text(l10n.patternChangePassword),
              trailing: chevron,
              onTap: () {},
            ),
            SDGASwitchListTile(
              leading: const Icon(SDGAIconsStroke.fingerprintScan),
              title: Text(l10n.patternBiometrics),
              value: _biometrics,
              onChanged: (value) => setState(() => _biometrics = value),
            ),
          ],
        ),
        _Section(
          title: l10n.patternHelp,
          children: [
            SDGAListTile(
              leading: const Icon(SDGAIconsStroke.helpCircle),
              title: Text(l10n.patternHelpCenter),
              trailing: chevron,
              onTap: () {},
            ),
            SDGAListTile(
              leading: const Icon(SDGAIconsStroke.customerSupport),
              title: Text(l10n.patternContactUs),
              trailing: chevron,
              onTap: () {},
            ),
            SDGAListTile(
              leading: const Icon(SDGAIconsStroke.shield01),
              title: Text(
                l10n.patternPrivacyPolicy,
                semanticsLabel: l10n.patternOpensOutsideApp(
                  l10n.patternPrivacyPolicy,
                ),
              ),
              trailing: const Icon(SDGAIconsStroke.linkSquare01),
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: SDGANumbers.spacing4XL),
        SDGAButton(
          style: SDGAButtonStyle.secondaryOutline,
          leadingIcon: const Icon(SDGAIconsStroke.logout01),
          onPressed: _signOut,
          child: Text(l10n.patternSignOut),
        ),
        const SizedBox(height: SDGANumbers.spacingLG),
        SDGAButton.destructive(
          style: SDGADestructiveButtonStyle.transparent,
          leadingIcon: const Icon(SDGAIconsStroke.delete02),
          onPressed: _deleteAccount,
          child: Text(l10n.patternDeleteAccount),
        ),
      ],
    );
  }
}

/// A titled group of list tiles.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: SDGANumbers.spacing4XL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: SDGATextStyles.textSmallSemiBold.copyWith(
                color: colors.texts.secondaryParagraph,
              ),
            ),
          ),
          const SizedBox(height: SDGANumbers.spacingMD),
          ...children,
        ],
      ),
    );
  }
}

class SettingsPatternPage extends BasePatternPage {
  const SettingsPatternPage({super.key});

  @override
  State<SettingsPatternPage> createState() => _SettingsPatternPageState();
}

class _SettingsPatternPageState
    extends BasePatternPageState<SettingsPatternPage> {
  @override
  bool get noProperties => true;

  @override
  Widget buildScreen(BuildContext context) => const SettingsScreen();
}
