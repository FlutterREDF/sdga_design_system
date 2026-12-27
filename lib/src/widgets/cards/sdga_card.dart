import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../toggleables/sdga_radio_group_enabled.dart';

part 'sdga_card_effect.dart';
part 'sdga_card_title_row.dart';

enum _SDGACardType { normal, selectable, expandable }

class _SDGACardContent {
  final List<Widget> mainContent;
  final List<Widget> bottomActions;

  /// Whether [mainContent] is only the collapsible expanded content, which
  /// already carries its own gap to [bottomActions].
  final bool collapsesMainContent;

  const _SDGACardContent({
    required this.mainContent,
    required this.bottomActions,
    this.collapsesMainContent = false,
  });
}

/// A card serves as a container for information and actions related
/// to a specific concept or object. It typically resembles a rectangular
/// box that combines images, text, and potentially some interactive elements.
///
/// Cards enhance the visibility of information and facilitate predictable patterns.
class SDGACard extends StatefulWidget {
  /// Creates a normal card.
  const SDGACard({
    super.key,
    this.effect = SDGACardEffect.shadow,
    this.onTap,
    this.primaryAction,
    this.secondaryAction,
    this.image,
    this.imageAspectRatio = 16.0 / 9.0,
    this.icon,
    this.title,
    this.description,
    this.child,
    this.semanticContainer = true,
    this.padChildHorizontally = true,
    this.enabled = true,
    this.onFocusChange,
    this.focusNode,
    this.autofocus = false,
  }) : _type = _SDGACardType.normal,
       headerAction = null,
       padExpandedChildHorizontally = true,
       indicator = SDGASelectableIndicator.checkbox,
       isSelected = false,
       isExpanded = false,
       expandedChild = null,
       onSelectionChanged = null,
       onExpandedChanged = null;

  /// Creates a selectable card.
  ///
  /// The card itself does not maintain any state. Instead, when the state of
  /// the card changes, the widget calls the [onSelectionChanged] callback. Most
  /// widgets that use the selectable card will listen for the [onSelectionChanged]
  /// callback and rebuild the card with a new [isSelected] to update the visual
  /// appearance of the card.
  ///
  /// The following arguments are required:
  ///
  /// * [isSelected], which determines whether the card is selected.
  /// * [onSelectionChanged], which is called when the value of the selection
  ///   should change. It can be set to null to disable the card.
  ///
  /// The [indicator] is a checkbox by default, for a multiple choice. For a
  /// single choice, such as picking one license from a list, use
  /// [SDGASelectableIndicator.radio]: tapping the selected card then does
  /// nothing, and the parent unselects the other cards when one is
  /// selected; for example:
  ///
  /// ```dart
  /// Column(
  ///   spacing: SDGANumbers.spacingMD,
  ///   children: <Widget>[
  ///     for (final License license in License.values)
  ///       SDGACard.selectable(
  ///         indicator: SDGASelectableIndicator.radio,
  ///         effect: SDGACardEffect.stroke,
  ///         title: Text(license.title),
  ///         description: Text(license.description),
  ///         isSelected: _licence == license,
  ///         onSelectionChanged: (_) => setState(() => _licence = license),
  ///       ),
  ///   ],
  /// )
  /// ```
  ///
  /// To validate the choice in a [Form], put the cards in an
  /// [SDGARadioGroupFormField] and read its value with [RadioGroup.maybeOf];
  /// see [SDGARadioGroupFormField.new].
  ///
  /// When the [title] comes first in the card (there is no [image] or
  /// [icon]), the indicator sits at the end of the title, centered on its
  /// first line, and the title wraps before it. Without a [title], the
  /// [description] comes first and takes its place. Otherwise the indicator
  /// is in the top-end corner of the card.
  ///
  /// The first line is measured in the card's title style
  /// ([SDGATextStyles.textLargeBold]), or the description's style
  /// ([SDGATextStyles.textMediumRegular]) without a title; a [Text] with a
  /// style of its own leaves the indicator a little off its center. For a
  /// long option name, keep the [title] short and put the name in
  /// [description].
  ///
  /// Without a [title], screen readers name the checkbox or radio button by
  /// the [description] (and the [child]).
  ///
  /// A [headerAction], such as a "View details" link, sits at the end of
  /// the title row, before the indicator, and keeps its own taps, focus and
  /// semantics: it doesn't select the card. See [headerAction].
  const SDGACard.selectable({
    super.key,
    this.effect = SDGACardEffect.shadow,
    this.image,
    this.imageAspectRatio = 16.0 / 9.0,
    this.icon,
    this.title,
    this.description,
    this.child,
    this.semanticContainer = true,
    this.padChildHorizontally = true,
    required this.isSelected,
    required this.onSelectionChanged,
    this.indicator = SDGASelectableIndicator.checkbox,
    this.onFocusChange,
    this.focusNode,
    this.autofocus = false,
    this.headerAction,
  }) : assert(
         headerAction == null || title != null || description != null,
         'A headerAction sits in the title row, so it needs a title or a '
         'description.',
       ),
       _type = _SDGACardType.selectable,
       padExpandedChildHorizontally = true,
       isExpanded = false,
       expandedChild = null,
       onExpandedChanged = null,
       onTap = null,
       primaryAction = null,
       secondaryAction = null,
       enabled = onSelectionChanged != null;

