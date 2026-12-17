// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A service rating collected by [SDGARatingSheet] or [showSDGARatingSheet].
@immutable
class SDGAServiceRating {
  /// Creates a rating of [stars] (1 to 5) with an optional [comment].
  const SDGAServiceRating({required this.stars, this.comment})
    : assert(stars >= 1 && stars <= 5, 'The [stars] must be between 1 and 5.');

  /// The number of stars the user picked, from 1 to 5.
  final int stars;

  /// What the user wrote in the comment field, trimmed, or null when they
  /// wrote nothing (or the sheet had no comment field).
  final String? comment;

  @override
  bool operator ==(Object other) =>
      other is SDGAServiceRating &&
      other.stars == stars &&
      other.comment == comment;

  @override
  int get hashCode => Object.hash(stars, comment);

  @override
  String toString() => 'SDGAServiceRating(stars: $stars, comment: $comment)';
}

/// Shows an [SDGARatingSheet] in a modal SDGA bottom sheet (see
/// [showSDGAModal]) and returns the user's rating, or null when they skip or
/// dismiss it.
///
/// Use it after a completed transaction to collect the satisfaction rating
/// the DGA asks government services for. The sheet only collects the rating:
/// send it to your backend, then confirm it with a success toast
/// ([showSDGANotificationToast]), or show an error toast if sending failed.
///
/// [title], [description], [commentEnabled], [maxCommentLength] and
/// [showSkipButton] are passed to [SDGARatingSheet]. [useRootNavigator] and
/// [isDismissible] are passed to [showSDGAModal].
///
/// [isDismissible] is also passed as [showSDGAModal]'s
/// `shouldCloseOnMinExtent`, so when it is false the sheet can be closed
/// neither by tapping the barrier nor by dragging it down. The close button,
/// the skip ("Not now") button and the system back gesture still close it,
/// and return null.
///
/// ```dart
/// final SDGAServiceRating? rating = await showSDGARatingSheet(
///   context: context,
///   maxCommentLength: 500,
/// );
/// if (rating == null || !context.mounted) return;
/// await api.rateService(rating.stars, rating.comment);
/// ```
Future<SDGAServiceRating?> showSDGARatingSheet({
  required BuildContext context,
  Widget? title,
  Widget? description,
  bool commentEnabled = true,
  int? maxCommentLength,
  bool showSkipButton = true,
  bool useRootNavigator = false,
  bool isDismissible = true,
}) {
  return showSDGAModal<SDGAServiceRating>(
    context: context,
    useRootNavigator: useRootNavigator,
    isDismissible: isDismissible,
    shouldCloseOnMinExtent: isDismissible,
    builder: (context, scrollController) => SDGARatingSheet(
      title: title,
      description: description,
      commentEnabled: commentEnabled,
      maxCommentLength: maxCommentLength,
      showSkipButton: showSkipButton,
    ),
  );
}

/// A "rate this service" sheet: a question, a 1 to 5 star [SDGARatingBar],
/// an optional comment and a submit button that is enabled once a star is
/// picked.
///
/// It is an [SDGAModal] with [SDGAModal.pinActions], so the buttons stay
/// visible above the keyboard while the user writes a comment. Usually you
/// show it with [showSDGARatingSheet]. To present it another way, put it
/// where an [SDGAModal] with pinned actions fits (a bounded height, or an
/// unbounded one where it takes its content height) and pass [onSubmit] and
/// [onSkip]; by default both pop the enclosing route, with the rating or with
/// null.
///
/// Every text has a localized default from [SDGALocalizations]: the title
/// ([SDGALocalizations.ratingSheetTitle]), the question
/// ([SDGALocalizations.ratingSheetDescription]), the comment label, and the
/// submit and skip buttons.
class SDGARatingSheet extends StatefulWidget {
  /// Creates a rating sheet.
  const SDGARatingSheet({
    super.key,
    this.title,
    this.description,
    this.commentEnabled = true,
    this.maxCommentLength,
    this.showSkipButton = true,
    this.showCloseButton = true,
    this.onSubmit,
    this.onSkip,
  }) : assert(
         maxCommentLength == null || maxCommentLength > 0,
         'The [maxCommentLength] must be null or greater than zero.',
       );

