import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// The home page: every [catalog] entry as a card, grouped, with a search
/// field and group filters.
class CatalogView extends StatefulWidget {
  const CatalogView({super.key, required this.onSelected});

  final ValueChanged<CatalogEntry> onSelected;

  @override
  State<CatalogView> createState() => _CatalogViewState();
}

class _CatalogViewState extends State<CatalogView> {
  final TextEditingController _search = TextEditingController();
  CatalogGroup? _group;

  // Search matches the English names too, so "slider" finds the slider in
  // the Arabic UI.
  static final AppLocalizations _english = lookupAppLocalizations(
    const Locale('en'),
  );

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(CatalogEntry entry, AppLocalizations l10n, String query) {
    if (_group != null && entry.group != _group) return false;
    if (query.isEmpty) return true;
    return entry.title(l10n).toLowerCase().contains(query) ||
        entry.title(_english).toLowerCase().contains(query) ||
        entry.group.title(l10n).toLowerCase().contains(query);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = SDGAColorScheme.of(context);
    final String query = _search.text.trim().toLowerCase();
    final entries = catalog.where((e) => _matches(e, l10n, query)).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _Constrained(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.catalogHeadline,
                    style: SDGATextStyles.displayExtraSmallSemiBold.copyWith(
                      color: colors.texts.display,
                    ),
                  ),
                ),
                const SizedBox(height: SDGANumbers.spacingMD),
                Text(
                  l10n.catalogIntro,
                  style: SDGATextStyles.textMediumRegular.copyWith(
                    color: colors.texts.secondaryParagraph,
                  ),
                ),
                const SizedBox(height: SDGANumbers.spacing3XL),
                SDGATextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: SDGAInputDecoration(
                    label: SDGALabel(l10n.catalogSearchLabel),
                    hintText: l10n.catalogSearchHint,
                    prefixIcon: const Icon(SDGAIconsStroke.search01),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : SDGAButton.icon(
                            style: SDGAButtonStyle.transparent,
                            size: SDGAWidgetSize.small,
                            tooltip: l10n.catalogClearSearch,
                            icon: const Icon(SDGAIconsStroke.cancel01),
                            onPressed: _search.clear,
                          ),
                  ),
                ),
                const SizedBox(height: SDGANumbers.spacingXL),
                Wrap(
                  spacing: SDGANumbers.spacingMD,
                  runSpacing: SDGANumbers.spacingMD,
                  children: [
                    SDGAChip(
                      size: SDGAWidgetSize.medium,
                      label: Text(l10n.catalogFilterAll),
                      selected: _group == null,
                      onSelected: (_) => setState(() => _group = null),
                    ),
                    for (final group in CatalogGroup.values)
                      SDGAChip(
                        size: SDGAWidgetSize.medium,
                        leadingIcon: Icon(group.icon),
                        label: Text(group.title(l10n)),
                        selected: _group == group,
                        onSelected: (selected) =>
                            setState(() => _group = selected ? group : null),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (entries.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _NoResults(
              query: _search.text.trim(),
              onClear: () => setState(() {
                _search.clear();
                _group = null;
              }),
            ),
          ),
        for (final group in CatalogGroup.values)
          if (entries.any((e) => e.group == group))
            SliverToBoxAdapter(
              child: _Constrained(
                child: _GroupSection(
                  group: group,
                  entries: entries.where((e) => e.group == group).toList(),
                  onSelected: widget.onSelected,
                ),
              ),
            ),
        const SliverToBoxAdapter(
          child: SizedBox(height: SDGANumbers.spacing6XL),
        ),
      ],
    );
  }
}

/// Centres the content with a maximum width and the page's side padding.
class _Constrained extends StatelessWidget {
  const _Constrained({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            SDGANumbers.spacing3XL,
            SDGANumbers.spacing3XL,
            SDGANumbers.spacing3XL,
            0,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _GroupSection extends StatelessWidget {
  const _GroupSection({
    required this.group,
    required this.entries,
    required this.onSelected,
  });

  final CatalogGroup group;
  final List<CatalogEntry> entries;
  final ValueChanged<CatalogEntry> onSelected;

  static const double _minCardWidth = 260;
  static const double _gap = SDGANumbers.spacingXL;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = SDGAColorScheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: SDGANumbers.spacingMD,
          runSpacing: SDGANumbers.spacingXS,
          children: [
            Semantics(
              header: true,
              child: Text(
                group.title(l10n),
                style: SDGATextStyles.textExtraLargeSemiBold.copyWith(
                  color: colors.texts.defaultColor,
                ),
              ),
            ),
            SDGATag(
              size: SDGATagSize.small,
              color: SDGATagColor.neutral,
              rounded: true,
              label: Text(l10n.catalogItemCount(entries.length)),
            ),
          ],
        ),
        const SizedBox(height: SDGANumbers.spacingXL),
        EqualHeightGrid(
          minChildWidth: _minCardWidth,
          gap: _gap,
          children: [
            for (final entry in entries)
              _EntryCard(entry: entry, onTap: () => onSelected(entry)),
          ],
        ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, required this.onTap});

  final CatalogEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = SDGAColorScheme.of(context);
    return SDGACard(
      effect: SDGACardEffect.stroke,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SDGANumbers.spacingXS),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SDGAFeaturedIcon(
              icon: Icon(entry.icon),
              circular: true,
              size: SDGAFeaturedIconSizes.small,
              color: SDGAWidgetColor.success,
              style: SDGAFeaturedIconStyle.light,
            ),
            const SizedBox(width: SDGANumbers.spacingLG),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The tag wraps under the title with large text.
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: SDGANumbers.spacingMD,
                    runSpacing: SDGANumbers.spacingXS,
                    children: [
                      Text(
                        entry.title(l10n),
                        style: SDGATextStyles.textMediumSemiBold.copyWith(
                          color: colors.texts.defaultColor,
                        ),
                      ),
                      if (entry.isNew)
                        SDGATag(
                          size: SDGATagSize.small,
                          color: SDGATagColor.info,
                          rounded: true,
                          label: Text(l10n.catalogNew),
                        ),
                    ],
                  ),
                  const SizedBox(height: SDGANumbers.spacingXS),
                  Text(
                    entry.description(l10n),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SDGATextStyles.textSmallRegular.copyWith(
                      color: colors.texts.secondaryParagraph,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = SDGAColorScheme.of(context);
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacing3XL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SDGAFeaturedIcon(
            icon: Icon(SDGAIconsStroke.searchRemove),
            circular: true,
            color: SDGAWidgetColor.neutral,
            style: SDGAFeaturedIconStyle.light,
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          Text(
            l10n.catalogNoResults(query),
            textAlign: TextAlign.center,
            style: SDGATextStyles.textLargeSemiBold.copyWith(
              color: colors.texts.defaultColor,
            ),
          ),
          const SizedBox(height: SDGANumbers.spacingSM),
          Text(
            l10n.catalogNoResultsHint,
            textAlign: TextAlign.center,
            style: SDGATextStyles.textMediumRegular.copyWith(
              color: colors.texts.secondaryParagraph,
            ),
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          SDGAButton(
            style: SDGAButtonStyle.secondary,
            onPressed: onClear,
            child: Text(l10n.catalogClearSearch),
          ),
        ],
      ),
    );
  }
}
