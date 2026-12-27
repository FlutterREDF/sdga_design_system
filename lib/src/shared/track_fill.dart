import 'package:flutter/painting.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// The fills drawn on a `backgrounds.neutral100` track: sliders, progress bars
/// and spinners.
///
/// In dark mode the shade 600 fills have only about 2:1 on the track, Neutral
/// 700, so these are lighter there. WCAG asks for 3:1.
///
/// Not exported from the package.
extension SDGATrackFill on SDGAColorScheme {
  /// The brand fill: Primary 600 in light mode and 400 in dark mode.
  Color get brandTrackFill =>
      isDark ? backgrounds.primary400 : backgrounds.primary;

  /// The fill of a completed track.
  Color get successTrackFill => isDark ? icons.success : backgrounds.success;

  /// The fill of a failed track.
  Color get errorTrackFill => isDark ? icons.error : backgrounds.error;
}
