// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// Provides styling utilities for SDGA date picker cells.
///
/// The [SDGADatePickerStyles] class contains static methods that return
/// [WidgetStateProperty] objects for consistent styling of date picker cells
/// across the SDGA design system. These utilities handle text colors, backgrounds,
/// and borders that adapt to different interaction states (hovered, pressed,
/// focused, disabled, selected) and date significance (current date, selected date).
class SDGADatePickerStyles {
  /// Returns a [WidgetStateProperty] for date picker cell text colors.
  ///
  /// The returned color adapts to the cell's interaction state (normal, hovered,
  /// pressed, focused, disabled, selected) as well as semantic properties
  /// (current date, selected date).
  ///
  /// Parameters:
  /// - [colors]: The SDGA color scheme providing semantic color tokens
  /// - [isCurrentDate]: Whether this cell represents today's date
  /// - [isSelected]: Whether this cell is currently selected
  static WidgetStateProperty<Color> textColor({
    required SDGAColorScheme colors,
    required bool isCurrentDate,
    required bool isSelected,
  }) {
    return WidgetStateProperty.resolveWith(
      (states) => SDGAUtils.resolveWidgetState(
        states,
        fallback: isCurrentDate
            ? colors.buttons.backgroundPrimaryDefault
            : colors.texts.defaultColor,
        selected: colors.texts.onColorPrimary,
        hovered:
            colors.isDark && isCurrentDate ? colors.texts.onColorPrimary : null,
        disabled: isSelected
            ? colors.texts.onColorPrimary
            : colors.globals.textDefaultDisabled,
      ),
    );
  }

  /// Returns a [WidgetStateProperty] for date picker cell background colors.
  ///
  /// The returned background color adapts to the cell's interaction state
  /// (hovered, pressed, focused, disabled, selected) and visual importance
  /// (current date, selected date).
  ///
  /// Parameters:
  /// - [colors]: The SDGA color scheme providing semantic color tokens
  /// - [isCurrentDate]: Whether this cell represents today's date
  /// - [isSelected]: Whether this cell is currently selected
  static WidgetStateProperty<Color> background({
    required SDGAColorScheme colors,
    required bool isCurrentDate,
    required bool isSelected,
  }) {
    final Color transparent = colors.backgrounds.white.withAlpha(0);
    return WidgetStateProperty.resolveWith(
      (states) => SDGAUtils.resolveWidgetState(
        states,
        fallback:
            isSelected ? colors.forms.datecellBackgroundDefault : transparent,
        disabled:
            isSelected ? colors.globals.backgroundDisabledPrimary : transparent,
        pressed: isSelected
            ? colors.forms.datecellBackgroundPressed
            : isCurrentDate
                ? colors.forms.datecellBackground200
                : colors.forms.datecellTodayBackgroundPressed,
        hovered: isSelected
            ? colors.forms.datecellBackgroundHovered
            : isCurrentDate
                ? colors.forms.datecellBackground100
                : colors.forms.datecellTodayBackgroundHovered,
        focused: isSelected
            ? colors.forms.datecellBackgroundFocused
            : colors.forms.datecellTodayBackgroundFocused,
      ),
    );
  }

  /// Returns a [WidgetStateProperty] for date picker cell borders.
  ///
  /// The returned border adapts to the cell's interaction state (selected,
  /// focused, disabled) and visual significance (current date). When a cell
  /// is both selected and current, uses [SDGADoubleBorder] to show both
  /// indicators simultaneously.
  ///
  /// Parameters:
  /// - [colors]: The SDGA color scheme providing semantic color tokens
  /// - [isCurrentDate]: Whether this cell represents today's date
  /// - [isSelected]: Whether this cell is currently selected
  static WidgetStateProperty<BoxBorder?> border({
    required SDGAColorScheme colors,
    required bool isCurrentDate,
    required bool isSelected,
  }) {
    return WidgetStateProperty.resolveWith(
      (states) => SDGAUtils.resolveWidgetState(
        states,
        fallback: isCurrentDate
            ? Border.all(
                color: colors.borders.primary,
                width: 2,
              )
            : null,
        disabled: isCurrentDate
            ? isSelected
                ? SDGADoubleBorder(
                    firstBorder: Border.all(
                      color: colors.texts.onColorPrimary,
                      width: 4,
                    ),
                    secondBorder: Border.all(
                      color: colors.globals.backgroundDisabledPrimary,
                      width: 2,
                    ),
                  )
                : Border.all(
                    color: colors.borders.disabled,
                    width: 2,
                  )
            : null,
        selected: isCurrentDate
            ? SDGADoubleBorder(
                firstBorder: Border.all(
                  color: colors.texts.onColorPrimary,
                  width: 4,
                ),
                secondBorder: Border.all(
                  color: background(
                          colors: colors,
                          isCurrentDate: isCurrentDate,
                          isSelected: isSelected)
                      .resolve(states),
                  width: 2,
                ),
              )
            : null,
        focused: isCurrentDate
            ? SDGADoubleBorder(
                firstBorder: Border.all(
                  color: colors.texts.onColorPrimary,
                  width: 4,
                ),
                secondBorder: Border.all(
                  color: colors.borders.black,
                  width: 2,
                ),
              )
            : Border.all(
                color: colors.borders.black,
                width: 2,
              ),
      ),
    );
  }
}
