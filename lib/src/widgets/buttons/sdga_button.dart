import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/widgets/indicators/sdga_spinner.dart'
    show SDGAIconThemeSpinner;
import 'package:sdga_icons/sdga_icons.dart';

part 'sdga_button_style.dart';

const double _kGap = 4.0;

const Duration _kLoadingFadeDuration = Duration(milliseconds: 150);

const Set<WidgetState> _kLoadingIgnoredStates = <WidgetState>{
  WidgetState.pressed,
  WidgetState.hovered,
};

void _ignoreTap() {}

/// Defines the available sizes for close buttons in the SDGA design system.
///
/// Close buttons are specifically designed for dismissing dialogs or exiting functions.
/// The size variants ensure appropriate touch targets while maintaining visual hierarchy.
enum SDGACloseButtonSize {
  /// Extra small close button, typically 20x20 pixels.
  ///
  /// Best used in compact UI elements where space is limited but dismissal
  /// functionality is still needed.
  xSmall,

  /// Small close button, typically 24x24 pixels.
  ///
  /// Suitable for inline dismissible elements and smaller modal components.
  small,

  /// Medium close button, typically 32x32 pixels.
  ///
  /// Standard size for modal dialogs and larger dismissible components.
  /// Provides a balanced touch target while maintaining visual harmony.
  medium,

  /// Large close button, typically 40x40 pixels.
  ///
  /// Used for prominent UI elements that need maximum visibility and touch target area.
  /// Ideal for main modal windows or primary dismissal actions.
  large,
}

/// A customizable button widget that follows the Platform Code design system.
///
/// The [SDGAButton] widget provides different types of buttons that serve distinct purposes
/// in the user interface:
///
/// * Standard buttons ([SDGAButton]): Used for primary actions and common interactions
/// * Destructive buttons ([SDGAButton.destructive]): For irreversible actions requiring confirmation
/// * Menu buttons ([SDGAButton.menu]): Toggle buttons that reveal option menus
/// * Icon buttons ([SDGAButton.icon]): Buttons that use icons as their primary visual element
/// * Close buttons ([SDGAButton.close]): Specifically for dismissing dialogs or exiting functions
///
/// Each button type supports different emphasis levels through styles:
/// * High-emphasis: For critical calls-to-action and primary actions (using primary styles)
/// * Medium-emphasis: For important but secondary actions (using secondary styles)
/// * Low-emphasis: For routine or less critical actions (using subtle or transparent styles)
///
/// Examples of different button types:
///
/// ```dart
/// // Standard high-emphasis button with brand colors
/// SDGAButton(
///   style: SDGAButtonStyle.primaryBrand,
///   onPressed: () => print('Primary action'),
///   child: Text('Submit'),
/// )
///
/// // Destructive button for irreversible actions
/// SDGAButton.destructive(
///   style: SDGADestructiveButtonStyle.primary,
///   onPressed: () => showDeleteConfirmation(),
///   child: Text('Delete Account'),
/// )
///
/// // Menu button for displaying options
/// SDGAButton.menu(
///   style: SDGAButtonStyle.secondary,
///   onPressed: () => showMenu(),
///   child: Text('More Options'),
/// )
///
/// // Icon-only button
/// SDGAButton.icon(
///   icon: Icon(SDGAIconsStroke.add01),
///   tooltip: 'Add item',
///   onPressed: () => print('Add item'),
/// )
///
/// // Close button for dismissing dialogs
/// SDGAButton.close(
///   size: SDGACloseButtonSize.medium,
///   onPressed: () => Navigator.pop(context),
/// )
/// ```
///
/// See also:
///
///  * [SDGAButtonStyle], which defines the visual styles for standard buttons
///  * [SDGADestructiveButtonStyle], which defines styles for destructive actions
///  * [SDGAFabButtonStyle], which defines styles for floating action buttons
///  * [SDGACloseButtonSize], which defines size options for close buttons
class SDGAButton extends StatelessWidget {
  /// Creates a regular [SDGAButton] widget.
  const SDGAButton({
    super.key,
    this.size = SDGAWidgetSize.large,
    SDGAButtonStyle this.style = SDGAButtonStyle.primaryBrand,
    this.onPressed,
    this.onLongPress,
    this.onHover,
    this.onFocusChange,
    this.canRequestFocus = true,
    this.focusNode,
    this.autofocus = false,
    this.onColor = false,
    this.removeBackground = false,
    this.child,
    this.leadingIcon,
    this.trailingIcon,
    this.statesController,
    this.isSemanticButton,
    this.tooltip,
    this.maxLines,
    this.loading = false,
    this.loadingLabel,
  }) : _type = _SDGAButtonType.button,
       badge = null,
       badgeLabel = null,
       closeSize = SDGACloseButtonSize.large,
       destructiveStyle = null,
       fabStyle = null,
       icon = null;

