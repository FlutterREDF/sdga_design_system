part of 'sdga_button.dart';

BoxConstraints _min(double width, double height) =>
    BoxConstraints(minWidth: width, minHeight: height);
BoxConstraints _minSquare(double dimension) =>
    BoxConstraints(minWidth: dimension, minHeight: dimension);
BoxConstraints _allSquare(double dimension) => BoxConstraints(
  minWidth: dimension,
  minHeight: dimension,
  maxWidth: dimension,
  maxHeight: dimension,
);

BoxConstraints _getButtonConstraints({
  required SDGAWidgetSize size,
  required SDGACloseButtonSize closeSize,
  required _SDGAButtonType type,
}) {
  switch (type) {
    case _SDGAButtonType.fab:
    case _SDGAButtonType.button:
    case _SDGAButtonType.destructiveButton:
      switch (size) {
        case SDGAWidgetSize.small:
          return _minSquare(32);
        case SDGAWidgetSize.medium:
          return _minSquare(40);
        case SDGAWidgetSize.large:
          return _minSquare(44);
      }
    case _SDGAButtonType.icon:
    case _SDGAButtonType.destructiveIcon:
      switch (size) {
        case SDGAWidgetSize.small:
          return _allSquare(24);
        case SDGAWidgetSize.medium:
          return _allSquare(32);
        case SDGAWidgetSize.large:
          return _allSquare(44);
      }
    case _SDGAButtonType.menu:
      switch (size) {
        case SDGAWidgetSize.small:
          return _min(28, 24);
        case SDGAWidgetSize.medium:
          return _min(40, 32);
        case SDGAWidgetSize.large:
          return _min(52, 40);
      }
    case _SDGAButtonType.close:
      switch (closeSize) {
        case SDGACloseButtonSize.xSmall:
          return _allSquare(20);
        case SDGACloseButtonSize.small:
          return _allSquare(24);
        case SDGACloseButtonSize.medium:
          return _allSquare(32);
        case SDGACloseButtonSize.large:
          return _allSquare(40);
      }
  }
}

/// Defines the available visual styles for standard SDGA buttons.
///
/// These styles implement a hierarchical system of emphasis levels (high, medium, and low)
/// to guide users through the interface. Each style is designed to convey a specific
/// level of importance for the associated action.
enum SDGAButtonStyle {
  /// High-emphasis primary button style with neutral coloring.
  ///
  /// Used for primary actions that don't need brand emphasis but should still
  /// stand out as important calls-to-action.
  primaryNeutral,

  /// High-emphasis primary button style with brand coloring.
  ///
  /// Reserved for the most critical calls-to-action that need maximum visibility
  /// and brand association.
  primaryBrand,

  /// Medium-emphasis button style.
  ///
  /// Used for important but not critical actions that need clear visibility
  /// while maintaining visual hierarchy below primary actions.
  secondary,

  /// Medium-emphasis button style with an outline.
  ///
  /// Provides a balanced visual weight for secondary actions while using borders
  /// instead of solid backgrounds.
  secondaryOutline,

  /// Low-emphasis button style with minimal visual weight.
  ///
  /// Used for actions that should be discoverable but not compete with
  /// higher-emphasis elements for attention.
  subtle,

  /// Lowest-emphasis button style without background.
  ///
  /// Used for actions that need to be available but should blend
  /// completely with their container, maintaining the lightest possible visual presence.
  transparent,
}

/// Defines the available styles for floating action buttons (FABs) in the SDGA design system.
///
/// FABs are a specialized type of button that maintain consistency with standard button styles
/// while providing a prominent, floating interface element for important actions.
enum SDGAFabButtonStyle {
  /// High-emphasis FAB style with neutral coloring.
  ///
  /// Used for primary floating actions that don't require brand emphasis.
  /// Maps to the standard primary neutral button style.
  primaryNeutral(SDGAButtonStyle.primaryNeutral),

  /// High-emphasis FAB style with brand coloring.
  ///
  /// Used for the most important floating actions that need brand emphasis.
  /// Maps to the standard primary brand button style.
  primaryBrand(SDGAButtonStyle.primaryBrand),

  /// Medium-emphasis FAB style.
  ///
  /// Used for floating actions that need clear visibility while maintaining
  /// hierarchy below primary FABs.
  /// Maps to the standard secondary button style.
  secondary(SDGAButtonStyle.secondary);

