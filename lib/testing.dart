/// Helpers for testing apps built with `sdga_design_system`.
///
/// Import this library from test files only:
///
/// ```dart
/// import 'package:sdga_design_system/testing.dart';
/// ```
///
/// It is kept out of `package:sdga_design_system/sdga_design_system.dart`,
/// so production code that imports the main library never compiles it.
///
/// - [loadSDGAFonts] loads the bundled IBM Plex Sans Arabic and Saudi Riyal
///   (`SDGARiyal`) fonts and the `sdga_icons` fonts, so golden tests show
///   real glyphs instead of boxes.
/// - [SDGATestApp] wraps a widget in an SDGA-themed, localized app (light or
///   dark, `en` or `ar`, text scale), for `tester.pumpWidget`.
///
/// ```dart
/// void main() {
///   setUpAll(loadSDGAFonts);
///
///   testWidgets('receipt in Arabic, dark', (tester) async {
///     tester.view.physicalSize = const Size(390, 844);
///     tester.view.devicePixelRatio = 1;
///     addTearDown(tester.view.reset);
///     await tester.pumpWidget(
///       const SDGATestApp(
///         locale: Locale('ar'),
///         brightness: Brightness.dark,
///         child: ReceiptCard(),
///       ),
///     );
///     await expectLater(
///       find.byType(ReceiptCard),
///       matchesGoldenFile('goldens/receipt_ar_dark.png'),
///     );
///   });
/// }
/// ```
library;

import 'src/testing/sdga_fonts.dart';
import 'src/testing/sdga_test_app.dart';

export 'src/testing/sdga_fonts.dart';
export 'src/testing/sdga_test_app.dart';
