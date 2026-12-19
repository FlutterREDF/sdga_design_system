import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

part 'sdga_tag_enums.dart';

/// A versatile tag widget that follows the Platforms Code Design system.
///
/// Tags are used to categorize, label, or indicate status of items within the interface.
/// The design system provides two primary types of tags:
/// - Standard tags: Used for primary actions and important items that need to stand out
/// - Status tags: Used for visual indication of status/condition with less emphasis
///
/// Example of a standard tag:
/// ```dart
/// SDGATag(
///   label: Text('Label'),
///   color: SDGATagColor.neutral,
///   size: SDGATagSize.medium,
/// )
/// ```
class SDGATag extends StatelessWidget {
  /// Creates a standard tag for primary actions and important items.
  ///
  /// Standard tags are designed to stand out and draw attention to key information
  /// or actions within the interface.
  const SDGATag({
    super.key,
    this.color = SDGATagColor.neutral,
    this.size = SDGATagSize.medium,
    this.outline = false,
    this.rounded = false,
    required Widget this.label,
    this.leadingIcon,
    this.trailingIcon,
  }) : _type = _SDGATagType.tag,
       status = SDGATagStatus.neutral,
       style = SDGATagStyle.inverted,
       icon = null,
       backgroundColor = null,
       dotColor = null,
       textColor = null,
       hideDot = false;

  /// Creates an icon-only tag for compact visual indicators.
  ///
  /// Icon tags provide a space-efficient way to display status or categories
  /// when text labels are not required or space is limited.
  const SDGATag.icon({
    super.key,
    this.color = SDGATagColor.neutral,
    this.size = SDGATagSize.medium,
    this.outline = false,
    this.rounded = false,
    required Widget this.icon,
  }) : _type = _SDGATagType.icon,
       status = SDGATagStatus.neutral,
       style = SDGATagStyle.inverted,
       label = null,
       leadingIcon = null,
       trailingIcon = null,
       backgroundColor = null,
       dotColor = null,
       textColor = null,
       hideDot = false;

  /// Creates a status tag for indicating states or conditions.
  ///
  /// Status tags are designed for less critical items and provide visual
  /// indication of an item's status or condition. They use predefined styles
  /// to maintain consistency across the interface.
  const SDGATag.status({
    super.key,
    this.status = SDGATagStatus.neutral,
    this.size = SDGATagSize.medium,
    this.style = SDGATagStyle.inverted,
    this.hideDot = false,
    required Widget this.label,
  }) : _type = _SDGATagType.status,
       color = SDGATagColor.neutral,
       outline = false,
       rounded = false,
       icon = null,
       leadingIcon = null,
       trailingIcon = null,
       backgroundColor = null,
       dotColor = null,
       textColor = null;

  /// Creates a custom status tag with user-defined colors.
  ///
  /// Custom status tags allow for personalized color schemes while maintaining
  /// the design language of the tag system. This is useful for specialized
  /// use cases where the predefined colors don't match the intended meaning.
  ///
  /// Set [dotColor] to null to hide the dot indicator.
  ///
  /// Like [SDGATag.status], the tag is pill-shaped and has no border. The
  /// [style] [SDGATagStyle.ghost] removes the [backgroundColor]; the other
  /// styles use [backgroundColor] as given.
  const SDGATag.customStatus({
    super.key,
    this.backgroundColor,
    this.textColor,
    this.dotColor,
    this.size = SDGATagSize.medium,
    this.style = SDGATagStyle.inverted,
    required Widget this.label,
  }) : _type = _SDGATagType.custom,
       status = SDGATagStatus.neutral,
       color = SDGATagColor.neutral,
       outline = false,
       rounded = false,
       icon = null,
       leadingIcon = null,
       trailingIcon = null,
       hideDot = false;

  /// The color scheme of the tag.
  ///
  /// Colors help differentiate tags based on their context and importance.
  /// Defaults to [SDGATagColor.neutral].
  final SDGATagColor color;

  /// The size variant of the tag.
  ///
  /// Available in three sizes to accommodate different space requirements:
  /// - medium: Standard size for common use cases
  /// - small: Compact size for constrained spaces
  /// - extraSmall: Minimal size for very limited spaces
  final SDGATagSize size;

  /// The status style of the tag when using [SDGATag.status] constructor.
  ///
  /// Status tags provide visual indicators for item conditions or states,
  /// used for less critical information display.
  final SDGATagStatus status;

  /// The visual style variation of the tag.
  ///
  /// Available styles:
  /// - inverted: High-contrast for important information
  /// - subtle: Soft colors for gentle visual cues
  /// - ghost: Minimalist style for secondary indicators
  final SDGATagStyle style;

  /// Whether the tag uses an outline style.
  ///
  /// Outline style provides a clean, modern look while maintaining clarity
  /// and readability. Defaults to false.
  final bool outline;

  /// Whether the tag has rounded corners.
  ///
  /// Affects the overall shape of the tag. Defaults to false.
  final bool rounded;

  /// The primary content displayed within the tag.
  final Widget? label;

  /// The icon displayed when using [SDGATag.icon] constructor.
  final Widget? icon;