  /// Creates a destructive [SDGAButton] widget.
  const SDGAButton.destructive({
    super.key,
    this.size = SDGAWidgetSize.large,
    SDGADestructiveButtonStyle style = SDGADestructiveButtonStyle.primary,
    this.onPressed,
    this.onLongPress,
    this.onHover,
    this.onFocusChange,
    this.canRequestFocus = true,
    this.focusNode,
    this.autofocus = false,
    this.onColor = false,
    this.removeBackground = false,
    this.child,
    this.leadingIcon,
    this.trailingIcon,
    this.statesController,
    this.isSemanticButton,
    this.tooltip,
    this.maxLines,
    this.loading = false,
    this.loadingLabel,
  }) : _type = _SDGAButtonType.destructiveButton,
       badge = null,
       badgeLabel = null,
       closeSize = SDGACloseButtonSize.large,
       destructiveStyle = style,
       style = null,
       fabStyle = null,
       icon = null;

  /// Creates an icon [SDGAButton] widget.
  const SDGAButton.icon({
    super.key,
    this.size = SDGAWidgetSize.large,
    SDGAButtonStyle this.style = SDGAButtonStyle.primaryBrand,
    this.onPressed,
    this.onLongPress,
    this.onHover,
    this.onFocusChange,
    this.canRequestFocus = true,
    this.focusNode,
    this.autofocus = false,
    this.onColor = false,
    this.removeBackground = false,
    required Widget this.icon,
    this.statesController,
    this.isSemanticButton,
    this.tooltip,
    this.loading = false,
    this.loadingLabel,
    this.badge,
    this.badgeLabel,
  }) : maxLines = null,
       _type = _SDGAButtonType.icon,
       closeSize = SDGACloseButtonSize.large,
       destructiveStyle = null,
       fabStyle = null,
       child = null,
       trailingIcon = null,
       leadingIcon = null;

  /// Creates a destructive icon [SDGAButton] widget.
  const SDGAButton.destructiveIcon({
    super.key,
    this.size = SDGAWidgetSize.large,
    SDGADestructiveButtonStyle style = SDGADestructiveButtonStyle.primary,
    this.onPressed,
    this.onLongPress,
    this.onHover,
    this.onFocusChange,
    this.canRequestFocus = true,
    this.focusNode,
    this.autofocus = false,
    this.onColor = false,
    this.removeBackground = false,
    required Widget this.icon,
    this.statesController,
    this.isSemanticButton,
    this.tooltip,
    this.loading = false,
    this.loadingLabel,
  }) : maxLines = null,
       _type = _SDGAButtonType.destructiveIcon,
       badge = null,
       badgeLabel = null,
       closeSize = SDGACloseButtonSize.large,
       destructiveStyle = style,
       style = null,
       fabStyle = null,
       child = null,
       trailingIcon = null,
       leadingIcon = null;

  /// Creates a floating action button (FAB) [SDGAButton] widget.
  const SDGAButton.fab({
    super.key,
    SDGAFabButtonStyle style = SDGAFabButtonStyle.primaryBrand,
    this.onPressed,
    this.onLongPress,
    this.onHover,
    this.onFocusChange,
    this.canRequestFocus = true,
    this.focusNode,
    this.autofocus = false,
    this.onColor = false,
    this.removeBackground = false,
    this.child,
    required Widget this.icon,
    this.statesController,
    this.isSemanticButton,
    this.tooltip,
    this.maxLines,
    this.loading = false,
    this.loadingLabel,
  }) : _type = _SDGAButtonType.fab,
       badge = null,
       badgeLabel = null,
       closeSize = SDGACloseButtonSize.large,
       size = SDGAWidgetSize.large,
       fabStyle = style,
       destructiveStyle = null,
       style = null,
       trailingIcon = null,
       leadingIcon = null;

