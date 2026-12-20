import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

enum _Example {
  imageButtonAndText,
  iconAndList,
  imageContentAndButton,
  chartAndContent,
  imageProfileContentAndButton,
  shapes,
  presetForm,
  presetCard;

  String label(AppLocalizations l10n) => switch (this) {
    _Example.imageButtonAndText => l10n.skeletonExampleImageButtonText,
    _Example.iconAndList => l10n.skeletonExampleIconList,
    _Example.imageContentAndButton => l10n.skeletonExampleImageContentButton,
    _Example.chartAndContent => l10n.skeletonExampleChartContent,
    _Example.imageProfileContentAndButton => l10n.skeletonExampleProfile,
    _Example.shapes => l10n.skeletonExampleShapes,
    _Example.presetForm => l10n.skeletonExampleForm,
    _Example.presetCard => l10n.skeletonExampleCard,
  };
}

extension on SDGASkeletonAnimation {
  String label(AppLocalizations l10n) => switch (this) {
    SDGASkeletonAnimation.backAndForth => l10n.skeletonAnimationBackAndForth,
    SDGASkeletonAnimation.sweep => l10n.skeletonAnimationSweep,
  };
}

class SkeletonPage extends BaseComponentsPage {
  const SkeletonPage({super.key});

  @override
  State<SkeletonPage> createState() => _SkeletonPageState();
}

class _SkeletonPageState extends BaseComponentsPageState<SkeletonPage> {
  _Example _example = _Example.imageProfileContentAndButton;
  bool _enabled = true;
  SDGASkeletonAnimation _animation = SDGASkeletonAnimation.backAndForth;
  bool _loaded = false;

