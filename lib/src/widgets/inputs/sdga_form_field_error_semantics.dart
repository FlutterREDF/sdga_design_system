// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// Puts a form field's error message in its own semantics node and, on
/// platforms that don't support announcements, a live region, like the
/// error of [SDGAInputDecorator].
///
/// Not exported: it is shared by the SDGA form fields.
class SDGAFormFieldErrorSemantics extends StatelessWidget {
  /// Wraps [child], the error message, in its semantics.
  const SDGAFormFieldErrorSemantics({super.key, required this.child});

  /// The error message.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: !MediaQuery.supportsAnnounceOf(context),
      child: child,
    );
  }
}
