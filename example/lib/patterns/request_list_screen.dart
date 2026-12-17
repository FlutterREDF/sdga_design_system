import 'dart:async';

import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// What the request list has to show.
enum RequestListState { loaded, loading, empty, error }

/// Which requests the content switcher shows.
enum RequestScope { all, open, closed }

/// How far back the period filter goes.
enum RequestPeriod {
  last30Days(30),
  last6Months(182),
  last12Months(365);

  const RequestPeriod(this.days);

  final int days;

  String label(AppLocalizations l10n) => switch (this) {
    RequestPeriod.last30Days => l10n.patternPeriod30Days,
    RequestPeriod.last6Months => l10n.patternPeriod6Months,
    RequestPeriod.last12Months => l10n.patternPeriod12Months,
  };
}

/// The filters of the request list. The panel edits a [copy].
class RequestFilters {
  Set<ServiceKind> kinds = {};
  RequestPeriod? period;

  RequestFilters copy() => RequestFilters()
    ..kinds = Set.of(kinds)
    ..period = period;

  bool get isEmpty => kinds.isEmpty && period == null;

  int get count => kinds.length + (period == null ? 0 : 1);

  bool matches(ServiceRequest request) =>
      (kinds.isEmpty || kinds.contains(request.kind)) &&
      (period == null ||
          kPatternToday.difference(request.submitted).inDays <= period!.days);
}

/// The user's requests as a screen of its own.
class RequestListScreen extends StatelessWidget {
  const RequestListScreen({
    super.key,
    this.initialState = RequestListState.loaded,
  });

  final RequestListState initialState;

  @override
  Widget build(BuildContext context) {
    return SDGAScaffold(
      backgroundColor: SDGAColorScheme.of(context).backgrounds.body,
      appBar: SDGAAppBar(title: Text(context.l10n.patternTabRequests)),
      body: RequestListView(
        initialState: initialState,
        onBrowseServices: () => openPatternHome(context),
      ),
    );
  }
}

/// The user's requests: search, a content switcher for open and closed
/// ones, filters, and the list with its loading, empty and error states.
///
/// Pattern (DGA search template, checklist #10): the query stays visible
/// above the results, the result count is announced when it changes, the
/// filters show as removable chips, and every state says what to do next.
class RequestListView extends StatefulWidget {
  const RequestListView({
    super.key,
    this.initialState = RequestListState.loaded,
    this.onBrowseServices,
  });

  final RequestListState initialState;

  /// Opens the services, from the empty state. Null hides the button.
  final VoidCallback? onBrowseServices;

  @override
  State<RequestListView> createState() => _RequestListViewState();
}

class _RequestListViewState extends State<RequestListView> {
  late RequestListState _state = widget.initialState;
  final TextEditingController _search = TextEditingController();
  RequestScope _scope = RequestScope.all;
  RequestFilters _filters = RequestFilters();
  Timer? _loadTimer;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _retry() {
    setState(() => _state = RequestListState.loading);
    _loadTimer?.cancel();
    _loadTimer = Timer(const Duration(milliseconds: 1200), () {
      setState(() => _state = RequestListState.loaded);
    });
  }

  void _clearAll() {
    _search.clear();
    setState(() {
      _scope = RequestScope.all;
      _filters = RequestFilters();
    });
  }

  List<ServiceRequest> _results(RequestFilters filters) {
    final l10n = context.l10n;
    final String query = _search.text.trim().toLowerCase();
    return [
      for (final request in sampleRequests)
        if (filters.matches(request) &&
            switch (_scope) {
              RequestScope.all => true,
              RequestScope.open => request.status.isOpen,
              RequestScope.closed => !request.status.isOpen,
            } &&
            (query.isEmpty ||
                request.number.toLowerCase().contains(query) ||
                request.kind.title(l10n).toLowerCase().contains(query)))
          request,
    ];
  }

