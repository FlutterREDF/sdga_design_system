import 'package:material_ui/material_ui.dart';

import 'sdga_color_scheme.dart';

/// An extension for [ThemeData] that provides a set of color schemes
/// specifically designed for the Saudi Digital Government Authority (SDGA).
///
/// This extension allows you to easily apply the SDGA color palette to
/// your application's theme. It integrates with Flutter's theme system by
/// extending [ThemeExtension] and provides both light and dark color schemes.
///
/// Example usage:
/// ```dart
/// // Apply SDGA theme to your app
/// MaterialApp(
///   theme: ThemeData.light().applySDGATheme(),
///   darkTheme: ThemeData.dark().applySDGATheme(),
///   // ... other properties
/// );
///
/// // Use SDGA theme in your widgets
/// Widget build(BuildContext context) {
///   final sdgaTheme = SDGATheme.of(context);
///   return Container(
///     color: sdgaTheme.colorScheme.backgrounds.primary,
///     // ... other widget properties
///   );
/// }
/// ```
class SDGATheme extends ThemeExtension<SDGATheme> {
  /// The color scheme to be used throughout the application.
  ///
  /// This provides access to all SDGA-specific colors through a structured API.
  final SDGAColorScheme colorScheme;

  /// Creates an [SDGATheme] with the specified color scheme.
  const SDGATheme({required this.colorScheme});

  /// Creates an [SDGATheme] with the light color scheme variant.
  ///
  /// This constructor is typically used when creating themes for light mode interfaces.
  SDGATheme.light() : colorScheme = SDGAColorScheme.light();

  /// Creates an [SDGATheme] with the dark color scheme variant.
  ///
  /// This constructor is typically used when creating themes for dark mode interfaces.
  SDGATheme.dark() : colorScheme = SDGAColorScheme.dark();

  /// Creates a copy of this theme with the given fields replaced.
  @override
  SDGATheme copyWith({SDGAColorScheme? colorScheme}) =>
      SDGATheme(colorScheme: colorScheme ?? this.colorScheme);

  @override
  SDGATheme lerp(SDGATheme? other, double t) {
    if (t == 0 || other == null) {
      return this;
    } else if (t == 1) {
      return other;
    } else {
      return SDGATheme(colorScheme: colorScheme.lerp(other.colorScheme, t));
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SDGATheme && other.colorScheme == colorScheme;

  @override
  int get hashCode => colorScheme.hashCode;

  /// Retrieves the [SDGATheme] from the given build context.
  ///
  /// This method must be called from a context that has a [Theme] ancestor
  /// with the [SDGATheme] extension applied. Typically, this is done by using
  /// [applySDGATheme] on your [ThemeData].
  ///
  /// Throws a [FlutterError] if the [SDGATheme] cannot be found in the widget tree.
  static SDGATheme of(BuildContext context) {
    final SDGATheme? theme = maybeOf(context);
    assert(() {
      if (theme == null) {
        throw FlutterError(
          'SDGATheme.of() was called with an invalid context. The provided context '
          'must be a descendant of a Theme widget that has the SDGATheme extension '
          'applied. Please ensure that you\'ve correctly added the SDGATheme '
          'extension to your ThemeData and that the context you\'re using is '
          'within the appropriate widget hierarchy.\n'
          'You can use applySDGATheme() method on your ThemeData to apply it.\n'
          'Use MaterialApp, Theme and ThemeData from package:material_ui, not '
          'package:flutter/material.dart: its classes are different types, so '
          'this package cannot see their theme.\n'
          'The context used was:\n'
          '  $context',
        );
      }
      return true;
    }());
    return theme!;
  }

  /// Retrieves the [SDGATheme] from the given build context, returning null if
  /// not found.
  ///
  /// This method is similar to [of], but returns null instead of throwing an error
  /// when the theme cannot be found.
  static SDGATheme? maybeOf(BuildContext context) =>
      Theme.of(context).extension<SDGATheme>();
}

/// Extension methods for [ThemeData] to easily apply SDGA theming.
extension ThemeDataEx on ThemeData {
  /// Applies the [SDGATheme] extension to this [ThemeData].
  ///
  /// This method automatically selects the appropriate light or dark theme based
  /// on the current [ThemeData.brightness].
  ///
  /// Pass a [colorScheme] to change some of its colors, see
  /// [SDGAColorScheme.copyWith]. It is used as it is, whatever the
  /// [ThemeData.brightness].
  ///
  /// Returns a new [ThemeData] instance with the SDGA theme extension applied.
  ThemeData applySDGATheme({SDGAColorScheme? colorScheme}) => copyWith(
    extensions: [
      ...extensions.values,
      if (colorScheme != null)
        SDGATheme(colorScheme: colorScheme)
      else if (brightness == Brightness.light)
        SDGATheme.light()
      else
        SDGATheme.dark(),
    ],
  );
}