  /// Creates an expandable card
  ///
  /// The card itself does not maintain any state. Instead, when the state of
  /// the expansion changes, the widget calls the [onExpandedChanged] callback.
  /// Most widgets that use the expandable card will listen for the [onExpandedChanged]
  /// callback and rebuild the card with a new [isExpanded] to update the visual
  /// appearance of the card.
  ///
  /// The following arguments are required:
  ///
  /// * [isExpanded] determines whether this card is expanded or not.
  /// * [onExpandedChanged] is called when the user expands the card or collapse it.
  /// * [expandedChild] the child to display when expanded.
  ///
  /// Use an expandable card for one object with optional extra details,
  /// such as a request whose history can be opened. For FAQs, service
  /// conditions and required documents (independent sections the user picks
  /// from, one open at a time), use [SDGAAccordionList] instead. A review
  /// before submitting shows every step as an open card, or as expandable
  /// cards the user can open together, never a one-at-a-time accordion,
  /// because the user must be able to check all of it.
  ///
  /// The card has two layouts:
  ///
  /// * With a [title] and no [primaryAction] or [secondaryAction], the card's
  ///   header (the [image], the [icon], the [title] and the [description],
  ///   from the card's top edge) is the expand/collapse control: a chevron
  ///   at the end of the title, centered on its first line, points down when
  ///   the card is collapsed and up when it is expanded, like
  ///   [SDGAAccordionList], and a tap on the header (or Enter/Space when it
  ///   has the focus) toggles the card. The whole card shows the header's
  ///   hover, pressed and focus feedback. Screen readers announce the header
  ///   as a button named by the title and description, with the expanded
  ///   state. The [expandedChild] opens below the header and the [child].
  ///   The [child] and the [expandedChild] are not part of the toggle, so
  ///   they can hold buttons, such as an Edit button in the [expandedChild]:
  ///   these keep their own taps and are announced on their own.
  /// * Otherwise (with actions, or without a title), an expand/collapse icon
  ///   button sits at the end of the card's bottom row, under the actions,
  ///   and only the button toggles the card. It is announced as "Expand" or
  ///   "Collapse" ([MaterialLocalizations.collapsedIconTapHint] and
  ///   [MaterialLocalizations.expandedIconTapHint]) with the expanded state.
  ///
  /// When [onExpandedChanged] is null the card can't be toggled: the chevron
  /// or button is shown as disabled, and the card is not focusable.
  ///
  /// A [headerAction], such as an Edit button, sits in the title row, before
  /// the chevron, and keeps its own taps, focus and semantics: it doesn't
  /// toggle the card. See [headerAction].
  const SDGACard.expandable({
    super.key,
    this.effect = SDGACardEffect.shadow,
    this.image,
    this.imageAspectRatio = 16.0 / 9.0,
    this.icon,
    this.title,
    this.description,
    this.child,
    this.primaryAction,
    this.secondaryAction,
    this.semanticContainer = true,
    this.padChildHorizontally = true,
    this.padExpandedChildHorizontally = true,
    required this.isExpanded,
    required Widget this.expandedChild,
    required this.onExpandedChanged,
    this.headerAction,
  }) : assert(
         headerAction == null || title != null,
         'A headerAction sits in the title row, so it needs a title.',
       ),
       _type = _SDGACardType.expandable,
       indicator = SDGASelectableIndicator.checkbox,
       isSelected = false,
       onTap = null,
       onSelectionChanged = null,
       enabled = true,
       onFocusChange = null,
       focusNode = null,
       autofocus = false;

  /// The visual effect to be applied to the card.
  final SDGACardEffect effect;

  /// The image to be displayed at the top of the card.
  ///
  /// The image will be automatically wrapped with a [ClipRRect] to
  /// clip the corners and it will have an aspect ratio of [imageAspectRatio]
  final Widget? image;

  /// The aspect ratio to attempt to use.
  ///
  /// The aspect ratio is expressed as a ratio of width to height. For example,
  /// a 16:9 width:height aspect ratio would have a value of 16.0/9.0.
  final double imageAspectRatio;

  /// The icon above the title to visually indicate the type of card.
  ///
  /// This is typically a [SDGAFeaturedIcon] with [SDGAFeaturedIcon.circular]
  /// set to `true`; for example:
  ///
  /// ```dart
  /// SDGACard(
  ///   title: Text('Card Title'),
  ///   icon: SDGAFeaturedIcon(
  ///     icon: Icon(SDGAIconsStroke.checkmarkCircle02),
  ///     circular: true,
  ///     size: SDGAFeaturedIconSizes.large,
  ///     color: SDGAWidgetColor.success,
  ///     style: SDGAFeaturedIconStyle.light,
  ///   ),
  /// );
  /// ```
  final Widget? icon;

  /// The main heading or label that provides a brief description or
  /// title for the content within the card.
  ///
  /// Typically a [Text] widget.
  ///
  /// Screen readers announce it as a heading on a [SDGACard] and on an
  /// [SDGACard.expandable] toggled by its icon button (with actions or no
  /// title), as a node of its own so the description isn't part of the
  /// heading. On a card with an [onTap], which screen readers activate as one
  /// node labeled by the title and description, that node is the heading.
  /// On a [SDGACard.selectable], the title is the label of the checkbox or
  /// radio button the card is announced as; on an [SDGACard.expandable]
  /// toggled by its header, it is the label of the button the header is
  /// announced as. It isn't a heading then.
  ///
  /// {@macro sdga.text_style}
  final Widget? title;

  /// The description for the card.
  ///
  /// Typically a [Text] widget.
  ///
  /// {@macro sdga.text_style}
  final Widget? description;

  /// The widget below the title and description of the card.
  ///
  /// This is used to render a custom component within the card layout.
  /// It allows for integrating specialized UI elements to provide unique
  /// functionality or display tailored content.
  ///
  /// This will be wrapped with a [DefaultTextStyle] the uses the same
  /// text style of the [description] which is [SDGATextStyles.textMediumRegular]
  ///
  /// To lay out multiple children you can use a [Column] with
  /// [Column.mainAxisSize] set to [MainAxisSize.min] and use
  /// `const SizedBox(height: SDGANumbers.spacing3XL)` as a separator
  /// between the widgets; for example:
  ///
  /// {@template sdga.card_example_code}
  /// ```dart
  /// SDGACard(
  ///   title: Text('Card Title'),
  ///   padChildHorizontally: false,
  ///   child: Column(
  ///     mainAxisSize: MainAxisSize.min,
  ///     children: [
  ///       SizedBox(
  ///         height: 24,
  ///         child: ListView.separated(
  ///           padding: const EdgeInsetsDirectional.only(
  ///             start: SDGANumbers.spacingXL,
  ///           ),
  ///           scrollDirection: Axis.horizontal,
  ///           itemCount: 3,
  ///           itemBuilder: (context, index) => SDGATag(
  ///             size: SDGATagSize.small,
  ///             label: Text('Label $index'),
  ///           ),
  ///           separatorBuilder: (context, index) =>
  ///               const SizedBox(width: SDGANumbers.spacingMD),
  ///         ),
  ///       ),
  ///       const SizedBox(height: SDGANumbers.spacing3XL),
  ///       Padding(
  ///         padding: const EdgeInsets.symmetric(
  ///           horizontal: SDGANumbers.spacingXL,
  ///         ),
  ///         child: Column(
  ///           crossAxisAlignment: CrossAxisAlignment.stretch,
  ///           children: [
  ///             const SDGARatingBar(
  ///               size: SDGAWidgetSize.small,
  ///               useBrandColors: false,
  ///               value: 3.5,
  ///             ),
  ///             const SizedBox(height: SDGANumbers.spacingXS),
  ///             Text(
  ///               '12 reviews',
  ///               style: SDGATextStyles.textExtraSmallRegular.copyWith(
  ///                 color: SDGAColorScheme.of(context)
  ///                     .links
  ///                     .iconNeutralVisited,
  ///               ),
  ///             ),
  ///           ],
  ///         ),
  ///       ),
  ///     ],
  ///   ),
  /// );
  /// ```
  /// {@endtemplate}
  final Widget? child;