  /// An optional icon displayed before the label.
  final Widget? leadingIcon;

  /// An optional icon displayed after the label.
  final Widget? trailingIcon;

  /// Custom background color for the tag when using [SDGATag.customStatus] constructor.
  ///
  /// Allows for personalized color schemes outside the predefined design system colors.
  final Color? backgroundColor;

  /// Custom dot color for the tag when using [SDGATag.customStatus] constructor.
  ///
  /// Allows for personalized color schemes outside the predefined design system colors.
  final Color? dotColor;

  /// Custom text color for the tag when using [SDGATag.customStatus] constructor.
  ///
  /// Allows for personalized color schemes outside the predefined design system colors.
  final Color? textColor;

  /// Whether to hide the dot indicator in status tags.
  ///
  /// When true, the dot indicator will not be displayed in status and custom status tags.
  /// Defaults to false.
  final bool hideDot;

  final _SDGATagType _type;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final vertical = size == SDGATagSize.medium ? 4.0 : 3.0;
    final horizontal = size == SDGATagSize.medium ? 12.0 : 8.0;
    final iconPadding = size == SDGATagSize.medium ? 7.0 : 5.0;
    final borderColor = _getBorderColor(colors);
    BoxBorder? border;
    if (borderColor != null) {
      border = Border.all(color: borderColor);
    }
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: _type == _SDGATagType.icon ? iconPadding : vertical,
        horizontal: _type == _SDGATagType.icon ? iconPadding : horizontal,
      ),
      decoration: BoxDecoration(
        color: _getBackgroundColor(colors),
        borderRadius: BorderRadius.all(
          Radius.circular(
            rounded ||
                    _type == _SDGATagType.status ||
                    _type == _SDGATagType.custom
                ? SDGANumbers.radiusFull
                : SDGANumbers.radiusSmall,
          ),
        ),
        border: border,
      ),
      child: _buildThemeOverrides(context, child: _buildContent(colors)),
    );
  }

  Widget _buildThemeOverrides(BuildContext context, {required Widget child}) {
    final color = _getTextColor(SDGAColorScheme.of(context));
    return DefaultTextStyle(
      style: _style.copyWith(color: color),
      child: IconTheme.merge(
        data: IconThemeData(size: _iconSize, color: color),
        child: child,
      ),
    );
  }

  Widget _buildDot(SDGAColorScheme colors) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _getDotColor(colors),
        borderRadius: const BorderRadius.all(
          Radius.circular(SDGAConstants.radius9999),
        ),
      ),
      child: const SizedBox.square(dimension: 10),
    );
  }

  Widget _buildContent(SDGAColorScheme colors) {
    final child = label;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leadingIcon != null) ...[
          leadingIcon!,
          if (trailingIcon != null || child != null || icon != null)
            const SizedBox(width: SDGANumbers.spacingMD),
        ],
        if (icon != null) ...[
          icon!,
          if (trailingIcon != null || child != null)
            const SizedBox(width: SDGANumbers.spacingMD),
        ],
        if (_type == _SDGATagType.status && !hideDot ||
            _type == _SDGATagType.custom && dotColor != null) ...[
          _buildDot(colors),
          const SizedBox(width: SDGANumbers.spacingMD),
        ],
        // Loose, so a long label (or large text) wraps instead of
        // overflowing; with an unbounded width it is laid out as is.
        if (child != null) Flexible(child: child),
        if (trailingIcon != null) ...[
          if (child != null) const SizedBox(width: SDGANumbers.spacingMD),
          trailingIcon!,
        ],
      ],
    );
  }

  Color? _getBackgroundColor(SDGAColorScheme colors) {
    if (_type == _SDGATagType.custom) {
      if (style == SDGATagStyle.ghost) return null;
      return backgroundColor;
    } else if (_type == _SDGATagType.status) {
      if (style == SDGATagStyle.ghost) return null;
      if (backgroundColor != null) return backgroundColor;
      final inverted = style == SDGATagStyle.inverted;
      switch (status) {
        case SDGATagStatus.neutral:
          return inverted
              ? colors.tags.backgroundNeutral
              : colors.tags.backgroundNeutralLight;
        case SDGATagStatus.error:
          return inverted
              ? colors.tags.backgroundError
              : colors.tags.backgroundErrorLight;
        case SDGATagStatus.success:
          return inverted
              ? colors.tags.backgroundSuccess
              : colors.tags.backgroundSuccessLight;
        case SDGATagStatus.warning:
          return inverted
              ? colors.tags.backgroundWarning
              : colors.tags.backgroundWarningLight;
        case SDGATagStatus.info:
          return inverted
              ? colors.tags.backgroundInfo
              : colors.tags.backgroundInfoLight;
      }
    } else {
      if (outline) return null;
      switch (color) {
        case SDGATagColor.neutral:
          return colors.tags.backgroundNeutralLight;
        case SDGATagColor.success:
          return colors.tags.backgroundSuccessLight;
        case SDGATagColor.error:
          return colors.tags.backgroundErrorLight;
        case SDGATagColor.warning:
          return colors.tags.backgroundWarningLight;
        case SDGATagColor.info:
          return colors.tags.backgroundInfoLight;
        case SDGATagColor.onColor:
          return colors.tags.backgroundOnColor;
      }
    }
  }

  Color _getDotColor(SDGAColorScheme colors) {
    if (dotColor != null) return dotColor!;
    if (_type == _SDGATagType.custom) {
      // Fallback for custom tags with null dotColor
      return colors.tags.backgroundNeutral;
    }
    if (style == SDGATagStyle.inverted) return colors.tags.dot;
    // In dark mode the neutral dot sits on a dark background (the page, or
    // the dark neutral subtle tag), so it uses the light neutral icon colour.
    if (status == SDGATagStatus.neutral && colors.isDark) {
      return colors.tags.iconNeutral;
    }
    // A ghost tag has no background, so in dark mode its dot uses the icon
    // colours for the page; tags.icon* are made for the light tag backgrounds.
    if (style == SDGATagStyle.ghost && colors.isDark) {
      switch (status) {
        case SDGATagStatus.error:
          return colors.icons.error;
        case SDGATagStatus.success:
          return colors.icons.success;
        case SDGATagStatus.warning:
          return colors.icons.warning;
        case SDGATagStatus.info:
          return colors.icons.info;
        case SDGATagStatus.neutral:
          break;
      }
    }
    switch (status) {
      case SDGATagStatus.neutral:
        return colors.tags.backgroundNeutral;
      case SDGATagStatus.error:
        return colors.tags.iconError;
      case SDGATagStatus.success:
        return colors.tags.iconSuccess;
      case SDGATagStatus.warning:
        return colors.tags.iconWarning;
      case SDGATagStatus.info:
        return colors.tags.iconInfo;
    }
  }

  Color? _getBorderColor(SDGAColorScheme colors) {
    if (_type == _SDGATagType.status || _type == _SDGATagType.custom) {
      return null;
    }
    switch (color) {
      case SDGATagColor.neutral:
        return outline
            ? colors.tags.borderNeutral
            : colors.borders.neutralSecondary;
      case SDGATagColor.success:
        return outline
            ? colors.tags.borderSuccess
            : colors.tags.borderSuccessLight;
      case SDGATagColor.error:
        return outline ? colors.tags.borderError : colors.tags.borderErrorLight;
      case SDGATagColor.warning:
        return outline
            ? colors.tags.borderWarning
            : colors.tags.borderWarningLight;
      case SDGATagColor.info:
        return outline ? colors.tags.borderInfo : colors.tags.borderInfoLight;
      case SDGATagColor.onColor:
        return outline ? colors.tags.borderOnColor : null;
    }
  }

  Color? _getTextColor(SDGAColorScheme colors) {
    if (_type == _SDGATagType.custom) {
      return textColor;
    } else if (_type == _SDGATagType.status) {
      if (style == SDGATagStyle.inverted) {
        return colors.texts.onColorPrimary;
      } else if (style == SDGATagStyle.ghost) {
        return colors.tags.textNeutral;
      } else {
        switch (status) {
          case SDGATagStatus.neutral:
            return colors.tags.textNeutral;
          case SDGATagStatus.error:
            return colors.tags.textError;
          case SDGATagStatus.success:
            return colors.tags.textSuccess;
          case SDGATagStatus.warning:
            return colors.tags.textWarning;
          case SDGATagStatus.info:
            return colors.tags.textInfo;
        }
      }
    } else {
      // The tags.text* colours are dark in both themes, made for the light
      // tag backgrounds. An outline tag has no background, so in dark mode
      // it uses the text colours for the page instead (WCAG 4.5:1).
      if (outline && colors.isDark) {
        switch (color) {
          case SDGATagColor.success:
            return colors.texts.success;
          case SDGATagColor.error:
            return colors.texts.error;
          case SDGATagColor.warning:
            return colors.texts.warning;
          case SDGATagColor.info:
            return colors.texts.info;
          case SDGATagColor.neutral:
          case SDGATagColor.onColor:
            break;
        }
      }
      switch (color) {
        case SDGATagColor.neutral:
          return colors.tags.textNeutral;
        case SDGATagColor.success:
          return colors.tags.textSuccess;
        case SDGATagColor.error:
          return colors.tags.textError;
        case SDGATagColor.warning:
          return colors.tags.textWarning;
        case SDGATagColor.info:
          return colors.tags.textInfo;
        case SDGATagColor.onColor:
          return colors.texts.onColorPrimary;
      }
    }
  }

  TextStyle get _style {
    switch (size) {
      case SDGATagSize.medium:
        return SDGATextStyles.textMediumMedium;
      case SDGATagSize.small:
        return SDGATextStyles.textExtraSmallMedium;
      case SDGATagSize.extraSmall:
        return SDGATextStyles.textExtraExtraSmallSemiBold;
    }
  }

  double get _iconSize {
    switch (size) {
      case SDGATagSize.medium:
        return 18;
      case SDGATagSize.small:
        return 14;
      case SDGATagSize.extraSmall:
        return 10;
    }
  }
}
