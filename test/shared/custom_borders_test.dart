import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

void _paint(BoxBorder border) {
  final recorder = ui.PictureRecorder();
  border.paint(Canvas(recorder), const Rect.fromLTWH(0, 0, 100, 40));
  recorder.endRecording().dispose();
}

void main() {
  const side = BorderSide(color: Colors.black);

  test('SDGADashedBorder paints with the default intervals', () {
    expect(() => _paint(const SDGADashedBorder(border: side)), returnsNormally);
  });

  test('SDGAUtils.resolveWidgetState priority', () {
    expect(
        SDGAUtils.resolveWidgetState<int>(
            {WidgetState.hovered, WidgetState.pressed},
            fallback: 0, pressed: 1, hovered: 2),
        1);
    expect(SDGAUtils.resolveWidgetState<int>({}, fallback: 0, pressed: 1), 0);
  });

  reviewTest('Foundations F12: SDGADashedBorder == compares intervals by value',
      () {
    final a = SDGADashedBorder(
        border: side, circularInterval: List<double>.filled(2, 4));
    final b = SDGADashedBorder(
        border: side, circularInterval: List<double>.filled(2, 4));
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  }, skip: 'REVIEW Foundations F12');

  // Only the empty-list case: an all-zero list hangs paint() forever, which a
  // test timeout cannot interrupt.
  reviewTest(
      'Foundations F12: empty circularInterval is rejected up front, not in paint',
      () {
    SDGADashedBorder border;
    try {
      // ignore: prefer_const_constructors
      border = SDGADashedBorder(border: side, circularInterval: const []);
    } on AssertionError {
      return; // rejecting it at construction is fine
    }
    expect(() => _paint(border), returnsNormally);
  }, skip: 'REVIEW Foundations F12');
}