  /// The primary action for this card.
  ///
  /// This is typically a [SDGAButton] with [SDGAButton.style] set
  /// to [SDGAButtonStyle.primaryBrand] and [SDGAButton.size] set to
  /// [SDGAWidgetSize.large]; for example:
  ///
  /// ```dart
  /// SDGACard(
  ///   title: Text('Card Title'),
  ///   primaryAction: SDGAButton(
  ///     style: SDGAButtonStyle.primaryBrand,
  ///     size: SDGAWidgetSize.large,
  ///     onPressed: () {},
  ///     child: Text('Action'),
  ///   ),
  /// )
  /// ```
  final Widget? primaryAction;

  /// The secondary action for this card.
  ///
  /// This is typically a [SDGAButton] with [SDGAButton.style] set
  /// to [SDGAButtonStyle.secondaryOutline] and [SDGAButton.size] set to
  /// [SDGAWidgetSize.large]; for example:
  ///
  /// ```dart
  /// SDGACard(
  ///   title: Text('Card Title'),
  ///   secondaryAction: SDGAButton(
  ///     style: SDGAButtonStyle.secondaryOutline,
  ///     size: SDGAWidgetSize.large,
  ///     onPressed: () {},
  ///     child: Text('Action'),
  ///   ),
  /// )
  /// ```
  final Widget? secondaryAction;

  /// A widget in the title row of an [SDGACard.expandable] or an
  /// [SDGACard.selectable].
  ///
  /// ## On an expandable card
  ///
  /// It sits after the [title] and before the chevron, such as an Edit
  /// button or a status [SDGATag]: "Section title · Edit · ⌄" on one row,
  /// also while the card is collapsed.
  ///
  /// It is not part of the toggle: a tap on it doesn't expand or collapse
  /// the card, it keeps its own focus, and screen readers announce it as a
  /// node of its own after the header button. The rest of the header (the
  /// [title], the [description], the chevron, the [image] and the [icon])
  /// still toggles the card.
  ///
  /// It is centered on the first line of the [title]; the [title] and the
  /// [description] wrap before it. Keep it short, such as a small subtle
  /// button or an icon button: when it is wider than half the title row
  /// (a long label, or a large text scale), it goes below the [title] and
  /// the [description] instead, at the start edge, so that neither has to
  /// wrap into a narrow column.
  ///
  /// ```dart
  /// SDGACard.expandable(
  ///   title: const Text('Applicant details'),
  ///   headerAction: SDGAButton(
  ///     style: SDGAButtonStyle.subtle,
  ///     size: SDGAWidgetSize.small,
  ///     onPressed: () => goToStep(1),
  ///     child: const Text('Edit'),
  ///   ),
  ///   isExpanded: _expanded,
  ///   expandedChild: const ApplicantSummary(),
  ///   onExpandedChanged: (bool value) => setState(() => _expanded = value),
  /// )
  /// ```
  ///
  /// With [primaryAction] or [secondaryAction] (the toggle is then an icon
  /// button in the bottom row) it still sits at the end of the title row.
  /// Requires a [title].
  ///
  /// ## On a selectable card
  ///
  /// It sits after the [title] (or the [description] without a title), such
  /// as a "View details" [SDGALink] or a small subtle [SDGAButton]. When the
  /// title row also holds the indicator (no [image] or [icon]), the order
  /// is "Title · View details · ◉": the indicator stays at the end edge, in
  /// line with the indicators of cards without an action. With an [image]
  /// or [icon], the indicator stays in the top-end corner and the action
  /// ends the title row.
  ///
  /// It is not part of the selection: a tap on it doesn't select the card
  /// and doesn't show the card's pressed or hovered feedback, it keeps its
  /// own focus (Tab reaches it after the card), and screen readers announce
  /// it as a node of its own after the card's checkbox or radio button. The
  /// rest of the card still selects it. With an action, the checkbox or
  /// radio button screen readers announce is named by the [title] and the
  /// [description] only: the [image], the [icon] and the [child] are read as
  /// nodes of their own.
  ///
  /// ```dart
  /// SDGACard.selectable(
  ///   indicator: SDGASelectableIndicator.radio,
  ///   effect: SDGACardEffect.stroke,
  ///   title: Text(license.title),
  ///   description: Text(license.number),
  ///   headerAction: SDGALink(
  ///     onPressed: () => showLicence(license),
  ///     child: const Text('View details'),
  ///   ),
  ///   isSelected: _licence == license,
  ///   onSelectionChanged: (_) => setState(() => _licence = license),
  /// )
  /// ```
  ///
  /// Requires a [title] or a [description].
  ///
  /// It is centered on the first line of the title (or the description); the
  /// title and the description wrap before it. As on an expandable card, an
  /// action wider than half the title row (a long label, or a large text
  /// scale) goes below the title and the description instead, at the start
  /// edge; the indicator stays at the end of the first line.
  ///
  /// Choose the action's size for that: an [SDGALink] or a small
  /// [SDGAButtonStyle.subtle] button stays beside the title on a phone,
  /// while a medium outline button often goes below it on a narrow screen
  /// or at a large text size.
  ///
  /// Null (and unused) on [SDGACard.new].
  ///
  /// Since 2.0.0.
  final Widget? headerAction;

  /// Whether the card is selected or not.
  final bool isSelected;

  /// The control that shows whether a [SDGACard.selectable] is selected.
  ///
  /// Defaults to [SDGASelectableIndicator.checkbox], for a multiple choice.
  /// Use [SDGASelectableIndicator.radio] when only one card of a group can be
  /// selected: the card shows a radio button, is announced by screen readers
  /// as a radio button in a group, and tapping it while it is selected does
  /// not call [onSelectionChanged].
  ///
  /// Always [SDGASelectableIndicator.checkbox] (and unused) on the other
  /// constructors.
  final SDGASelectableIndicator indicator;

  /// Called when the value of the card's selection should change.
  ///
  /// The card passes the new value to the callback but does not actually
  /// change state until the parent widget rebuilds the card with the new
  /// style.
  ///
  /// If this callback is null, the card and its indicator will be displayed
  /// as disabled and will not respond to input gestures.
  ///
  /// With [SDGASelectableIndicator.radio] it is only called with `true`,
  /// when the user selects an unselected card.
  ///
  /// The callback provided to [onSelectionChanged] should update the state of the parent
  /// [StatefulWidget] using the [State.setState] method, so that the parent
  /// gets rebuilt; for example:
  ///
  /// ```dart
  /// SDGACard.selectable(
  ///   title: Text('Card Title'),
  ///   isSelected: _cardSelected,
  ///   onSelectionChanged: (bool newValue) {
  ///     setState(() {
  ///       _cardSelected = newValue;
  ///     });
  ///   },
  /// )
  /// ```
  final ValueChanged<bool>? onSelectionChanged;