  /// Creates a menu [SDGAButton] widget.
  const SDGAButton.menu({
    super.key,
    this.size = SDGAWidgetSize.large,
    SDGAButtonStyle this.style = SDGAButtonStyle.primaryBrand,
    this.onPressed,
    this.onLongPress,
    this.onHover,
    this.onFocusChange,
    this.canRequestFocus = true,
    this.focusNode,
    this.autofocus = false,
    this.child,
    this.leadingIcon,
    this.statesController,
    this.isSemanticButton,
    this.tooltip,
    this.maxLines,
  }) : _type = _SDGAButtonType.menu,
       badge = null,
       badgeLabel = null,
       loading = false,
       loadingLabel = null,
       closeSize = SDGACloseButtonSize.large,
       onColor = false,
       removeBackground = false,
       destructiveStyle = null,
       fabStyle = null,
       icon = null,
       trailingIcon = null;

  /// Creates a close [SDGAButton] widget.
  const SDGAButton.close({
    super.key,
    SDGACloseButtonSize size = SDGACloseButtonSize.large,
    this.onPressed,
    this.onLongPress,
    this.onHover,
    this.onFocusChange,
    this.canRequestFocus = true,
    this.focusNode,
    this.autofocus = false,
    this.onColor = false,
    this.removeBackground = false,
    this.icon,
    this.statesController,
    this.isSemanticButton,
    this.tooltip,
  }) : maxLines = null,
       loading = false,
       loadingLabel = null,
       _type = _SDGAButtonType.close,
       badge = null,
       badgeLabel = null,
       size = SDGAWidgetSize.large,
       closeSize = size,
       style = null,
       destructiveStyle = null,
       fabStyle = null,
       child = null,
       trailingIcon = null,
       leadingIcon = null;

  /// Called when the button is tapped or otherwise activated.
  ///
  /// If this callback and [onLongPress] are null, then the button will be disabled.
  final VoidCallback? onPressed;

  /// Called when the button is long-pressed.
  ///
  /// If this callback and [onPressed] are null, then the button will be disabled.
  final VoidCallback? onLongPress;

  /// Called when a pointer enters or exits the button response area.
  ///
  /// The value passed to the callback is true if a pointer has entered this
  /// part of the material and false if a pointer has exited this part of the
  /// material.
  final ValueChanged<bool>? onHover;

  /// Handler called when the focus changes.
  ///
  /// Called with true if this widget's node gains focus, and false if it loses
  /// focus.
  final ValueChanged<bool>? onFocusChange;

  /// {@macro flutter.widgets.Focus.canRequestFocus}
  final bool canRequestFocus;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// {@macro material_ui.inkwell.statesController}
  final WidgetStatesController? statesController;

  /// Determine whether this subtree represents a button.
  ///
  /// If this is null, the screen reader will not announce "button" when this
  /// is focused. This is useful when we traverse the menu system.
  ///
  /// Defaults to true.
  final bool? isSemanticButton;

  /// Typically the button's label.
  ///
  /// {@template sdga.text_style}
  /// The [TextStyle] of the text widgets is configured automatically using
  /// a [DefaultTextStyle] and therefore should not be explicitly given in the
  /// text widgets.
  /// {@endtemplate}
  ///
  /// {@macro flutter.widgets.ProxyWidget.child}
  final Widget? child;

  /// Defines the size of this button.
  final SDGAWidgetSize size;

  /// Defines the size of this button.
  final SDGACloseButtonSize closeSize;

  /// Customizes this button's appearance.
  final SDGAButtonStyle? style;

  /// Customizes this destructive button's appearance.
  final SDGADestructiveButtonStyle? destructiveStyle;

  /// Customizes this fab's appearance.
  final SDGAFabButtonStyle? fabStyle;

  /// Indicates whether the button is on a darker background.
  final bool onColor;

  /// The icon to display inside the button.
  ///
  /// {@template sdga.icon_style}
  /// The [Icon.size] and [Icon.color] of the icon is configured automatically
  /// using an [IconTheme] and therefore should not be explicitly given in the
  /// icon widget.
  /// {@endtemplate}
  ///
  /// See [Icon], [ImageIcon].
  final Widget? icon;

  /// A widget to display before the child.
  ///
  /// Typically an [Icon].
  ///
  /// {@macro sdga.icon_style}
  ///
  /// See [Icon], [ImageIcon].
  final Widget? leadingIcon;

