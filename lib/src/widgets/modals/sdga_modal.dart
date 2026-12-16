import 'dart:ui';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

part 'sdga_modal_header.dart';
part 'sdga_modal_draggable.dart';

/// Stands in for an unbounded height when [SDGAModal.pinActions] is true, so
/// the scrolling content can be [Flexible] and just take its own height.
const double _kUnboundedModalHeight = 1000000.0;

/// A widget that displays a modal dialog with a customizable header and actions.
///
/// This widget provides a standard modal dialog with a title, optional actions in
/// the header, a close button, and a customizable body. The actions can be laid out
/// either horizontally or vertically.
///
/// By default the whole modal is meant to be placed in a scroll view (for
/// example the one [showSDGAModal]'s builder gets a controller for), so the
/// [actions] scroll away with long content. Set [pinActions] to keep them at
/// the bottom instead: the modal then scrolls its header and body itself.
///
/// ```dart
/// SDGAModal(
///   title: const Text('Modal Title'),
///   child: const Text('Modal Content'),
///   actions: [
///     SDGAButton(
///       onPressed: () {},
///       child: const Text('Confirm'),
///     ),
///   ],
/// )
/// ```
class SDGAModal extends StatelessWidget {
  /// Creates an SDGAModal.
  const SDGAModal({
    super.key,
    required this.child,
    required this.title,
    this.actions,
    this.headerLeadingAction,
    this.headerTrailingAction,
    this.actionsDirection = Axis.vertical,
    this.showCloseButton = true,
    this.padChildHorizontally = true,
    this.pinActions = false,
    this.scrollController,
  });

  /// The widget below this widget in the tree.
  ///
  /// {@macro sdga.text_style}
  ///
  /// {@macro flutter.widgets.ProxyWidget.child}
  final Widget child;

  /// The title of the modal, shown in its header.
  ///
  /// Typically a [Text] widget.
  ///
  /// This should not wrap. To enforce the single line limit, use
  /// [Text.maxLines].
  ///
  /// {@macro sdga.text_style}
  final Widget title;

  /// The action that will be displayed before the title.
  ///
  /// This is typically a [SDGAButton] widget with [SDGAButton.style] set
  /// to [SDGAButtonStyle.subtle] and [SDGAButton.size] set to
  /// [SDGAWidgetSize.small]; for example:
  ///
  /// ```dart
  /// SDGAModal(
  ///   headerLeadingAction: SDGAButton(
  ///     style: SDGAButtonStyle.subtle,
  ///     size: SDGAWidgetSize.small,
  ///     onPressed: () {},
  ///     child: const Text('Button'),
  ///   ),
  ///   title: const Text('Modal Title'),
  ///   child: const Text('Modal Body'),
  /// )
  /// ```
  final Widget? headerLeadingAction;

  /// The action that will be displayed after the title.
  ///
  /// This is typically a [SDGAButton] widget with [SDGAButton.style] set
  /// to [SDGAButtonStyle.subtle] and [SDGAButton.size] set to
  /// [SDGAWidgetSize.small]; for example:
  ///
  /// ```dart
  /// SDGAModal(
  ///   headerTrailingAction: SDGAButton(
  ///     style: SDGAButtonStyle.subtle,
  ///     size: SDGAWidgetSize.small,
  ///     onPressed: () {},
  ///     child: const Text('Button'),
  ///   ),
  ///   title: const Text('Modal Title'),
  ///   child: const Text('Modal Body'),
  /// )
  /// ```
  final Widget? headerTrailingAction;

  /// The direction in which to place the actions.
  ///
  /// Defaults to [Axis.vertical].
  ///
  /// If this is set to [Axis.vertical] actions will be stacked in a
  /// [Column], stretched to the full width, with padding between each action.
  ///
  /// If this is set to [Axis.horizontal] actions will be placed side by side
  /// in a [Row] and each action will be wrapped with [Expanded]. This works
  /// best with one or two short actions.
  final Axis actionsDirection;

  /// Whether to show the close button next to the [title]  or not.
  ///
  /// This will only take effect if [headerTrailingAction] is null.
  final bool showCloseButton;

