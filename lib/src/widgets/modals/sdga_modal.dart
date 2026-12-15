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

/// A widget that displays a modal dialog with a customizable header and actions.
///
/// This widget provides a standard modal dialog with a title, optional actions in
/// the header, a close button, and a customizable body. The actions can be laid out
/// either horizontally or vertically.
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

  @override
  Widget build(BuildContext context) {
    Widget? effectiveHeaderTrailing = headerTrailingAction;
    if (effectiveHeaderTrailing == null && showCloseButton) {
      effectiveHeaderTrailing = SDGAButton.close(
        size: SDGACloseButtonSize.medium,
        onPressed: () => Navigator.pop(context),
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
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
          ),
          Padding(
            padding: EdgeInsets.only(
              left: padChildHorizontally ? SDGANumbers.spacingXL : 0,
              right: padChildHorizontally ? SDGANumbers.spacingXL : 0,
              top: SDGANumbers.spacingMD,
              // Without actions the body is last, so it keeps clear of the
              // bottom safe area (for example the home indicator).
              bottom: actions == null
                  ? math.max(
                      MediaQuery.paddingOf(context).bottom,
                      SDGANumbers.spacingMD,
                    )
                  : SDGANumbers.spacingMD,
            ),
            child: DefaultTextStyle.merge(
              style: SDGATextStyles.textSmallRegular,
              child: child,
            ),
          ),
          if (actions != null)
            Padding(
              padding: EdgeInsets.only(
                left: SDGANumbers.spacingXL,
                right: SDGANumbers.spacingXL,
                bottom: math.max(
                  MediaQuery.paddingOf(context).bottom,
                  SDGANumbers.spacingXL,
                ),
              ),
              child: Flex(
                direction: actionsDirection,
                crossAxisAlignment: actionsDirection == Axis.vertical
                    ? CrossAxisAlignment.stretch
                    : CrossAxisAlignment.center,
                children: _paddedActions!,
              ),
            ),
        ],
      ),
    );
  }

  List<Widget>? get _paddedActions {
    final List<Widget>? actions = this.actions;
    final bool vertical = actionsDirection == Axis.vertical;
    if (actions == null || actions.isEmpty) return actions;
    if (actions.length == 1 && !vertical) return [Expanded(child: actions[0])];
    return List.generate(
      actions.length * 2 - 1,
      (index) {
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
      },
    );
  }
}