  /// A widget to display after the child.
  ///
  /// Typically an [Icon].
  ///
  /// {@macro sdga.icon_style}
  ///
  /// See [Icon], [ImageIcon].
  final Widget? trailingIcon;

  /// Determines whether the background of the widget should be removed.
  final bool removeBackground;

  /// Text that describes the action that will occur when the button is pressed or
  /// hovered over.
  ///
  /// This text is displayed when the user long-presses or hovers over the button
  /// in a tooltip. This string is also used for accessibility.
  ///
  /// If null, the button will not display a tooltip.
  ///
  /// A [SDGAButton.close] with the default "X" [icon] and no tooltip is still
  /// announced by screen readers, with the localized
  /// [MaterialLocalizations.closeButtonTooltip] ("Close") as its label. Give
  /// a tooltip to use another label.
  final String? tooltip;

  /// The maximum number of lines for the label ([child]).
  ///
  /// The label always shrinks to the width the button is given. By default
  /// (null) a label that doesn't fit wraps onto more lines and the button
  /// grows taller, as Flutter's own buttons do, so that nothing is cut off
  /// with large text. The button never gets shorter than its usual height.
  ///
  /// As with Flutter's buttons, a label is laid out with the width left by
  /// the icons, so a [Row] label should use `mainAxisSize: MainAxisSize.min`,
  /// or it stretches the button to the full width.
  ///
  /// Set it to `1` to keep the button one line high and end a label that
  /// doesn't fit with an ellipsis instead. Only use this for short, known
  /// labels: text cut off at large text sizes can't be read.
  ///
  /// Applies to [Text] labels through the [DefaultTextStyle]; a [Text] that
  /// sets its own `maxLines` wins.
  final int? maxLines;

  /// Whether the button is busy with the action it started, for example
  /// sending a form.
  ///
  /// While loading, a spinner replaces the label and icons, centered and in
  /// the label's color, and the button keeps its exact size, so nothing
  /// around it moves. Taps, long presses and keyboard activation are
  /// ignored, so the action can't be started twice, but the button keeps its
  /// colors (it doesn't look disabled) and its focus. Screen readers still
  /// read its label and "button", followed by [loadingLabel], and hear
  /// [loadingLabel] when loading starts.
  ///
  /// Keep [onPressed] set while loading: a button without callbacks is
  /// disabled as usual, and then shows the spinner in the disabled colors.
  ///
  /// Use it instead of swapping the button for an [SDGASpinner], which
  /// changes the layout and drops the button's label for screen readers:
  ///
  /// ```dart
  /// BlocBuilder<ApplicationCubit, ApplicationState>(
  ///   builder: (context, state) => SDGAButton(
  ///     loading: state.isSubmitting,
  ///     onPressed: () => context.read<ApplicationCubit>().submit(),
  ///     child: const Text('Submit'),
  ///   ),
  /// )
  /// ```
  ///
  /// [SDGAButton.menu] and [SDGAButton.close] have no loading state: a menu
  /// that loads its options shows that in the menu, and closing shouldn't
  /// wait.
  ///
  /// Defaults to false.
  final bool loading;

  /// What screen readers hear after the label while [loading], and when
  /// loading starts, for example "جارٍ الإرسال" ("Sending").
  ///
  /// Defaults to [SDGALocalizations.buttonLoadingLabel] ("Loading").
  final String? loadingLabel;

  /// A badge at the top end corner of an [SDGAButton.icon], usually an
  /// [SDGABadge] with the number of unread notifications, or a dot
  /// (`SDGABadge()`) for "something new".
  ///
  /// Screen readers hear the button's [tooltip] (its label) followed by
  /// [badgeLabel]: "Notifications, 3 unread". Give the button a [tooltip],
  /// as every icon button needs one.
  ///
  /// ```dart
  /// SDGAButton.icon(
  ///   icon: const Icon(SDGAIconsStroke.notification01),
  ///   tooltip: 'Notifications',
  ///   badge: unread > 0 ? SDGABadge(count: unread) : null,
  ///   onPressed: _openNotifications,
  /// )
  /// ```
  ///
  /// Since 2.0.0.
  final SDGABadge? badge;