  /// The widget to show when this card is expanded.
  ///
  /// This will be wrapped with a [DefaultTextStyle] the uses the same
  /// text style of the [description] which is [SDGATextStyles.textMediumRegular]
  ///
  /// To lay out multiple children you can use a [Column] with
  /// [Column.mainAxisSize] set to [MainAxisSize.min] and use
  /// `const SizedBox(height: SDGANumbers.spacing3XL)` as a separator
  /// between the widgets; for example:
  ///
  /// {@template sdga.card_example_code2}
  /// ```dart
  /// SDGACard.expandable(
  ///   title: Text('Card Title'),
  ///   padExpandedChildHorizontally: false,
  ///   expandedChild: Column(
  ///     mainAxisSize: MainAxisSize.min,
  ///     children: [
  ///       SizedBox(
  ///         height: 24,
  ///         child: ListView.separated(
  ///           padding: const EdgeInsetsDirectional.only(
  ///             start: SDGANumbers.spacingXL,
  ///           ),
  ///           scrollDirection: Axis.horizontal,
  ///           itemCount: 3,
  ///           itemBuilder: (context, index) => SDGATag(
  ///             size: SDGATagSize.small,
  ///             label: Text('Label $index'),
  ///           ),
  ///           separatorBuilder: (context, index) =>
  ///               const SizedBox(width: SDGANumbers.spacingMD),
  ///         ),
  ///       ),
  ///       const SizedBox(height: SDGANumbers.spacing3XL),
  ///       Padding(
  ///         padding: const EdgeInsets.symmetric(
  ///           horizontal: SDGANumbers.spacingXL,
  ///         ),
  ///         child: const SDGARatingBar(
  ///           size: SDGAWidgetSize.small,
  ///           useBrandColors: false,
  ///           value: 3.5,
  ///         ),
  ///       ),
  ///     ],
  ///   ),
  /// );
  /// ```
  /// {@endtemplate}
  final Widget? expandedChild;

  /// Whether to apply a horizontal padding to the [child] or not.
  ///
  /// Defaults to `true`
  ///
  /// This is useful if you want to have a horizontal scroll within
  /// the card, see the following example code in which we set this to
  /// `false` and apply padding manually to other widgets inside the [Column].
  ///
  /// {@macro sdga.card_example_code}
  final bool padChildHorizontally;

  /// Whether to apply a horizontal padding to the [expandedChild] or not.
  ///
  /// Defaults to `true`
  ///
  /// This is useful if you want to have a horizontal scroll within
  /// the card, see the following example code in which we set this to
  /// `false` and apply padding manually to other widgets inside the [Column].
  ///
  /// {@macro sdga.card_example_code2}
  final bool padExpandedChildHorizontally;

  /// Whether the card is expanded or not.
  final bool isExpanded;

  /// Whether the card is enabled or not.
  final bool enabled;

  /// Called when the user taps this card.
  ///
  /// When this is non-null (and [enabled] is true) the card can be focused
  /// with the keyboard and activated with Enter or Space. When it is null the
  /// card is not interactive: it is not focusable, shows no hover or pressed
  /// feedback and exposes no tap action to assistive technologies.
  final GestureTapCallback? onTap;

  /// Called when the user expands the card or collapse it.
  ///
  /// The card passes the new value to the callback but does not actually
  /// change state until the parent widget rebuilds the card with the new
  /// [isExpanded].
  ///
  /// If null, the card's chevron or expand button will be displayed as
  /// disabled and the card can't be focused or toggled; the rest of the card
  /// keeps its normal appearance.
  ///
  /// The callback provided to [onExpandedChanged] should update the state of the parent
  /// [StatefulWidget] using the [State.setState] method, so that the parent
  /// gets rebuilt; for example:
  ///
  /// ```dart
  /// SDGACard.expandable(
  ///   title: Text('Card Title'),
  ///   isExpanded: _isExpanded,
  ///   expandedChild: Text('More details'),
  ///   onExpandedChanged: (bool newValue) {
  ///     setState(() {
  ///       _isExpanded = newValue;
  ///     });
  ///   },
  /// )
  /// ```
  final ValueChanged<bool>? onExpandedChanged;

  /// Handler called when the focus changes.
  ///
  /// Called with true if this widget's node gains focus, and false if it loses
  /// focus.
  final ValueChanged<bool>? onFocusChange;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// Whether this widget represents a single semantic container, or if false
  /// a collection of individual semantic nodes.
  ///
  /// Defaults to true.
  ///
  /// Setting this flag to true will attempt to merge all child semantics into
  /// this node. Setting this flag to false will force all child semantic nodes
  /// to be explicit.
  ///
  /// This flag should be false if the card contains multiple different types
  /// of content.
  final bool semanticContainer;
  final _SDGACardType _type;

  @override
  State<SDGACard> createState() => _SDGACardState();
}

/// The width of the slot the indicator of a selectable card is centered in,
/// at the end of the card's content (a 44px touch target).
const double _kIndicatorSlotSize = 44;

/// The size of the chevron of an expandable card in its title row, as
/// [SDGAExpandIcon] in an [SDGAAccordionList] header.
const double _kChevronSize = 16;

/// The diameter of the circle [SDGARadio] paints.
const double _kRadioCircleSize = 24;

/// The registry of the radio of a selectable card: selected when
/// [groupValue] is true. Selection goes through the card, not the radio.
class _SDGACardRadioRegistry extends RadioGroupRegistry<bool> {
  _SDGACardRadioRegistry(this.groupValue);

  @override
  final bool? groupValue;

  @override
  ValueChanged<bool?> get onChanged => _ignore;

  static void _ignore(bool? value) {}

  @override
  void registerClient(RadioClient<bool> radio) {}

  @override
  void unregisterClient(RadioClient<bool> radio) {}
}

