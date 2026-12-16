import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

const List<IconData> _icons = [
  SDGAIconsStroke.computer,
  SDGAIconsStroke.database01,
  SDGAIconsStroke.building03,
  SDGAIconsStroke.wheelchair,
];

class CarouselPage extends BaseComponentsPage {
  const CarouselPage({super.key});

  @override
  State<CarouselPage> createState() => _CarouselPageState();
}

class _CarouselPageState extends BaseComponentsPageState<CarouselPage> {
  SDGACarouselStyle _style = SDGACarouselStyle.dots;
  SDGACarouselArrowStyle _arrowStyle = SDGACarouselArrowStyle.primary;
  SDGAWidgetSize _arrowSize = SDGAWidgetSize.large;
  SDGAWidgetSize _indicatorSize = SDGAWidgetSize.medium;
  bool _autoPlay = false;
  bool _loop = false;

  List<(String, String)> get _slides => [
    (l10n.carouselSlideServices, l10n.carouselSlideServicesBody),
    (l10n.carouselSlideData, l10n.carouselSlideDataBody),
    (l10n.carouselSlidePlatforms, l10n.carouselSlidePlatformsBody),
    (l10n.carouselSlideAccess, l10n.carouselSlideAccessBody),
  ];

  String _styleLabel(SDGACarouselStyle style) => switch (style) {
    SDGACarouselStyle.dots => l10n.carouselStyleDots,
    SDGACarouselStyle.arrows => l10n.carouselStyleArrows,
    SDGACarouselStyle.dotsOnly => l10n.carouselStyleDotsOnly,
  };

  String _arrowStyleLabel(SDGACarouselArrowStyle style) => switch (style) {
    SDGACarouselArrowStyle.primary => l10n.carouselArrowPrimary,
    SDGACarouselArrowStyle.subtle => l10n.carouselArrowSubtle,
  };

  @override
  Widget buildContent() {
    final slides = _slides;
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SDGACarousel.builder(
          focusNode: focusNode,
          height: 200,
          style: _style,
          arrowStyle: _arrowStyle,
          arrowSize: _arrowSize,
          indicatorSize: _indicatorSize,
          autoPlay: _autoPlay,
          loop: _loop,
          itemCount: slides.length,
          itemBuilder: (context, index) => _Slide(
            title: slides[index].$1,
            body: slides[index].$2,
            icon: _icons[index],
          ),
        ),
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.propStyle,
        value: _styleLabel(_style),
        values: SDGACarouselStyle.values,
        getText: _styleLabel,
        onSelected: (item) => setState(() => _style = item),
      ),
      if (_style == SDGACarouselStyle.arrows) ...[
        buildSelectionProperty(
          title: l10n.carouselArrowStyle,
          value: _arrowStyleLabel(_arrowStyle),
          values: SDGACarouselArrowStyle.values,
          getText: _arrowStyleLabel,
          onSelected: (item) => setState(() => _arrowStyle = item),
        ),
        buildSelectionProperty(
          title: l10n.carouselArrowSize,
          value: _arrowSize.label(l10n),
          values: SDGAWidgetSize.values,
          getText: (item) => item.label(l10n),
          onSelected: (item) => setState(() => _arrowSize = item),
        ),
      ] else
        buildSelectionProperty(
          title: l10n.carouselDotSize,
          value: _indicatorSize.label(l10n),
          values: SDGAWidgetSize.values,
          getText: (item) => item.label(l10n),
          onSelected: (item) => setState(() => _indicatorSize = item),
        ),
      buildSwitchProperty(
        title: l10n.carouselAutoPlay,
        value: _autoPlay,
        onChanged: (v) => setState(() => _autoPlay = v),
      ),
      buildSwitchProperty(
        title: l10n.carouselLoop,
        value: _loop,
        onChanged: (v) => setState(() => _loop = v),
      ),
    ];
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.title, required this.body, required this.icon});

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SDGANumbers.spacingXS),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.backgrounds.primary50,
          borderRadius: const BorderRadius.all(
            Radius.circular(SDGANumbers.radiusMedium),
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SDGANumbers.spacingXL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 32, color: colors.icons.primary),
                const SizedBox(height: SDGANumbers.spacingMD),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: SDGATextStyles.textLargeSemiBold.copyWith(
                    color: colors.texts.primary,
                  ),
                ),
                const SizedBox(height: SDGANumbers.spacingXS),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: SDGATextStyles.textSmallRegular.copyWith(
                    color: colors.texts.primaryParagraph,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