  /// What screen readers hear after the button's label when it has a
  /// [badge], for example "3 غير مقروءة".
  ///
  /// Defaults to [SDGALocalizations.badgeCountLabel] with the badge's count
  /// ("3 unread"), or [SDGALocalizations.badgeDotLabel] ("New") for a dot.
  ///
  /// Since 2.0.0.
  final String? badgeLabel;

  final _SDGAButtonType _type;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final buttonStyle = _SDGAButtonStyle.fromStyle(
      _type,
      style ?? fabStyle?.normalStyle ?? SDGAButtonStyle.primaryBrand,
      destructiveStyle ?? SDGADestructiveButtonStyle.primary,
      onColor,
      colors,
    );
    final bool interactive = onPressed != null || onLongPress != null;
    // While loading, the button looks and behaves like an idle enabled
    // button: no pressed or hovered colors, as it can't be pressed.
    Set<WidgetState> effective(Set<WidgetState> states) =>
        loading ? states.difference(_kLoadingIgnoredStates) : states;
    Widget child = SDGAAction(
      // Taps are swallowed rather than removed, so the button stays enabled
      // and focusable (and keeps its focus) while loading.
      onTap: loading ? (interactive ? _ignoreTap : null) : onPressed,
      onLongPress: loading ? null : onLongPress,
      enableFeedback: !loading,
      // No tap action for screen readers while loading.
      excludeFromSemantics: loading,
      mouseCursor: loading && interactive ? SystemMouseCursors.basic : null,
      autofocus: autofocus,
      onFocusChange: onFocusChange,
      canRequestFocus: canRequestFocus,
      onHover: onHover,
      focusNode: focusNode,
      statesController: statesController,
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => SDGAUtils.resolveWidgetState(
          effective(states),
          fallback: removeBackground
              ? SDGAColorScheme.of(context).backgrounds.white.withAlpha(0)
              : buttonStyle.background,
          disabled: buttonStyle.backgroundDisabled,
          pressed: buttonStyle.backgroundPressed,
          selected: buttonStyle.backgroundSelected,
          hovered: buttonStyle.backgroundHovered,
          focused: buttonStyle.backgroundFocused,
        ),
      ),
      border: WidgetStateProperty.resolveWith(
        (states) => SDGAUtils.resolveWidgetState(
          effective(states),
          fallback: buttonStyle.border,
          disabled: buttonStyle.borderDisabled,
          focused: buttonStyle.borderFocused,
        ),
      ),
      textColor: WidgetStateProperty.resolveWith(
        (states) => SDGAUtils.resolveWidgetState(
          effective(states),
          fallback: buttonStyle.text,
          disabled: buttonStyle.textDisabled,
          hovered: buttonStyle.textHovered ?? buttonStyle.text,
          pressed: buttonStyle.textPressed ?? buttonStyle.text,
          selected: buttonStyle.textSelected ?? buttonStyle.text,
        ),
      ),
      borderRadius: BorderRadius.all(
        Radius.circular(
          _type == _SDGAButtonType.fab || _type == _SDGAButtonType.close
              ? SDGAConstants.radius9999
              : SDGANumbers.radiusSmall,
        ),
      ),
      child: ConstrainedBox(
        constraints: _getButtonConstraints(
          type: _type,
          size: size,
          closeSize: closeSize,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: _verticalPadding,
            horizontal: _horizontalPadding,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: _canLoad
                ? _SDGAButtonLoadingContent(
                    loading: loading,
                    spinnerSize: size == SDGAWidgetSize.small ? 16 : 20,
                    child: _buildContent(),
                  )
                : _buildContent(),
          ),
        ),
      ),
    );

    // Always a Stack, so the button keeps its state (focus, hover) when a
    // badge appears or goes away.
    child = Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        child,
        if (badge != null)
          PositionedDirectional(
            top: -SDGANumbers.spacingXS,
            end: -SDGANumbers.spacingXS,
            // Read with the button, from badgeLabel.
            child: IgnorePointer(
              child: ExcludeSemantics(
                // The button doesn't grow with the text, so a badge that
                // did would hide its icon.
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.34,
                  child: badge!,
                ),
              ),
            ),
          ),
      ],
    );

    if (tooltip != null) {
      child = SDGATooltip(
        body: Text(tooltip!),
        semanticMessage: tooltip!,
        child: child,
      );
    }

    // The default "X" has no text, so give it the "Close" label screen
    // readers expect, as Flutter's CloseButton does. A tooltip replaces it.
    final String? closeLabel =
        _type == _SDGAButtonType.close && icon == null && tooltip == null
        ? Localizations.of<MaterialLocalizations>(
            context,
            MaterialLocalizations,
          )?.closeButtonTooltip
        : null;

    final String? busyLabel = loading
        ? loadingLabel ?? SDGALocalizations.of(context).buttonLoadingLabel
        : null;
    final String? effectiveBadgeLabel = badge == null
        ? null
        : badgeLabel ?? _defaultBadgeLabel(context, badge!.count);
    // The value is read right after the label: "Notifications, 3 unread".
    final String? semanticValue = switch ((effectiveBadgeLabel, busyLabel)) {
      (final String badge, final String busy) => '$badge, $busy',
      (final String badge, null) => badge,
      (null, final String? busy) => busy,
    };

    child = MergeSemantics(
      child: Semantics(
        container: true,
        enabled: interactive,
        button: isSemanticButton ?? true,
        label: closeLabel,
        // The value is read right after the label ("Submit, Loading,
        // button"), even with hints turned off, unlike a hint.
        value: semanticValue,
        child: DefaultTextStyle(
          style: _textStyle,
          // A label that wraps is centered, like a single line, and only as
          // wide as its longest line, so the icons stay next to it.
          textAlign: TextAlign.center,
          textWidthBasis: TextWidthBasis.longestLine,
          maxLines: maxLines,
          overflow: maxLines == null
              ? TextOverflow.clip
              : TextOverflow.ellipsis,
          child: IconTheme.merge(
            data: IconThemeData(size: _iconSize),
            child: child,
          ),
        ),
      ),
    );

    if (!_canLoad) return child;
    return _SDGAButtonLoadingAnnouncer(
      loading: loading,
      message: busyLabel,
      child: child,
    );
  }

  static String _defaultBadgeLabel(BuildContext context, int? count) {
    final SDGALocalizations l10n = SDGALocalizations.of(context);
    return count == null || count <= 0
        ? l10n.badgeDotLabel
        : l10n.badgeCountLabel(count);
  }

  bool get _canLoad =>
      _type != _SDGAButtonType.menu && _type != _SDGAButtonType.close;

  Widget _buildContent() {
    if (_type == _SDGAButtonType.close) {
      return icon ?? const Icon(SDGAIconsStroke.cancel01);
    } else {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingIcon != null) ...[
            leadingIcon!,
            if (trailingIcon != null || child != null || icon != null)
              const SizedBox(width: _kGap),
          ],
          if (icon != null) ...[
            icon!,
            if (trailingIcon != null || child != null)
              const SizedBox(width: _kGap),
          ],
          // Loose, so a label that fits keeps its own width, and one that
          // doesn't shrinks to the space left by the icons (see [maxLines]).
          // A loose Flexible is fine in a min-size Row with unbounded width.
          if (child != null) Flexible(child: child!),
          if (trailingIcon != null || _type == _SDGAButtonType.menu) ...[
            if (child != null) const SizedBox(width: _kGap),
            trailingIcon ?? const Icon(SDGAIconsStroke.arrowDown01),
          ],
        ],
      );
    }
  }

  TextStyle get _textStyle {
    switch (size) {
      case SDGAWidgetSize.small:
        return SDGATextStyles.textExtraSmallMedium;
      case SDGAWidgetSize.medium:
        return SDGATextStyles.textSmallMedium;
      case SDGAWidgetSize.large:
        return SDGATextStyles.textMediumMedium;
    }
  }

  double get _iconSize {
    if (_type == _SDGAButtonType.close) {
      switch (closeSize) {
        case SDGACloseButtonSize.xSmall:
          return SDGAIconSizes.extraExtraSmall;
        case SDGACloseButtonSize.small:
          return SDGAIconSizes.extraSmall;
        case SDGACloseButtonSize.medium:
          return SDGAIconSizes.small;
        case SDGACloseButtonSize.large:
          return SDGAIconSizes.medium;
      }
    } else {
      switch (size) {
        case SDGAWidgetSize.small:
          return _type == _SDGAButtonType.menu
              ? SDGAIconSizes.extraExtraSmall
              : SDGAIconSizes.extraSmall;
        case SDGAWidgetSize.medium:
          return _type == _SDGAButtonType.menu
              ? SDGAIconSizes.extraSmall
              : SDGAIconSizes.small;
        case SDGAWidgetSize.large:
          return _type == _SDGAButtonType.menu
              ? SDGAIconSizes.small
              : SDGAIconSizes.medium;
      }
    }
  }

  bool get _removePadding {
    return (_type == _SDGAButtonType.close ||
        _type == _SDGAButtonType.icon ||
        _type == _SDGAButtonType.destructiveIcon ||
        (_type == _SDGAButtonType.fab && child == null));
  }

  double get _horizontalPadding {
    if (_removePadding) return 0;
    switch (size) {
      case SDGAWidgetSize.small:
        return SDGAConstants.spacing2;
      case SDGAWidgetSize.medium:
        return SDGAConstants.spacing2;
      case SDGAWidgetSize.large:
        return SDGAConstants.spacing4;
    }
  }

  double get _verticalPadding {
    if (_removePadding) return 0;
    switch (size) {
      case SDGAWidgetSize.small:
        return _type == _SDGAButtonType.menu ? 3 : 7;
      case SDGAWidgetSize.medium:
        return _type == _SDGAButtonType.menu ? 6 : 8;
      case SDGAWidgetSize.large:
        return _type == _SDGAButtonType.menu ? 8 : 10;
    }
  }
}

