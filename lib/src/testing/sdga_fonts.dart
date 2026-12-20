import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The font families [loadSDGAFonts] loads, keyed by family name, with the
/// package that declares each one.
const Map<String, String> _sdgaFontFamilies = {
  'IBMPlexSansArabic': 'sdga_design_system',
  'SDGARiyal': 'sdga_design_system',
  'SDGAIconsStroke': 'sdga_icons',
  'SDGAIconsSolid': 'sdga_icons',
};

Future<void>? _loading;
bool _webNoticePrinted = false;

/// Loads the fonts SDGA widgets draw with, so that tests render real glyphs.
///
/// `flutter test` replaces every font it has not been told about with a font
/// in which each glyph is a box (Ahem), which makes golden files unreadable.
/// This loads:
///
/// - IBM Plex Sans Arabic, all weights (the text font of `SDGATextStyles`,
///   bundled with `sdga_design_system`).
/// - `SDGARiyal`, all weights (the Saudi Riyal sign, U+20C1, of `SDGAAmount`
///   and the default `fontFamilyFallback` of every `SDGATextStyle`, bundled
///   with `sdga_design_system`).
/// - `SDGAIconsStroke` and `SDGAIconsSolid` (the icon fonts of `sdga_icons`).
///
/// The fonts are read from the test's asset bundle (`FontManifest.json`), so
/// nothing has to be copied into the app: `flutter test` bundles the fonts of
/// every dependency. Each family is registered under the name the widgets ask
/// for, such as `packages/sdga_design_system/IBMPlexSansArabic`.
///
/// Call it once per test file, before the tests that need it:
///
/// ```dart
/// void main() {
///   setUpAll(loadSDGAFonts);
///   // testWidgets(...)
/// }
/// ```
///
/// or once for the whole suite, in `test/flutter_test_config.dart`:
///
/// ```dart
/// import 'dart:async';
///
/// import 'package:flutter_test/flutter_test.dart';
/// import 'package:sdga_design_system/testing.dart';
///
/// Future<void> testExecutable(FutureOr<void> Function() testMain) async {
///   TestWidgetsFlutterBinding.ensureInitialized();
///   await loadSDGAFonts();
///   await testMain();
/// }
/// ```
///
/// Inside a `testWidgets` body, call it through `tester.runAsync`, because
/// loading a font waits on the engine, which the fake clock of `testWidgets`
/// does not run: `await tester.runAsync(loadSDGAFonts);`.
///
/// Calling it again does nothing. Throws a [StateError] when the asset bundle
/// has none of the SDGA fonts.
///
/// Only the SDGA fonts are loaded. Text in another font family (for example
/// an app's own font, or `Icons` from Material) still renders as boxes until
/// the app loads it with a [FontLoader].
///
/// **Web.** Under `flutter test --platform chrome` this does nothing (it
/// prints a note once and returns), because real fonts can't be used there:
/// the web test environment draws every font family with its own test font
/// (`FlutterTest`), whatever is loaded, and it doesn't answer asset requests,
/// so reading `FontManifest.json` or a font from the asset bundle never
/// completes. Text and icons in Chrome tests and their goldens are boxes.
/// Keep golden tests with real glyphs on the Dart VM (`flutter test`); for an
/// app whose code only runs on the web (it uses `dart:js_interop`), check the
/// real fonts with screenshots of a web build instead, for example
/// `flutter build web` driven by Playwright.
Future<void> loadSDGAFonts() async {
  if (kIsWeb) {
    if (!_webNoticePrinted) {
      _webNoticePrinted = true;
      debugPrint(
        'loadSDGAFonts() does nothing on the web: flutter test --platform '
        'chrome draws all text with its test font. Run golden tests with real '
        'glyphs on the Dart VM.',
      );
    }
    return;
  }
  final loading = _loading ??= _loadSDGAFonts();
  try {
    await loading;
  } catch (_) {
    // Let a later call try again.
    if (identical(_loading, loading)) _loading = null;
    rethrow;
  }
}

Future<void> _loadSDGAFonts() async {
  try {
    ServicesBinding.instance;
  } catch (_) {
    throw FlutterError(
      'loadSDGAFonts() was called before the test binding was set up.\n'
      'Call TestWidgetsFlutterBinding.ensureInitialized() first, for example '
      'at the start of testExecutable in test/flutter_test_config.dart. '
      '(setUpAll(loadSDGAFonts) in a file with testWidgets needs nothing: '
      'testWidgets sets the binding up.)',
    );
  }
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;

  final loaded = <String>{};
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    // A dependency's family is listed as `packages/<package>/<family>`; the
    // package under test lists its own fonts without the prefix.
    final name = family.split('/').last;
    final package = _sdgaFontFamilies[name];
    if (package == null) continue;

    final assets = [
      for (final font in (entry['fonts'] as List<dynamic>))
        (font as Map<String, dynamic>)['asset'] as String,
    ];
    // Register under the name the widgets ask for and, when it differs, the
    // name in the manifest (used when a `TextStyle` has no `package`).
    for (final target in {'packages/$package/$name', family}) {
      final loader = FontLoader(target);
      for (final asset in assets) {
        loader.addFont(rootBundle.load(asset));
      }
      await loader.load();
    }
    loaded.add(name);
  }

  if (loaded.isEmpty) {
    throw StateError(
      'loadSDGAFonts() found none of the SDGA fonts '
      '(${_sdgaFontFamilies.keys.join(', ')}) in FontManifest.json. '
      'Is sdga_design_system a dependency of the package under test?',
    );
  }
}
