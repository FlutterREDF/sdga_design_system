import 'package:flutter_test/flutter_test.dart';

/// When true (`flutter test --dart-define=SDGA_RUN_OPEN_REVIEW=true`), tests
/// skipped for a known open bug run anyway. Every one of them is
/// expected to FAIL until its bug is fixed.
const bool kRunOpenReview = bool.fromEnvironment('SDGA_RUN_OPEN_REVIEW');

/// A widget regression test for a known bug, identified by an issue ID such
/// as `Forms H2` (see test/README.md).
///
/// While the bug is open, pass `skip: 'REVIEW <Area> <ID>'`. Delete the
/// `skip:` argument when you fix the bug. ([testWidgets] itself only accepts a
/// `bool` skip, so the reason is carried by a wrapping group.)
void reviewTestWidgets(
  String description,
  WidgetTesterCallback callback, {
  String? skip,
  bool semanticsEnabled = true,
}) {
  if (skip == null || kRunOpenReview) {
    testWidgets(description, callback, semanticsEnabled: semanticsEnabled);
  } else {
    group(description, () {
      testWidgets('(open bug)', callback, semanticsEnabled: semanticsEnabled);
    }, skip: skip);
  }
}

/// A unit regression test for a known bug. See [reviewTestWidgets].
void reviewTest(String description, dynamic Function() body, {String? skip}) {
  test(description, body, skip: kRunOpenReview ? null : skip);
}
