import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

class RatingSheetPage extends BaseComponentsPage {
  const RatingSheetPage({super.key});

  @override
  State<RatingSheetPage> createState() => _RatingSheetPageState();
}

class _RatingSheetPageState extends BaseComponentsPageState<RatingSheetPage> {
  bool _commentEnabled = true;
  bool _limitComment = true;
  bool _showSkipButton = true;
  bool _customTexts = false;

  /// Null before the first try; a rating, or `false` when it was skipped.
  Object? _last;

  Future<void> _open() async {
    final SDGAServiceRating? rating = await showSDGARatingSheet(
      context: context,
      title: _customTexts ? Text(l10n.ratingSheetCustomTitle) : null,
      description: _customTexts
          ? Text(l10n.ratingSheetCustomDescription)
          : null,
      commentEnabled: _commentEnabled,
      maxCommentLength: _limitComment ? 200 : null,
      showSkipButton: _showSkipButton,
    );
    if (!mounted) return;
    setState(() => _last = rating ?? false);
    // The app sends the rating to its backend, then confirms it (DGA #40).
    if (rating != null) {
      showSDGANotificationToast(
        context: context,
        toast: SDGANotificationToast(
          type: SDGAAlertType.success,
          icon: const Icon(SDGAIconsStroke.checkmarkCircle02),
          title: Text(l10n.ratingSheetThanks),
          helperText: Text(l10n.ratingSheetThanksMessage),
        ),
      );
    }
  }

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    final Object? last = _last;
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SDGAButton(
            style: Theme.of(context).brightness == Brightness.light
                ? SDGAButtonStyle.primaryNeutral
                : SDGAButtonStyle.secondary,
            leadingIcon: const Icon(SDGAIconsStroke.star),
            onPressed: _open,
            child: Text(l10n.ratingSheetOpen),
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          if (last is SDGAServiceRating) ...[
            SDGARatingBar(
              size: SDGAWidgetSize.small,
              value: last.stars.toDouble(),
            ),
            const SizedBox(height: SDGANumbers.spacingSM),
            Text(
              l10n.ratingSheetResult(last.stars),
              style: SDGATextStyles.textSmallMedium.copyWith(
                color: colors.texts.primaryParagraph,
              ),
            ),
            if (last.comment != null)
              Text(
                l10n.ratingSheetResultComment(last.comment!),
                textAlign: TextAlign.center,
                style: SDGATextStyles.textSmallRegular.copyWith(
                  color: colors.texts.secondaryParagraph,
                ),
              ),
          ] else
            buildHintText(
              last == null ? l10n.ratingSheetNoResult : l10n.ratingSheetSkipped,
            ),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSwitchProperty(
        title: l10n.ratingSheetPropComment,
        value: _commentEnabled,
        onChanged: (v) => setState(() => _commentEnabled = v),
      ),
      buildSwitchProperty(
        title: l10n.ratingSheetPropMaxLength,
        value: _limitComment,
        onChanged: (v) => setState(() => _limitComment = v),
      ),
      buildSwitchProperty(
        title: l10n.ratingSheetPropSkip,
        value: _showSkipButton,
        onChanged: (v) => setState(() => _showSkipButton = v),
      ),
      buildSwitchProperty(
        title: l10n.ratingSheetPropCustomTitle,
        value: _customTexts,
        onChanged: (v) => setState(() => _customTexts = v),
      ),
    ];
  }
}
