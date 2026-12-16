import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// From this width, a page shows its properties in a side panel; below it,
/// in a bottom sheet opened from a button under the preview.
const double kPropertiesPanelBreakpoint = 720;

/// The width of the properties side panel.
const double kPropertiesPanelWidth = 320;

/// The catalog entry the current page belongs to, set by [HomePage].
///
/// [BaseComponentsPage] shows the entry's description above the preview.
class CatalogEntryScope extends InheritedWidget {
  const CatalogEntryScope({
    super.key,
    required this.entry,
    required super.child,
  });

  final CatalogEntry entry;

  static CatalogEntry? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CatalogEntryScope>()?.entry;

  @override
  bool updateShouldNotify(CatalogEntryScope oldWidget) =>
      entry != oldWidget.entry;
}

/// A demo page: a live preview of a component and a panel of properties that
/// change it.
///
/// Subclasses override [BaseComponentsPageState.buildContent] (the preview)
/// and [BaseComponentsPageState.buildProperties] (the controls).
class BaseComponentsPage extends StatefulWidget {
  const BaseComponentsPage({super.key});

  @override
  State<BaseComponentsPage> createState() => BaseComponentsPageState();
}

class BaseComponentsPageState<T extends BaseComponentsPage> extends State<T> {
  /// Give it to the previewed component so [buildFocusProperty] can focus it.
  final FocusNode focusNode = FocusNode();

  /// Bumped on every [setState], so the properties sheet (a separate route)
  /// rebuilds along with the page.
  final ValueNotifier<int> _revision = ValueNotifier<int>(0);

  bool _sheetOpen = false;

  /// The app's strings.
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  /// The controls shown in the properties panel or sheet.
  List<Widget> buildProperties() => const [];

  /// The previewed component(s).
  Widget buildContent() => throw UnimplementedError('buildContent');

  /// The background of the preview stage, e.g. for on-color styles.
  Color? get backgroundColor => null;

  /// Replaces the preview's subtree when it changes, e.g. to reset state when
  /// switching between very different variants.
  Key? get contentKey => null;

  /// Whether the preview is centred in the remaining height (true) or laid
  /// out at its natural height and scrolls (false). Use false when the
  /// content can be taller than the pane.
  ///
  /// With true, the stage is sized from the content's intrinsic height, which
  /// some widgets underestimate (e.g. text under a `ConstrainedBox` with a
  /// `maxWidth` is measured at the full width). Use false for such content
  /// too.
  bool get wrapWithFill => true;

  /// Whether the page has no properties at all (no panel, no button).
  bool get noProperties => false;

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _revision.value++;
  }

  @override
  void dispose() {
    focusNode.dispose();
    _revision.dispose();
    super.dispose();
  }

  void focus() {
    if (_sheetOpen) Navigator.of(context).pop();
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final Widget preview = _buildPreview(context);
        if (noProperties) return preview;
        if (constraints.maxWidth >= kPropertiesPanelBreakpoint) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: preview),
              _PropertiesPanel(children: buildProperties()),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: preview),
            _PropertiesBar(onPressed: _openPropertiesSheet),
          ],
        );
      },
    );
  }

  Widget _buildPreview(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    final entry = CatalogEntryScope.maybeOf(context);
    final Widget stage = Container(
      margin: const EdgeInsetsDirectional.fromSTEB(
        SDGANumbers.spacingLG,
        0,
        SDGANumbers.spacingLG,
        SDGANumbers.spacingLG,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.backgrounds.white,
        borderRadius: BorderRadius.circular(SDGANumbers.radiusLarge),
        border: Border.all(color: colors.borders.neutralSecondary),
      ),
      child: Center(key: contentKey, child: buildContent()),
    );
    return ColoredBox(
      color: colors.backgrounds.body,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(SDGANumbers.spacingLG),
            sliver: SliverToBoxAdapter(
              child: entry == null
                  ? const SizedBox.shrink()
                  : Text(
                      entry.description(l10n),
                      style: SDGATextStyles.textSmallRegular.copyWith(
                        color: colors.texts.secondaryParagraph,
                      ),
                    ),
            ),
          ),
          if (wrapWithFill)
            SliverFillRemaining(hasScrollBody: false, child: stage)
          else
            SliverToBoxAdapter(child: stage),
        ],
      ),
    );
  }

  Future<void> _openPropertiesSheet() async {
    _sheetOpen = true;
    await showSDGAModal<void>(
      context: context,
      builder: (context, controller) => SingleChildScrollView(
        controller: controller,
        child: SDGAModal(
          title: Text(l10n.propertiesTitle),
          padChildHorizontally: false,
          child: ValueListenableBuilder<int>(
            valueListenable: _revision,
            builder: (context, _, _) => _propertiesColumn(buildProperties()),
          ),
        ),
      ),
    );
    _sheetOpen = false;
  }

  // ------------------------------------------------------------ properties

  /// A choice between [values], shown as a row of chips.
  ///
  /// The chip whose [getText] equals [value] is selected.
  Widget buildSelectionProperty<K>({
    required String title,
    required String value,
    required List<K> values,
    required String Function(K item) getText,
    required void Function(K item) onSelected,
  }) {
    return PropertyGroup(
      title: title,
      child: Wrap(
        spacing: SDGANumbers.spacingSM,
        runSpacing: SDGANumbers.spacingSM,
        children: [
          for (final item in values)
            SDGAChip(
              size: SDGAWidgetSize.small,
              label: Text(getText(item)),
              selected: getText(item) == value,
              onSelected: (_) => onSelected(item),
            ),
        ],
      ),
    );
  }

  /// An on/off property.
  Widget buildSwitchProperty({
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SDGANumbers.spacingSM),
      child: SDGASwitchListTile(
        value: value,
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle),
        onChanged: onChanged,
      ),
    );
  }

  /// A numeric property, shown as a slider with its value.
  Widget buildSliderProperty({
    required String title,
    required double value,
    required ValueChanged<double> onChanged,
    double min = 0,
    double max = 1,
    int? divisions,
    String Function(double value)? format,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SDGANumbers.spacingLG,
        vertical: SDGANumbers.spacingSM,
      ),
      child: SDGASlider(
        labelText: title,
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        valueFormatter: format,
        onChanged: onChanged,
      ),
    );
  }

  /// A heading that groups the properties below it.
  Widget buildPropertySection(String title) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        SDGANumbers.spacingLG,
        SDGANumbers.spacingXL,
        SDGANumbers.spacingLG,
        SDGANumbers.spacingXS,
      ),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: SDGATextStyles.textSmallSemiBold.copyWith(
            color: SDGAColorScheme.of(context).texts.primaryParagraph,
          ),
        ),
      ),
    );
  }

  /// A property that moves the keyboard focus to the previewed component
  /// (give it [focusNode]).
  Widget buildFocusProperty() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SDGANumbers.spacingSM),
      child: SDGAListTile(
        leading: const Icon(SDGAIconsStroke.cursorPointer01),
        title: Text(l10n.propRequestFocus),
        onTap: focus,
      ),
    );
  }

  /// A short, secondary note shown next to a demo, e.g. keyboard usage.
  Widget buildHintText(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: SDGATextStyles.textSmallRegular.copyWith(
        color: SDGAColorScheme.of(context).texts.secondaryParagraph,
      ),
    );
  }

  /// Shows [child] in a fixed [direction], whatever the app's language, with
  /// a caption that says so.
  ///
  /// Use it only where a demo is about direction on purpose (e.g. comparing
  /// an LTR and an RTL field); everything else follows the app's language.
  Widget buildDirectionalDemo({
    required TextDirection direction,
    required Widget child,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          direction == TextDirection.ltr
              ? l10n.directionLtrLabel
              : l10n.directionRtlLabel,
          style: SDGATextStyles.textExtraSmallMedium.copyWith(
            color: SDGAColorScheme.of(context).texts.secondaryParagraph,
          ),
        ),
        const SizedBox(height: SDGANumbers.spacingXS),
        Directionality(textDirection: direction, child: child),
      ],
    );
  }
}

