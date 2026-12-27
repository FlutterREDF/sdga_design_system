// Smoke "gallery": builds every public widget through its main constructors
// and variants in light/dark x LTR/RTL (phone size) and once at desktop size,
// and asserts nothing throws. This is the main regression net for the fix
// phase. Combinations that used to crash have their own
// regression tests.

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../helpers/helpers.dart';

void _noop() {}
void _noop1(Object? _) {}

const _icon = Icon(SDGAIconsStroke.home01);
const _phone = Size(390, 844);
const _desktop = Size(1280, 800);
const _longLabel =
    'A long label that does not fit on one line of a phone screen at large text';

// SDGATabBar currently crashes under a DefaultTabController (see
// navigation/tab_bar_default_controller_test.dart), so the gallery passes an
// explicit controller.
TabController _tabController(int length, {int initialIndex = 0}) =>
    TabController(
      length: length,
      initialIndex: initialIndex,
      vsync: const TestVSync(),
    );

/// A gallery entry: a name and a builder (a builder so non-const widgets and
/// controllers are created per test).
typedef _Entry = (String, Widget Function());

List<_Entry> _buttons() => [
  for (final s in SDGAButtonStyle.values)
    for (final size in SDGAWidgetSize.values)
      (
        'SDGAButton ${s.name} ${size.name}',
        () => SDGAButton(
          style: s,
          size: size,
          leadingIcon: _icon,
          trailingIcon: _icon,
          onPressed: _noop,
          child: const Text('Button'),
        ),
      ),
  ('SDGAButton disabled', () => const SDGAButton(child: Text('Disabled'))),
  (
    'SDGAButton onColor + removeBackground',
    () => SDGAButton(
      onColor: true,
      removeBackground: true,
      onPressed: _noop,
      child: const Text('On'),
    ),
  ),
  for (final s in SDGADestructiveButtonStyle.values) ...[
    (
      'SDGAButton.destructive ${s.name}',
      () => SDGAButton.destructive(
        style: s,
        onPressed: _noop,
        child: const Text('Delete'),
      ),
    ),
    (
      'SDGAButton.destructiveIcon ${s.name}',
      () => SDGAButton.destructiveIcon(style: s, onPressed: _noop, icon: _icon),
    ),
  ],
  for (final s in SDGAButtonStyle.values)
    (
      'SDGAButton.icon ${s.name}',
      () => SDGAButton.icon(style: s, onPressed: _noop, icon: _icon),
    ),
  for (final s in SDGAFabButtonStyle.values) ...[
    (
      'SDGAButton.fab ${s.name}',
      () => SDGAButton.fab(style: s, onPressed: _noop, icon: _icon),
    ),
    (
      'SDGAButton.fab extended ${s.name}',
      () => SDGAButton.fab(
        style: s,
        onPressed: _noop,
        icon: _icon,
        child: const Text('New'),
      ),
    ),
  ],
  for (final size in SDGAWidgetSize.values)
    (
      'SDGAButton.menu ${size.name}',
      () => SDGAButton.menu(
        size: size,
        onPressed: _noop,
        child: const Text('Menu'),
      ),
    ),
  for (final size in SDGACloseButtonSize.values)
    (
      'SDGAButton.close ${size.name}',
      () => SDGAButton.close(size: size, onPressed: _noop),
    ),
  (
    'SDGAButton long label (wraps)',
    () => SDGAButton(
      onPressed: _noop,
      leadingIcon: _icon,
      trailingIcon: _icon,
      child: const Text(_longLabel),
    ),
  ),
  (
    'SDGAButton long label, maxLines 1',
    () => SDGAButton.menu(
      maxLines: 1,
      onPressed: _noop,
      child: const Text(_longLabel),
    ),
  ),
  (
    'SDGAButton with tooltip',
    () => SDGAButton.icon(
      tooltip: 'Add',
      onPressed: _noop,
      icon: const Icon(SDGAIconsStroke.add01),
    ),
  ),
];