  /// The sheet's title, one short line.
  ///
  /// Defaults to [SDGALocalizations.ratingSheetTitle], "Rate the service".
  final Widget? title;

  /// The question above the stars.
  ///
  /// Defaults to [SDGALocalizations.ratingSheetDescription], "How satisfied
  /// are you with this service?".
  final Widget? description;

  /// Whether to show the optional multi-line comment field.
  final bool commentEnabled;

  /// The most characters the comment can have. When set, the field shows a
  /// counter and stops accepting input at the limit. Null means no limit.
  final int? maxCommentLength;

  /// Whether to show the skip ("Not now") button below the submit button.
  final bool showSkipButton;

  /// Whether to show the header's close button. Pass false when the sheet is
  /// not in its own route, since the button pops the enclosing route.
  final bool showCloseButton;

  /// Called with the rating when the user submits it.
  ///
  /// Defaults to popping the enclosing route with the rating.
  final ValueChanged<SDGAServiceRating>? onSubmit;

  /// Called when the user taps the skip button.
  ///
  /// Defaults to popping the enclosing route with null.
  final VoidCallback? onSkip;

  @override
  State<SDGARatingSheet> createState() => _SDGARatingSheetState();
}

class _SDGARatingSheetState extends State<SDGARatingSheet> {
  final TextEditingController _comment = TextEditingController();
  int _stars = 0;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    final String comment = _comment.text.trim();
    final SDGAServiceRating rating = SDGAServiceRating(
      stars: _stars,
      comment: widget.commentEnabled && comment.isNotEmpty ? comment : null,
    );
    if (widget.onSubmit != null) {
      widget.onSubmit!(rating);
    } else {
      Navigator.pop(context, rating);
    }
  }

  void _skip() {
    if (widget.onSkip != null) {
      widget.onSkip!();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final SDGALocalizations l10n = SDGALocalizations.of(context);
    final MaterialLocalizations? materialL10n = Localizations.of(
      context,
      MaterialLocalizations,
    );

    return SDGAModal(
      pinActions: true,
      title: Semantics(
        container: true,
        header: true,
        child: widget.title ?? Text(l10n.ratingSheetTitle),
      ),
      headerTrailingAction: widget.showCloseButton
          ? SDGAButton.close(
              size: SDGACloseButtonSize.medium,
              tooltip: materialL10n?.closeButtonTooltip,
              onPressed: () => Navigator.pop(context),
            )
          : null,
      showCloseButton: widget.showCloseButton,
      actions: [
        SDGAButton(
          onPressed: _stars == 0 ? null : _submit,
          child: Text(l10n.ratingSheetSubmitLabel),
        ),
        if (widget.showSkipButton)
          SDGAButton(
            style: SDGAButtonStyle.subtle,
            onPressed: _skip,
            child: Text(l10n.ratingSheetSkipLabel),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DefaultTextStyle.merge(
            textAlign: TextAlign.center,
            style: SDGATextStyles.textMediumRegular.copyWith(
              color: colors.texts.defaultColor,
            ),
            child: widget.description ?? Text(l10n.ratingSheetDescription),
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          Center(
            child: MergeSemantics(
              child: Semantics(
                label: l10n.ratingSheetRatingLabel,
                child: SDGARatingBar(
                  value: _stars.toDouble(),
                  allowFractions: false,
                  onChanged: (value) =>
                      setState(() => _stars = value.round().clamp(1, 5)),
                  semanticFormatterCallback: (value) =>
                      l10n.ratingSheetRatingValue(value.round()),
                ),
              ),
            ),
          ),
          if (widget.commentEnabled) ...[
            const SizedBox(height: SDGANumbers.spacingXL),
            SDGATextField(
              controller: _comment,
              minLines: 3,
              maxLines: 5,
              maxLength: widget.maxCommentLength,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              textCapitalization: TextCapitalization.sentences,
              decoration: SDGAInputDecoration(
                labelText: l10n.ratingSheetCommentLabel,
              ),
            ),
          ],
          const SizedBox(height: SDGANumbers.spacingMD),
        ],
      ),
    );
  }
}