/// Shows a spinner over the button's content while [loading], and hides the
/// content without taking it out of the layout or the semantics tree, so the
/// button keeps its size and its label.
class _SDGAButtonLoadingContent extends StatelessWidget {
  const _SDGAButtonLoadingContent({
    required this.loading,
    required this.spinnerSize,
    required this.child,
  });

  final bool loading;
  final double spinnerSize;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        AnimatedOpacity(
          opacity: loading ? 0 : 1,
          duration: _kLoadingFadeDuration,
          // The hidden label stays the button's semantic label.
          alwaysIncludeSemantics: true,
          child: child,
        ),
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: _kLoadingFadeDuration,
            child: loading
                // Centered on the content, and allowed to be larger than a
                // short label without growing the button.
                ? OverflowBox(
                    maxWidth: double.infinity,
                    maxHeight: double.infinity,
                    child: SDGAIconThemeSpinner(dimension: spinnerSize),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}

/// Announces [message] when [loading] starts.
///
/// Uses [SemanticsService.sendAnnouncement] where the platform supports it.
/// Elsewhere (Android) it adds a polite live region with [message] behind
/// the button while loading, which TalkBack reads when it appears.
class _SDGAButtonLoadingAnnouncer extends StatefulWidget {
  const _SDGAButtonLoadingAnnouncer({
    required this.loading,
    required this.message,
    required this.child,
  });