List<_Entry> _display() => [
  for (final style in SDGAWidgetStyle.values)
    for (final size in SDGAWidgetSize.values)
      for (final selected in [false, true])
        (
          'SDGAChip ${style.name} ${size.name} selected=$selected',
          () => SDGAChip(
            style: style,
            size: size,
            selected: selected,
            leadingIcon: _icon,
            label: const Text('Chip'),
            onSelected: _noop1,
          ),
        ),
  (
    'SDGAChip action, square, with delete',
    () => SDGAChip(
      rounded: false,
      label: const Text('Chip'),
      onPressed: _noop,
      onDeleted: _noop,
    ),
  ),
  (
    'SDGAChip disabled',
    () => SDGAChip(
      enabled: false,
      label: const Text('Disabled'),
      onDeleted: _noop,
    ),
  ),
  ('SDGAChip static', () => const SDGAChip(label: Text('Static'))),
  for (final style in SDGAWidgetStyle.values)
    for (final size in SDGALinkSize.values)
      (
        'SDGALink ${style.name} ${size.name}',
        () => SDGALink(
          style: style,
          size: size,
          icon: const Icon(SDGAIconsStroke.link02),
          onPressed: _noop,
          child: const Text('Link'),
        ),
      ),
  (
    'SDGALink inline visited',
    () => SDGALink(
      inline: true,
      visited: true,
      onPressed: _noop,
      child: const Text('Visited'),
    ),
  ),
  ('SDGALink disabled', () => const SDGALink(child: Text('Disabled'))),
  for (final inline in [false, true])
    (
      'SDGALink long label inline=$inline',
      () => SDGALink(
        inline: inline,
        icon: const Icon(SDGAIconsStroke.link02),
        onPressed: _noop,
        child: const Text(_longLabel),
      ),
    ),
  for (final c in SDGATagColor.values)
    for (final size in SDGATagSize.values) ...[
      (
        'SDGATag ${c.name} ${size.name}',
        () => SDGATag(
          color: c,
          size: size,
          leadingIcon: _icon,
          trailingIcon: _icon,
          label: const Text('Tag'),
        ),
      ),
      (
        'SDGATag.icon ${c.name} ${size.name}',
        () => SDGATag.icon(color: c, size: size, icon: _icon),
      ),
    ],
  for (final layout in SDGADescriptionLayout.values)
    for (final dividers in [true, false])
      (
        'SDGADescriptionList ${layout.name} dividers=$dividers',
        () => SDGADescriptionList(
          layout: layout,
          dividers: dividers,
          children: [
            SDGADescriptionItem.text(
              icon: _icon,
              label: 'Mobile',
              value: '+966 55 123 4567',
            ),
            SDGADescriptionItem.text(label: _longLabel, value: _longLabel),
            SDGADescriptionItem(
              label: const Text('Status'),
              value: const SDGATag.status(label: Text('Status')),
            ),
          ],
        ),
      ),
  (
    'SDGATag outline rounded',
    () => const SDGATag(outline: true, rounded: true, label: Text('Tag')),
  ),
  for (final st in SDGATagStatus.values)
    for (final style in SDGATagStyle.values)
      (
        'SDGATag.status ${st.name} ${style.name}',
        () => SDGATag.status(
          status: st,
          style: style,
          label: const Text('Status'),
        ),
      ),
  (
    'SDGATag.status hideDot',
    () => const SDGATag.status(hideDot: true, label: Text('Status')),
  ),
  (
    'SDGATag.customStatus',
    () => const SDGATag.customStatus(
      backgroundColor: Color(0xFF6B21A8),
      textColor: Color(0xFFFFFFFF),
      dotColor: Color(0xFFFFFFFF),
      label: Text('Custom'),
    ),
  ),
  for (final c in SDGATagColor.values)
    for (final count in [null, 0, 3, 42, 120])
      ('SDGABadge ${c.name} $count', () => SDGABadge(color: c, count: count)),
  for (final size in SDGAAvatarSizes.values) ...[
    (
      'SDGAAvatar.initials ${size.name}',
      () => SDGAAvatar.initials(size: size, initials: 'OG'),
    ),
    (
      'SDGAAvatar.icon ${size.name} square',
      () => SDGAAvatar.icon(size: size, square: true, icon: _icon),
    ),
    (
      'SDGAAvatar.image ${size.name}',
      () => SDGAAvatar.image(
        size: size,
        image: const ColoredBox(color: Color(0xFF888888)),
      ),
    ),
  ],
  (
    'SDGAAvatar(type: initials)',
    () => const SDGAAvatar(type: SDGAAvatarType.initials, initials: 'AB'),
  ),
  (
    'SDGAAvatar initialsWidget',
    () => const SDGAAvatar.initials(initialsWidget: Text('W')),
  ),
  for (final stacked in [true, false])
    (
      'SDGAAvatarGroup stacked=$stacked',
      () => SDGAAvatarGroup(
        stacked: stacked,
        avatars: [
          for (var i = 0; i < 30; i++) SDGAAvatar.initials(initials: 'U$i'),
        ],
      ),
    ),
  (
    'SDGAAvatarGroup single square small',
    () => SDGAAvatarGroup(
      size: SDGAAvatarSizes.small,
      square: true,
      avatars: const [
        SDGAAvatar.icon(size: SDGAAvatarSizes.small, square: true, icon: _icon),
      ],
    ),
  ),
  for (final size in SDGAFeaturedIconSizes.values)
    for (final style in SDGAFeaturedIconStyle.values)
      for (final c in SDGAWidgetColor.values)
        (
          'SDGAFeaturedIcon ${size.name} ${style.name} ${c.name}',
          () => SDGAFeaturedIcon(
            size: size,
            style: style,
            color: c,
            circular: c.index.isEven,
            icon: _icon,
          ),
        ),
  for (final t in SDGAFeedbackIconType.values)
    for (final size in SDGAWidgetSize.values) ...[
      (
        'SDGAFeedbackIcon ${t.name} ${size.name}',
        () => SDGAFeedbackIcon(
          type: t,
          size: size,
          color: SDGAWidgetColor.values[t.index % 5],
          addRing: true,
        ),
      ),
      (
        'SDGAFeedbackIcon ${t.name} ${size.name} outline triangle',
        () => SDGAFeedbackIcon(
          type: t,
          size: size,
          outlineBorder: true,
          useTriangle: true,
        ),
      ),
    ],
  (
    'SDGAFeedbackIcon.customColor',
    () => const SDGAFeedbackIcon.customColor(
      iconColor: Color(0xFF6B21A8),
      type: SDGAFeedbackIconType.info,
    ),
  ),
  (
    'SDGAFeedbackIcon.customSize',
    () => const SDGAFeedbackIcon.customSize(
      size: 40,
      iconFillColor: Color(0xFFFFFFFF),
      addRing: true,
    ),
  ),
  for (final style in SDGAWidgetStyle.values)
    for (final size in SDGASpinnerSizes.values)
      (
        'SDGASpinner ${style.name} ${size.name}',
        () => SDGASpinner(style: style, size: size, semanticsLabel: 'Loading'),
      ),
  for (final style in [SDGAWidgetStyle.brand, SDGAWidgetStyle.neutral])
    for (final size in SDGAWidgetSize.values)
      (
        'SDGAProgressBar ${style.name} ${size.name}',
        () => SDGAProgressBar(
          value: 0.5,
          style: style,
          size: size,
          labelText: 'Label',
          helperText: 'Help text',
        ),
      ),
  (
    'SDGAProgressBar large success',
    () => const SDGAProgressBar(
      value: 1,
      size: SDGAWidgetSize.large,
      success: true,
      labelText: 'Label',
      helperText: 'Success',
    ),
  ),
  (
    'SDGAProgressBar large error',
    () => const SDGAProgressBar(
      value: 0,
      size: SDGAWidgetSize.large,
      error: true,
      labelText: 'Label',
      helperText: 'Something went wrong with a long message that wraps',
    ),
  ),
  (
    'SDGAProgressBar indeterminate',
    () => const SDGAProgressBar(labelText: 'Loading'),
  ),
  for (final style in SDGACircularProgressBarStyle.values)
    for (final size in SDGACircularProgressBarSize.values)
      (
        'SDGACircularProgressBar ${style.name} ${size.name}',
        () => SDGACircularProgressBar(
          value: 0.5,
          style: style,
          size: size,
          caption: size.supportsCaption ? const Text('Active users') : null,
        ),
      ),
  (
    'SDGACircularProgressBar indeterminate',
    () => const SDGACircularProgressBar(semanticsLabel: 'Loading'),
  ),
  for (final enabled in [true, false])
    (
      'SDGASkeleton enabled=$enabled',
      () => SDGASkeleton(
        enabled: enabled,
        semanticLabel: 'Loading',
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SDGASkeletonCircle(size: 48),
                SizedBox(width: 12),
                Expanded(
                  child: SDGASkeletonLine(size: SDGASkeletonLineSize.small),
                ),
              ],
            ),
            SizedBox(height: 12),
            SDGASkeletonBox.square(size: 240),
            SizedBox(height: 12),
            SDGASkeletonLine(lines: 3, lastLineWidthFactor: 0.6),
            SizedBox(height: 12),
            SDGASkeletonLine.text(text: 'Sample text'),
            SizedBox(height: 12),
            SDGASkeletonBox.rectangle(),
            SizedBox(height: 12),
            SDGASkeletonBox.rectangle(size: SDGAWidgetSize.small, short: true),
          ],
        ),
      ),
    ),
  (
    'SDGASkeleton custom colors',
    () => const SDGASkeleton(
      baseColor: Color(0xFFEEEEEE),
      highlightColor: Color(0xFFFAFAFA),
      child: SDGASkeletonBox(width: 200, height: 40),
    ),
  ),
  ('SDGASkeletonCircle alone', () => const SDGASkeletonCircle(size: 64)),
  for (final enabled in [true, false])
    (
      'SDGASkeleton sweep enabled=$enabled',
      () => SDGASkeleton(
        animation: SDGASkeletonAnimation.sweep,
        enabled: enabled,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SDGASkeletonCircle(size: 48),
            SizedBox(height: 12),
            SDGASkeletonLine(lines: 2),
            SizedBox(height: 12),
            Text('Any widget becomes a silhouette'),
            Icon(SDGAIconsStroke.home01),
          ],
        ),
      ),
    ),
  for (final t in SDGAAlertType.values)
    (
      'SDGABanner ${t.name} full',
      () => SDGABanner(
        type: t,
        title: 'Title',
        content: 'Some banner content that is long enough to wrap onto a second line on phones.',
        linkChild: const Text('Details'),
        onLinkPressed: _noop,
        buttonChild: const Text('Action'),
        onButtonPressed: _noop,
        onDismissPressed: _noop,
      ),
    ),
  (
    'SDGABanner minimal widgets',
    () => const SDGABanner(
      showIcon: false,
      titleWidget: Text('T'),
      contentWidget: Text('C'),
    ),
  ),
  (
    'SDGABanner link only, no title',
    () => SDGABanner(
      type: SDGAAlertType.error,
      content: 'A short message',
      linkChild: const Text('More'),
      onLinkPressed: _noop,
      onDismissPressed: _noop,
    ),
  ),
  for (final style in SDGACarouselStyle.values)
    for (final autoPlay in [false, true])
      (
        'SDGACarousel ${style.name} autoPlay=$autoPlay',
        () => SDGACarousel(
          height: 160,
          style: style,
          autoPlay: autoPlay,
          children: [
            for (int i = 0; i < 4; i++) SDGAPlaceholder(message: 'Slide $i'),
          ],
        ),
      ),
  (
    'SDGACarousel.builder subtle small arrows, loop',
    () => SDGACarousel.builder(
      height: 120,
      style: SDGACarouselStyle.arrows,
      arrowStyle: SDGACarouselArrowStyle.subtle,
      arrowSize: SDGAWidgetSize.small,
      loop: true,
      itemCount: 3,
      itemBuilder: (context, i) => Text('Item $i'),
    ),
  ),
  for (final size in SDGAWidgetSize.values)
    (
      'SDGACarouselIndicator ${size.name}',
      () => SDGACarouselIndicator(
        count: 5,
        currentIndex: 1,
        size: size,
        onDotPressed: _noop1,
      ),
    ),
  for (final style in SDGACarouselArrowStyle.values)
    for (final size in SDGAWidgetSize.values)
      (
        'SDGACarouselArrow ${style.name} ${size.name}',
        () => Row(
          children: [
            SDGACarouselArrow(
              direction: SDGACarouselArrowDirection.previous,
              style: style,
              size: size,
              onPressed: null,
            ),
            SDGACarouselArrow(
              direction: SDGACarouselArrowDirection.next,
              style: style,
              size: size,
              onPressed: _noop,
            ),
          ],
        ),
      ),
];

