import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import 'alert_examples.dart';

/// Whether the toast picks its layout from the screen width or is forced.
enum _Layout {
  auto(null),
  desktop(false),
  mobile(true);

  const _Layout(this.compact);

  final bool? compact;

  String label(AppLocalizations l10n) => switch (this) {
    _Layout.auto => l10n.toastLayoutAuto,
    _Layout.desktop => l10n.toastLayoutDesktop,
    _Layout.mobile => l10n.toastLayoutMobile,
  };
}

/// Where the "Show toast" demo places the toast.
enum _Position {
  auto(null),
  topStart(SDGAToastPosition.topStart),
  topCenter(SDGAToastPosition.topCenter),
  topEnd(SDGAToastPosition.topEnd),
  bottomStart(SDGAToastPosition.bottomStart),
  bottomCenter(SDGAToastPosition.bottomCenter),
  bottomEnd(SDGAToastPosition.bottomEnd);

  const _Position(this.position);

  final SDGAToastPosition? position;

  String label(AppLocalizations l10n) => switch (this) {
    _Position.auto => l10n.toastPositionAuto,
    _Position.topStart => l10n.toastPositionTopStart,
    _Position.topCenter => l10n.toastPositionTopCenter,
    _Position.topEnd => l10n.toastPositionTopEnd,
    _Position.bottomStart => l10n.toastPositionBottomStart,
    _Position.bottomCenter => l10n.toastPositionBottomCenter,
    _Position.bottomEnd => l10n.toastPositionBottomEnd,
  };
}

class NotificationToastPage extends BaseComponentsPage {
  const NotificationToastPage({super.key});

  @override
  State<NotificationToastPage> createState() => _NotificationToastPageState();
}

class _NotificationToastPageState
    extends BaseComponentsPageState<NotificationToastPage> {
  SDGAAlertType _type = SDGAAlertType.success;
  _Layout _layout = _Layout.auto;
  bool _dismissible = true;
  bool _dismissed = false;
  bool _showHelperText = true;
  bool _showActions = true;
  _Position _position = _Position.auto;
  bool _persistent = false;

  // The preview caps its width with a ConstrainedBox, whose intrinsic
  // height (used to fill the pane) is measured at the full pane width,
  // where the text wraps less: lay it out at its natural height instead.
  @override
  bool get wrapWithFill => false;

  @override
  Widget buildContent() {
    final bool compact =
        _layout.compact ??
        MediaQuery.sizeOf(context).width <
            SDGANotificationToast.compactBreakpoint;
    // Figma: subtle 32px buttons on desktop, full-width secondary 40px
    // buttons on mobile.
    SDGAButton action(String label, VoidCallback onPressed) => SDGAButton(
      style: compact ? SDGAButtonStyle.secondary : SDGAButtonStyle.subtle,
      size: compact ? SDGAWidgetSize.medium : SDGAWidgetSize.small,
      onPressed: onPressed,
      child: Text(label),
    );
    return Padding(
      // Room for the toast's shadow inside the clipped preview stage.
      padding: const EdgeInsets.all(SDGANumbers.spacing4XL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_dismissed)
            DismissedAlert(
              onShowAgain: () => setState(() => _dismissed = false),
            )
          else
            ConstrainedBox(
              // The Figma widths of the mobile and desktop toasts.
              constraints: BoxConstraints(maxWidth: compact ? 343 : 484),
              child: _buildToast(
                onDismissPressed: _dismissible
                    ? () => setState(() => _dismissed = true)
                    : null,
                actions: [
                  action(l10n.alertActionDetails, () {}),
                  action(l10n.alertActionLater, () {}),
                ],
              ),
            ),
          const SizedBox(height: SDGANumbers.spacing3XL),
          SDGAButton(
            style: SDGAButtonStyle.secondary,
            onPressed: () => _showToast(action),
            child: Text(l10n.toastShow),
          ),
        ],
      ),
    );
  }

  SDGANotificationToast _buildToast({
    VoidCallback? onDismissPressed,
    required List<Widget> actions,
  }) {
    return SDGANotificationToast(
      compact: _layout.compact,
      type: _type,
      icon: Icon(_type.exampleIcon),
      title: Text(_type.exampleTitle(l10n)),
      helperText: _showHelperText ? Text(_type.exampleHelper(l10n)) : null,
      onDismissPressed: onDismissPressed,
      actions: _showActions ? actions : null,
    );
  }

  /// Shows the configured toast over the app with
  /// `showSDGANotificationToast`. Its actions close it.
  void _showToast(SDGAButton Function(String, VoidCallback) action) {
    late final SDGANotificationToastController controller;
    controller = showSDGANotificationToast(
      context: context,
      persistent: _persistent,
      position: _position.position,
      toast: _buildToast(
        actions: [
          action(l10n.alertActionDetails, () => controller.close()),
          action(l10n.alertActionLater, () => controller.close()),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.propType,
        value: _type.label(l10n),
        values: SDGAAlertType.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _type = item),
      ),
      buildSelectionProperty(
        title: l10n.toastPropLayout,
        value: _layout.label(l10n),
        values: _Layout.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _layout = item),
      ),
      buildSwitchProperty(
        title: l10n.propHelperText,
        value: _showHelperText,
        onChanged: (v) => setState(() => _showHelperText = v),
      ),
      buildSwitchProperty(
        title: l10n.propActions,
        value: _showActions,
        onChanged: (v) => setState(() => _showActions = v),
      ),
      buildSelectionProperty(
        title: l10n.toastPropPosition,
        value: _position.label(l10n),
        values: _Position.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _position = item),
      ),
      buildSwitchProperty(
        title: l10n.toastPropPersistent,
        value: _persistent,
        onChanged: (v) => setState(() => _persistent = v),
      ),
      buildSwitchProperty(
        title: l10n.alertPropDismissible,
        value: _dismissible,
        onChanged: (v) => setState(() {
          _dismissible = v;
          _dismissed = false;
        }),
      ),
    ];
  }
}