class _SDGACardState extends State<SDGACard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _iconTurns;

  /// The states of the header of an expandable card toggled from its title
  /// row, or of the selection control of a selectable card with a
  /// [SDGACard.headerAction] (hovered, pressed, focused), which the whole
  /// card shows.
  final WidgetStatesController _headerStates = WidgetStatesController();

  /// The states (hovered, pressed) of the area behind the header of a card
  /// with a [SDGACard.headerAction]: the image, the icon, the chevron and the
  /// padding, which toggle the card too (on a selectable card: the whole
  /// card but the title block and the action, which select it too). The
  /// card shows them as the header's.
  final WidgetStatesController _headerAreaStates = WidgetStatesController();

  /// The header's states the card last showed; [WidgetState.disabled] is
  /// left out, as the card's disabled look follows [SDGACard.enabled].
  Set<WidgetState> _shownHeaderStates = const <WidgetState>{};

  void _handleHeaderStatesChange() {
    final Set<WidgetState> states = <WidgetState>{
      ..._headerStates.value,
      ..._headerAreaStates.value.difference(const {WidgetState.focused}),
    }.difference(const {WidgetState.disabled});
    if (setEquals(states, _shownHeaderStates)) return;
    _shownHeaderStates = states;
    // The card's background and border follow the header's states. The
    // header may update them while it builds (when it is disabled while
    // pressed): rebuild the card after that frame then.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  @override
  void initState() {
    _headerStates.addListener(_handleHeaderStatesChange);
    _headerAreaStates.addListener(_handleHeaderStatesChange);
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: widget.isExpanded ? 1 : 0,
    );
    // The chevron points down when collapsed and turns half a turn to point
    // up when expanded, like [SDGAExpandIcon].
    _iconTurns = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(_animationController);
    super.initState();
  }

  @override
  void dispose() {
    _headerStates.removeListener(_handleHeaderStatesChange);
    _headerStates.dispose();
    _headerAreaStates.removeListener(_handleHeaderStatesChange);
    _headerAreaStates.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SDGACard oldWidget) {
    if (widget._type == _SDGACardType.expandable) {
      if (widget.isExpanded != oldWidget.isExpanded) {
        if (widget.isExpanded) {
          _animationController.forward();
        } else {
          _animationController.reverse();
        }
      }
    }
    super.didUpdateWidget(oldWidget);
  }

  bool get _isSelectable => widget._type == _SDGACardType.selectable;

  bool get _isExpandable => widget._type == _SDGACardType.expandable;

  /// Whether an expandable card is toggled by its header (the image, icon,
  /// title and description), with the chevron at the end of the title row,
  /// instead of by an icon button in a bottom row: it has a title and no
  /// actions.
  bool get _toggleInTitleRow =>
      _isExpandable &&
      widget.title != null &&
      widget.primaryAction == null &&
      widget.secondaryAction == null;

  /// "Expand" or "Collapse", as [SDGAAccordionList] says.
  String? get _expandHint {
    final MaterialLocalizations? localizations =
        Localizations.of<MaterialLocalizations>(context, MaterialLocalizations);
    return widget.isExpanded
        ? localizations?.expandedIconTapHint
        : localizations?.collapsedIconTapHint;
  }

  bool get _isRadio =>
      _isSelectable && widget.indicator == SDGASelectableIndicator.radio;

  /// Whether the card has a [SDGACard.headerAction] in its title row.
  bool get _hasHeaderAction =>
      widget.headerAction != null &&
      (widget.title != null || (_isSelectable && widget.description != null));

  /// Whether a selectable card has a [SDGACard.headerAction]: the card is
  /// then selected through a control around its title block (focus and
  /// semantics) and an area behind the rest of the card (taps), so that the
  /// action is outside both.
  bool get _selectableWithAction => _isSelectable && _hasHeaderAction;

  /// Whether a part of the card, not the card itself, is its control (and
  /// the card shows that part's states): the header of an expandable card
  /// toggled from its title row, or the selection control of a selectable
  /// card with a header action.
  bool get _partIsControl => _toggleInTitleRow || _selectableWithAction;

  /// The `selected` semantics flag of a radio card: Apple platforms also use
  /// it for a radio button's state, like [SDGARadio].
  bool? get _accessibilitySelected {
    if (!_isRadio) return null;
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return widget.isSelected;
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return null;
    }
  }

  /// Whether the card is enabled: [SDGACard.enabled], and for a radio card
  /// also not under a disabled [SDGARadioGroupFormField].
  bool get _enabled =>
      widget.enabled && (!_isRadio || SDGARadioGroupEnabled.of(context));

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final bool enabled = _enabled;
    VoidCallback? onTap;
    if (enabled) {
      if (_isRadio) {
        // Like a radio button: selecting the selected card does nothing.
        onTap = () {
          if (!widget.isSelected) widget.onSelectionChanged?.call(true);
        };
      } else if (_isSelectable) {
        onTap = () {
          widget.onSelectionChanged?.call(!widget.isSelected);
        };
      } else if (widget._type == _SDGACardType.normal) {
        onTap = widget.onTap;
      } else if (_toggleInTitleRow && widget.onExpandedChanged != null) {
        onTap = () => widget.onExpandedChanged!(!widget.isExpanded);
      }
    }
    final bool partIsControl = _partIsControl;
    // With the chevron in the title row, the header is the toggle (see
    // [_buildHeader]); with a header action, a selectable card is selected
    // through its title block and an area behind the rest of it (see
    // [_buildSelectionControl]). The card itself then takes no taps, focus
    // or semantics actions, but shows the states (hovered, pressed, focused)
    // of those parts, so it looks as when the whole card was the control.
    final VoidCallback? cardOnTap = partIsControl ? null : onTap;
    // (The card's own Focus reports `focused` while any widget in it has the
    // focus, such as a button in the expanded child or the header action:
    // only the control's focus counts.)
    Set<WidgetState> cardStates(Set<WidgetState> states) => partIsControl
        ? <WidgetState>{
            ...states.difference(const {WidgetState.focused}),
            ..._shownHeaderStates,
          }
        : states;
    // A selectable card is announced as the checkbox or radio button it
    // shows; the indicator itself is excluded from semantics. With a header
    // action, the selection control carries these instead.
    final bool cardIsSelection = _isSelectable && !partIsControl;
    return Semantics(
      container: widget.semanticContainer,
      // With the chevron in the title row, the header is a button node of its
      // own, and what is below it (the child and the expanded child, which
      // may hold buttons) keeps nodes of its own instead of merging into the
      // card. With a header action, the action is a node of its own beside
      // the selection control's.
      explicitChildNodes: !widget.semanticContainer || partIsControl,
      checked: cardIsSelection ? widget.isSelected : null,
      inMutuallyExclusiveGroup: cardIsSelection && _isRadio ? true : null,
      selected: cardIsSelection ? _accessibilitySelected : null,
      enabled: cardIsSelection ? enabled : null,
      child: SDGAAction(
        onFocusChange: partIsControl ? null : widget.onFocusChange,
        focusNode: partIsControl ? null : widget.focusNode,
        autofocus: !partIsControl && widget.autofocus,
        // Only pass a real callback, so that a card without a tap action is
        // not announced as tappable and gets no hover or pressed feedback.
        onTap: cardOnTap,
        canRequestFocus: cardOnTap != null,
        border: WidgetStateProperty.resolveWith(
          (states) => SDGAUtils.resolveWidgetState<Border?>(
            cardStates(states),
            fallback: widget.effect == SDGACardEffect.stroke
                ? Border.all(color: colors.borders.neutralPrimary)
                : null,
            focused: Border.all(color: colors.borders.black, width: 2),
          ),
        ),
        borderRadius: const BorderRadius.all(
          Radius.circular(SDGANumbers.radiusLarge),
        ),
        boxShadow: widget.effect == SDGACardEffect.shadow
            ? SDGAShadows.shadowMedium
            : null,
        mouseCursor: cardOnTap == null ? SystemMouseCursors.basic : null,
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => SDGAUtils.resolveWidgetState(
            cardStates(states),
            fallback: colors.backgrounds.card,
            // SDGAAction reports a card without a tap action as disabled, so
            // the disabled color follows [SDGACard.enabled] instead.
            disabled: enabled ? null : colors.globals.backgroundDisabled,
            hovered: onTap != null ? colors.backgrounds.cardHovered : null,
            pressed: onTap != null ? colors.backgrounds.cardPressed : null,
          ),
        ),
        child: _buildContent(enabled, onTap),
      ),
    );
  }

  /// The header of an expandable card with the chevron in its title row: the
  /// [items] (the image, the icon, and the title row with the description),
  /// under the card's top padding, so that the header reaches the card's
  /// top edge.
  ///
  /// The header is the expand/collapse control: it takes the taps, the focus
  /// (the card shows its focus border) and Enter/Space, and is announced as a
  /// button labeled by its content, with the expanded state. The child and
  /// the expanded child are outside it, so buttons in them keep their own
  /// taps and semantics.
  Widget _buildHeader(List<Widget> items, VoidCallback? onTap) {
    return _buildToggle(
      onTap,
      Padding(
        padding: const EdgeInsets.only(top: SDGANumbers.spacingXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items,
        ),
      ),
    );
  }

  /// The expand/collapse control of a card toggled from its title row: the
  /// [child] takes the taps, the focus and Enter/Space, and is announced as
  /// a button labeled by its content, with the expanded state.
  Widget _buildToggle(VoidCallback? onTap, Widget child) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        expanded: widget.isExpanded,
        enabled: onTap != null,
        onTapHint: onTap != null ? _expandHint : null,
        child: SDGAAction(
          statesController: _headerStates,
          onFocusChange: widget.onFocusChange,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          onTap: onTap,
          canRequestFocus: onTap != null,
          mouseCursor: onTap == null ? SystemMouseCursors.basic : null,
          child: child,
        ),
      ),
    );
  }

  /// The header of a card toggled from its title row that has a
  /// [SDGACard.headerAction]: the [above] items (the image and the icon) and
  /// the title row, with the [titleBlock] (the title and the description),
  /// the action and the chevron.
  ///
  /// The [titleBlock] is the button screen readers announce and the keyboard
  /// focuses (see [_buildToggle]); the action is outside it, so it keeps its
  /// own taps, focus and node. The rest of the header (the padding, the
  /// [above] items and the chevron) lets taps through to an area behind it
  /// that toggles the card too, without a focus or a node of its own.
  Widget _buildHeaderWithAction({
    required List<Widget> above,
    required Widget titleBlock,
    required double lineHeight,
    required VoidCallback? onTap,
  }) {
    return Stack(
      children: [
        Positioned.fill(child: _buildHeaderArea(onTap)),
        Padding(
          padding: const EdgeInsets.only(top: SDGANumbers.spacingXL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _spaced([
              for (final Widget item in above) IgnorePointer(child: item),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SDGANumbers.spacingXL,
                ),
                child: _SDGACardTitleRow(
                  lineHeight: lineHeight,
                  children: [
                    _buildToggle(onTap, titleBlock),
                    widget.headerAction!,
                    _buildChevronSlot(height: lineHeight),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  /// The area behind the header of a card with a [SDGACard.headerAction]
  /// (or, on a selectable card, behind the whole card): it takes the taps
  /// that the parts in front of it let through, and has no focus or
  /// semantics node of its own.
  Widget _buildHeaderArea(VoidCallback? onTap) {
    return ExcludeSemantics(
      child: SDGAAction(
        statesController: _headerAreaStates,
        excludeFromSemantics: true,
        canRequestFocus: false,
        onTap: onTap,
        mouseCursor: onTap == null ? SystemMouseCursors.basic : null,
      ),
    );
  }

  /// The selection control of a selectable card with a
  /// [SDGACard.headerAction]: the [child] (the title and the description)
  /// takes the taps, the focus and Enter/Space, and is announced as the
  /// checkbox or radio button the card shows, labeled by its content. The
  /// action is outside it.
  Widget _buildSelectionControl(
    bool enabled,
    VoidCallback? onTap,
    Widget child,
  ) {
    return MergeSemantics(
      child: Semantics(
        checked: widget.isSelected,
        inMutuallyExclusiveGroup: _isRadio ? true : null,
        selected: _accessibilitySelected,
        enabled: enabled,
        child: SDGAAction(
          statesController: _headerStates,
          onFocusChange: widget.onFocusChange,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          onTap: onTap,
          canRequestFocus: onTap != null,
          mouseCursor: onTap == null ? SystemMouseCursors.basic : null,
          child: child,
        ),
      ),
    );
  }

  /// Whether the title is announced as a heading: on a normal card, and on
  /// an expandable card with the toggle in a bottom row. On a selectable card
  /// and on an expandable card toggled by its header, the title is the
  /// label of the control (the checkbox, radio button or button), so it isn't
  /// a heading.
  bool get _titleIsHeading => !_isSelectable && !_toggleInTitleRow;

  /// Whether the card is one tappable node: a normal card with an [onTap].
  bool _tappedAsWhole(bool enabled) =>
      widget._type == _SDGACardType.normal && enabled && widget.onTap != null;

  /// Whether the indicator of a selectable card is laid out in a row with the
  /// title, or the description without a title (the text comes first),
  /// instead of in the top-end corner.
  bool get _indicatorBesideTitle =>
      _isSelectable &&
      (widget.title != null || widget.description != null) &&
      widget.image == null &&
      widget.icon == null;

  /// The checkbox or radio of a selectable card, visual only: the card
  /// handles taps, focus and semantics.
  Widget _buildIndicator(bool enabled) {
    final Widget indicator = switch (widget.indicator) {
      SDGASelectableIndicator.checkbox => SDGACheckbox(
        disableRipple: true,
        value: widget.isSelected,
        size: SDGACheckBoxSize.small,
        onChanged: enabled ? _ignoreChange : null,
      ),
      // The radio paints a 24px circle in a 32px box (for its focus border
      // and ripple, which the card doesn't show); keep only the circle's
      // size in the layout.
      SDGASelectableIndicator.radio => SizedBox.square(
        dimension: _kRadioCircleSize,
        child: OverflowBox(
          minWidth: 0,
          minHeight: 0,
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          child: SDGARadio<bool>(
            value: true,
            groupRegistry: _SDGACardRadioRegistry(
              widget.isSelected ? true : null,
            ),
            enabled: enabled,
          ),
        ),
      ),
    };
    return ExcludeFocus(
      child: ExcludeSemantics(child: IgnorePointer(child: indicator)),
    );
  }

  static void _ignoreChange(bool? value) {}

  /// The chevron of an expandable card at the end of its title row, as tall
  /// as [height] and centered in it. Visual only: the header handles taps,
  /// focus and semantics.
  Widget _buildChevronSlot({required double height}) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    return SizedBox(
      width: _kChevronSize,
      height: height,
      child: OverflowBox(
        minWidth: 0,
        minHeight: 0,
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        child: ExcludeSemantics(
          child: IgnorePointer(
            child: RotationTransition(
              turns: _iconTurns,
              child: Icon(
                SDGAIconsStroke.arrowDown01,
                size: _kChevronSize,
                color: widget.onExpandedChanged != null
                    ? colors.icons.defaultColor
                    : colors.globals.iconDefaultDisabled,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The indicator centered in a [_kIndicatorSlotSize] wide slot, as tall as
  /// [height] (the corner slot is square).
  Widget _buildIndicatorSlot(bool enabled, {double? height}) {
    return SizedBox(
      width: _kIndicatorSlotSize,
      height: height ?? _kIndicatorSlotSize,
      child: OverflowBox(
        minWidth: 0,
        minHeight: 0,
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        child: _buildIndicator(enabled),
      ),
    );
  }

  Widget _buildContent(bool enabled, VoidCallback? onTap) {
    final contentData = _getChildren(enabled, onTap);
    final bool hasBottomActions = contentData.bottomActions.isNotEmpty;

    Widget child = Padding(
      // The header of a card toggled from its title row holds the top padding.
      padding: _toggleInTitleRow
          ? const EdgeInsets.only(bottom: SDGANumbers.spacingXL)
          : const EdgeInsets.symmetric(vertical: SDGANumbers.spacingXL),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: hasBottomActions
              ? 0
              // A corner indicator needs the card to be as tall as its slot.
              : _isSelectable && !_indicatorBesideTitle
              ? _kIndicatorSlotSize
              : SDGANumbers.spacingXL,
        ),
        child: hasBottomActions
            ? Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (contentData.mainContent.isNotEmpty)
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: contentData.mainContent,
                    ),
                  if (contentData.mainContent.isNotEmpty &&
                      !contentData.collapsesMainContent &&
                      contentData.bottomActions.isNotEmpty)
                    const SizedBox(height: SDGANumbers.spacingXL),
                  if (contentData.bottomActions.isNotEmpty)
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: contentData.bottomActions,
                    ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: contentData.mainContent,
              ),
      ),
    );
    if (_isSelectable && (!_indicatorBesideTitle || _selectableWithAction)) {
      return Stack(
        children: [
          // With a header action, the parts of the card in front of this
          // area (but the title block, which selects the card itself, and
          // the action) let taps through to it.
          if (_selectableWithAction)
            Positioned.fill(child: _buildHeaderArea(onTap)),
          child,
          if (!_indicatorBesideTitle)
            PositionedDirectional(
              end: SDGANumbers.spacingXL,
              top: SDGANumbers.spacingXL,
              child: _buildIndicatorSlot(enabled),
            ),
        ],
      );
    }
    return child;
  }

  _SDGACardContent _getChildren(bool enabled, VoidCallback? onTap) {
    const EdgeInsets padding = EdgeInsets.symmetric(
      horizontal: SDGANumbers.spacingXL,
    );
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final List<Widget> mainContent = [];
    final List<Widget> bottomActions = [];
    final TextStyle defaultStyle = SDGATextStyles.textMediumRegular.copyWith(
      color: colors.texts.display,
    );
    final TextStyle titleStyle = SDGATextStyles.textLargeBold.copyWith(
      color: colors.texts.display,
    );
    // A header action shares the title row with the title and the
    // description, which wrap before it (see [_SDGACardTitleRow]).
    final bool hasHeaderAction = _hasHeaderAction;
    final bool selectableWithAction = _selectableWithAction;
    // On a selectable card with a header action, the parts outside the
    // selection control let taps through to the area behind them, which
    // selects the card (see [_buildContent]).
    Widget passTaps(Widget child) =>
        selectableWithAction ? IgnorePointer(child: child) : child;
    Widget? title;
    if (widget.title != null) {
      title = DefaultTextStyle(style: titleStyle, child: widget.title!);
      if (_titleIsHeading) {
        // A heading node of its own, like SDGAPageHeading, so the
        // description isn't read as part of the heading. On a card tapped as
        // a whole, the heading merges into the card's tap node instead: a
        // node of its own would take the title out of the label of the node
        // that screen readers activate.
        title = Semantics(
          container: !_tappedAsWhole(enabled),
          header: true,
          child: title,
        );
      }
      if (_indicatorBesideTitle && !hasHeaderAction) {
        // The title wraps before the indicator, which is centered on the
        // title's first line in the card's title style (a title Text with a
        // style of its own may have taller or shorter lines).
        title = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: title),
            _buildIndicatorSlot(enabled, height: _lineHeight(titleStyle)),
          ],
        );
      } else if (_toggleInTitleRow && !hasHeaderAction) {
        // The same layout for the chevron of an expandable card, with the
        // accordion's gap before it.
        title = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: title),
            const SizedBox(width: SDGANumbers.spacingXL),
            _buildChevronSlot(height: _lineHeight(titleStyle)),
          ],
        );
      }
      if (!hasHeaderAction) title = Padding(padding: padding, child: title);
    }
    final Widget? unpaddedDescription = widget.description != null
        ? DefaultTextStyle(style: defaultStyle, child: widget.description!)
        : null;
    Widget? description = unpaddedDescription;
    if (description != null &&
        widget.title == null &&
        _indicatorBesideTitle &&
        !hasHeaderAction) {
      // Without a title, the description comes first: the indicator is
      // centered on its first line, as it would be on the title's.
      description = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: description),
          _buildIndicatorSlot(enabled, height: _lineHeight(defaultStyle)),
        ],
      );
    }
    if (description != null) {
      description = Padding(padding: padding, child: description);
    }

    // The image, the icon, the title and the description: the header of an
    // expandable card toggled from its title row.
    final List<Widget> headerContent = [];
    if (widget.image != null) {
      headerContent.add(
        Padding(
          padding: padding,
          child: passTaps(
            ClipRRect(
              borderRadius: const BorderRadius.all(
                Radius.circular(SDGANumbers.radiusMedium),
              ),
              child: AspectRatio(
                aspectRatio: widget.imageAspectRatio,
                child: widget.image!,
              ),
            ),
          ),
        ),
      );
    }
    if (widget.icon != null) {
      headerContent.add(
        Padding(
          padding: padding,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: passTaps(widget.icon!),
          ),
        ),
      );
    }

    if (hasHeaderAction) {
      final Widget titleBlock = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?title,
          if (unpaddedDescription != null) ...[
            if (title != null) const SizedBox(height: SDGANumbers.spacingMD),
            unpaddedDescription,
          ],
        ],
      );
      // The first line is the title's, or the description's without one.
      final double lineHeight = _lineHeight(
        title != null ? titleStyle : defaultStyle,
      );
      if (_toggleInTitleRow) {
        mainContent.add(
          _buildHeaderWithAction(
            above: headerContent,
            titleBlock: titleBlock,
            lineHeight: lineHeight,
            onTap: onTap,
          ),
        );
      } else if (selectableWithAction) {
        // "Title · Action · indicator": the indicator, when it is in the
        // title row, stays at the end edge, in line with the indicators of
        // cards without an action.
        mainContent.addAll(headerContent);
        mainContent.add(
          Padding(
            padding: padding,
            child: _SDGACardTitleRow(
              lineHeight: lineHeight,
              endGap: 0,
              slotGap: 0,
              children: [
                _buildSelectionControl(enabled, onTap, titleBlock),
                widget.headerAction!,
                if (_indicatorBesideTitle)
                  _buildIndicatorSlot(enabled, height: lineHeight),
              ],
            ),
          ),
        );
      } else {
        mainContent.addAll(headerContent);
        mainContent.add(
          Padding(
            padding: padding,
            child: _SDGACardTitleRow(
              lineHeight: lineHeight,
              children: [titleBlock, widget.headerAction!],
            ),
          ),
        );
      }
    } else if (title != null && description != null) {
      headerContent.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title,
            const SizedBox(height: SDGANumbers.spacingMD),
            description,
          ],
        ),
      );
    } else if (title != null) {
      headerContent.add(title);
    } else if (description != null) {
      headerContent.add(description);
    }
    // (A header with an action is already in [mainContent].)
    if (!hasHeaderAction) {
      if (_toggleInTitleRow) {
        mainContent.add(_buildHeader(_spaced(headerContent), onTap));
      } else {
        mainContent.addAll(headerContent);
      }
    }
    if (widget.child != null) {
      mainContent.add(
        Padding(
          padding: widget.padChildHorizontally ? padding : EdgeInsets.zero,
          child: passTaps(
            DefaultTextStyle(style: defaultStyle, child: widget.child!),
          ),
        ),
      );
    }

    // Add bottom actions (primary/secondary actions and expandable button)
    if (widget.primaryAction != null || widget.secondaryAction != null) {
      bottomActions.add(
        Padding(
          padding: padding,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (widget.secondaryAction != null) widget.secondaryAction!,
                if (widget.primaryAction != null) ...[
                  if (widget.secondaryAction != null)
                    const SizedBox(width: SDGANumbers.spacingXL),
                  widget.primaryAction!,
                ],
              ],
            ),
          ),
        ),
      );
    }
    if (_isExpandable && !_toggleInTitleRow) {
      bottomActions.add(
        Padding(
          padding: padding,
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SDGAButton.icon(
              style: SDGAButtonStyle.subtle,
              size: SDGAWidgetSize.large,
              onPressed: widget.onExpandedChanged != null
                  ? () => widget.onExpandedChanged!(!widget.isExpanded)
                  : null,
              // Merged into the button's node.
              icon: Semantics(
                label: _expandHint,
                expanded: widget.isExpanded,
                child: RotationTransition(
                  turns: _iconTurns,
                  child: const Icon(SDGAIconsStroke.arrowDown01),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final List<Widget> spacedMainContent = _spaced(mainContent);

    // Add spacing between bottom actions
    final List<Widget> spacedBottomActions = [];
    bool isFirstAction = true;
    for (final action in bottomActions) {
      if (!isFirstAction) {
        spacedBottomActions.add(const SizedBox(height: SDGANumbers.spacing3XL));
      }
      isFirstAction = false;
      spacedBottomActions.add(action);
    }

    // Handle expandedChild - this should go to main content, not bottom actions
    bool collapsesMainContent = false;
    if (widget.expandedChild != null) {
      // The gap that separates the expanded content from the content above
      // it (or, when it is the only main content, from the expand button
      // below it) lives inside the size transition, so it collapses with it.
      final EdgeInsets gap = spacedMainContent.isNotEmpty
          ? const EdgeInsets.only(top: SDGANumbers.spacing2XL)
          : const EdgeInsets.only(bottom: SDGANumbers.spacingXL);
      collapsesMainContent = spacedMainContent.isEmpty;
      // With the chevron in the title row, the content opens downwards from
      // under the header (top-aligned); above the bottom button row, it is
      // pushed up from the button (bottom-aligned).
      final Alignment revealAlignment = _toggleInTitleRow
          ? Alignment.topCenter
          : Alignment.bottomCenter;
      spacedMainContent.add(
        SizeTransition(
          sizeFactor: _animationController,
          alignment: revealAlignment,
          // Keep the collapsed content out of the focus and semantics trees.
          child: ExcludeFocus(
            excluding: !widget.isExpanded,
            child: ExcludeSemantics(
              excluding: !widget.isExpanded,
              child: Padding(
                padding: widget.padExpandedChildHorizontally
                    ? padding + gap
                    : gap,
                child: DefaultTextStyle(
                  style: defaultStyle,
                  child: widget.expandedChild!,
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Ensure minimum content when empty
    if (spacedMainContent.isEmpty && spacedBottomActions.isEmpty) {
      spacedMainContent.add(const SizedBox());
    }

    return _SDGACardContent(
      mainContent: spacedMainContent,
      bottomActions: spacedBottomActions,
      collapsesMainContent: collapsesMainContent,
    );
  }

  /// The [items] with the gap between main content items.
  static List<Widget> _spaced(List<Widget> items) => <Widget>[
    for (int i = 0; i < items.length; i++) ...[
      if (i > 0) const SizedBox(height: SDGANumbers.spacing2XL),
      items[i],
    ],
  ];

  /// The height of one line of [style] as a [Text] under a
  /// `DefaultTextStyle(style: style)` here lays it out: at the current text
  /// scale, with the inherited bold text, text height behavior and locale.
  /// (A text height behavior that trims the first ascent or the last
  /// descent trims both from a one-line title, only one from the first line
  /// of a wrapped one: this measures the one-line title.)
  double _lineHeight(TextStyle style) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: '',
        style: MediaQuery.boldTextOf(context)
            ? style.merge(const TextStyle(fontWeight: FontWeight.bold))
            : style,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      textHeightBehavior: DefaultTextHeightBehavior.maybeOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    final double height = painter.preferredLineHeight;
    painter.dispose();
    return height;
  }
}
