import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show listEquals;
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/src/src.dart';

/// A base class for SDGA border implementations that enables smooth transitions
/// between different border states.
///
/// This abstract class provides the foundation for creating custom borders that can
/// smoothly animate between different states using linear interpolation (lerp).
abstract class SDGACustomBorder extends BoxBorder {
  /// Creates an SDGACustomBorder
  const SDGACustomBorder();

  /// Linearly interpolate between two borders.
  BoxBorder? lerpBorder(BoxBorder? b, double t);

  /// Linearly interpolate from a border to no border.
  BoxBorder? lerpFromBorder(double t);

  /// Linearly interpolate from no border to a border.
  BoxBorder? lerpToBorder(double t);

  /// Creates a border that is a linear interpolation between two borders.
  ///
  /// If both [a] and [b] are SDGACustomBorder, calls [lerpBorder].
  /// If [a] is SDGACustomBorder and [b] is null, calls [lerpFromBorder].
  /// If [a] is null and [b] is SDGACustomBorder, calls [lerpToBorder].
  /// If neither are SDGACustomBorder, delegates to [BoxBorder.lerp].
  ///
  /// The `t` parameter represents position on the timeline, with 0.0 meaning
  /// [a] and 1.0 meaning [b].
  ///
  /// ```dart
  /// final border = SDGACustomBorder.lerp(borderA, borderB, 0.5);
  /// ```
  static BoxBorder? lerp(BoxBorder? a, BoxBorder? b, double t) {
    if (a is SDGACustomBorder && b is SDGACustomBorder) {
      return a.lerpBorder(b, t);
    } else if (a is SDGACustomBorder && b == null) {
      return a.lerpFromBorder(t);
    } else if (a == null && b is SDGACustomBorder) {
      return b.lerpToBorder(t);
    } else if (a is! SDGACustomBorder && b is! SDGACustomBorder) {
      return BoxBorder.lerp(a, b, t);
    } else {
      return t < 0.5 ? a : b;
    }
  }
}

/// A border that draws lines with rounded ends and padding from the edges.
///
/// This border creates an indicator effect by drawing lines that are inset from
/// the edges of the container. Each line has rounded caps and respects the
/// specified padding.
///
/// ```dart
/// SDGAIndicatorBorder(
///   border: BorderDirectional(bottom: BorderSide(width: 2)),
///   padding: 8.0,
/// )
/// ```
class SDGAIndicatorBorder extends SDGACustomBorder {
  /// Creates an indicator border.
  ///
  /// The [border] parameter determines which sides are drawn and their appearance.
  /// The [padding] parameter determines how far the lines are inset from the edges.
  const SDGAIndicatorBorder({
    required this.border,
    this.padding = SDGANumbers.spacingXS,
  });

  /// The border configuration that determines which sides to draw and their appearance.
  final BorderDirectional border;

  /// The amount of padding to apply from the edges of the container.
  final double padding;

  @override
  BorderSide get bottom => border.bottom;

  @override
  BorderSide get top => border.top;

  @override
  EdgeInsetsGeometry get dimensions {
    return border.dimensions;
  }

