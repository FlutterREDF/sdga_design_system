import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// A service's page: what it is, what it takes, and the button that starts
/// it.
///
/// Pattern (DGA service page template, checklist #8): the DGA headings as
/// they are (Steps, Requirements, Required documents), a service details
/// card, the rating and feedback section, and the primary action fixed to
/// the bottom so it is always in reach.
class ServicePageScreen extends StatelessWidget {
  const ServicePageScreen({super.key, this.kind = ServiceKind.buildingPermit});

  final ServiceKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SDGAScaffold(
      appBar: SDGAAppBar(
        title: Text(kind.title(l10n)),
        actions: [
          SDGAAppBarAction.icon(
            tooltip: l10n.patternShare,
            icon: const Icon(SDGAIconsStroke.share01),
            onPressed: () => showPatternToast(
              context,
              type: SDGAAlertType.success,
              icon: SDGAIconsStroke.checkmarkCircle02,
              title: l10n.patternLinkCopied,
            ),
          ),
        ],
      ),
      body: SDGAPageBody(
        children: [
          SDGAPageHeading(
            leading: SDGAFeaturedIcon(
              icon: Icon(kind.icon),
              circular: true,
              size: SDGAFeaturedIconSizes.extraLarge,
              style: SDGAFeaturedIconStyle.light,
              color: SDGAWidgetColor.neutral,
            ),
            title: Text(kind.title(l10n)),
            description: Text(kind.description(l10n)),
          ),
          const SizedBox(height: SDGANumbers.spacingLG),
          Wrap(
            spacing: SDGANumbers.spacingMD,
            runSpacing: SDGANumbers.spacingMD,
            children: [
              SDGATag(
                leadingIcon: const Icon(SDGAIconsStroke.smartPhone01),
                label: Text(l10n.patternDigitalService),
              ),
              SDGATag(label: kind.feeValue(l10n)),
            ],
          ),
          const SizedBox(height: SDGANumbers.spacing3XL),
          SDGACard(
            effect: SDGACardEffect.stroke,
            title: Text(l10n.patternServiceDetails),
            child: Padding(
              padding: const EdgeInsets.only(top: SDGANumbers.spacingMD),
              child: SDGADescriptionList(
                children: [
                  SDGADescriptionItem.text(
                    icon: const Icon(SDGAIconsStroke.clock01),
                    label: l10n.patternProcessingTime,
                    value: l10n.patternWorkingDays(kind.days),
                  ),
                  SDGADescriptionItem(
                    icon: const Icon(SDGAIconsStroke.money01),
                    label: Text(l10n.patternFee),
                    value: kind.feeValue(l10n),
                  ),
                  SDGADescriptionItem.text(
                    icon: const Icon(SDGAIconsStroke.smartPhone01),
                    label: l10n.patternChannels,
                    value: l10n.patternChannelsValue,
                  ),
                  SDGADescriptionItem.text(
                    icon: const Icon(SDGAIconsStroke.userAccount),
                    label: l10n.patternBeneficiaries,
                    value: l10n.patternBeneficiariesValue,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: SDGANumbers.spacing3XL),
          SDGAAccordionList<int>(
            initialOpenAccordionValue: 0,
            children: [
              SDGAAccordion(
                value: 0,
                title: Text(l10n.patternSteps, maxLines: 1),
                body: _ItemList(
                  ordered: true,
                  items: [
                    l10n.patternStep1,
                    l10n.patternStep2,
                    l10n.patternStep3,
                    l10n.patternStep4,
                    l10n.patternStep5,
                  ],
                ),
              ),
              SDGAAccordion(
                value: 1,
                title: Text(l10n.patternRequirements, maxLines: 1),
                body: _ItemList(
                  items: [
                    l10n.patternRequirement1,
                    l10n.patternRequirement2,
                    l10n.patternRequirement3,
                  ],
                ),
              ),
              SDGAAccordion(
                value: 2,
                title: Text(l10n.patternRequiredDocuments, maxLines: 1),
                body: _ItemList(
                  items: [
                    l10n.patternDocument1,
                    l10n.patternDocument2,
                    l10n.patternDocument3,
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SDGANumbers.spacing4XL),
          const _RatingSection(),
        ],
      ),
      bottomNavigationBar: SDGABottomActionBar(
        children: [
          SDGAButton(
            trailingIcon: const Icon(SDGAIconsStroke.arrowRight02),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => ApplicationScreen(kind: kind),
              ),
            ),
            child: Text(l10n.patternStartService),
          ),
        ],
      ),
    );
  }
}

/// Lines of text as a numbered or bulleted list.
class _ItemList extends StatelessWidget {
  const _ItemList({required this.items, this.ordered = false});

  final List<String> items;
  final bool ordered;

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    final TextStyle style = SDGATextStyles.textMediumRegular.copyWith(
      color: colors.texts.primaryParagraph,
    );
    final localizations = MaterialLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SDGANumbers.spacingMD,
      children: [
        for (final (index, item) in items.indexed)
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: SDGANumbers.spacing3XL,
                  child: Text(
                    ordered
                        ? '${localizations.formatDecimal(index + 1)}.'
                        : '•',
                    style: style,
                  ),
                ),
                Expanded(child: Text(item, style: style)),
              ],
            ),
          ),
      ],
    );
  }
}

