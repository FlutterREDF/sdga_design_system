import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

// The space kept above and below a field that validateAndReveal scrolls
// into view, so its label isn't flush with the edge.
const double _kRevealMargin = 24;

/// Validates a [Form] and brings its first invalid field to the user.
extension SDGAFormStateReveal on FormState {
  /// Validates every field like [FormState.validate] and, when one is
  /// invalid, brings the first invalid field to the user: it scrolls the
  /// field into view and moves the focus to it. Returns true when every
  /// field is valid, like [FormState.validate].
  ///
  /// ```dart
  /// void _submit() {
  ///   if (!_formKey.currentState!.validateAndReveal()) return;
  ///   _formKey.currentState!.save();
  ///   // send the form
  /// }
  /// ```
  ///
  /// Works with every SDGA form field (text, number, dropdowns, dates, radio
  /// and checkbox groups, file input, OTP) and any other [FormField].
  ///
  /// * **Which field.** The first invalid field in the order
  ///   [FormState.validateGranularly] gives (the order the fields were first
  ///   built: top to bottom in a column), preferring a field that scrolls
  ///   over one that doesn't. So when the [Form] wraps an `SDGAScaffold`
  ///   whose `SDGABottomActionBar` holds a consent checkbox, an invalid
  ///   field in the content is revealed before the checkbox, which is always
  ///   on screen. A lazy list (`ListView.builder`,
  ///   `SDGAPageBody.builder`) only validates the fields it has built.
  /// * **Scrolling.** Once the errors are laid out (the next frame), every
  ///   scroll view around the field scrolls just enough to show the whole
  ///   field (label, input and error) with 24 px to spare, in [duration]
  ///   with [curve]; a field already in view doesn't move. Pinned slivers
  ///   (a pinned `SliverAppBar`) are taken into account; the
  ///   `SDGAPageBody.header` and a fixed `SDGABottomActionBar` sit outside
  ///   the scroll view, so they never cover the field. A field taller than
  ///   the view shows its top.
  /// * **Focus.** When [focus] is true (the default), the field's first
  ///   focusable control (its text input when it has one) gets the focus
  ///   once the scroll ends. A text field then opens the keyboard; pass
  ///   `focus: false` to keep it closed.
  /// * **Screen readers.** The [Form] announces the first error message on
  ///   platforms that support announcements (iOS, web, desktop), as
  ///   [FormState.validate] does; on Android the error texts of the SDGA
  ///   fields are live regions that TalkBack reads as they appear. So this
  ///   method announces nothing more.
  ///
  /// The scroll and the focus happen after this method returns.
  bool validateAndReveal({
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
    bool focus = true,
  }) {
    final Set<FormFieldState<Object?>> invalid = validateGranularly();
    if (invalid.isEmpty) return true;
    final List<FormFieldState<Object?>> mounted = [
      for (final FormFieldState<Object?> field in invalid)
        if (field.mounted) field,
    ];
    if (mounted.isEmpty) return false;
    final FormFieldState<Object?> field = mounted.firstWhere(
      (FormFieldState<Object?> f) => Scrollable.maybeOf(f.context) != null,
      orElse: () => mounted.first,
    );

    // The error texts appear in the next frame and change the field's
    // height: measure it after that.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!field.mounted) return;
      final Future<void> revealed = _reveal(
        field.context,
        duration: duration,
        curve: curve,
      );
      if (!focus) return;
      unawaited(
        revealed.then((_) {
          if (!field.mounted) return;
          _firstFocusNode(field.context)?.requestFocus();
        }),
      );
    }, debugLabel: 'SDGAFormStateReveal.validateAndReveal');
    SchedulerBinding.instance.ensureVisualUpdate();
    return false;
  }
}

// Scrolls every Scrollable around [context] just enough to show its render
// object with _kRevealMargin above and below, like RenderObject.showOnScreen
// but with a future that completes when the scrolling ends.
Future<void> _reveal(
  BuildContext context, {
  required Duration duration,
  required Curve curve,
}) {
  final RenderObject? target = context.findRenderObject();
  if (target is! RenderBox || !target.attached || !target.hasSize) {
    return Future<void>.value();
  }
  final List<Future<void>> futures = <Future<void>>[];
  ScrollableState? scrollable = Scrollable.maybeOf(context);
  // Each Scrollable's viewport, from the innermost out.
  RenderAbstractViewport? viewport = RenderAbstractViewport.maybeOf(target);
  while (scrollable != null && viewport != null) {
    final ScrollPosition position = scrollable.position;
    if (!position.hasContentDimensions) break;
    final Rect rect = switch (position.axis) {
      Axis.vertical => Rect.fromLTRB(
        0,
        -_kRevealMargin,
        target.size.width,
        target.size.height + _kRevealMargin,
      ),
      Axis.horizontal => Rect.fromLTRB(
        -_kRevealMargin,
        0,
        target.size.width + _kRevealMargin,
        target.size.height,
      ),
    };
    // The offsets that put the field at the leading and the trailing edge.
    final double leading = viewport
        .getOffsetToReveal(target, 0, rect: rect, axis: position.axis)
        .offset;
    final double trailing = viewport
        .getOffsetToReveal(target, 1, rect: rect, axis: position.axis)
        .offset;
    final double current = position.pixels;
    double offset;
    if (trailing > leading) {
      // Taller than the view: show its top.
      offset = leading;
    } else if (current > leading) {
      offset = leading;
    } else if (current < trailing) {
      offset = trailing;
    } else {
      offset = current;
    }
    offset = offset.clamp(position.minScrollExtent, position.maxScrollExtent);
    if (offset != current) {
      if (duration == Duration.zero) {
        position.jumpTo(offset);
      } else {
        futures.add(
          position.animateTo(offset, duration: duration, curve: curve),
        );
      }
    }
    scrollable = Scrollable.maybeOf(scrollable.context);
    viewport = RenderAbstractViewport.maybeOf(viewport.parent);
  }
  if (futures.isEmpty) return Future<void>.value();
  return Future.wait<void>(futures);
}

// The first focus node under [context] that can take the focus, preferring a
// text input's.
FocusNode? _firstFocusNode(BuildContext context) {
  FocusNode? first;
  FocusNode? text;
  void visit(Element element) {
    if (text != null) return;
    final Widget widget = element.widget;
    if (widget is EditableText) {
      final FocusNode node = widget.focusNode;
      if (node.canRequestFocus && !node.skipTraversal) {
        text = node;
        return;
      }
    } else if (widget is Focus && first == null) {
      Element? child;
      element.visitChildElements((Element c) => child ??= c);
      final FocusNode? node = child == null
          ? null
          : Focus.maybeOf(child!, scopeOk: true, createDependency: false);
      if (node != null &&
          node is! FocusScopeNode &&
          node.canRequestFocus &&
          !node.skipTraversal) {
        first = node;
      }
    }
    element.visitChildElements(visit);
  }

  (context as Element).visitChildElements(visit);
  return text ?? first;
}
