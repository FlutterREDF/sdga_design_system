// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Whether the [Icon] found by [icon] is drawn mirrored.
bool isMirrored(WidgetTester tester, Finder icon) {
  final Finder flips = find.descendant(
    of: icon,
    matching: find.byWidgetPredicate(
      (widget) => widget is Transform && widget.transform.entry(0, 0) == -1,
    ),
  );
  return flips.evaluate().isNotEmpty;
}
