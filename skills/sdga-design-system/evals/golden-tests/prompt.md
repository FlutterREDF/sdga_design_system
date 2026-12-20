---
tags: [sdga, rtl]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

Write golden tests for this card from our app (it uses sdga_design_system). I want it checked in Arabic (RTL) and in English, each in light and dark mode, on a phone-sized screen, and once with the system font size turned up. Our first try just pumped it in a MaterialApp: it crashed about SDGAColorScheme and once we fixed that every letter in the PNG was a box. Put the test in test/request_card_golden_test.dart.

```dart
// lib/request_card.dart
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

class RequestCard extends StatelessWidget {
  const RequestCard({super.key, required this.title, required this.reference});
  final String title;
  final String reference;

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    return SDGACard(
      child: Row(children: [
        Icon(SDGAIconsStroke.file01, color: colors.icons.defaultColor),
        const SizedBox(width: SDGANumbers.spacingMD),
        Expanded(child: Text(title, style: SDGATextStyles.textMediumSemiBold)),
        SDGATag(label: Text(reference)),
      ]),
    );
  }
}
```
