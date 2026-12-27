import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/shared/max_width_box.dart';

/// Lays [child] out like the content of an [SDGAPageBody]: at most
/// [maxWidth] wide, centered, with the DGA side padding of the window
/// around it.
///
/// Use it for page content that isn't in a scrolling [SDGAPageBody], so it
/// lines up with the rest of the app: a search field above a full-bleed
/// map, a form in a dialog-like screen, content in your own scroll view.
///
/// ```dart
/// SDGAScaffold(
///   appBar: SDGAAppBar(title: const Text('Branches')),
///   body: Column(
///     crossAxisAlignment: CrossAxisAlignment.stretch,
///     children: [
///       SDGAPageWidth(
///         // The DGA sides of the body, 24 above and 16 below.
///         padding: SDGAPageBody.defaultPadding(
///           context,
///         ).copyWith(bottom: SDGANumbers.spacingXL),
///         child: const BranchSearchField(),
///       ),
///       // Full bleed: the map reaches the edges of the screen.
///       const Expanded(child: BranchMap()),
///     ],
///   ),
/// )
/// ```
///
/// The child is as wide as the room inside the padding, at most
/// [maxWidth]. Its height is loose: in a bounded height (an `Expanded`) it
/// is at the top and may grow to fill it (a map, a `Column` does); in an
/// unbounded one (a scroll view) it is as tall as it needs.
class SDGAPageWidth extends StatelessWidget {
  /// Centers [child] at most [maxWidth] wide, with [padding] around it.
  const SDGAPageWidth({
    super.key,
    this.maxWidth = SDGAPageBody.formWidth,
    this.padding,
    required this.child,
  });

  /// The widest [child] gets, not counting the [padding]:
  /// [SDGAPageBody.compactWidth], [SDGAPageBody.formWidth] (the default) or
  /// [SDGAPageBody.wideWidth], as the body of the same screen.
  final double maxWidth;

  /// The space around [child]. Defaults to the DGA side padding of the
  /// window ([SDGAPageBody.horizontalPadding]) at the sides, nothing above
  /// or below.
  ///
  /// Like an [SDGAPageBody]'s, the padding is outside [maxWidth]: on a wide
  /// window the child is [maxWidth] wide and centered, with the padding
  /// beyond its edges.
  final EdgeInsetsGeometry? padding;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final EdgeInsetsGeometry space =
        padding ??
        EdgeInsets.symmetric(
          horizontal: SDGAPageBody.horizontalPadding(context),
        );
    // Centering the padded box, rather than padding a centered box, gives
    // the same layout with asymmetric padding. The box measures the
    // child's intrinsic height (a SliverFillRemaining sizes from it) at the
    // width it lays it out at, not at the full width of the window.
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: MaxWidthBox(
        maxWidth: maxWidth + space.horizontal,
        child: Padding(
          padding: space,
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}