  /// The list of widgets to be displayed as actions for the alert.
  ///
  /// These are typically a [SDGAButton] widget; for example:
  ///
  /// ```dart
  /// SDGAModal(
  ///   actions: [
  ///     SDGAButton(
  ///       style: SDGAButtonStyle.primaryNeutral,
  ///       size: SDGAWidgetSize.medium,
  ///       onPressed: () {},
  ///       child: const Text('Confirm'),
  ///     ),
  ///     SDGAButton(
  ///       style: SDGAButtonStyle.secondaryOutline,
  ///       size: SDGAWidgetSize.medium,
  ///       onPressed: () {},
  ///       child: const Text('Cancel'),
  ///     ),
  ///   ],
  ///   title: const Text('Modal Title'),
  ///   child: const Text('Modal Body'),
  /// )
  /// ```
  final List<Widget>? actions;

  /// Whether to apply a horizontal padding to the [child] or not.
  ///
  /// Defaults to `true`
  ///
  /// This is useful if you want to have a horizontal scroll within
  /// the modal
  final bool padChildHorizontally;

  /// Whether the [actions] stay at the bottom of the modal while the header
  /// and [child] scroll above them.
  ///
  /// Defaults to `false`: the whole modal is meant to be placed in a scroll
  /// view, and the actions scroll with the content.
  ///
  /// When `true`, the modal scrolls its header and [child] itself, so don't
  /// wrap it in a scroll view. The actions are drawn below a divider and keep
  /// clear of the bottom safe area. In an [SDGADraggableScrollable] (as shown
  /// by [showSDGAModal]) the content uses the sheet's scroll controller, so
  /// dragging the content still drags the sheet:
  ///
  /// ```dart
  /// showSDGAModal<void>(
  ///   context: context,
  ///   builder: (context, scrollController) => SDGAModal(
  ///     pinActions: true,
  ///     title: const Text('Terms'),
  ///     actions: [
  ///       SDGAButton(
  ///         onPressed: () => Navigator.pop(context),
  ///         child: const Text('Accept'),
  ///       ),
  ///     ],
  ///     child: const Text(longText),
  ///   ),
  /// );
  /// ```
  ///
  /// The modal needs a bounded height to keep the actions visible, which the
  /// sheet gives it. With an unbounded height it is as tall as its content.
  final bool pinActions;

  /// The controller of the scroll view that holds the header and [child]
  /// when [pinActions] is `true`. Ignored otherwise.
  ///
  /// Defaults to the controller of the enclosing [SDGADraggableScrollable],
  /// if any, so the content drags the sheet; outside a sheet the scroll view
  /// creates its own controller.
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    Widget? effectiveHeaderTrailing = headerTrailingAction;
    if (effectiveHeaderTrailing == null && showCloseButton) {
      effectiveHeaderTrailing = SDGAButton.close(
        size: SDGACloseButtonSize.medium,
        onPressed: () => Navigator.pop(context),
      );
    }

