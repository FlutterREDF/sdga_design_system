import 'package:sdga_design_system/sdga_design_system.dart';

/// Extension on [DateTime] to convert it to [HijriDateTime].
extension HijriDateExtension on DateTime {
  /// Converts this [DateTime] to a [HijriDateTime] instance.
  ///
  /// The Hijri date components are automatically calculated from the
  /// Gregorian date. This extension provides a convenient way to convert
  /// any [DateTime] to its Hijri equivalent.
  ///
  /// Example:
  /// ```dart
  /// final gregorianDate = DateTime(2024, 2, 15);
  /// final hijriDate = gregorianDate.toHijri();
  /// print('Hijri: ${hijriDate.year}/${hijriDate.month}/${hijriDate.day}');
  /// ```
  HijriDateTime toHijri() {
    return HijriDateTime.fromDatetime(this);
  }
}