  // The page would size the content from its height at the full pane width,
  // where the shapes wrap onto fewer rows than at 336px, and overflow on wide
  // screens. Laying it out as a plain scrollable box avoids that.
  @override
  bool get wrapWithFill => false;

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 336),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _loaded
              ? const _LoadedContent(key: ValueKey('loaded'))
              : switch (_example) {
                  // New in 2.0: ready-made skeletons for a form and a card.
                  _Example.presetForm => SDGASkeleton.form(
                    key: ValueKey(_example),
                    animation: _animation,
                    enabled: _enabled,
                    semanticLabel: l10n.loadingLabel,
                  ),
                  _Example.presetCard => SDGASkeleton.card(
                    key: ValueKey(_example),
                    animation: _animation,
                    enabled: _enabled,
                    semanticLabel: l10n.loadingLabel,
                  ),
                  _ => SDGASkeleton(
                    key: ValueKey(_example),
                    animation: _animation,
                    enabled: _enabled,
                    semanticLabel: l10n.loadingLabel,
                    child: _buildExample(),
                  ),
                },
        ),
      ),
    );
  }

  // The DGA "Skeleton Component" examples.
  Widget _buildExample() {
    switch (_example) {
      case _Example.imageButtonAndText:
        return const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SDGASkeletonCircle(size: 48),
            SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SDGASkeletonLine(size: SDGASkeletonLineSize.small),
                  SizedBox(height: 10),
                  SDGASkeletonBox.rectangle(
                    size: SDGAWidgetSize.medium,
                    short: true,
                  ),
                ],
              ),
            ),
          ],
        );
      case _Example.iconAndList:
        return const Row(
          children: [
            SDGASkeletonBox.square(size: 48),
            SizedBox(width: SDGANumbers.spacingXL),
            Expanded(
              child: SDGASkeletonLine(
                size: SDGASkeletonLineSize.small,
                lines: 3,
              ),
            ),
          ],
        );
      case _Example.imageContentAndButton:
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SDGASkeletonBox(
              height: 221,
              borderRadius: BorderRadius.all(
                Radius.circular(SDGANumbers.radiusLarge),
              ),
            ),
            SizedBox(height: SDGANumbers.spacing3XL),
            SDGASkeletonLine(lines: 3),
            SizedBox(height: SDGANumbers.spacing3XL),
            SDGASkeletonBox.rectangle(size: SDGAWidgetSize.small, short: true),
          ],
        );
      case _Example.chartAndContent:
        return const Column(
          children: [
            SDGASkeletonCircle(size: 240),
            SizedBox(height: SDGANumbers.spacing3XL),
            SDGASkeletonLine(lines: 3),
          ],
        );
      case _Example.imageProfileContentAndButton:
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SDGASkeletonBox(
              height: 221,
              borderRadius: BorderRadius.all(
                Radius.circular(SDGANumbers.radiusLarge),
              ),
            ),
            SizedBox(height: SDGANumbers.spacing3XL),
            Row(
              children: [
                SDGASkeletonCircle(size: 24),
                SizedBox(width: SDGANumbers.spacingXS),
                SDGASkeletonLine(size: SDGASkeletonLineSize.small, width: 67),
              ],
            ),
            SizedBox(height: SDGANumbers.spacing3XL),
            SDGASkeletonLine(lines: 3, lastLineWidthFactor: 0.6),
            SizedBox(height: SDGANumbers.spacing3XL),
            SDGASkeletonBox.rectangle(size: SDGAWidgetSize.small, short: true),
          ],
        );
      case _Example.presetForm:
      case _Example.presetCard:
        throw StateError('Built by SDGASkeleton.form/.card in buildContent.');
      case _Example.shapes:
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: SDGANumbers.spacingMD,
              runSpacing: SDGANumbers.spacingMD,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                SDGASkeletonCircle(size: 24),
                SDGASkeletonCircle(size: 48),
                SDGASkeletonCircle(size: 64),
                SDGASkeletonCircle(size: 80),
                SDGASkeletonBox.square(size: 24),
                SDGASkeletonBox.square(size: 48),
                SDGASkeletonBox.square(size: 64),
                SDGASkeletonBox.square(size: 80),
              ],
            ),
            SizedBox(height: SDGANumbers.spacingXL),
            SDGASkeletonBox.rectangle(width: double.infinity),
            SizedBox(height: SDGANumbers.spacingMD),
            Wrap(
              spacing: SDGANumbers.spacingMD,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                SDGASkeletonBox.rectangle(short: true),
                SDGASkeletonBox.rectangle(
                  size: SDGAWidgetSize.medium,
                  short: true,
                ),
                SDGASkeletonBox.rectangle(
                  size: SDGAWidgetSize.small,
                  short: true,
                ),
              ],
            ),
            SizedBox(height: SDGANumbers.spacingXL),
            SDGASkeletonLine(),
            SizedBox(height: SDGANumbers.spacingMD),
            SDGASkeletonLine(size: SDGASkeletonLineSize.small),
            SizedBox(height: SDGANumbers.spacingXL),
            SDGASkeletonLine.text(
              style: SDGATextStyles.textMediumRegular,
              lines: 2,
              lastLineWidthFactor: 0.4,
            ),
          ],
        );
    }
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.skeletonPropExample,
        value: _example.label(l10n),
        values: _Example.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _example = item),
      ),
      buildSelectionProperty(
        title: l10n.propAnimation,
        value: _animation.label(l10n),
        values: SDGASkeletonAnimation.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _animation = item),
      ),
      buildSwitchProperty(
        title: l10n.skeletonPropAnimated,
        value: _enabled,
        onChanged: (v) => setState(() => _enabled = v),
      ),
      buildSwitchProperty(
        title: l10n.skeletonPropLoaded,
        value: _loaded,
        onChanged: (v) => setState(() => _loaded = v),
      ),
    ];
  }
}

/// What the skeleton stands in for once the content has loaded.
class _LoadedContent extends StatelessWidget {
  const _LoadedContent({super.key});

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 221,
          decoration: BoxDecoration(
            color: colors.backgrounds.primary50,
            borderRadius: BorderRadius.circular(SDGANumbers.radiusLarge),
          ),
        ),
        const SizedBox(height: SDGANumbers.spacing3XL),
        Text(
          l10n.skeletonLoadedTitle,
          style: SDGATextStyles.textLargeSemiBold.copyWith(
            color: colors.texts.defaultColor,
          ),
        ),
        const SizedBox(height: SDGANumbers.spacingSM),
        Text(
          l10n.skeletonLoadedBody,
          style: SDGATextStyles.textMediumRegular.copyWith(
            color: colors.texts.primaryParagraph,
          ),
        ),
      ],
    );
  }
}