  /// The corresponding standard button style for this FAB style.
  final SDGAButtonStyle normalStyle;

  const SDGAFabButtonStyle(this.normalStyle);
}

/// Defines the available styles for destructive actions in the SDGA design system.
///
/// Destructive buttons are specifically designed for irreversible actions like
/// data deletion or process cancellation. These styles ensure users are aware
/// of the significant consequences while maintaining the emphasis hierarchy.
enum SDGADestructiveButtonStyle {
  /// High-emphasis destructive style.
  ///
  /// Used for critical destructive actions that need immediate attention
  /// and clear user confirmation.
  primary,

  /// Medium-emphasis destructive style.
  ///
  /// Used for important but not critical destructive actions that need
  /// clear visibility while maintaining hierarchy.
  secondary,

  /// Medium-emphasis outline destructive style.
  ///
  /// Provides a balanced visual weight for secondary destructive actions
  /// using borders instead of solid backgrounds.
  secondaryOutline,

  /// Low-emphasis destructive style.
  ///
  /// Used for destructive actions that should be discoverable but not
  /// alarming in the interface.
  subtle,

  /// Lowest-emphasis destructive style.
  ///
  /// Used for destructive actions that need to blend with their container
  /// while maintaining their destructive nature through color.
  transparent,
}

enum _SDGAButtonType {
  button,
  icon,
  destructiveButton,
  destructiveIcon,
  menu,
  close,
  fab,
}

class _SDGAButtonStyle {
  final Color background;
  final Color backgroundDisabled;
  final Color backgroundPressed;
  final Color backgroundSelected;
  final Color backgroundFocused;
  final Color backgroundHovered;
  final Color text;
  final Color? textPressed;
  final Color? textHovered;
  final Color? textSelected;
  final Color textDisabled;
  final BoxBorder? border;
  final BoxBorder? borderFocused;
  final BoxBorder? borderDisabled;

  _SDGAButtonStyle({
    this.background = Colors.transparent,
    this.backgroundDisabled = Colors.transparent,
    this.backgroundPressed = Colors.transparent,
    this.backgroundSelected = Colors.transparent,
    this.backgroundFocused = Colors.transparent,
    this.backgroundHovered = Colors.transparent,
    required this.text,
    required this.textDisabled,
    this.textPressed,
    this.textHovered,
    this.textSelected,
    this.border,
    this.borderFocused,
    this.borderDisabled,
  });

