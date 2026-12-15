// Derived from Flutter 3.50.3: `Divider` and `VerticalDivider`
// (packages/flutter/lib/src/material/divider.dart).

import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

//  SDGAColorScheme.of(context).borders.neutralPrimary

/// A thin horizontal line widget that follows the SDGA design system,
/// with padding on either side.
///
/// This widget creates a thin horizontal line that spans the full width of its
/// parent container. It's commonly used to visually separate content sections
/// using the standard neutral primary border color from the SDGA design system.
///
/// ```dart
/// Column(
///   children: [
///     ListTile(title: Text('Section 1')),
///     SDGADivider(),
///     ListTile(title: Text('Section 2')),
///   ],
/// )
/// ```
///
/// See also:
///
///  * [SDGAVerticalDivider], which is the vertical analog of this widget.
class SDGADivider extends StatelessWidget {
  /// Creates a horizontal divider following SDGA design system.
  ///
  /// The [thickness], [indent], and [endIndent] must be null or
  /// non-negative. The divider will use the neutral primary border color
  /// from [SDGAColorScheme].
  const SDGADivider({super.key, this.thickness, this.indent, this.endIndent})
    : assert(thickness == null || thickness >= 0.0),
      assert(indent == null || indent >= 0.0),
      assert(endIndent == null || endIndent >= 0.0);

  /// The thickness of the line drawn within the divider.
  ///
  /// A divider with a [thickness] of 0.0 is always drawn as a line with a
  /// height of exactly one device pixel.
  ///
  /// If this is null, then this defaults to 1.0.
  final double? thickness;

  /// The amount of empty space to the leading edge of the divider.
  ///
  /// If this is null, then this defaults to 0.0.
  final double? indent;

  /// The amount of empty space to the trailing edge of the divider.
  ///
  /// If this is null, then this defaults to 0.0.
  final double? endIndent;

  /// Computes the [BorderSide] that represents a divider.
  ///
  /// If [width] is null, then this defaults to 1.0.
  static BorderSide createBorderSide({required Color color, double? width}) {
    return BorderSide(color: color, width: width ?? 1);
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final double thickness = this.thickness ?? 1.0;
    final double indent = this.indent ?? 0.0;
    final double endIndent = this.endIndent ?? 0.0;

    return SizedBox(
      height: thickness,
      child: Center(
        child: Container(
          height: thickness,
          margin: EdgeInsetsDirectional.only(start: indent, end: endIndent),
          decoration: BoxDecoration(
            border: Border(
              bottom: createBorderSide(
                color: colors.borders.neutralPrimary,
                width: thickness,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A vertical divider widget that follows the SDGA design system.
///
/// This widget creates a vertical line that spans the available height of its
/// parent container, using the neutral primary border color from the SDGA design
/// system. It's commonly used to separate content horizontally within layouts.
///
/// ```dart
/// Row(
///   children: [
///     Text('Left Content'),
///     SDGAVerticalDivider(),
///     Text('Right Content'),
///   ],
/// )
/// ```
///
/// See also:
///
///  * [SDGADivider], which is the horizontal analog of this widget.
class SDGAVerticalDivider extends StatelessWidget {
  /// Creates a vertical divider following SDGA design system.
  ///
  /// The [thickness], [indent], and [endIndent] must be null or
  /// non-negative. The divider will use the neutral primary border color
  /// from [SDGAColorScheme].
  const SDGAVerticalDivider({
    super.key,
    this.thickness,
    this.indent,
    this.endIndent,
  }) : assert(thickness == null || thickness >= 0.0),
       assert(indent == null || indent >= 0.0),
       assert(endIndent == null || endIndent >= 0.0);

  /// The thickness of the line drawn within the divider.
  ///
  /// A divider with a [thickness] of 0.0 is always drawn as a line with a
  /// width of exactly one device pixel.
  ///
  /// If this is null, then this defaults to 1.0.
  final double? thickness;

  /// The amount of empty space on top of the divider.
  ///
  /// If this is null, then this defaults to 0.0.
  final double? indent;

  /// The amount of empty space under the divider.
  ///
  /// If this is null, then this defaults to 0.0.
  final double? endIndent;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final double thickness = this.thickness ?? 1.0;
    final double indent = this.indent ?? 0.0;
    final double endIndent = this.endIndent ?? 0.0;

    return SizedBox(
      width: thickness,
      child: Center(
        child: Container(
          width: thickness,
          margin: EdgeInsetsDirectional.only(top: indent, bottom: endIndent),
          decoration: BoxDecoration(
            border: Border(
              left: SDGADivider.createBorderSide(
                color: colors.borders.neutralPrimary,
                width: thickness,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