List<_Entry> _containers() => [
  for (final effect in SDGACardEffect.values)
    (
      'SDGACard ${effect.name} full',
      () => SDGACard(
        effect: effect,
        image: const ColoredBox(color: Color(0xFF888888)),
        icon: const SDGAFeaturedIcon(icon: _icon),
        title: const Text('Card title'),
        description: const Text('Card description'),
        onTap: _noop,
        secondaryAction: SDGAButton(
          style: SDGAButtonStyle.secondaryOutline,
          onPressed: _noop,
          child: const Text('Cancel'),
        ),
        primaryAction: SDGAButton(
          onPressed: _noop,
          child: const Text('Continue'),
        ),
        child: const Text('Child'),
      ),
    ),
  (
    'SDGACard disabled',
    () => const SDGACard(enabled: false, title: Text('Disabled')),
  ),
  for (final sel in [true, false])
    (
      'SDGACard.selectable $sel',
      () => SDGACard.selectable(
        title: const Text('Plan'),
        description: const Text('Desc'),
        isSelected: sel,
        onSelectionChanged: _noop1,
      ),
    ),
  (
    'SDGACard.selectable disabled',
    () => const SDGACard.selectable(
      title: Text('Plan'),
      isSelected: false,
      onSelectionChanged: null,
    ),
  ),
  for (final exp in [true, false])
    (
      'SDGACard.expandable $exp',
      () => SDGACard.expandable(
        title: const Text('Expandable'),
        isExpanded: exp,
        onExpandedChanged: _noop1,
        expandedChild: const Text('Hidden content'),
      ),
    ),
  for (final size in SDGAWidgetSize.values)
    for (final aff in SDGAAccordionIconAffinity.values)
      (
        'SDGAAccordionList ${size.name} ${aff.name}',
        () => SDGAAccordionList<int>(
          size: size,
          iconAffinity: aff,
          initialOpenAccordionValue: 1,
          flushPadding: size == SDGAWidgetSize.small,
          flushEndPadding: size == SDGAWidgetSize.small,
          children: const [
            SDGAAccordion(
              value: 1,
              title: Text('One', maxLines: 1),
              body: Text('Body one'),
            ),
            SDGAAccordion(
              value: 2,
              title: Text('Two', maxLines: 1),
              body: Text('Body two'),
            ),
            SDGAAccordion(
              value: 3,
              title: Text('Three', maxLines: 1),
              body: Text('Body'),
              disabled: true,
            ),
          ],
        ),
      ),
  for (final scrollable in [true, false])
    for (final onColor in [true, false])
      (
        'SDGAContentSwitcher scrollable=$scrollable onColor=$onColor',
        () => SDGAContentSwitcher<String>(
          items: const ['day', 'week', 'month'],
          selectedItem: 'week',
          getText: (s) => s,
          scrollable: scrollable,
          onColor: onColor,
          onChanged: _noop1,
        ),
      ),
  (
    'SDGAContentSwitcher disabled',
    () => SDGAContentSwitcher<int>(
      items: const [1, 2],
      selectedItem: null,
      getText: (i) => '$i',
      onChanged: null,
    ),
  ),
  for (final size in SDGAWidgetSize.values)
    for (final (page, total) in [(1, 1), (1, 5), (50, 99), (99, 99)])
      (
        'SDGAPagination ${size.name} $page/$total',
        () => SDGAPagination(
          size: size,
          currentPage: page,
          totalPageCount: total,
          onPageChange: _noop1,
        ),
      ),
  (
    'SDGAPagination disabled',
    () => const SDGAPagination(
      onPageChange: null,
      currentPage: 2,
      totalPageCount: 10,
    ),
  ),
  (
    'SDGAAction',
    () => SDGAAction(
      onTap: _noop,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      backgroundColor: WidgetStateProperty.all(const Color(0xFFEEEEEE)),
      child: const Padding(padding: EdgeInsets.all(16), child: Text('Action')),
    ),
  ),
  (
    'SDGADivider',
    () => const SDGADivider(indent: 8, endIndent: 8, thickness: 2),
  ),
  (
    'SDGAVerticalDivider',
    () => const SizedBox(height: 40, child: SDGAVerticalDivider(indent: 4)),
  ),
  (
    'SDGAPlaceholder',
    () => const SDGAPlaceholder(message: 'MAP', fallbackHeight: 120),
  ),
  (
    'SDGAPlaceholder dense',
    () =>
        const SDGAPlaceholder(message: 'MAP', fallbackHeight: 80, dense: true),
  ),
  (
    'SDGAEmptyState',
    () => SDGAEmptyState(
      icon: _icon,
      title: const Text(_longLabel),
      description: const Text(_longLabel),
      actions: [
        SDGAButton(onPressed: _noop, child: const Text('Try again')),
        SDGAButton(
          style: SDGAButtonStyle.secondaryOutline,
          onPressed: _noop,
          child: const Text(_longLabel),
        ),
      ],
    ),
  ),
  (
    'SDGAEmptyState minimal',
    () => const SDGAEmptyState(icon: _icon, title: Text('Empty')),
  ),
  for (final inline in [false, true])
    for (final count in [1, 2, 3])
      (
        'SDGABottomActionBar inline=$inline count=$count',
        () {
          final List<Widget> actions = [
            for (var i = 0; i < count; i++)
              SDGAButton(
                style: i == count - 1
                    ? SDGAButtonStyle.primaryBrand
                    : SDGAButtonStyle.secondaryOutline,
                onPressed: _noop,
                child: Text(i == 0 ? _longLabel : 'Action $i'),
              ),
          ];
          return inline
              ? SDGABottomActionBar.inline(children: actions)
              : SDGABottomActionBar(children: actions);
        },
      ),
  for (final e in [true, false])
    ('SDGAExpandIcon $e', () => SDGAExpandIcon(isExpanded: e, iconSize: 24)),
  (
    'SDGAAnimatedWidget',
    () => SDGAAnimatedWidget<double>(
      duration: const Duration(milliseconds: 100),
      value: 10,
      lerp: (a, b, t) => (a ?? 0) + ((b ?? 0) - (a ?? 0)) * t,
      builder: (context, v, child) =>
          SizedBox(width: v, height: v, child: child),
    ),
  ),
];