  factory _SDGAButtonStyle.fromStyle(
    _SDGAButtonType type,
    SDGAButtonStyle style,
    SDGADestructiveButtonStyle destructiveStyle,
    bool onColor,
    SDGAColorScheme colors,
  ) {
    final Color transparent = colors.backgrounds.white.withAlpha(0);
    switch (type) {
      case _SDGAButtonType.button:
      case _SDGAButtonType.icon:
      case _SDGAButtonType.menu:
      case _SDGAButtonType.fab:
        switch (style) {
          case SDGAButtonStyle.primaryNeutral:
            return _SDGAButtonStyle(
              background: onColor
                  ? colors.buttons.backgroundOnColorDefault
                  : colors.buttons.backgroundBlackDefault,
              backgroundDisabled: onColor
                  ? colors.buttons.backgroundDisabledOnColor
                  : colors.globals.backgroundDisabled,
              backgroundPressed: onColor
                  ? colors.buttons.backgroundOnColorPressed
                  : colors.buttons.backgroundBlackPressed,
              backgroundSelected: onColor
                  ? colors.buttons.backgroundOnColorSelected
                  : colors.buttons.backgroundBlackSelected,
              backgroundHovered: onColor
                  ? colors.buttons.backgroundOnColorHovered
                  : colors.buttons.backgroundBlackHovered,
              backgroundFocused: onColor
                  ? colors.buttons.backgroundOnColorFocused
                  : colors.buttons.backgroundBlackFocused,
              text: onColor
                  ? colors.texts.defaultColor
                  : colors.texts.onColorPrimary,
              textDisabled: onColor
                  ? colors.globals.textDefaultOnColorDisabled
                  : colors.globals.textDefaultDisabled,
              borderFocused: SDGADoubleBorder(
                firstBorder: Border.all(
                  color: onColor
                      ? colors.borders.black
                      : colors.texts.onColorPrimary,
                  width: 3,
                ),
                secondBorder: Border.all(
                  color: onColor ? colors.borders.white : colors.borders.black,
                  width: 2,
                ),
              ),
            );
          case SDGAButtonStyle.primaryBrand:
            return _SDGAButtonStyle(
              background: onColor
                  ? colors.buttons.backgroundOnColorDefault
                  : colors.buttons.backgroundPrimaryDefault,
              backgroundDisabled: onColor
                  ? colors.buttons.backgroundDisabledOnColor
                  : colors.globals.backgroundDisabled,
              backgroundPressed: onColor
                  ? colors.buttons.backgroundOnColorPressed
                  : colors.buttons.backgroundPrimaryPressed,
              backgroundSelected: onColor
                  ? colors.buttons.backgroundOnColorSelected
                  : colors.buttons.backgroundPrimarySelected,
              backgroundHovered: onColor
                  ? colors.buttons.backgroundOnColorHovered
                  : colors.buttons.backgroundPrimaryHovered,
              backgroundFocused: onColor
                  ? colors.buttons.backgroundOnColorFocused
                  : colors.buttons.backgroundPrimaryFocused,
              text: onColor
                  ? colors.texts.defaultColor
                  : colors.texts.onColorPrimary,
              textDisabled: onColor
                  ? colors.globals.textDefaultOnColorDisabled
                  : colors.globals.textDefaultDisabled,
              borderFocused: SDGADoubleBorder(
                firstBorder: Border.all(
                  color: onColor
                      ? colors.borders.black
                      : colors.texts.onColorPrimary,
                  width: 3,
                ),
                secondBorder: Border.all(
                  color: onColor ? colors.borders.white : colors.borders.black,
                  width: 2,
                ),
              ),
            );
          case SDGAButtonStyle.secondary:
            return _SDGAButtonStyle(
              background: onColor
                  ? colors.buttons.backgroundTransparentDefault
                  : colors.buttons.backgroundNeutralDefault,
              backgroundDisabled: onColor
                  ? colors.buttons.backgroundDisabledOnColor
                  : colors.globals.backgroundDisabled,
              backgroundPressed: onColor
                  ? colors.buttons.backgroundTransparentPressed
                  : colors.buttons.backgroundNeutralPressed,
              backgroundSelected: onColor
                  ? colors.buttons.backgroundTransparentSelected
                  : colors.buttons.backgroundNeutralSelected,
              backgroundHovered: onColor
                  ? colors.buttons.backgroundTransparentHovered
                  : colors.buttons.backgroundNeutralHovered,
              backgroundFocused: onColor
                  ? colors.buttons.backgroundTransparentSelected
                  : colors.buttons.backgroundNeutralFocused,
              text: onColor
                  ? colors.texts.onColorPrimary
                  : colors.texts.defaultColor,
              textDisabled: onColor
                  ? colors.globals.textDefaultOnColorDisabled
                  : colors.globals.textDefaultDisabled,
              borderFocused: Border.all(
                color: onColor ? colors.borders.white : colors.borders.black,
                width: 2,
              ),
            );
          case SDGAButtonStyle.secondaryOutline:
            return _SDGAButtonStyle(
              background: transparent,
              backgroundFocused: transparent,
              backgroundDisabled: transparent,
              backgroundPressed: onColor
                  ? colors.buttons.backgroundTransparentPressed
                  : colors.buttons.backgroundNeutralPressed,
              backgroundSelected: onColor
                  ? colors.buttons.backgroundTransparentSelected
                  : colors.buttons.backgroundNeutralSelected,
              backgroundHovered: onColor
                  ? colors.buttons.backgroundTransparentHovered
                  : colors.buttons.backgroundNeutralHovered,
              text: onColor
                  ? colors.texts.onColorPrimary
                  : colors.texts.defaultColor,
              textDisabled: onColor
                  ? colors.globals.textDefaultOnColorDisabled
                  : colors.globals.textDefaultDisabled,
              border: Border.all(
                color: onColor
                    ? colors.borders.white
                    : colors.borders.neutralPrimary,
                width: 1,
              ),
              borderDisabled: Border.all(
                color: onColor
                    ? colors.globals.iconDefaultOnColorDisabled
                    : colors.borders.neutralSecondary,
                width: 1,
              ),
              borderFocused: Border.all(
                color: onColor ? colors.borders.white40 : colors.borders.black,
                width: 2,
              ),
            );
          case SDGAButtonStyle.subtle:
            return _SDGAButtonStyle(
              background: transparent,
              backgroundFocused: transparent,
              backgroundDisabled: transparent,
              backgroundPressed: onColor
                  ? colors.buttons.backgroundTransparentPressed
                  : colors.buttons.backgroundNeutralPressed,
              backgroundSelected: onColor
                  ? colors.buttons.backgroundTransparentSelected
                  : colors.buttons.backgroundNeutralSelected,
              backgroundHovered: onColor
                  ? colors.buttons.backgroundTransparentHovered
                  : colors.buttons.backgroundNeutralHovered,
              text: onColor
                  ? colors.texts.onColorPrimary
                  : colors.texts.defaultColor,
              textDisabled: onColor
                  ? colors.globals.textDefaultOnColorDisabled
                  : colors.globals.textDefaultDisabled,
              borderFocused: Border.all(
                color: onColor ? colors.borders.white40 : colors.borders.black,
                width: 2,
              ),
            );
          case SDGAButtonStyle.transparent:
            return _SDGAButtonStyle(
              text: onColor
                  ? colors.texts.onColorPrimary
                  : colors.texts.defaultColor,
              textDisabled: onColor
                  ? colors.globals.textDefaultOnColorDisabled
                  : colors.globals.textDefaultDisabled,
              // Light greens in both modes, for the colored surface: the
              // link colors are for the page.
              textHovered: onColor
                  ? SDGAColors.primary.shade400
                  : colors.buttons.backgroundPrimaryHovered,
              textPressed: onColor
                  ? SDGAColors.primary.shade300
                  : colors.buttons.backgroundPrimaryPressed,
              borderFocused: Border.all(
                color: onColor ? colors.borders.white40 : colors.borders.black,
                width: 2,
              ),
            );
        }
      case _SDGAButtonType.destructiveButton:
      case _SDGAButtonType.destructiveIcon:
        // On a colored surface the label switches to the light "danger on
        // color" tokens, and the disabled colors and focus rings switch to
        // the on-color variants used by the standard buttons.
        final Color dangerText = onColor
            ? colors.buttons.labelDangerPrimaryDefaultOnColor
            : colors.texts.error;
        final Color textDisabled = onColor
            ? colors.globals.textDefaultOnColorDisabled
            : colors.globals.textDefaultDisabled;
        final Color backgroundDisabled = onColor
            ? colors.buttons.backgroundDisabledOnColor
            : colors.globals.backgroundDisabled;
        final Color backgroundPressed = onColor
            ? colors.buttons.backgroundTransparentPressed
            : colors.buttons.backgroundDangerSecondaryPressed;
        final Color backgroundSelected = onColor
            ? colors.buttons.backgroundTransparentSelected
            : colors.buttons.backgroundDangerSecondarySelected;
        final Color backgroundHovered = onColor
            ? colors.buttons.backgroundTransparentHovered
            : colors.buttons.backgroundDangerSecondaryHovered;
        final Color focusColor = onColor
            ? colors.borders.white40
            : colors.borders.black;
        switch (destructiveStyle) {
          case SDGADestructiveButtonStyle.primary:
            // Mirrors the on-color primary buttons: a white fill with the
            // error color as the label.
            return _SDGAButtonStyle(
              background: onColor
                  ? colors.buttons.backgroundOnColorDefault
                  : colors.buttons.backgroundDangerPrimaryDefault,
              backgroundDisabled: backgroundDisabled,
              backgroundPressed: onColor
                  ? colors.buttons.backgroundOnColorPressed
                  : colors.buttons.backgroundDangerPrimaryPressed,
              backgroundSelected: onColor
                  ? colors.buttons.backgroundOnColorSelected
                  : colors.buttons.backgroundDangerPrimarySelected,
              backgroundHovered: onColor
                  ? colors.buttons.backgroundOnColorHovered
                  : colors.buttons.backgroundDangerPrimaryHovered,
              backgroundFocused: onColor
                  ? colors.buttons.backgroundOnColorFocused
                  : colors.buttons.backgroundDangerPrimaryFocused,
              text: onColor ? colors.texts.error : colors.texts.onColorPrimary,
              textDisabled: textDisabled,
              borderFocused: SDGADoubleBorder(
                firstBorder: Border.all(
                  color: onColor
                      ? colors.borders.black
                      : colors.texts.onColorPrimary,
                  width: 3,
                ),
                secondBorder: Border.all(
                  color: onColor ? colors.borders.white : colors.borders.black,
                  width: 2,
                ),
              ),
            );
          case SDGADestructiveButtonStyle.secondary:
            return _SDGAButtonStyle(
              background: onColor
                  ? colors.buttons.backgroundTransparentDefault
                  : colors.buttons.backgroundDangerSecondaryDefault,
              backgroundDisabled: backgroundDisabled,
              backgroundPressed: backgroundPressed,
              backgroundSelected: backgroundSelected,
              backgroundHovered: backgroundHovered,
              backgroundFocused: onColor
                  ? colors.buttons.backgroundTransparentSelected
                  : colors.buttons.backgroundDangerSecondaryFocused,
              text: dangerText,
              textDisabled: textDisabled,
              borderFocused: Border.all(
                color: onColor ? colors.borders.white : colors.borders.black,
                width: 2,
              ),
            );
          case SDGADestructiveButtonStyle.secondaryOutline:
            return _SDGAButtonStyle(
              background: transparent,
              backgroundFocused: transparent,
              backgroundDisabled: transparent,
              backgroundPressed: backgroundPressed,
              backgroundSelected: backgroundSelected,
              backgroundHovered: backgroundHovered,
              text: dangerText,
              textDisabled: textDisabled,
              border: Border.all(
                color: onColor
                    ? colors.buttons.labelDangerPrimaryDefaultOnColor
                    : colors.borders.error,
                width: 1,
              ),
              borderDisabled: Border.all(
                color: onColor
                    ? colors.globals.iconDefaultOnColorDisabled
                    : colors.borders.neutralSecondary,
                width: 1,
              ),
              borderFocused: Border.all(color: focusColor, width: 2),
            );
          case SDGADestructiveButtonStyle.subtle:
            return _SDGAButtonStyle(
              background: transparent,
              backgroundFocused: transparent,
              backgroundDisabled: transparent,
              backgroundPressed: backgroundPressed,
              backgroundSelected: backgroundSelected,
              backgroundHovered: backgroundHovered,
              text: dangerText,
              textDisabled: textDisabled,
              borderFocused: Border.all(color: focusColor, width: 2),
            );
          case SDGADestructiveButtonStyle.transparent:
            return _SDGAButtonStyle(
              text: dangerText,
              textDisabled: textDisabled,
              textHovered: onColor
                  ? colors.buttons.labelDangerPrimaryHoveredOnColor
                  : colors.buttons.backgroundDangerPrimaryHovered,
              textPressed: onColor
                  ? colors.buttons.labelDangerPrimaryPressedOnColor
                  : colors.buttons.backgroundDangerPrimaryPressed,
              textSelected: onColor
                  ? colors.buttons.labelDangerPrimaryPressedOnColor
                  : colors.buttons.backgroundDangerPrimarySelected,
              borderFocused: Border.all(color: focusColor, width: 2),
            );
        }
      case _SDGAButtonType.close:
        return _SDGAButtonStyle(
          background: onColor
              ? colors.buttons.backgroundTransparentDefault
              : colors.buttons.backgroundNeutralDefault,
          backgroundDisabled: onColor
              ? colors.buttons.backgroundDisabledOnColor
              : colors.globals.backgroundDisabled,
          backgroundPressed: onColor
              ? colors.buttons.backgroundTransparentPressed
              : colors.buttons.backgroundNeutralPressed,
          backgroundSelected: onColor
              ? colors.buttons.backgroundTransparentSelected
              : colors.buttons.backgroundNeutralSelected,
          backgroundHovered: onColor
              ? colors.buttons.backgroundTransparentHovered
              : colors.buttons.backgroundNeutralHovered,
          backgroundFocused: onColor
              ? colors.buttons.backgroundTransparentSelected
              : colors.buttons.backgroundNeutralFocused,
          text: onColor
              ? colors.texts.onColorPrimary
              : colors.texts.defaultColor,
          textDisabled: onColor
              ? colors.globals.textDefaultOnColorDisabled
              : colors.globals.textDefaultDisabled,
          borderFocused: Border.all(
            color: onColor ? colors.borders.white : colors.borders.black,
            width: 2,
          ),
        );
    }
  }
}
