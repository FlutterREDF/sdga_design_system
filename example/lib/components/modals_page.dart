import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

class ModalsPage extends BaseComponentsPage {
  const ModalsPage({super.key});

  @override
  State<ModalsPage> createState() => _ModalsPageState();
}

class _ModalsPageState extends BaseComponentsPageState<ModalsPage> {
  bool _showActions = true;
  bool _stackedActions = true;
  bool _showCloseButton = true;
  bool _showHeaderLeadingAction = false;
  bool _showHeaderTrailingAction = false;
  bool _dismissible = true;
  bool _snap = true;
  bool _constrainDialog = true;
  bool _pinActions = true;
  bool _longContent = true;

  SDGAButtonStyle get _openButtonStyle =>
      Theme.of(context).brightness == Brightness.light
      ? SDGAButtonStyle.primaryNeutral
      : SDGAButtonStyle.secondary;

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: SDGANumbers.spacingMD,
        runSpacing: SDGANumbers.spacingMD,
        children: [
          SDGAButton(
            style: _openButtonStyle,
            leadingIcon: const Icon(SDGAIconsStroke.sidebarBottom),
            onPressed: _openSheet,
            child: Text(l10n.modalsOpenSheet),
          ),
          SDGAButton(
            style: _openButtonStyle,
            leadingIcon: const Icon(SDGAIconsStroke.alertSquare),
            onPressed: _openDialog,
            child: Text(l10n.openDialog),
          ),
        ],
      ),
    );
  }

  void _openSheet() {
    showSDGAModal<void>(
      context: context,
      isDismissible: _dismissible,
      shouldCloseOnMinExtent: _dismissible,
      snap: _snap,
      builder: (context, scrollController) {
        // A modal with pinned actions scrolls its header and content itself,
        // with the sheet's controller; otherwise the whole modal scrolls.
        if (_pinActions) {
          return _buildModal(context, scrollController: scrollController);
        }
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          controller: scrollController,
          child: _buildModal(context),
        );
      },
    );
  }

  void _openDialog() {
    showSDGADialog<void>(
      context: context,
      builder: (context) => SDGAAlertDialog(
        // Caps the width so the text wraps into a compact dialog. Without
        // constraints, SDGA dialogs only enforce a 280px minimum width.
        constraints: _constrainDialog
            ? const BoxConstraints(maxWidth: 400)
            : null,
        title: Text(l10n.deleteFileTitle),
        content: Text(l10n.deleteFileContent),
        actions: [
          SDGAButton(
            size: SDGAWidgetSize.medium,
            style: SDGAButtonStyle.primaryNeutral,
            child: Text(l10n.delete),
            onPressed: () => Navigator.pop(context),
          ),
          SDGAButton(
            size: SDGAWidgetSize.medium,
            style: SDGAButtonStyle.secondaryOutline,
            child: Text(l10n.cancel),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildModal(
    BuildContext context, {
    ScrollController? scrollController,
  }) {
    final colors = SDGAColorScheme.of(context);
    SDGAButton button(String label, SDGAButtonStyle style) => SDGAButton(
      style: style,
      size: SDGAWidgetSize.medium,
      onPressed: () => Navigator.pop(context),
      child: Text(label),
    );
    SDGAButton headerButton(String label) => SDGAButton(
      style: SDGAButtonStyle.subtle,
      size: SDGAWidgetSize.small,
      onPressed: () {},
      child: Text(label),
    );
    final TextStyle bodyStyle = SDGATextStyles.textMediumRegular.copyWith(
      color: colors.texts.primaryParagraph,
    );

    return SDGAModal(
      pinActions: _pinActions,
      scrollController: scrollController,
      actionsDirection: _stackedActions ? Axis.vertical : Axis.horizontal,
      showCloseButton: _showCloseButton,
      headerLeadingAction: _showHeaderLeadingAction
          ? headerButton(l10n.modalsBack)
          : null,
      headerTrailingAction: _showHeaderTrailingAction
          ? headerButton(l10n.modalsHelp)
          : null,
      title: Text(l10n.modalsSheetTitle),
      actions: !_showActions
          ? null
          : _stackedActions
          ? [
              button(l10n.modalsConfirm, SDGAButtonStyle.primaryNeutral),
              button(l10n.modalsReschedule, SDGAButtonStyle.secondaryOutline),
              button(l10n.cancel, SDGAButtonStyle.subtle),
            ]
          : [
              button(l10n.cancel, SDGAButtonStyle.secondaryOutline),
              button(l10n.modalsConfirm, SDGAButtonStyle.primaryNeutral),
            ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.modalsSheetBody, style: bodyStyle),
          if (_longContent)
            for (int i = 1; i <= 6; i++) ...[
              const SizedBox(height: SDGANumbers.spacing3XL),
              Text(
                l10n.modalsSectionTitle(i),
                style: SDGATextStyles.textMediumSemiBold.copyWith(
                  color: colors.texts.defaultColor,
                ),
              ),
              const SizedBox(height: SDGANumbers.spacingXS),
              Text(l10n.modalsSectionBody, style: bodyStyle),
            ],
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildPropertySection(l10n.modalsSectionSheet),
      buildSwitchProperty(
        title: l10n.modalsPropPinActions,
        subtitle: l10n.modalsPropPinActionsHint,
        value: _pinActions,
        onChanged: (v) => setState(() => _pinActions = v),
      ),
      buildSwitchProperty(
        title: l10n.modalsPropLongContent,
        value: _longContent,
        onChanged: (v) => setState(() => _longContent = v),
      ),
      buildSwitchProperty(
        title: l10n.propActions,
        value: _showActions,
        onChanged: (v) => setState(() => _showActions = v),
      ),
      if (_showActions)
        buildSwitchProperty(
          title: l10n.modalsPropStackActions,
          value: _stackedActions,
          onChanged: (v) => setState(() => _stackedActions = v),
        ),
      buildSwitchProperty(
        title: l10n.modalsPropHeaderLeading,
        value: _showHeaderLeadingAction,
        onChanged: (v) => setState(() => _showHeaderLeadingAction = v),
      ),
      buildSwitchProperty(
        title: l10n.modalsPropHeaderTrailing,
        value: _showHeaderTrailingAction,
        onChanged: (v) => setState(() => _showHeaderTrailingAction = v),
      ),
      // A header end action takes the close button's place.
      if (!_showHeaderTrailingAction)
        buildSwitchProperty(
          title: l10n.propCloseButton,
          value: _showCloseButton,
          onChanged: (v) => setState(() => _showCloseButton = v),
        ),
      buildSwitchProperty(
        title: l10n.modalsPropDismissible,
        value: _dismissible,
        onChanged: (v) => setState(() => _dismissible = v),
      ),
      buildSwitchProperty(
        title: l10n.modalsPropSnap,
        value: _snap,
        onChanged: (v) => setState(() => _snap = v),
      ),
      buildPropertySection(l10n.modalsSectionDialog),
      buildSwitchProperty(
        title: l10n.modalsPropDialogMaxWidth,
        value: _constrainDialog,
        onChanged: (v) => setState(() => _constrainDialog = v),
      ),
    ];
  }
}
