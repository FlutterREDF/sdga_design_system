import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A compact badge widget designed for navigation bars and other UI elements.
///
/// Badges are used to display notification counts or status indicators in a compact form.
/// They are particularly useful in navigation bars to show unread counts or alerts.
///
/// The badge automatically adjusts its size based on the content:
/// - Empty badge: 12×12 (no content)
/// - Single digit: 16×16 (1-9)
/// - Double digit: 16 height × tight width (10-99)
/// - Triple digit with plus: 16 height × tight width (100+ shows as "99+")
///
/// Example usage:
/// ```dart
/// // Empty badge (dot indicator)
/// SDGABadge(
///   color: SDGATagColor.error,
/// )
///
/// // Single digit badge
/// SDGABadge(
///   count: 5,
///   color: SDGATagColor.error,
/// )
///
/// // Double digit badge
/// SDGABadge(
///   count: 15,
///   color: SDGATagColor.info,
/// )
///
/// // Large count badge (shows "99+")
/// SDGABadge(
///   count: 150,
///   color: SDGATagColor.warning,
/// )
/// ```
class SDGABadge extends StatelessWidget {
  /// Creates a badge that displays a notification count or status indicator.
  ///
  /// If [count] is null or 0, an empty badge (dot) will be shown.
  /// If [count] is between 1-9, a single digit badge will be shown.
  /// If [count] is between 10-99, the actual count will be shown.
  /// If [count] is 100 or more, "99+" will be shown.
  ///
  /// The [color] parameter determines the visual style of the badge.
  const SDGABadge({super.key, this.count, this.color = SDGATagColor.error});

  /// The count to display in the badge.
  ///
  /// - If null or 0: Shows an empty badge (12×12 dot)
  /// - If 1-9: Shows the digit in a 16×16 badge
  /// - If 10-99: Shows the count in a 16 height × tight width badge
  /// - If 100+: Shows "99+" in a 16 height × tight width badge
  final int? count;

  /// The color scheme of the badge.
  ///
  /// Defaults to [SDGATagColor.error] which is commonly used for notifications.
  final SDGATagColor color;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final badgeStyle = _getBadgeStyle(MediaQuery.textScalerOf(context));

    return Container(
      constraints: badgeStyle.constraints,
      padding: badgeStyle.padding,
      decoration: BoxDecoration(
        color: _getBackgroundColor(colors),
        borderRadius: BorderRadius.circular(SDGANumbers.radiusFull),
        border: Border.all(color: _getBorderColor(colors), width: 1),
      ),
      child: badgeStyle.showContent
          ? Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                _getDisplayText(),
                style: SDGATextStyles.textExtraExtraSmallSemiBold.copyWith(
                  color: _getTextColor(colors),
                  height: 1.0,
                ),
              ),
            )
          : null,
    );
  }

  /// Returns the badge style configuration based on the count.
  _BadgeStyle _getBadgeStyle(TextScaler textScaler) {
    if (count == null || count == 0) {
      // Empty badge: 12×12
      return const _BadgeStyle(
        constraints: BoxConstraints.tightFor(width: 12, height: 12),
        padding: EdgeInsets.zero,
        showContent: false,
      );
    } else if (count! >= 1 && count! <= 9) {
      // Single digit: 16×16, a circle that grows with the text
      final double fontSize =
          SDGATextStyles.textExtraExtraSmallSemiBold.fontSize!;
      final double extra = textScaler.scale(fontSize) - fontSize;
      return _BadgeStyle(
        constraints: BoxConstraints.tight(
          Size.square(16 + (extra > 0 ? extra : 0)),
        ),
        // The digit is centered, so this only has to leave room for it.
        padding: const EdgeInsets.all(2),
        showContent: true,
      );
    } else {
      // Double/triple digit: 16 height × tight width
      return const _BadgeStyle(
        constraints: BoxConstraints(minWidth: 16, minHeight: 16),
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        showContent: true,
      );
    }
  }

  /// Returns the text to display in the badge.
  String _getDisplayText() {
    if (count == null || count == 0) return '';
    if (count! <= 9) return count.toString();
    if (count! <= 99) return count.toString();
    return '99+';
  }

  /// Returns the background color based on the badge color scheme.
  Color _getBackgroundColor(SDGAColorScheme colors) {
    switch (color) {
      case SDGATagColor.neutral:
        return colors.tags.backgroundNeutral;
      case SDGATagColor.success:
        return colors.tags.backgroundSuccess;
      case SDGATagColor.error:
        return colors.tags.backgroundError;
      case SDGATagColor.warning:
        return colors.tags.backgroundWarning;
      case SDGATagColor.info:
        return colors.tags.backgroundInfo;
      case SDGATagColor.onColor:
        return colors.tags.backgroundOnColor;
    }
  }

  /// Returns the border color based on the badge color scheme.
  Color _getBorderColor(SDGAColorScheme colors) {
    switch (color) {
      case SDGATagColor.neutral:
        return colors.tags.borderNeutral;
      case SDGATagColor.success:
        return colors.tags.borderSuccess;
      case SDGATagColor.error:
        return colors.tags.borderError;
      case SDGATagColor.warning:
        return colors.tags.borderWarning;
      case SDGATagColor.info:
        return colors.tags.borderInfo;
      case SDGATagColor.onColor:
        return colors.tags.borderOnColor;
    }
  }

  /// Returns the text color for the badge content.
  Color _getTextColor(SDGAColorScheme colors) {
    // All badges use on-color text for high contrast
    return colors.texts.onColorPrimary;
  }
}

/// Internal class to hold badge style configuration.
class _BadgeStyle {
  const _BadgeStyle({
    required this.constraints,
    required this.padding,
    required this.showContent,
  });

  final BoxConstraints constraints;
  final EdgeInsetsGeometry padding;
  final bool showContent;
}
