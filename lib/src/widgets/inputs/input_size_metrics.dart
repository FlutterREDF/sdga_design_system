// Internal measurements of the input affixes per SDGAInputSize, from the DGA
// "Input Prefix-Suffix" (text and dropdown affixes) and "Input Prefix-Suffix"
// plus/minus (SDGANumberInput) components.
//
// Not exported from the package: `inputs.dart` doesn't export this file, so
// import it by its path.

import 'package:sdga_design_system/src/src.dart';

/// The affix measurements of a [SDGAInputSize].
extension SDGAInputSizeMetrics on SDGAInputSize {
  /// The horizontal padding of an affix: 16px for large, 12px for medium.
  /// The vertical padding is 2px in both sizes.
  double get affixHorizontalPadding {
    switch (this) {
      case SDGAInputSize.medium:
        return SDGANumbers.spacingLG;
      case SDGAInputSize.large:
        return SDGANumbers.spacingXL;
    }
  }

  /// The size of an affix's icon (the leading icon of a dropdown affix and
  /// the plus and minus icons of SDGANumberInput): 24px for large, 20px for
  /// medium.
  double get affixIconSize {
    switch (this) {
      case SDGAInputSize.medium:
        return 20.0;
      case SDGAInputSize.large:
        return 24.0;
    }
  }

  /// The size of a dropdown affix's chevron: 20px for large, 16px for
  /// medium.
  double get affixChevronSize {
    switch (this) {
      case SDGAInputSize.medium:
        return 16.0;
      case SDGAInputSize.large:
        return 20.0;
    }
  }
}
