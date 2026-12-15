import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every node in the current semantics tree (call `tester.ensureSemantics()`
/// first).
List<SemanticsNode> allSemanticsNodes(WidgetTester tester) {
  final nodes = <SemanticsNode>[];
  bool visit(SemanticsNode n) {
    nodes.add(n);
    n.visitChildren(visit);
    return true;
  }

  final root = tester.binding.pipelineOwner.semanticsOwner?.rootSemanticsNode;
  if (root != null) visit(root);
  return nodes;
}

/// Collects every exception reported to `FlutterError.onError` while [body]
/// runs, instead of failing the test. Useful when a widget reports several
/// layout errors per frame.
Future<List<FlutterErrorDetails>> collectFlutterErrors(
  Future<void> Function() body,
) async {
  final errors = <FlutterErrorDetails>[];
  final old = FlutterError.onError;
  FlutterError.onError = errors.add;
  try {
    await body();
  } finally {
    FlutterError.onError = old;
  }
  return errors;
}
