import 'package:flutter/widgets.dart';

/// Disables the [SDGARadio]s and [SDGARadioListTile]s below it, whatever
/// their own `enabled`.
///
/// Used by a disabled [SDGARadioGroupFormField], because a [RadioGroup] has
/// no way to disable its radios. Not exported.
class SDGARadioGroupEnabled extends InheritedWidget {
  /// Creates a scope whose radios are disabled when [enabled] is false.
  const SDGARadioGroupEnabled({
    super.key,
    required this.enabled,
    required super.child,
  });

  /// Whether the radios below may be enabled.
  final bool enabled;

  /// Whether the radios below [context] may be enabled: false under a
  /// disabled [SDGARadioGroupEnabled], true otherwise.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<SDGARadioGroupEnabled>()
          ?.enabled ??
      true;

  @override
  bool updateShouldNotify(SDGARadioGroupEnabled oldWidget) =>
      enabled != oldWidget.enabled;
}