List<_Entry> _forms() {
  const items = <SDGADropdownItem<String>>[
    SDGADropdownItem.groupTitle(label: 'Cities'),
    SDGADropdownItem(value: 'RUH', label: 'Riyadh'),
    SDGADropdownItem(value: 'JED', label: 'Jeddah'),
    SDGADropdownItem(value: 'DMM', label: 'Dammam', enabled: false),
  ];
  return [
    for (final style in SDGAInputDecorationStyle.values)
      (
        'SDGATextField ${style.name} full decoration',
        () => SDGATextField(
          initialValue: 'Value',
          decoration: SDGAInputDecoration(
            style: style,
            label: const SDGALabel(
              'Label',
              required: true,
              semiBold: true,
              size: SDGALabelSize.large,
            ),
            hintText: 'Hint',
            helperText: 'Helper',
            prefixIcon: const Icon(SDGAIconsStroke.search01),
            suffixIcon: const Icon(SDGAIconsStroke.cancel01),
            prefixText: 'SAR',
            suffix: const SDGAInputTextAffix(
              'kg',
              style: SDGAInputAffixStyle.subtle,
            ),
          ),
        ),
      ),
    (
      'SDGATextField error',
      () => const SDGATextField(
        decoration: SDGAInputDecoration(labelText: 'L', errorText: 'Bad'),
      ),
    ),
    (
      'SDGATextField disabled',
      () => const SDGATextField(
        enabled: false,
        decoration: SDGAInputDecoration(labelText: 'L'),
      ),
    ),
    (
      'SDGATextField readOnly obscure',
      () => const SDGATextField(
        readOnly: true,
        obscureText: true,
        initialValue: 'secret',
      ),
    ),
    (
      'SDGATextField multiline maxLength',
      () => const SDGATextField(
        maxLines: 4,
        maxLength: 100,
        initialValue: 'Text',
      ),
    ),
    (
      'SDGATextField noMaxLength',
      () => const SDGATextField(maxLength: SDGATextField.noMaxLength),
    ),
    (
      'SDGATextField dropdown affix',
      () => SDGATextField(
        decoration: SDGAInputDecoration(
          labelText: 'Phone',
          prefix: SDGAInputDropdownAffix<String>(
            hint: 'Code',
            items: const [
              SDGADropdownItem(value: '+966', label: '+966'),
              SDGADropdownItem(value: '+971', label: '+971'),
            ],
            selectedItem: '+966',
            onSelected: _noop1,
          ),
          suffix: const SDGAInputAffix(child: _icon),
        ),
      ),
    ),
    (
      'SDGATextFormField in Form',
      () => Form(
        child: SDGATextFormField(
          initialValue: 'x',
          autovalidateMode: AutovalidateMode.always,
          validator: (v) => 'Always invalid',
          decoration: const SDGAInputDecoration(
            labelText: 'Form field',
            helperText: 'Helper',
          ),
        ),
      ),
    ),
    (
      'SDGALabel / SDGAInputHelper',
      () => const Column(
        children: [
          SDGALabel('Label', required: true),
          SDGAInputHelper('Helper'),
          SDGAInputHelper('Error', error: true),
        ],
      ),
    ),
    for (final style in SDGAInputDecorationStyle.values)
      (
        'SDGADropdownInput ${style.name}',
        () => SDGADropdownInput<String>(
          style: style,
          labelText: 'City',
          hintText: 'Select',
          helperText: 'Helper',
          items: items,
          initialSelection: 'RUH',
          addClearButton: true,
          onSelected: _noop1,
        ),
      ),
    (
      'SDGADropdownInput error',
      () => SDGADropdownInput<String>(
        labelText: 'City',
        errorText: 'Required',
        items: items,
      ),
    ),
    (
      'SDGADropdownInput disabled',
      () => SDGADropdownInput<String>(enabled: false, items: items),
    ),
    (
      'SDGADropdownInput readOnly',
      () =>
          SDGADropdownInput<String>(readOnly: true, value: 'JED', items: items),
    ),
    (
      'SDGADropdownInput searchable builder',
      () => SDGADropdownInput<String>(
        label: const SDGALabel('City'),
        items: items,
        useBuilder: true,
        onFilter: (q) =>
            items.where((i) => (i.label ?? '').contains(q)).toList(),
      ),
    ),
    (
      'SDGADropdownInput.multiselect',
      () => SDGADropdownInput<String>.multiselect(
        labelText: 'Cities',
        items: items,
        initialSelections: const ['RUH', 'JED'],
        onMultiSelected: _noop1,
      ),
    ),
    (
      'SDGAAutocomplete',
      () => SDGAAutocomplete<String>(
        decoration: const SDGAInputDecoration(labelText: 'Country'),
        optionsBuilder: (v) =>
            const ['Saudi Arabia', 'Egypt'].where((c) => c.contains(v.text)),
      ),
    ),
    (
      'SDGAFileInput.single empty',
      () => SDGAFileInput<String>.single(
        label: const Text('Upload'),
        helperText: const Text('Max 2MB'),
        onBrowseFile: _noop,
      ),
    ),
    (
      'SDGAFileInput.single file',
      () => SDGAFileInput<String>.single(
        label: const Text('Upload'),
        file: const SDGAFile(file: 'a', filename: 'a.pdf'),
        onRemoveFile: _noop1,
      ),
    ),
    (
      'SDGAFileInput.multiple states',
      () => SDGAFileInput<String>.multiple(
        label: const Text('Upload'),
        onBrowseFile: _noop,
        onRemoveFile: _noop1,
        onReuploadFile: _noop1,
        files: [
          const SDGAFile(file: 'a', filename: 'done.pdf'),
          const SDGAFile(
            file: 'b',
            filename: 'uploading.pdf',
            isUploading: true,
          ),
          const SDGAFile(
            file: 'c',
            filename: 'error.pdf',
            errorMessage: 'Too big',
          ),
          SDGAFile.advanced(
            file: 'd',
            filename: 'adv.pdf',
            getFileState: (_) => const SDGAFileState(),
          ),
        ],
      ),
    ),
    (
      'SDGAFileInput.multiple upload progress',
      () => SDGAFileInput<String>.multiple(
        label: const Text('Upload'),
        onBrowseFile: _noop,
        onRemoveFile: _noop1,
        files: const [
          SDGAFile(
            file: 'a',
            filename: 'uploading.pdf',
            isUploading: true,
            uploadProgress: 0.4,
          ),
          SDGAFile(file: 'b', filename: 'done.pdf', uploadProgress: 1),
          SDGAFile(
            file: 'c',
            filename: 'failed.pdf',
            uploadProgress: 0.7,
            errorMessage: 'Connection lost',
          ),
        ],
      ),
    ),
    (
      'SDGAFileInput disabled',
      () => const SDGAFileInput<String>.multiple(
        label: Text('Upload'),
        files: null,
      ),
    ),
    for (final size in SDGAWidgetSize.values)
      for (final brand in [true, false])
        (
          'SDGARatingBar ${size.name} brand=$brand',
          () => SDGARatingBar(
            size: size,
            useBrandColors: brand,
            value: 3.5,
            onChanged: _noop1,
          ),
        ),
    (
      'SDGARatingBar read-only',
      () => const SDGARatingBar(value: 2, allowFractions: false),
    ),
    for (final size in [SDGAWidgetSize.small, SDGAWidgetSize.medium]) ...[
      (
        'SDGASlider ${size.name}',
        () => SDGASlider(
          size: size,
          labelText: 'Label',
          helperText: 'Help text',
          min: 0,
          max: 100,
          value: 20,
          onChanged: _noop1,
        ),
      ),
      (
        'SDGARangeSlider ${size.name}',
        () => SDGARangeSlider(
          size: size,
          labelText: 'Label',
          helperText: 'Help text',
          min: 0,
          max: 100,
          divisions: 10,
          labels: const RangeLabels('20', '70'),
          values: const RangeValues(20, 70),
          onChanged: _noop1,
        ),
      ),
    ],
    for (final style in SDGAInputDecorationStyle.values)
      (
        'SDGANumberInput ${style.name}',
        () => SDGANumberInput(
          value: 3,
          min: 0,
          max: 10,
          decoration: SDGAInputDecoration(
            style: style,
            labelText: 'Quantity',
            helperText: 'Between 0 and 10',
          ),
          onChanged: _noop1,
        ),
      ),
    (
      'SDGANumberInput decimal error',
      () => const SDGANumberInput(
        value: 2.5,
        step: 0.5,
        decimalPlaces: 1,
        decoration: SDGAInputDecoration(errorText: 'Too high'),
      ),
    ),
    (
      'SDGANumberInput disabled',
      () => const SDGANumberInput(value: 1, enabled: false),
    ),
    (
      'SDGANumberInput readOnly',
      () => const SDGANumberInput(value: 1, readOnly: true),
    ),
    for (final size in SDGAInputSize.values)
      for (final style in SDGAInputDecorationStyle.values)
        (
          'SDGAOtpInput ${size.name} ${style.name}',
          () => SDGAOtpInput(
            decoration: SDGAInputDecoration(
              size: size,
              style: style,
              labelText: 'Verification code',
              helperText: 'Sent to 05•••0123',
            ),
          ),
        ),
    (
      'SDGAOtpInput error obscured',
      () => const SDGAOtpInput(
        length: 4,
        obscureText: true,
        decoration: SDGAInputDecoration(errorText: _longLabel),
      ),
    ),
    (
      'SDGAOtpInput disabled',
      () => const SDGAOtpInput(
        decoration: SDGAInputDecoration(labelText: _longLabel, enabled: false),
      ),
    ),
    (
      'SDGAOtpFormField',
      () => SDGAOtpFormField(
        length: 8,
        validator: (value) => value == null ? 'Required' : null,
      ),
    ),
    (
      'SDGANumberFormField',
      () => SDGANumberFormField(
        initialValue: 1,
        min: 1,
        validator: (value) => value == null ? 'Required' : null,
      ),
    ),
    for (final size in SDGAInputSize.values) ...[
      (
        'SDGATextField size ${size.name} with affixes',
        () => SDGATextField(
          initialValue: 'Value',
          decoration: SDGAInputDecoration(
            size: size,
            labelText: 'Label',
            hintText: 'Hint',
            helperText: 'Helper',
            prefixIcon: const Icon(SDGAIconsStroke.search01),
            prefix: SDGAInputDropdownAffix<String>(
              hint: 'Code',
              icon: _icon,
              items: const [SDGADropdownItem(value: '+966', label: '+966')],
              selectedItem: '+966',
              onSelected: _noop1,
            ),
            suffixText: 'SAR',
          ),
        ),
      ),
      (
        'SDGANumberInput size ${size.name}',
        () => SDGANumberInput(
          value: 3,
          decoration: SDGAInputDecoration(size: size, labelText: 'Quantity'),
          onChanged: _noop1,
        ),
      ),
      (
        'SDGADropdownInput size ${size.name}',
        () => SDGADropdownInput<String>(
          size: size,
          labelText: 'City',
          addClearButton: true,
          items: items,
          initialSelection: 'RUH',
          onSelected: _noop1,
        ),
      ),
      (
        'SDGADropdownInput searchable size ${size.name}',
        () => SDGADropdownInput<String>(
          size: size,
          hintText: 'Search',
          items: items,
          onSelected: _noop1,
          onFilter: (_) => items,
        ),
      ),
      (
        'SDGAAutocomplete size ${size.name}',
        () => SDGAAutocomplete<String>(
          decoration: SDGAInputDecoration(size: size, hintText: 'City'),
          optionsBuilder: (_) => const ['Riyadh'],
        ),
      ),
      (
        'SDGAInputDatePickerFormField size ${size.name}',
        () => SDGAInputDatePickerFormField(
          size: size,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
      ),
    ],
    ('SDGASlider bare', () => SDGASlider(value: 0.5, onChanged: _noop1)),
    (
      'SDGASlider disabled',
      () => const SDGASlider(value: 0.5, labelText: 'Off', onChanged: null),
    ),
    (
      'SDGARangeSlider disabled',
      () => SDGARangeSlider(
        values: const RangeValues(0.2, 0.7),
        labelText: 'Off',
        onChanged: null,
      ),
    ),
    for (final style in SDGAToggleableStyle.values)
      for (final size in SDGACheckBoxSize.values)
        for (final v in [true, false, null])
          (
            'SDGACheckbox ${style.name} ${size.name} $v',
            () => SDGACheckbox(
              style: style,
              size: size,
              tristate: true,
              value: v,
              onChanged: _noop1,
            ),
          ),
    (
      'SDGACheckbox disabled/readonly',
      () => const Row(
        children: [
          SDGACheckbox(value: true, onChanged: null),
          SDGACheckbox(value: true, readonly: true, onChanged: _noop1),
        ],
      ),
    ),
    for (final t in SDGAAlertType.values)
      (
        'SDGACheckbox.layout ${t.name}',
        () => SDGACheckbox.layout(
          value: true,
          labelText: 'Label',
          helperText: 'Helper',
          alertMessage: 'Alert',
          alertType: t,
          onChanged: _noop1,
        ),
      ),
    (
      'SDGACheckbox.layout label widget',
      () => const SDGACheckbox.layout(
        value: false,
        label: Text('Widget label'),
        onChanged: _noop1,
      ),
    ),
    for (final style in SDGAToggleableStyle.values)
      (
        'SDGARadio ${style.name}',
        () => Row(
          children: [
            RadioGroup<int>(
              groupValue: 1,
              onChanged: _noop1,
              child: Row(
                children: [
                  SDGARadio<int>(style: style, value: 1),
                  SDGARadio<int>(style: style, value: 2),
                  const SDGARadio<int>(value: 3, enabled: false),
                ],
              ),
            ),
            const RadioGroup<int>(
              groupValue: 1,
              onChanged: _noop1,
              child: SDGARadio<int>(value: 1, readonly: true),
            ),
          ],
        ),
      ),
    (
      'SDGARadio.layout',
      () => const RadioGroup<int>(
        groupValue: 2,
        onChanged: _noop1,
        child: SDGARadio<int>.layout(
          value: 1,
          labelText: 'Radio',
          helperText: 'Helper',
          alertMessage: 'Alert',
        ),
      ),
    ),
    for (final v in [true, false])
      (
        'SDGASwitch $v',
        () => Row(
          children: [
            SDGASwitch(value: v, onChanged: _noop1),
            SDGASwitch(value: v, onChanged: null),
          ],
        ),
      ),
    for (final trail in [true, false])
      (
        'SDGASwitch.layout trail=$trail',
        () => SDGASwitch.layout(
          value: true,
          labelText: 'Switch',
          helperText: 'Helper',
          alertMessage: 'Alert',
          trailSwitch: trail,
          onChanged: _noop1,
        ),
      ),
    (
      'SDGAToggleableLayout',
      () => const SDGAToggleableLayout(
        toggleable: SizedBox.square(dimension: 32),
        labelText: 'Custom',
        helperText: 'Helper',
        states: {},
      ),
    ),
    (
      'SDGAListTile',
      () => SDGAListTile(
        leading: _icon,
        title: const Text('Title'),
        subtitle: const Text('Subtitle'),
        trailing: _icon,
        onTap: _noop,
      ),
    ),
    (
      'SDGAListTile disabled',
      () => const SDGAListTile(enabled: false, title: Text('Disabled')),
    ),
    for (final effect in SDGACardEffect.values)
      (
        'SDGAListGroup ${effect.name}',
        () => SDGAListGroup(
          title: const Text('Group'),
          effect: effect,
          children: [
            SDGAListTile(
              leading: _icon,
              title: const Text('Title'),
              subtitle: const Text('Subtitle'),
              trailing: _icon,
              onTap: _noop,
            ),
            SDGASwitchListTile(
              value: true,
              title: const Text('Switch'),
              onChanged: _noop1,
            ),
          ],
        ),
      ),
    (
      'SDGAListGroup.builder',
      () => SizedBox(
        height: 200,
        child: SDGAListGroup.builder(
          title: const Text('Group'),
          itemCount: 100,
          itemBuilder: (context, i) =>
              SDGAListTile(title: Text('Row $i'), onTap: _noop),
        ),
      ),
    ),
    for (final effect in SDGACardEffect.values)
      (
        'SDGAListGroup.sliver ${effect.name}',
        () => SizedBox(
          height: 300,
          child: CustomScrollView(
            slivers: [
              SDGAListGroup.sliver(
                title: const Text('Group'),
                effect: effect,
                itemCount: 100,
                itemBuilder: (context, i) =>
                    SDGAListTile(title: Text('Row $i'), onTap: _noop),
              ),
            ],
          ),
        ),
      ),
    for (final v in [true, false, null])
      (
        'SDGACheckboxListTile $v',
        () => SDGACheckboxListTile(
          tristate: true,
          value: v,
          leading: _icon,
          title: const Text('Check'),
          subtitle: const Text('Sub'),
          onChanged: _noop1,
        ),
      ),
    for (final style in SDGAToggleableStyle.values)
      (
        'SDGARadioListTile ${style.name}',
        () => RadioGroup<int>(
          groupValue: 1,
          onChanged: _noop1,
          child: SDGARadioListTile<int>(
            style: style,
            value: 1,
            title: const Text('Radio'),
          ),
        ),
      ),
    (
      'SDGASwitchListTile',
      () => SDGASwitchListTile(
        value: true,
        title: const Text('Switch'),
        subtitle: const Text('Sub'),
        onChanged: _noop1,
      ),
    ),
    (
      'SDGASwitchListTile disabled',
      () => const SDGASwitchListTile(
        value: false,
        title: Text('Switch'),
        onChanged: null,
      ),
    ),
    (
      'SDGAInputDecorator',
      () => const SDGAInputDecorator(
        decoration: SDGAInputDecoration(labelText: 'Custom'),
        isEmpty: true,
        child: Text('child'),
      ),
    ),
    (
      'SDGAFilterPanel every section',
      () => SDGAFilterPanel(
        elevated: true,
        applyLabel: const Text('Apply filters (9)'),
        onApply: _noop,
        clearLabel: const Text('Clear filters'),
        onClear: _noop,
        sections: [
          SDGAFilterSection<String>.checkboxes(
            title: 'Checkboxes',
            summary: '(1 selection)',
            options: const [
              SDGAFilterOption(value: 'RUH', label: 'Riyadh', count: 22),
              SDGAFilterOption(value: 'JED', label: 'Jeddah', count: 12),
              SDGAFilterOption(value: 'DMM', label: 'Dammam', enabled: false),
            ],
            values: const {'RUH'},
            onChanged: _noop1,
            searchHintText: 'Search',
            collapsedCount: 2,
            showMoreLabel: (n) => Text('Show $n more'),
            showLessLabel: const Text('Show less'),
          ),
          SDGAFilterSection<String>.singleSelect(
            title: 'Single select',
            options: const [
              SDGAFilterOption(value: 'H', label: 'Highest', count: 22),
              SDGAFilterOption(value: 'L', label: 'Lowest', count: 22),
            ],
            value: 'H',
            onChanged: _noop1,
          ),
          SDGAFilterSection<int>.radio(
            title: 'Radio',
            options: const [
              SDGAFilterOption(value: 1, label: 'One'),
              SDGAFilterOption(value: 2, label: 'Two', enabled: false),
            ],
            value: 1,
            onChanged: _noop1,
          ),
          SDGAFilterSection<int>.chips(
            title: 'Chips',
            options: const [
              SDGAFilterOption(value: 1, label: 'Item'),
              SDGAFilterOption(value: 2, label: 'Item Loooong', count: 3),
            ],
            values: const {2},
            onChanged: _noop1,
          ),
          SDGAFilterSection.rangeSlider(
            title: 'Range',
            values: const RangeValues(20, 70),
            max: 100,
            onChanged: _noop1,
          ),
          SDGAFilterSection.textRange(
            title: 'Price',
            start: '10000',
            end: '',
            startLabel: 'Min',
            endLabel: 'Max',
            suffixText: 'SAR',
            onStartChanged: _noop1,
            onEndChanged: _noop1,
          ),
          SDGAFilterSection.date(
            title: 'Date',
            value: DateTime(2025, 3, 4),
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
            onChanged: _noop1,
          ),
          SDGAFilterSection.dateRange(
            title: 'Period',
            value: null,
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
            onChanged: null,
          ),
          const SDGAFilterSection(title: 'Custom', child: SDGAPlaceholder()),
        ],
      ),
    ),
    (
      'SDGAFilterPanel no footer',
      () => const SDGAFilterPanel(
        sections: [SDGAFilterSection(title: 'Custom', child: Text('Body'))],
      ),
    ),
    for (final placement in SDGAFilterPlacement.values)
      (
        'SDGAFilterBar ${placement.name}',
        () => SDGAFilterBar(
          placement: placement,
          button: SDGAFilterButton(
            label: const Text('Filter'),
            activeCount: 3,
            onPressed: _noop,
          ),
          appliedFilters: [
            for (final city in ['Riyadh', 'Jeddah', 'Dammam'])
              SDGAAppliedFilter(label: Text(city), onDeleted: _noop),
          ],
        ),
      ),
    (
      'SDGAFilterButton disabled',
      () => const SDGAFilterButton(label: Text('Filter'), onPressed: null),
    ),
  ];
}

List<_Entry> _navigation() => [
  (
    'SDGAAppBar full',
    () => SizedBox(
      height: 200,
      child: SDGAAppBar(
        leading: const SDGAAppBarAction.icon(icon: _icon, onPressed: _noop),
        title: const Text('Title'),
        subtitle: const Text('Subtitle'),
        actions: const [
          SDGAAppBarAction.icon(
            icon: _icon,
            tooltip: 'Search',
            onPressed: _noop,
          ),
          SDGAAppBarAction(onPressed: _noop, child: Text('Skip')),
        ],
      ),
    ),
  ),
  (
    'SDGAAppBar subtitle only',
    () => SizedBox(
      height: 100,
      child: SDGAAppBar(subtitle: const Text('Promoted')),
    ),
  ),
  (
    'SDGAAppBar.main with tabs',
    () => SizedBox(
      height: 200,
      child: SDGAAppBar.main(
        title: const Text('Main'),
        actions: const [SDGAAppBarAction.icon(icon: _icon, onPressed: _noop)],
        bottom: SDGATabBar(
          controller: _tabController(2),
          tabs: const [
            SDGATab(text: 'A'),
            SDGATab(text: 'B'),
          ],
        ),
      ),
    ),
  ),
  for (final onColor in [true, false])
    for (final overlay in [true, false])
      (
        'SDGADrawer onColor=$onColor overlay=$overlay',
        () => SizedBox(
          height: 700,
          child: SDGADrawer(
            onColor: onColor,
            overlay: overlay,
            header: SDGADrawerHeader(
              onColor: onColor,
              leading: const SDGAAvatar.initials(
                initials: 'OG',
                size: SDGAAvatarSizes.small,
              ),
              title: const Text('User'),
              description: const Text('user@example.com'),
              trailing: const SDGATag.status(label: Text('Active')),
              onClosePressed: (_) {},
            ),
            items: [
              const SDGADrawerItem(label: 'Disabled', leading: _icon),
              SDGADrawerItem(
                label: 'Home',
                leading: _icon,
                selected: true,
                onTap: _noop,
                trailing: const SDGABadge(count: 2),
              ),
              const SDGADrawerItem.divider(),
              SDGADrawerItem.expandable(
                label: 'Services',
                leading: _icon,
                items: [
                  SDGADrawerSubItem(
                    label: 'Requests',
                    selected: true,
                    onTap: _noop,
                  ),
                  const SDGADrawerSubItem(label: 'Payments'),
                ],
              ),
              const SDGADrawerItem.expandable(
                label: 'Closed',
                enabled: false,
                items: [SDGADrawerSubItem(label: 'x')],
              ),
            ],
          ),
        ),
      ),
  for (final onColor in [true, false])
    (
      'SDGANavigationBar onColor=$onColor',
      () => SDGANavigationBar(
        onColor: onColor,
        items: [
          SDGANavigationBarItem(
            title: const Text('Home'),
            icon: _icon,
            selected: true,
            onPressed: _noop,
          ),
          SDGANavigationBarItem(
            title: const Text('Inbox'),
            icon: _icon,
            badge: const SDGABadge(count: 3),
            onPressed: _noop,
          ),
          const SDGANavigationBarItem(title: Text('Disabled'), icon: _icon),
        ],
      ),
    ),
  for (final size in SDGAWidgetSize.values)
    for (final dir in Axis.values)
      (
        'SDGATabBar ${size.name} ${dir.name}',
        () => SDGATabBar(
          controller: _tabController(8, initialIndex: 5),
          size: size,
          direction: dir,
          showBottomDivider: dir == Axis.horizontal,
          tabs: [
            const SDGATab(text: 'Icon', icon: _icon),
            const SDGATab(child: Text('Child')),
            const SDGATab(text: 'Disabled', enabled: false),
            for (var i = 3; i < 8; i++) SDGATab(text: 'Tab number $i'),
          ],
        ),
      ),
  for (final style in SDGAStepperStyle.values)
    for (final dir in Axis.values)
      for (final current in [0, 2, 4])
        (
          'SDGAStepper ${style.name} ${dir.name} current=$current',
          () => SingleChildScrollView(
            scrollDirection: dir == Axis.horizontal
                ? Axis.horizontal
                : Axis.vertical,
            child: SDGAStepper(
              style: style,
              direction: dir,
              currentStepIndex: current,
              selectedStepIndex: current == 2 ? 1 : null,
              onStepSelected: _noop1,
              steps: [
                SDGAStep(title: 'Details', description: 'Basic info'),
                SDGAStep(title: 'Documents'),
                SDGAStep(description: 'Only description'),
                SDGAStep(),
              ],
            ),
          ),
        ),
  for (final style in SDGAWidgetStyle.values)
    for (final size in SDGARadialStepperSize.values)
      (
        'SDGARadialStepper ${style.name} ${size.name}',
        () => SDGARadialStepper(
          currentStepIndex: 1,
          stepCount: 4,
          size: size,
          style: style,
          title: const Text('Payment details'),
          description: const Text('Enter your card details'),
          previousStep: const Text('Previous: Address'),
          nextStep: const Text('Next: Review'),
        ),
      ),
  for (final current in [0, 3])
    (
      'SDGARadialStepper ring only step ${current + 1}',
      () => SDGARadialStepper(currentStepIndex: current, stepCount: 4),
    ),
  (
    'SDGAMenu closed anchor',
    () => SDGAMenu(
      buildItems: (c, _) => [
        SDGAMenuItem(label: const Text('Item'), onTap: _noop),
      ],
      builder: (c, controller, _) => SDGAButton.icon(
        onPressed: controller.toggle,
        icon: const Icon(SDGAIconsStroke.moreHorizontalCircle01),
      ),
    ),
  ),
  for (final inverted in [true, false])
    for (final pos in SDGATooltipPosition.values)
      (
        'SDGATooltip inverted=$inverted ${pos.name}',
        () => SDGATooltip(
          inverted: inverted,
          preferredPosition: pos,
          title: const Text('Title'),
          icon: const SDGAFeedbackIcon(
            type: SDGAFeedbackIconType.info,
            color: SDGAWidgetColor.info,
          ),
          semanticMessage: 'Tooltip',
          body: const Text('Body'),
          child: _icon,
        ),
      ),
];

List<_Entry> _overlays() => [
  for (final t in SDGAAlertType.values)
    for (final colored in [true, false])
      (
        'SDGAInlineAlert ${t.name} colored=$colored',
        () => SDGAInlineAlert(
          type: t,
          coloredBackground: colored,
          icon: _icon,
          title: const Text('Title'),
          helperText: const Text('Helper text'),
          onDismissPressed: _noop,
          actions: [
            SDGAButton(
              style: SDGAButtonStyle.subtle,
              size: SDGAWidgetSize.small,
              onPressed: _noop,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
  (
    'SDGAInlineAlert minimal',
    () => const SDGAInlineAlert(icon: _icon, title: Text('Title')),
  ),
  for (final c in [false, true])
    (
      'SDGANotificationToast compact=$c',
      () => SDGANotificationToast(
        compact: c,
        icon: _icon,
        title: const Text('Saved'),
        helperText: const Text('Helper'),
        onDismissPressed: _noop,
        actions: [
          SDGAButton(
            style: SDGAButtonStyle.secondary,
            size: SDGAWidgetSize.medium,
            onPressed: _noop,
            child: const Text('Undo'),
          ),
          SDGAButton(
            style: SDGAButtonStyle.secondary,
            size: SDGAWidgetSize.medium,
            onPressed: _noop,
            child: const Text('Redo'),
          ),
        ],
      ),
    ),
  for (final t in SDGAAlertType.values)
    (
      'SDGANotificationToast ${t.name}',
      () => SDGANotificationToast(
        type: t,
        icon: _icon,
        title: const Text('Saved'),
        helperText: const Text('Helper'),
        onDismissPressed: _noop,
        actions: [
          SDGAButton(
            size: SDGAWidgetSize.small,
            onPressed: _noop,
            child: const Text('Undo'),
          ),
        ],
      ),
    ),
  // Dialog widgets inline (they are also opened as routes below).
  (
    'SDGAAlertDialog inline',
    () => SDGAAlertDialog(
      icon: const SDGAFeaturedIcon(
        icon: _icon,
        size: SDGAFeaturedIconSizes.small,
      ),
      title: const Text('Delete?'),
      content: const Text('Cannot be undone'),
      centerTitle: true,
      actions: [SDGAButton(onPressed: _noop, child: const Text('Delete'))],
    ),
  ),
  (
    'SDGAContentDialog inline',
    () => SDGAContentDialog(
      title: const Text('Terms'),
      showCloseButton: true,
      actions: Row(
        children: [SDGAButton(onPressed: _noop, child: const Text('OK'))],
      ),
      child: const Text('Terms text'),
    ),
  ),
  (
    'SDGASimpleDialog inline',
    () => const SDGASimpleDialog(
      title: Text('Pick'),
      children: [
        SDGASimpleDialogOption(onPressed: _noop, child: Text('A')),
        SDGASimpleDialogOption(child: Text('B')),
      ],
    ),
  ),
  ('SDGADialog inline', () => const SDGADialog(child: Text('Custom'))),
  for (final dir in Axis.values)
    (
      'SDGAModal inline ${dir.name}',
      () => SDGAModal(
        title: const Text('Modal'),
        showCloseButton: false,
        actionsDirection: dir,
        headerLeadingAction: SDGAButton(
          style: SDGAButtonStyle.subtle,
          size: SDGAWidgetSize.small,
          onPressed: _noop,
          child: const Text('Back'),
        ),
        actions: [
          SDGAButton(onPressed: _noop, child: const Text('Apply')),
          SDGAButton(
            style: SDGAButtonStyle.secondaryOutline,
            onPressed: _noop,
            child: const Text('Cancel'),
          ),
        ],
        child: const Text('Modal body'),
      ),
    ),
  (
    'SDGAModal inline pinned actions',
    () => SDGAModal(
      title: const Text('Modal'),
      showCloseButton: false,
      pinActions: true,
      actions: [SDGAButton(onPressed: _noop, child: const Text('Apply'))],
      child: const Text('Modal body'),
    ),
  ),
];

List<_Entry> _dates() {
  final hFirst = HijriDateTime.fromHijri(1440, 1, 1);
  final hLast = HijriDateTime.fromHijri(1450, 12, 1);
  final hInit = HijriDateTime.fromHijri(1446, 8, 15);
  return [
    for (final mode in DatePickerMode.values) ...[
      (
        'SDGACalendarDatePicker ${mode.name}',
        () => SizedBox(
          height: 400,
          child: SDGACalendarDatePicker(
            initialDate: DateTime(2025, 1, 15),
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
            currentDate: DateTime(2025, 1, 10),
            initialCalendarMode: mode,
            selectableDayPredicate: (d) => d.weekday != DateTime.friday,
            onDateChanged: _noop1,
          ),
        ),
      ),
      (
        'SDGACalendarDatePicker.hijri ${mode.name}',
        () => SizedBox(
          height: 400,
          child: SDGACalendarDatePicker.hijri(
            initialDate: hInit,
            firstDate: hFirst,
            lastDate: hLast,
            initialCalendarMode: mode,
            useArabicNumerals: mode == DatePickerMode.day,
            onDateChanged: _noop1,
          ),
        ),
      ),
    ],
    (
      'SDGACalendarDatePicker ar delegate',
      () => SizedBox(
        height: 400,
        child: SDGACalendarDatePicker(
          initialDate: hInit,
          firstDate: hFirst,
          lastDate: hLast,
          calendarDelegate: const HijriCalendarDelegate(locale: 'ar'),
          onDateChanged: _noop1,
        ),
      ),
    ),
    (
      'SDGAYearPicker',
      () => SizedBox(
        height: 300,
        child: SDGAYearPicker(
          firstDate: DateTime(2000),
          lastDate: DateTime(2040),
          selectedDate: DateTime(2025),
          onChanged: _noop1,
        ),
      ),
    ),
    (
      'SDGAYearPicker hijri',
      () => SizedBox(
        height: 300,
        child: SDGAYearPicker(
          firstDate: hFirst,
          lastDate: hLast,
          selectedDate: hInit,
          calendarDelegate: const HijriCalendarDelegate(),
          onChanged: _noop1,
        ),
      ),
    ),
    (
      'SDGAInputDatePickerFormField',
      () => Form(
        child: SDGAInputDatePickerFormField(
          initialDate: DateTime(2025, 1, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
      ),
    ),
    (
      'SDGAInputDatePickerFormField hijri',
      () => Form(
        child: SDGAInputDatePickerFormField(
          initialDate: hInit,
          firstDate: hFirst,
          lastDate: hLast,
          calendarDelegate: const HijriCalendarDelegate(),
        ),
      ),
    ),
    (
      'SDGADatePickerFormField',
      () => Form(
        child: SDGADatePickerFormField(
          initialDate: DateTime(2025, 1, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          decoration: const SDGAInputDecoration(labelText: 'Date'),
        ),
      ),
    ),
    (
      'SDGADatePickerFormField empty disabled',
      () => Form(
        child: SDGADatePickerFormField(
          enabled: false,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
      ),
    ),
    (
      'SDGADatePickerFormField.hijri',
      () => Form(
        child: SDGADatePickerFormField.hijri(
          initialDate: hInit,
          firstDate: hFirst,
          lastDate: hLast,
          useArabicNumerals: true,
          forceErrorText: 'Error',
        ),
      ),
    ),
    (
      'SDGADatePickerDialog inline',
      () => SDGADatePickerDialog(
        initialDate: DateTime(2025, 1, 15),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
    ),
    (
      'SDGADatePickerDialog inline input hijri',
      () => SDGADatePickerDialog(
        initialDate: hInit,
        firstDate: hFirst,
        lastDate: hLast,
        initialEntryMode: DatePickerEntryMode.input,
        calendarDelegate: const HijriCalendarDelegate(),
      ),
    ),
    (
      'SDGADateRangePickerDialog inline',
      () => SDGADateRangePickerDialog(
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        currentDate: DateTime(2025, 1, 10),
        initialDateRange: DateTimeRange(
          start: DateTime(2025, 1, 5),
          end: DateTime(2025, 1, 9),
        ),
      ),
    ),
    for (final mode in CupertinoDatePickerMode.values)
      (
        'SDGACupertinoDatePicker ${mode.name}',
        () => SizedBox(
          height: 216,
          child: SDGACupertinoDatePicker(
            mode: mode,
            initialDateTime: DateTime(2025, 1, 15, 10, 30),
            onDateTimeChanged: _noop1,
          ),
        ),
      ),
    for (final mode in CupertinoTimerPickerMode.values)
      (
        'SDGACupertinoTimerPicker ${mode.name}',
        () => SizedBox(
          height: 216,
          child: SDGACupertinoTimerPicker(
            mode: mode,
            initialTimerDuration: const Duration(minutes: 5),
            onTimerDurationChanged: _noop1,
          ),
        ),
      ),
    (
      'SDGACupertinoPicker',
      () => SizedBox(
        height: 216,
        child: SDGACupertinoPicker(
          itemExtent: 32,
          looping: true,
          onSelectedItemChanged: _noop1,
          children: [for (var i = 0; i < 10; i++) Text('Item $i')],
        ),
      ),
    ),
    (
      'SDGACupertinoPicker.builder',
      () => SizedBox(
        height: 216,
        child: SDGACupertinoPicker.builder(
          itemExtent: 32,
          childCount: 20,
          onSelectedItemChanged: _noop1,
          itemBuilder: (c, i) => Text('Item $i'),
        ),
      ),
    ),
  ];
}

final Map<String, List<_Entry> Function()> _areas = {
  'buttons': _buttons,
  'display': _display,
  'containers': _containers,
  'forms': _forms,
  'navigation': _navigation,
  'overlays': _overlays,
  'dates': _dates,
};

Future<void> _pumpEntry(
  WidgetTester tester,
  Widget child,
  SDGATestConfig c,
  Size size,
) async {
  await pumpSDGA(
    tester,
    SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
    brightness: c.brightness,
    textDirection: c.textDirection,
    surfaceSize: size,
  );
  // Let entry animations run; spinners animate forever so no pumpAndSettle.
  await tester.pump(const Duration(milliseconds: 400));
  expect(tester.takeException(), isNull);
}

void main() {
  group('gallery', () {
    for (final MapEntry(key: area, value: entries) in _areas.entries) {
      group(area, () {
        for (final (name, build) in entries()) {
          for (final c in SDGATestConfig.all) {
            testWidgets('$name [$c]', (tester) async {
              await _pumpEntry(tester, build(), c, _phone);
            });
          }
          testWidgets('$name [light/ltr desktop]', (tester) async {
            await _pumpEntry(
              tester,
              build(),
              SDGATestConfig.all.first,
              _desktop,
            );
          });
        }
      });
    }

    // Full-page shells: scaffold + app bar + drawer + navigation bar.
    for (final c in SDGATestConfig.all) {
      testWidgets('SDGAScaffold app shell [$c]', (tester) async {
        await pumpSDGA(
          tester,
          SDGAScaffold(
            appBar: SDGAAppBar(title: const Text('Home')),
            drawer: SDGADrawer(
              items: [SDGADrawerItem(label: 'Home', onTap: _noop)],
            ),
            endDrawer: SDGADrawer(
              items: [SDGADrawerItem(label: 'End', onTap: _noop)],
            ),
            floatingActionButton: SDGAButton.fab(icon: _icon, onPressed: _noop),
            bottomNavigationBar: SDGANavigationBar(
              items: [
                SDGANavigationBarItem(
                  title: const Text('A'),
                  icon: _icon,
                  selected: true,
                  onPressed: _noop,
                ),
                SDGANavigationBarItem(
                  title: const Text('B'),
                  icon: _icon,
                  onPressed: _noop,
                ),
              ],
            ),
            body: const Center(child: Text('Body')),
          ),
          scaffold: false,
          brightness: c.brightness,
          textDirection: c.textDirection,
          surfaceSize: _phone,
        );
        final ScaffoldState scaffold = tester.state(find.byType(Scaffold));
        scaffold.openDrawer();
        await tester.pumpAndSettle();
        expect(find.text('Home'), findsWidgets);
        scaffold.closeDrawer();
        await tester.pumpAndSettle();
        scaffold.openEndDrawer();
        await tester.pumpAndSettle();
        expect(find.text('End'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('interactions', () {
    for (final c in SDGATestConfig.all) {
      Future<void> pump(WidgetTester tester, Widget child) => pumpSDGA(
        tester,
        child,
        brightness: c.brightness,
        textDirection: c.textDirection,
        surfaceSize: _phone,
      );

      testWidgets('tap SDGAButton [$c]', (tester) async {
        var taps = 0;
        await pump(
          tester,
          Center(
            child: SDGAButton(
              onPressed: () => taps++,
              child: const Text('Tap'),
            ),
          ),
        );
        await tester.tap(find.text('Tap'));
        await tester.pump();
        expect(taps, 1);
      });

      testWidgets('disabled SDGAButton ignores taps [$c]', (tester) async {
        await pump(tester, const Center(child: SDGAButton(child: Text('Tap'))));
        await tester.tap(find.text('Tap'), warnIfMissed: false);
        await tester.pump();
        expect(tester.takeException(), isNull);
      });

      testWidgets('toggle SDGACheckbox.layout, SDGASwitch, SDGARadio [$c]', (
        tester,
      ) async {
        bool? checked = false;
        var on = false;
        int? radio;
        await pump(
          tester,
          StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                SDGACheckbox.layout(
                  value: checked,
                  labelText: 'Check',
                  onChanged: (v) => setState(() => checked = v),
                ),
                SDGASwitch(value: on, onChanged: (v) => setState(() => on = v)),
                RadioGroup<int>(
                  groupValue: radio,
                  onChanged: (v) => setState(() => radio = v),
                  child: const SDGARadio<int>(value: 1),
                ),
              ],
            ),
          ),
        );
        await tester.tap(find.text('Check'));
        await tester.tap(find.byType(SDGASwitch));
        await tester.tap(find.byType(SDGARadio<int>));
        await tester.pumpAndSettle();
        expect(checked, isTrue);
        expect(on, isTrue);
        expect(radio, 1);
      });

      testWidgets('select in SDGADropdownInput [$c]', (tester) async {
        String? picked;
        await pump(
          tester,
          SDGADropdownInput<String>(
            hintText: 'Select',
            items: const [
              SDGADropdownItem(value: 'a', label: 'Alpha'),
              SDGADropdownItem(value: 'b', label: 'Beta'),
            ],
            onSelected: (v) => picked = v,
          ),
        );
        await tester.tap(find.text('Select'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Beta').last);
        await tester.pumpAndSettle();
        expect(picked, 'b');
      });

      testWidgets('type in SDGATextField [$c]', (tester) async {
        String? text;
        await pump(
          tester,
          SDGATextField(
            onChanged: (v) => text = v,
            decoration: const SDGAInputDecoration(labelText: 'L'),
          ),
        );
        await tester.enterText(find.byType(EditableText), 'hello');
        expect(text, 'hello');
      });

      testWidgets('showSDGADialog returns the popped value [$c]', (
        tester,
      ) async {
        await pump(tester, const SizedBox());
        final ctx = scaffoldContext(tester);
        final result = showSDGADialog<bool>(
          context: ctx,
          builder: (dCtx) => SDGAAlertDialog(
            title: const Text('Delete?'),
            content: const Text('Sure?'),
            actions: [
              SDGAButton(
                onPressed: () => Navigator.pop(dCtx, true),
                child: const Text('Yes'),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Delete?'), findsOneWidget);
        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();
        expect(await result, isTrue);
        expect(find.text('Delete?'), findsNothing);
      });

      testWidgets('showSDGADialog with every dialog type [$c]', (tester) async {
        await pump(tester, const SizedBox());
        final ctx = scaffoldContext(tester);
        for (final dialog in <Widget>[
          const SDGAAlertDialog(
            title: Text('Alert'),
            scrollable: true,
            content: Text('C'),
          ),
          const SDGAContentDialog(
            title: Text('Content'),
            showCloseButton: true,
            child: Text('C'),
          ),
          const SDGASimpleDialog(
            title: Text('Simple'),
            children: [SDGASimpleDialogOption(child: Text('O'))],
          ),
          const SDGADialog(child: Text('Plain')),
        ]) {
          showSDGADialog<void>(context: ctx, builder: (_) => dialog);
          await tester.pumpAndSettle();
          expect(find.byWidget(dialog), findsOneWidget);
          Navigator.of(ctx).pop();
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('showSDGAModal opens and closes [$c]', (tester) async {
        await pump(tester, const SizedBox());
        final ctx = scaffoldContext(tester);
        final result = showSDGAModal<String>(
          context: ctx,
          builder: (mCtx, controller) => SingleChildScrollView(
            controller: controller,
            physics: const ClampingScrollPhysics(),
            child: SDGAModal(
              title: const Text('Filters'),
              actions: [
                SDGAButton(
                  onPressed: () => Navigator.pop(mCtx, 'apply'),
                  child: const Text('Apply'),
                ),
              ],
              child: const Text('Modal content'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Modal content'), findsOneWidget);
        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();
        expect(await result, 'apply');
      });

      testWidgets('showSDGADatePicker (Gregorian) picks a day [$c]', (
        tester,
      ) async {
        await pump(tester, const SizedBox());
        final ctx = scaffoldContext(tester);
        final result = showSDGADatePicker(
          context: ctx,
          initialDate: DateTime(2025, 1, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        await tester.pumpAndSettle();
        final loc = MaterialLocalizations.of(
          tester.element(find.byType(SDGADatePickerDialog)),
        );
        await tester.tap(find.text(loc.formatDecimal(20)));
        await tester.pump();
        await tester.tap(find.text(loc.okButtonLabel));
        await tester.pumpAndSettle();
        expect(await result, DateTime(2025, 1, 20));
      });

      testWidgets('showSDGADatePicker (Hijri) picks a day [$c]', (
        tester,
      ) async {
        await pump(tester, const SizedBox());
        final ctx = scaffoldContext(tester);
        final result = showSDGADatePicker(
          context: ctx,
          initialDate: HijriDateTime.fromHijri(1446, 8, 15),
          firstDate: HijriDateTime.fromHijri(1440, 1, 1),
          lastDate: HijriDateTime.fromHijri(1450, 12, 1),
          calendarDelegate: HijriCalendarDelegate(
            locale: c.textDirection == TextDirection.rtl ? 'ar' : 'en',
          ),
        );
        await tester.pumpAndSettle();
        final loc = MaterialLocalizations.of(
          tester.element(find.byType(SDGADatePickerDialog)),
        );
        await tester.tap(find.text('20'));
        await tester.pump();
        await tester.tap(find.text(loc.okButtonLabel));
        await tester.pumpAndSettle();
        final picked = await result;
        expect(picked, isA<HijriDateTime>());
        final h = picked! as HijriDateTime;
        expect((h.hYear, h.hMonth, h.hDay), (1446, 8, 20));
      });

      testWidgets('showSDGADatePicker input mode (Gregorian) [$c]', (
        tester,
      ) async {
        await pump(tester, const SizedBox());
        final ctx = scaffoldContext(tester);
        final result = showSDGADatePicker(
          context: ctx,
          initialDate: DateTime(2025, 1, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          initialEntryMode: DatePickerEntryMode.input,
        );
        await tester.pumpAndSettle();
        final loc = MaterialLocalizations.of(
          tester.element(find.byType(SDGADatePickerDialog)),
        );
        await tester.tap(find.text(loc.okButtonLabel));
        await tester.pumpAndSettle();
        expect(await result, DateTime(2025, 1, 15));
      });

      testWidgets(
        'showSDGADateRangePicker (Gregorian and Hijri) open and cancel [$c]',
        (tester) async {
          await pump(tester, const SizedBox());
          final ctx = scaffoldContext(tester);
          for (final hijri in [false, true]) {
            final result = showSDGADateRangePicker(
              context: ctx,
              firstDate: hijri
                  ? HijriDateTime.fromHijri(1445, 1, 1)
                  : DateTime(2024),
              lastDate: hijri
                  ? HijriDateTime.fromHijri(1447, 12, 1)
                  : DateTime(2026),
              initialDateRange: hijri
                  ? DateTimeRange<HijriDateTime>(
                      start: HijriDateTime.fromHijri(1446, 9, 1),
                      end: HijriDateTime.fromHijri(1446, 9, 10),
                    )
                  : DateTimeRange(
                      start: DateTime(2025, 3, 1),
                      end: DateTime(2025, 3, 10),
                    ),
              calendarDelegate: hijri
                  ? const HijriCalendarDelegate()
                  : const GregorianCalendarDelegate(),
            );
            await tester.pumpAndSettle();
            expect(find.byType(SDGADateRangePickerDialog), findsOneWidget);
            Navigator.of(tester.element(find.byType(SDGADateRangePickerDialog)))
                .pop();
            await tester.pumpAndSettle();
            expect(await result, isNull);
          }
        },
      );

      testWidgets('open SDGAMenu and pick an item [$c]', (tester) async {
        String? picked;
        await pump(
          tester,
          Center(
            child: SDGAMenu(
              buildItems: (context, controller) => [
                const SDGAMenuItem.groupTitle(Text('GROUP')),
                SDGAMenuItem(
                  leading: const Icon(SDGAIconsStroke.edit02),
                  label: const Text('Rename'),
                  onTap: () {
                    picked = 'rename';
                    controller.close();
                  },
                ),
                const SDGAMenuItem.divider(),
                const SDGAMenuItem(label: Text('Disabled')),
              ],
              builder: (context, controller, _) => SDGAButton(
                onPressed: controller.toggle,
                child: const Text('Open'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(find.text('GROUP'), findsOneWidget);
        await tester.tap(find.text('Rename'));
        await tester.pumpAndSettle();
        expect(picked, 'rename');
        expect(find.text('Rename'), findsNothing);
      });

      testWidgets('expand SDGAAccordionList and SDGACard.expandable [$c]', (
        tester,
      ) async {
        var expanded = false;
        await pump(
          tester,
          SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  const SDGAAccordionList<int>(
                    children: [
                      SDGAAccordion(
                        value: 1,
                        title: Text('Acc 1'),
                        body: Text('Body 1'),
                      ),
                      SDGAAccordion(
                        value: 2,
                        title: Text('Acc 2'),
                        body: Text('Body 2'),
                      ),
                    ],
                  ),
                  SDGACard.expandable(
                    title: const Text('Card'),
                    isExpanded: expanded,
                    onExpandedChanged: (v) => setState(() => expanded = v),
                    expandedChild: const Text('More'),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.tap(find.text('Acc 2'));
        await tester.pumpAndSettle();
        // A card with a title and no actions is toggled by the card itself.
        await tester.tap(find.text('Card'));
        await tester.pumpAndSettle();
        expect(expanded, isTrue);
        expect(tester.takeException(), isNull);
      });

      testWidgets('tap tabs, pagination, content switcher, stepper [$c]', (
        tester,
      ) async {
        int? page, step;
        String? segment;
        final tabs = _tabController(3);
        await pump(
          tester,
          Column(
            children: [
              SDGATabBar(
                controller: tabs,
                tabs: const [
                  SDGATab(text: 'T0'),
                  SDGATab(text: 'T1'),
                  SDGATab(text: 'T2'),
                ],
              ),
              SDGAPagination(
                currentPage: 1,
                totalPageCount: 5,
                onPageChange: (p) => page = p,
              ),
              SDGAContentSwitcher<String>(
                items: const ['a', 'b'],
                selectedItem: 'a',
                getText: (s) => s.toUpperCase(),
                onChanged: (s) => segment = s,
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SDGAStepper(
                  currentStepIndex: 2,
                  onStepSelected: (i) => step = i,
                  steps: [
                    SDGAStep(title: 'S0'),
                    SDGAStep(title: 'S1'),
                    SDGAStep(title: 'S2'),
                  ],
                ),
              ),
            ],
          ),
        );
        await tester.tap(find.text('T2'));
        await tester.tap(find.text('3'));
        await tester.tap(find.text('B'));
        await tester.tap(find.text('S0'));
        await tester.pumpAndSettle();
        expect(tabs.index, 2);
        expect(page, 3);
        expect(segment, 'b');
        expect(step, 0);
      });
    }
  });
}