  Future<void> _openFilters(BuildContext buttonContext) async {
    final l10n = context.l10n;
    // The panel edits a draft; Apply commits it, dismissing drops it.
    RequestFilters draft = _filters.copy();
    await showSDGAFilterPanel<void>(
      context: buttonContext,
      builder: (context, setPanelState) => SDGAFilterPanel(
        title: Text(l10n.patternFilterTitle),
        sections: [
          SDGAFilterSection<ServiceKind>.checkboxes(
            title: l10n.patternService,
            options: [
              for (final kind in ServiceKind.values)
                SDGAFilterOption(value: kind, label: kind.title(l10n)),
            ],
            values: draft.kinds,
            onChanged: (kinds) => setPanelState(() => draft.kinds = kinds),
          ),
          SDGAFilterSection<RequestPeriod>.radio(
            title: l10n.patternSubmittedDate,
            toggleable: true,
            options: [
              for (final period in RequestPeriod.values)
                SDGAFilterOption(value: period, label: period.label(l10n)),
            ],
            value: draft.period,
            onChanged: (period) => setPanelState(() => draft.period = period),
          ),
        ],
        applyLabel: Text(l10n.patternFilterApply(_results(draft).length)),
        onApply: () {
          setState(() => _filters = draft);
          Navigator.pop(context);
        },
        clearLabel: Text(l10n.patternFilterClear),
        onClear: () => setPanelState(() => draft = RequestFilters()),
      ),
    );
  }

  List<SDGAAppliedFilter> _appliedFilters() {
    final l10n = context.l10n;
    SDGAAppliedFilter chip(String key, String label, VoidCallback remove) =>
        SDGAAppliedFilter(
          key: ValueKey(key),
          label: Text(label),
          deleteButtonTooltipMessage: l10n.patternRemoveFilter(label),
          onDeleted: () => setState(remove),
        );
    return [
      for (final kind in _filters.kinds)
        chip(
          'kind-${kind.name}',
          kind.title(l10n),
          () => _filters.kinds.remove(kind),
        ),
      if (_filters.period != null)
        chip(
          'period',
          _filters.period!.label(l10n),
          () => _filters.period = null,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool ready = _state == RequestListState.loaded;
    return SDGAPageBody(
      maxWidth: SDGAPageBody.wideWidth,
      children: [
        SDGATextField(
          controller: _search,
          enabled: ready,
          textInputAction: TextInputAction.search,
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          decoration: SDGAInputDecoration(
            label: SDGALabel(l10n.patternSearchRequestsLabel),
            hintText: l10n.patternSearchRequestsHint,
            prefixIcon: const Icon(SDGAIconsStroke.search01),
            suffixIcon: _search.text.isEmpty
                ? null
                : SDGAButton.icon(
                    style: SDGAButtonStyle.transparent,
                    size: SDGAWidgetSize.small,
                    tooltip: l10n.patternClearSearch,
                    icon: const Icon(SDGAIconsStroke.cancel01),
                    onPressed: _search.clear,
                  ),
          ),
        ),
        const SizedBox(height: SDGANumbers.spacingXL),
        SDGAContentSwitcher<RequestScope>(
          items: RequestScope.values,
          selectedItem: _scope,
          scrollable: false,
          getText: (scope) => switch (scope) {
            RequestScope.all => l10n.patternScopeAll,
            RequestScope.open => l10n.patternScopeOpen,
            RequestScope.closed => l10n.patternScopeClosed,
          },
          onChanged: ready ? (scope) => setState(() => _scope = scope) : null,
        ),
        const SizedBox(height: SDGANumbers.spacingXL),
        SDGAFilterBar(
          button: Builder(
            builder: (buttonContext) => SDGAFilterButton(
              style: SDGAButtonStyle.secondary,
              activeCount: _filters.count,
              onPressed: ready ? () => _openFilters(buttonContext) : null,
            ),
          ),
          appliedFilters: _appliedFilters(),
        ),
        const SizedBox(height: SDGANumbers.spacing3XL),
        ...switch (_state) {
          RequestListState.loading => [const _RequestListSkeleton()],
          // Nothing loaded: the whole list area says so, with a retry.
          RequestListState.error => [
            SDGAEmptyState(
              icon: const Icon(SDGAIconsStroke.wifiDisconnected01),
              title: Text(l10n.patternLoadErrorTitle),
              description: Text(l10n.patternLoadErrorMessage),
              actions: [
                SDGAButton(
                  style: SDGAButtonStyle.secondary,
                  leadingIcon: const Icon(SDGAIconsStroke.refresh),
                  onPressed: _retry,
                  child: Text(l10n.patternTryAgain),
                ),
              ],
            ),
          ],
          RequestListState.empty => [
            SDGAEmptyState(
              icon: const Icon(SDGAIconsStroke.folderOpen),
              title: Text(l10n.patternNoRequestsTitle),
              description: Text(l10n.patternNoRequestsMessage),
              actions: [
                if (widget.onBrowseServices != null)
                  SDGAButton(
                    style: SDGAButtonStyle.secondary,
                    onPressed: widget.onBrowseServices,
                    child: Text(l10n.patternBrowseServices),
                  ),
              ],
            ),
          ],
          RequestListState.loaded => _buildResults(context),
        },
      ],
    );
  }

  List<Widget> _buildResults(BuildContext context) {
    final l10n = context.l10n;
    final colors = SDGAColorScheme.of(context);
    final results = _results(_filters);
    return [
      // Announced when a search or filter changes the count.
      Semantics(
        liveRegion: true,
        child: Text(
          l10n.patternRequestCount(results.length),
          style: SDGATextStyles.textSmallMedium.copyWith(
            color: colors.texts.secondaryParagraph,
          ),
        ),
      ),
      const SizedBox(height: SDGANumbers.spacingLG),
      if (results.isEmpty)
        SDGAEmptyState(
          icon: const Icon(SDGAIconsStroke.fileSearch),
          title: Text(l10n.patternNoMatchTitle),
          description: Text(l10n.patternNoMatchMessage),
          actions: [
            SDGAButton(
              style: SDGAButtonStyle.secondary,
              onPressed: _clearAll,
              child: Text(l10n.patternClearAll),
            ),
          ],
        )
      else
        EqualHeightGrid(
          // One column, or two from 720 wide.
          minChildWidth: 352,
          maxColumns: 2,
          children: [
            for (final request in results)
              RequestCard(
                request: request,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) =>
                        RequestDetailsScreen(request: request),
                  ),
                ),
              ),
          ],
        ),
    ];
  }
}

