part of 'sdga_skeleton.dart';

// The widths of the label lines of SDGASkeleton.form, in turn, so the
// fields don't all look the same.
const List<double> _kLabelWidthFactors = [0.4, 0.3, 0.5];

// The height of a large input (SDGAInputSize.large).
const double _kInputHeight = 40;

/// The layout of [SDGASkeleton.form].
class _SkeletonForm extends StatelessWidget {
  const _SkeletonForm({required this.fields, required this.heading});

  final int fields;
  final bool heading;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (heading) ...[
          // An SDGAPageHeading: its title, a line of description, and the 24
          // the page leaves below it.
          const SDGASkeletonLine.text(
            style: SDGATextStyles.displayExtraSmallSemiBold,
            widthFactor: 0.6,
          ),
          const SizedBox(height: SDGANumbers.spacingMD),
          const SDGASkeletonLine.text(
            style: SDGATextStyles.textMediumRegular,
            widthFactor: 0.9,
          ),
          const SizedBox(height: SDGANumbers.spacing3XL),
        ],
        for (int i = 0; i < fields; i++) ...[
          if (i > 0) const SizedBox(height: SDGANumbers.spacingXL),
          SDGASkeletonLine.text(
            // An SDGALabel's default (medium) style.
            style: SDGATextStyles.textSmallRegular,
            widthFactor: _kLabelWidthFactors[i % _kLabelWidthFactors.length],
          ),
          const SizedBox(height: SDGANumbers.spacingMD),
          const SDGASkeletonBox(
            height: _kInputHeight,
            borderRadius: BorderRadius.all(
              Radius.circular(SDGANumbers.radiusSmall),
            ),
          ),
        ],
      ],
    );
  }
}

/// The layout of [SDGASkeleton.card].
class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.lines, required this.effect});

  final int lines;
  final SDGACardEffect effect;

  @override
  Widget build(BuildContext context) {
    // The lines take the card's title and description text styles.
    return SDGACard(
      effect: effect,
      title: const SDGASkeletonLine.text(widthFactor: 0.5),
      description: lines == 0
          ? null
          : SDGASkeletonLine.text(
              lines: lines,
              lastLineWidthFactor: lines > 1 ? 0.6 : null,
            ),
    );
  }
}