    final double bottomSafeArea = MediaQuery.paddingOf(context).bottom;
    final Widget header = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SDGANumbers.spacingXL,
        vertical: SDGANumbers.spacingMD,
      ),
      child: _ModalHeader(
        notch: const _ModalNotch(),
        title: DefaultTextStyle.merge(
          style: SDGATextStyles.textSmallMedium,
          child: title,
        ),
        leading: headerLeadingAction,
        trailing: effectiveHeaderTrailing,
      ),
    );
    final Widget body = Padding(
      padding: EdgeInsets.only(
        left: padChildHorizontally ? SDGANumbers.spacingXL : 0,
        right: padChildHorizontally ? SDGANumbers.spacingXL : 0,
        top: SDGANumbers.spacingMD,
        // Without actions the body is last, so it keeps clear of the
        // bottom safe area (for example the home indicator).
        bottom: actions == null
            ? math.max(bottomSafeArea, SDGANumbers.spacingMD)
            : SDGANumbers.spacingMD,
      ),
      child: DefaultTextStyle.merge(
        style: SDGATextStyles.textSmallRegular,
        child: child,
      ),
    );
    Widget? actionsRow;
    if (actions != null) {
      actionsRow = Flex(
        direction: actionsDirection,
        crossAxisAlignment: actionsDirection == Axis.vertical
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.center,
        children: _paddedActions!,
      );
    }
    final EdgeInsets actionsPadding = EdgeInsets.only(
      left: SDGANumbers.spacingXL,
      right: SDGANumbers.spacingXL,
      top: pinActions ? SDGANumbers.spacingMD : 0,
      bottom: math.max(bottomSafeArea, SDGANumbers.spacingXL),
    );

    if (!pinActions) {
      return Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            body,
            if (actionsRow != null)
              Padding(padding: actionsPadding, child: actionsRow),
          ],
        ),
      );
    }

    final _ModalExtentWrapper? sheet = _ModalExtentWrapper.maybeOf(context);
    // The pre-pinActions pattern wraps the modal in a scroll view that already
    // uses the sheet's controller; attaching it again would give it two
    // positions, so the modal's own scroll view creates its own instead.
    final bool inSheetScrollView =
        sheet != null && _hasVerticalScrollableBelowSheet(context);
    assert(() {
      if (inSheetScrollView) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: FlutterError.fromParts(<DiagnosticsNode>[
              ErrorSummary(
                'An SDGAModal with pinActions: true was placed in a vertical '
                'scroll view inside a modal sheet.',
              ),
              ErrorDescription(
                'With pinActions, the modal scrolls its header and child '
                'itself, and the enclosing scroll view gives it an unbounded '
                'height, so its actions scroll with the content instead of '
                'staying at the bottom.',
              ),
              ErrorHint(
                'Return the SDGAModal directly from the showSDGAModal (or '
                'SDGADraggableScrollable) builder, without wrapping it in a '
                'SingleChildScrollView: it uses the sheet\'s scroll controller '
                'by itself.',
              ),
              context.describeElement('The SDGAModal was'),
            ]),
            library: 'sdga_design_system',
            context: ErrorDescription('while building an SDGAModal'),
          ),
        );
      }
      return true;
    }());

    return Material(
      type: MaterialType.transparency,
      // In an unbounded parent the content can't scroll, so the modal takes
      // its content height there instead of failing.
      child: LimitedBox(
        maxHeight: _kUnboundedModalHeight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                controller:
                    scrollController ??
                    (inSheetScrollView ? null : sheet?.scrollController),
                physics: const ClampingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [header, body],
                ),
              ),
            ),
            if (actionsRow != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: SDGAColorScheme.of(context).borders.neutralPrimary,
                    ),
                  ),
                ),
                child: Padding(padding: actionsPadding, child: actionsRow),
              ),
          ],
        ),
      ),
    );
  }

  /// Whether there is a vertical [Scrollable] between [context] and the
  /// enclosing [SDGADraggableScrollable].
  static bool _hasVerticalScrollableBelowSheet(BuildContext context) {
    bool found = false;
    context.visitAncestorElements((Element element) {
      final Widget widget = element.widget;
      if (widget is _ModalExtentWrapper) return false;
      if (widget is Scrollable &&
          axisDirectionToAxis(widget.axisDirection) == Axis.vertical) {
        found = true;
        return false;
      }
      return true;
    });
    return found;
  }

  List<Widget>? get _paddedActions {
    final List<Widget>? actions = this.actions;
    final bool vertical = actionsDirection == Axis.vertical;
    if (actions == null || actions.isEmpty) return actions;
    if (actions.length == 1 && !vertical) return [Expanded(child: actions[0])];
    return List.generate(actions.length * 2 - 1, (index) {
      final int itemIndex = index ~/ 2;
      if (index.isEven) {
        return vertical
            ? actions[itemIndex]
            : Expanded(child: actions[itemIndex]);
      }
      if (vertical) {
        return const SizedBox(height: SDGANumbers.spacingMD);
      } else {
        return const SizedBox(width: SDGANumbers.spacingMD);
      }
    });
  }
}