  final bool loading;
  final String? message;
  final Widget child;

  @override
  State<_SDGAButtonLoadingAnnouncer> createState() =>
      _SDGAButtonLoadingAnnouncerState();
}

class _SDGAButtonLoadingAnnouncerState
    extends State<_SDGAButtonLoadingAnnouncer> {
  final GlobalKey _buttonKey = GlobalKey();

  // Only a change to loading is announced, not a button built loading.
  bool _liveRegion = false;

  @override
  void didUpdateWidget(_SDGAButtonLoadingAnnouncer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.loading) {
      _liveRegion = false;
    } else if (!oldWidget.loading && widget.message != null) {
      if (MediaQuery.maybeSupportsAnnounceOf(context) ?? false) {
        SemanticsService.sendAnnouncement(
          View.of(context),
          widget.message!,
          Directionality.of(context),
        ).catchError((Object exception, StackTrace stack) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: exception,
              stack: stack,
              library: 'sdga_design_system',
              context: ErrorDescription('while announcing a loading button'),
            ),
          );
        });
      } else {
        _liveRegion = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget button = KeyedSubtree(key: _buttonKey, child: widget.child);
    // The Stack is only there while the live region is, so the button's
    // semantics node is otherwise the root of its render tree. The global
    // key keeps the button (and its focus) when the Stack comes and goes.
    if (!_liveRegion) return button;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        // Behind the button, so touch exploration finds the button.
        Positioned.fill(
          child: Semantics(
            container: true,
            liveRegion: true,
            label: widget.message,
          ),
        ),
        button,
      ],
    );
  }
}