/// The outline of three request cards while the list loads.
class _RequestListSkeleton extends StatelessWidget {
  const _RequestListSkeleton();

  @override
  Widget build(BuildContext context) {
    return SDGASkeleton(
      semanticLabel: context.l10n.patternLoadingRequests,
      child: EqualHeightGrid(
        minChildWidth: 352,
        maxColumns: 2,
        children: [
          for (var i = 0; i < 3; i++)
            const SDGACard(
              effect: SDGACardEffect.stroke,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SDGASkeletonCircle(size: 40),
                      SizedBox(width: SDGANumbers.spacingLG),
                      Expanded(
                        child: SDGASkeletonLine(
                          size: SDGASkeletonLineSize.small,
                          lines: 2,
                          lastLineWidthFactor: 0.5,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: SDGANumbers.spacingLG),
                  SDGASkeletonBox.rectangle(
                    size: SDGAWidgetSize.small,
                    short: true,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class RequestListPatternPage extends BasePatternPage {
  const RequestListPatternPage({super.key});

  @override
  State<RequestListPatternPage> createState() => _RequestListPatternPageState();
}

class _RequestListPatternPageState
    extends BasePatternPageState<RequestListPatternPage> {
  RequestListState _state = RequestListState.loaded;

  @override
  List<Object?> get screenConfig => [_state];

  @override
  Widget buildScreen(BuildContext context) =>
      RequestListScreen(initialState: _state);

  @override
  List<Widget> buildProperties() {
    String label(RequestListState state) => switch (state) {
      RequestListState.loaded => l10n.patternStateLoaded,
      RequestListState.loading => l10n.patternStateLoading,
      RequestListState.empty => l10n.patternStateEmpty,
      RequestListState.error => l10n.patternStateError,
    };
    return [
      buildSelectionProperty(
        title: l10n.patternPropState,
        value: label(_state),
        values: RequestListState.values,
        getText: label,
        onSelected: (state) => setState(() => _state = state),
      ),
    ];
  }
}
