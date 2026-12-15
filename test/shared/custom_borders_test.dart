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
        fallback: 0,
        pressed: 1,
        hovered: 2,
      ),
      1,
    );
    expect(SDGAUtils.resolveWidgetState<int>({}, fallback: 0, pressed: 1), 0);
  });

  reviewTest(
    'Foundations F12: SDGADashedBorder == compares intervals by value',
    () {
      final a = SDGADashedBorder(
        border: side,
        circularInterval: List<double>.filled(2, 4),
      );
      final b = SDGADashedBorder(
        border: side,
        circularInterval: List<double>.filled(2, 4),
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    },
  );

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
    },
  );

  reviewTest(
    'Foundations F12: zero, negative or scaled-to-zero intervals do not hang paint',
    () {
      expect(
        () => _paint(
          const SDGADashedBorder(border: side, circularInterval: [0, 0]),
        ),
        returnsNormally,
      );
      expect(
        () => _paint(
          const SDGADashedBorder(border: side, circularInterval: [-4, 0]),
        ),
        returnsNormally,
      );
      expect(
        () => _paint(const SDGADashedBorder(border: side).scale(0)),
        returnsNormally,
      );
      expect(
        () => _paint(
          SDGADashedBorder.lerp(const SDGADashedBorder(border: side), null, 1)!,
        ),
        returnsNormally,
      );
    },
  );
}
