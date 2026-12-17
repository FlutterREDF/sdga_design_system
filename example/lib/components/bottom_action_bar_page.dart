import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// Where an [SDGABottomActionBar] puts the actions.
enum BottomBarStyle { fixed, inline }

/// The bar in a screen, in a phone frame and full screen: fixed to the
/// bottom of a long screen, or at the end of a short one.
class BottomActionBarPage extends BasePatternPage {
  const BottomActionBarPage({super.key});

  @override
  State<BottomActionBarPage> createState() => _BottomActionBarPageState();
}

class _BottomActionBarPageState
    extends BasePatternPageState<BottomActionBarPage> {
  BottomBarStyle _style = BottomBarStyle.fixed;
  int _count = 2;

  @override
  List<Object?> get screenConfig => [_style, _count];

  @override
  Widget buildScreen(BuildContext context) =>
      BottomActionBarDemoScreen(style: _style, actionCount: _count);

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.propStyle,
        value: _styleLabel(_style),
        values: BottomBarStyle.values,
        getText: _styleLabel,
        onSelected: (style) => setState(() => _style = style),
      ),
      buildSelectionProperty(
        title: l10n.propCount,
        value: '$_count',
        values: const [1, 2],
        getText: (count) => '$count',
        onSelected: (count) => setState(() => _count = count),
      ),
    ];
  }

  String _styleLabel(BottomBarStyle style) => switch (style) {
    BottomBarStyle.fixed => l10n.bottomBarStyleFixed,
    BottomBarStyle.inline => l10n.bottomBarStyleInline,
  };
}

/// A screen with its actions in an [SDGABottomActionBar].
class BottomActionBarDemoScreen extends StatelessWidget {
  const BottomActionBarDemoScreen({
    super.key,
    required this.style,
    this.actionCount = 2,
  });

  final BottomBarStyle style;
  final int actionCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final List<Widget> actions = [
      if (actionCount > 1)
        SDGAButton(
          style: SDGAButtonStyle.secondaryOutline,
          onPressed: () {},
          child: Text(l10n.patternBack),
        ),
      SDGAButton(
        trailingIcon: const Icon(SDGAIconsStroke.arrowRight02),
        onPressed: () {},
        child: Text(l10n.patternNext),
      ),
    ];
    final colors = SDGAColorScheme.of(context);
    final TextStyle bodyStyle = SDGATextStyles.textMediumRegular.copyWith(
      color: colors.texts.primaryParagraph,
    );
    return switch (style) {
      BottomBarStyle.fixed => SDGAScaffold(
        appBar: SDGAAppBar(title: Text(l10n.bottomBarLongTitle)),
        body: SDGAPageBody(
          children: [
            SDGAPageHeading(title: Text(l10n.bottomBarLongTitle)),
            for (var i = 0; i < 8; i++) ...[
              const SizedBox(height: SDGANumbers.spacingXL),
              Text(l10n.bottomBarLongBody, style: bodyStyle),
            ],
          ],
        ),
        bottomNavigationBar: SDGABottomActionBar(children: actions),
      ),
      BottomBarStyle.inline => SDGAScaffold(
        appBar: SDGAAppBar(title: Text(l10n.bottomBarShortTitle)),
        body: SDGAPageBody(
          maxWidth: SDGAPageBody.compactWidth,
          actions: actions,
          children: [
            SDGAPageHeading(
              title: Text(l10n.bottomBarShortTitle),
              description: Text(l10n.bottomBarShortBody),
            ),
            const SizedBox(height: SDGANumbers.spacing3XL),
            SDGATextField(
              keyboardType: TextInputType.number,
              decoration: SDGAInputDecoration(
                label: SDGALabel(l10n.patternCodeLabel),
                hintText: l10n.patternCodeHint,
              ),
            ),
          ],
        ),
      ),
    };
  }
}