  @override
  bool get isUniform => border.isUniform;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) {
    final bool shouldDraw = rect.width > padding * 2;
    if (border.bottom.width > 0 && shouldDraw) {
      canvas.drawLine(
        Offset(rect.left + padding, rect.bottom - border.bottom.strokeInset),
        Offset(rect.right - padding, rect.bottom - border.bottom.strokeInset),
        border.bottom.toPaint()..strokeCap = StrokeCap.round,
      );
    }
    if (border.top.width > 0 && shouldDraw) {
      canvas.drawLine(
        Offset(rect.left + padding, rect.top + border.top.strokeInset),
        Offset(rect.right - padding, rect.top + border.top.strokeInset),
        border.top.toPaint()..strokeCap = StrokeCap.round,
      );
    }
    final BorderSide left =
        textDirection == TextDirection.rtl ? border.end : border.start;
    final BorderSide right =
        textDirection == TextDirection.rtl ? border.start : border.end;
    if (left.width > 0) {
      canvas.drawLine(
        Offset(rect.left + left.strokeInset, rect.top + padding),
        Offset(rect.left + left.strokeInset, rect.bottom - padding),
        left.toPaint()..strokeCap = StrokeCap.round,
      );
    }
    if (right.width > 0) {
      canvas.drawLine(
        Offset(rect.right - right.strokeInset, rect.top + padding),
        Offset(rect.right - right.strokeInset, rect.bottom - padding),
        right.toPaint()..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  SDGAIndicatorBorder scale(double t) {
    return SDGAIndicatorBorder(
      border: border.scale(t),
      padding: padding,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is SDGAIndicatorBorder &&
        other.border == border &&
        other.padding == padding;
  }

  @override
  int get hashCode => Object.hash(border, padding);

  @override
  BoxBorder? lerpBorder(BoxBorder? b, double t) {
    return lerp(this, b, t);
  }

  @override
  BoxBorder? lerpFromBorder(double t) {
    return scale(1.0 - t);
  }

  @override
  BoxBorder? lerpToBorder(double t) {
    return scale(t);
  }

  /// Creates an indicator border that is a linear interpolation between two borders.
  ///
  /// If both [a] and [b] are SDGAIndicatorBorder, interpolates between their
  /// properties. If one is null, transitions from or to a zero-width border.
  /// If neither are SDGAIndicatorBorder, delegates to [BoxBorder.lerp].
  ///
  /// The `t` parameter represents position on the timeline, with 0.0 meaning
  /// [a] and 1.0 meaning [b].
  ///
  /// ```dart
  /// final border = SDGAIndicatorBorder.lerp(borderA, borderB, 0.5);
  /// ```
  static BoxBorder? lerp(BoxBorder? a, BoxBorder? b, double t) {
    if (a is SDGAIndicatorBorder && b is SDGAIndicatorBorder) {
      return SDGAIndicatorBorder(
        border: BorderDirectional.lerp(a.border, b.border, t)!,
        padding: lerpDouble(a.padding, b.padding, t)!,
      );
    } else if (a is SDGAIndicatorBorder && b == null) {
      return a.lerpFromBorder(t);
    } else if (a == null && b is SDGAIndicatorBorder) {
      return b.lerpToBorder(t);
    } else if (a is! SDGAIndicatorBorder && b is! SDGAIndicatorBorder) {
      return BoxBorder.lerp(a, b, t);
    } else {
      return t < 0.5 ? a : b;
    }
  }
}

/// A border that combines and draws two separate borders simultaneously.
///
/// This border allows you to stack two different border effects, which is useful
/// for creating complex border designs or transitions between border states.
///
/// ```dart
/// SDGADoubleBorder(
///   firstBorder: Border.all(),
///   secondBorder: Border(bottom: BorderSide(width: 2)),
/// )
/// ```
class SDGADoubleBorder extends SDGACustomBorder {
  /// Creates a double border.
  ///
  /// Both [firstBorder] and [secondBorder] must be provided.
  const SDGADoubleBorder({
    required this.firstBorder,
    required this.secondBorder,
  });

  /// The first border to be drawn.
  final BoxBorder firstBorder;

  /// The second border to be drawn on top of the first border.
  final BoxBorder secondBorder;

  @override
  BorderSide get bottom => firstBorder.bottom;

  @override
  BorderSide get top => firstBorder.top;

  @override
  EdgeInsetsGeometry get dimensions {
    final dim1 = firstBorder.dimensions;
    final dim2 = secondBorder.dimensions;
    return dim1.collapsedSize > dim2.collapsedSize ? dim1 : dim2;
  }

  @override
  bool get isUniform => firstBorder.isUniform && secondBorder.isUniform;

  @override
  void paint(Canvas canvas, Rect rect,
      {TextDirection? textDirection,
      BoxShape shape = BoxShape.rectangle,
      BorderRadius? borderRadius}) {
    firstBorder.paint(
      canvas,
      rect,
      textDirection: textDirection,
      shape: shape,
      borderRadius: borderRadius,
    );
    secondBorder.paint(
      canvas,
      rect,
      textDirection: textDirection,
      shape: shape,
      borderRadius: borderRadius,
    );
  }

  @override
  SDGADoubleBorder scale(double t) {
    // BoxBorder.lerp
    return SDGADoubleBorder(
      firstBorder: firstBorder.scale(t) as BoxBorder,
      secondBorder: secondBorder.scale(t) as BoxBorder,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is SDGADoubleBorder &&
        other.firstBorder == firstBorder &&
        other.secondBorder == secondBorder;
  }

  @override
  int get hashCode => Object.hash(firstBorder, secondBorder);

  @override
  BoxBorder? lerpBorder(BoxBorder? b, double t) {
    return lerp(this, b, t);
  }

  @override
  BoxBorder? lerpFromBorder(double t) {
    return scale(1.0 - t);
  }

  @override
  BoxBorder? lerpToBorder(double t) {
    return scale(t);
  }

  /// Creates a double border that is a linear interpolation between two borders.
  ///
  /// If both [a] and [b] are SDGADoubleBorder, interpolates between both their
  /// first and second borders. If one is null, transitions from or to a zero-width border.
  /// If neither are SDGADoubleBorder, delegates to [BoxBorder.lerp].
  ///
  /// The `t` parameter represents position on the timeline, with 0.0 meaning
  /// [a] and 1.0 meaning [b].
  ///
  /// ```dart
  /// final border = SDGADoubleBorder.lerp(borderA, borderB, 0.5);
  /// ```
  static BoxBorder? lerp(BoxBorder? a, BoxBorder? b, double t) {
    if (a is SDGADoubleBorder && b is SDGADoubleBorder) {
      return SDGADoubleBorder(
        firstBorder: SDGACustomBorder.lerp(a.firstBorder, b.firstBorder, t)!,
        secondBorder: SDGACustomBorder.lerp(a.secondBorder, b.secondBorder, t)!,
      );
    } else if (a is SDGADoubleBorder && b == null) {
      return a.lerpFromBorder(t);
    } else if (a == null && b is SDGADoubleBorder) {
      return b.lerpToBorder(t);
    } else if (a is! SDGADoubleBorder && b is! SDGADoubleBorder) {
      return BoxBorder.lerp(a, b, t);
    } else {
      return t < 0.5 ? a : b;
    }
  }
}

/// A border that creates a dashed line effect around a container.
///
/// This border draws dashed lines with customizable dash and gap lengths. It supports
/// both rectangular and circular container shapes, and can be used with border radius.
///
/// ```dart
/// SDGADashedBorder(
///   border: BorderSide(width: 2),
///   circularInterval: [5, 3], // 5 pixel dash, 3 pixel gap
/// )
/// ```
class SDGADashedBorder extends SDGACustomBorder {
  /// Creates a dashed border.
  ///
  /// The [border] parameter defines the appearance of the dashes.
  /// The [circularInterval] parameter defines the dash pattern as alternating
  /// lengths of dashes and gaps.
  const SDGADashedBorder({
    required this.border,
    this.circularInterval = const [10.0, 5.0],
  });

  /// The appearance of the border's dashes.
  final BorderSide border;

  /// A circular array of dash offsets and lengths.
  ///
  /// For example, the array `[5, 10]` would result in dashes 5 pixels long
  /// followed by blank spaces 10 pixels long.  The array `[5, 10, 5]` would
  /// result in a 5 pixel dash, a 10 pixel gap, a 5 pixel dash, a 5 pixel gap,
  /// a 10 pixel dash, etc.
  ///
  /// Negative lengths are treated as zero. If the list is empty or its lengths
  /// add up to zero, the border is painted as a solid line.
  final List<double> circularInterval;

  @override
  BorderSide get top => border;

  @override
  BorderSide get bottom => border;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(border.strokeInset);

  @override
  bool get isUniform => true;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) {
    if (border.style == BorderStyle.none) {
      return;
    }
    final Paint paint = top.toPaint();
    final Path path = _getPath(rect: rect, shape: shape, radius: borderRadius);
    canvas.drawPath(_dashPath(path), paint);
  }

  @override
  SDGADashedBorder scale(double t) {
    return SDGADashedBorder(
      border: border.scale(t),
      circularInterval:
          circularInterval.map((e) => math.max(0.0, e * t)).toList(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is SDGADashedBorder &&
        other.border == border &&
        listEquals(other.circularInterval, circularInterval);
  }

  @override
  int get hashCode => Object.hash(border, Object.hashAll(circularInterval));

  @override
  BoxBorder? lerpBorder(BoxBorder? b, double t) {
    return lerp(this, b, t);
  }

  @override
  BoxBorder? lerpFromBorder(double t) {
    return scale(1.0 - t);
  }

  @override
  BoxBorder? lerpToBorder(double t) {
    return scale(t);
  }

  /// Creates a dashed border that is a linear interpolation between two borders.
  ///
  /// If both [a] and [b] are SDGADashedBorder, interpolates between their border
  /// properties and circular intervals. If circular intervals have different lengths,
  /// uses [a]'s intervals for t < 0.5 and [b]'s intervals for t ≥ 0.5.
  /// If one is null, transitions from or to a zero-width border.
  /// If neither are SDGADashedBorder, delegates to [BoxBorder.lerp].
  ///
  /// The `t` parameter represents position on the timeline, with 0.0 meaning
  /// [a] and 1.0 meaning [b].
  ///
  /// ```dart
  /// final border = SDGADashedBorder.lerp(borderA, borderB, 0.5);
  /// ```
  static BoxBorder? lerp(BoxBorder? a, BoxBorder? b, double t) {
    if (a is SDGADashedBorder && b is SDGADashedBorder) {
      return SDGADashedBorder(
        border: BorderSide.lerp(a.border, b.border, t),
        circularInterval: a.circularInterval.length == b.circularInterval.length
            ? List.generate(
                a.circularInterval.length,
                (i) => lerpDouble(
                    a.circularInterval[i], b.circularInterval[i], t)!,
              )
            : t < 0.5
                ? a.circularInterval
                : b.circularInterval,
      );
    } else if (a is SDGADashedBorder && b == null) {
      return a.lerpFromBorder(t);
    } else if (a == null && b is SDGADashedBorder) {
      return b.lerpToBorder(t);
    } else if (a is! SDGADashedBorder && b is! SDGADashedBorder) {
      return BoxBorder.lerp(a, b, t);
    } else {
      return t < 0.5 ? a : b;
    }
  }

  static Path _getPath(
      {required Rect rect, required BoxShape shape, BorderRadius? radius}) {
    Path path;
    switch (shape) {
      case BoxShape.rectangle:
        if (radius != null) {
          path = Path()..addRRect(radius.toRRect(rect));
        } else {
          path = Path()..addRect(rect);
        }
        break;
      case BoxShape.circle:
        path = Path()..addOval(rect);
        break;
    }
    return path;
  }

  Path _dashPath(Path source) {
    final List<double> intervals =
        circularInterval.map((e) => math.max(0.0, e)).toList();
    // Without a positive pattern length the loop below would never advance.
    if (intervals.fold<double>(0, (a, b) => a + b) <= 0) {
      return source;
    }
    final Path dest = Path();
    int index = 0;
    for (final PathMetric metric in source.computeMetrics()) {
      double distance = 0;
      bool draw = true;
      while (distance < metric.length) {
        final double len = intervals[index % intervals.length];
        if (draw) {
          dest.addPath(
              metric.extractPath(distance, distance + len), Offset.zero);
        }
        distance += len;
        draw = !draw;
        index++;
      }
    }

    return dest;
  }
}

/// A custom border for the SDGA Cupertino picker selection overlay.
///
/// This border draws differently based on the cap settings:
/// - If [capStart] is true: draws radius on start side and no border on end side
/// - If [capEnd] is true: draws radius on end side and no border on start side
/// - If both are false: only draws top and bottom border lines
///
/// ```dart
/// SDGAPickerSelectionBorder(
///   side: BorderSide(color: Colors.blue, width: 2),
///   radius: Radius.circular(8),
///   capStart: true,
///   capEnd: false,
/// )
/// ```
class SDGAPickerSelectionBorder extends ShapeBorder {
  /// Creates a picker selection border.
  const SDGAPickerSelectionBorder({
    this.side = BorderSide.none,
    this.radius = Radius.zero,
    this.capStart = false,
    this.capEnd = false,
  });

  /// The style of the border.
  final BorderSide side;

  /// The radius to use for rounded corners.
  final Radius radius;

  /// Whether to cap (round) the start edge.
  final bool capStart;

  /// Whether to cap (round) the end edge.
  final bool capEnd;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  ShapeBorder scale(double t) {
    return SDGAPickerSelectionBorder(
      side: side.scale(t),
      radius: radius * t,
      capStart: capStart,
      capEnd: capEnd,
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return _getPath(rect.deflate(side.width), textDirection);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return _getPath(rect, textDirection);
  }

  Path _getPath(Rect rect, TextDirection? textDirection) {
    final bool isLTR = textDirection == TextDirection.ltr;
    final Path path = Path();

    if (!capStart && !capEnd) {
      // No caps: just a rectangle (for top/bottom only borders)
      path.addRect(rect);
    } else if (capStart && capEnd) {
      // Both caps: fully rounded rectangle
      path.addRRect(
        RRect.fromRectAndRadius(rect, radius),
      );
    } else if (capStart) {
      // Only start cap: rounded on start (left in LTR, right in RTL)
      if (isLTR) {
        path.addRRect(
          RRect.fromRectAndCorners(
            rect,
            topLeft: radius,
            bottomLeft: radius,
          ),
        );
      } else {
        path.addRRect(
          RRect.fromRectAndCorners(
            rect,
            topRight: radius,
            bottomRight: radius,
          ),
        );
      }
    } else {
      // Only end cap: rounded on end (right in LTR, left in RTL)
      if (isLTR) {
        path.addRRect(
          RRect.fromRectAndCorners(
            rect,
            topRight: radius,
            bottomRight: radius,
          ),
        );
      } else {
        path.addRRect(
          RRect.fromRectAndCorners(
            rect,
            topLeft: radius,
            bottomLeft: radius,
          ),
        );
      }
    }

    return path;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;

    final Paint paint = side.toPaint();
    final bool isLTR = textDirection == TextDirection.ltr;

    final bool capLeft = isLTR ? capStart : capEnd;
    final bool capRight = isLTR ? capEnd : capStart;

    final double rX = math.min(radius.x, rect.width / 2);
    final double rY = math.min(radius.y, rect.height / 2);
    final Radius cornerRadius = Radius.elliptical(rX, rY);

    if (capLeft && capRight) {
      canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), paint);
    } else if (!capLeft && !capRight) {
      canvas.drawLine(rect.topLeft, rect.topRight, paint);
      canvas.drawLine(rect.bottomLeft, rect.bottomRight, paint);
    } else {
      final Path path = Path();

      if (capLeft) {
        // Draw Left Cap (⊂ shape)
        // Start at Top-Right -> Draw to Left -> Arc Left Corners -> Draw to Bottom-Right
        path.moveTo(rect.right, rect.top);
        path.lineTo(rect.left + rX, rect.top);
        path.arcToPoint(
          Offset(rect.left, rect.top + rY),
          radius: cornerRadius,
          clockwise: false,
        );
        path.lineTo(rect.left, rect.bottom - rY);
        path.arcToPoint(
          Offset(rect.left + rX, rect.bottom),
          radius: cornerRadius,
          clockwise: false,
        );
        path.lineTo(rect.right, rect.bottom);
      } else {
        // Draw Right Cap (⊃ shape)
        // Start at Top-Left -> Draw to Right -> Arc Right Corners -> Draw to Bottom-Left
        path.moveTo(rect.left, rect.top);
        path.lineTo(rect.right - rX, rect.top);
        path.arcToPoint(
          Offset(rect.right, rect.top + rY),
          radius: cornerRadius,
          clockwise: true,
        );
        path.lineTo(rect.right, rect.bottom - rY);
        path.arcToPoint(
          Offset(rect.right - rX, rect.bottom),
          radius: cornerRadius,
          clockwise: true,
        );
        path.lineTo(rect.left, rect.bottom);
      }

      // Draw the continuous path
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    return other is SDGAPickerSelectionBorder &&
        other.side == side &&
        other.radius == radius &&
        other.capStart == capStart &&
        other.capEnd == capEnd;
  }

  @override
  int get hashCode => Object.hash(side, radius, capStart, capEnd);

  @override
  String toString() {
    return 'SDGAPickerSelectionBorder($side, $radius, capStart: $capStart, capEnd: $capEnd)';
  }
}