/// The DGA rating and feedback section: a question with stars, then an
/// optional comment and a send button once the user has rated.
class _RatingSection extends StatefulWidget {
  const _RatingSection();

  @override
  State<_RatingSection> createState() => _RatingSectionState();
}

class _RatingSectionState extends State<_RatingSection> {
  double _rating = 0;
  bool _sent = false;

  void _send() {
    final l10n = context.l10n;
    setState(() => _sent = true);
    showPatternToast(
      context,
      type: SDGAAlertType.success,
      icon: SDGAIconsStroke.checkmarkCircle02,
      title: l10n.patternFeedbackSent,
      message: l10n.patternFeedbackSentMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = SDGAColorScheme.of(context);
    if (_sent) {
      return SDGAInlineAlert(
        type: SDGAAlertType.success,
        icon: const Icon(SDGAIconsStroke.checkmarkCircle02),
        title: Text(l10n.patternFeedbackSent),
        helperText: Text(l10n.patternFeedbackSentMessage),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.patternRatingQuestion,
                style: SDGATextStyles.textLargeSemiBold.copyWith(
                  color: colors.texts.display,
                ),
              ),
              const SizedBox(height: SDGANumbers.spacingLG),
              SDGARatingBar(
                value: _rating,
                allowFractions: false,
                onChanged: (value) => setState(() => _rating = value),
              ),
            ],
          ),
        ),
        if (_rating > 0) ...[
          const SizedBox(height: SDGANumbers.spacingXL),
          SDGATextField(
            minLines: 3,
            maxLines: 5,
            decoration: SDGAInputDecoration(
              label: SDGALabel(l10n.patternFeedbackLabel),
            ),
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SDGAButton(
              style: SDGAButtonStyle.secondary,
              onPressed: _send,
              child: Text(l10n.patternFeedbackSend),
            ),
          ),
        ],
      ],
    );
  }
}

class ServicePagePatternPage extends BasePatternPage {
  const ServicePagePatternPage({super.key});

  @override
  State<ServicePagePatternPage> createState() => _ServicePagePatternPageState();
}

class _ServicePagePatternPageState
    extends BasePatternPageState<ServicePagePatternPage> {
  ServiceKind _kind = ServiceKind.buildingPermit;

  @override
  List<Object?> get screenConfig => [_kind];

  @override
  Widget buildScreen(BuildContext context) => ServicePageScreen(kind: _kind);

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.patternPropService,
        value: _kind.title(l10n),
        values: ServiceKind.values,
        getText: (kind) => kind.title(l10n),
        onSelected: (kind) => setState(() => _kind = kind),
      ),
    ];
  }
}
