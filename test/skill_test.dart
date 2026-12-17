import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The `version: x.y.z` value of a `pubspec.yaml`.
String _pubspecVersion() => RegExp(
  r'^version:\s*(\S+)',
  multiLine: true,
).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1)!;

void main() {
  // Apps copy the skill into their project; its version tells them when
  // their copy is stale, so it must name the package version it ships with.
  test('the skill names the package version', () {
    final String skill = File(
      'skills/sdga-design-system/SKILL.md',
    ).readAsStringSync();
    final String frontmatter = skill.split(
      RegExp(r'^---$', multiLine: true),
    )[1];
    final Match? match = RegExp(
      r'^metadata:\n  version: "([^"]+)"$',
      multiLine: true,
    ).firstMatch(frontmatter);
    expect(match, isNotNull, reason: 'SKILL.md needs metadata.version');
    expect(match!.group(1), _pubspecVersion());
  });
}