Widget _propertiesColumn(List<Widget> children) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (children.isEmpty)
        Builder(
          builder: (context) => Padding(
            padding: const EdgeInsets.all(SDGANumbers.spacingLG),
            child: Text(
              AppLocalizations.of(context)!.propertiesNone,
              style: SDGATextStyles.textSmallRegular.copyWith(
                color: SDGAColorScheme.of(context).texts.secondaryParagraph,
              ),
            ),
          ),
        ),
      ...children,
      const SizedBox(height: SDGANumbers.spacingXL),
    ],
  );
}

/// A titled property whose control is [child], e.g. a row of chips.
class PropertyGroup extends StatelessWidget {
  const PropertyGroup({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SDGANumbers.spacingLG,
        vertical: SDGANumbers.spacingSM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: SDGATextStyles.textSmallMedium.copyWith(
              color: SDGAColorScheme.of(context).texts.defaultColor,
            ),
          ),
          const SizedBox(height: SDGANumbers.spacingSM),
          Align(alignment: AlignmentDirectional.centerStart, child: child),
        ],
      ),
    );
  }
}

class _PropertiesPanel extends StatelessWidget {
  const _PropertiesPanel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    return Container(
      width: kPropertiesPanelWidth,
      decoration: BoxDecoration(
        color: colors.backgrounds.white,
        border: BorderDirectional(
          start: BorderSide(color: colors.borders.neutralSecondary),
        ),
      ),
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              SDGANumbers.spacingLG,
              SDGANumbers.spacingLG,
              SDGANumbers.spacingLG,
              SDGANumbers.spacingSM,
            ),
            sliver: SliverToBoxAdapter(
              child: Semantics(
                header: true,
                child: Text(
                  AppLocalizations.of(context)!.propertiesTitle,
                  style: SDGATextStyles.textLargeSemiBold.copyWith(
                    color: colors.texts.defaultColor,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _propertiesColumn(children)),
        ],
      ),
    );
  }
}

class _PropertiesBar extends StatelessWidget {
  const _PropertiesBar({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.backgrounds.white,
        border: Border(top: BorderSide(color: colors.borders.neutralSecondary)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SDGANumbers.spacingLG,
            vertical: SDGANumbers.spacingMD,
          ),
          child: SizedBox(
            width: double.infinity,
            child: SDGAButton(
              style: SDGAButtonStyle.secondary,
              leadingIcon: const Icon(SDGAIconsStroke.slidersHorizontal),
              onPressed: onPressed,
              child: Text(AppLocalizations.of(context)!.propertiesButton),
            ),
          ),
        ),
      ),
    );
  }
}
