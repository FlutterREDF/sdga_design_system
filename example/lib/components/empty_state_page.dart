import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// What an [SDGAEmptyState] says.
enum EmptyStateKind { empty, noResults, error }

class EmptyStatePage extends BaseComponentsPage {
  const EmptyStatePage({super.key});

  @override
  State<EmptyStatePage> createState() => _EmptyStatePageState();
}

class _EmptyStatePageState extends BaseComponentsPageState<EmptyStatePage> {
  EmptyStateKind _kind = EmptyStateKind.empty;
  bool _description = true;
  bool _actions = true;
  bool _compact = false;

  // The text is at most 480 wide, which the stage's intrinsic sizing
  // underestimates (see [wrapWithFill]).
  @override
  bool get wrapWithFill => false;

  @override
  Widget buildContent() {
    final (
      IconData icon,
      String title,
      String message,
      String actionLabel,
    ) = switch (_kind) {
      EmptyStateKind.empty => (
        SDGAIconsStroke.folderOpen,
        l10n.patternNoRequestsTitle,
        l10n.patternNoRequestsMessage,
        l10n.patternBrowseServices,
      ),
      EmptyStateKind.noResults => (
        SDGAIconsStroke.fileSearch,
        l10n.patternNoMatchTitle,
        l10n.patternNoMatchMessage,
        l10n.patternClearAll,
      ),
      EmptyStateKind.error => (
        SDGAIconsStroke.wifiDisconnected01,
        l10n.patternLoadErrorTitle,
        l10n.patternLoadErrorMessage,
        l10n.patternTryAgain,
      ),
    };
    final Widget state;
    if (_compact) {
      // One sentence for an empty section among loaded content.
      state = SDGAEmptyState.compact(
        icon: Icon(icon),
        title: Text(title),
        actions: [
          if (_actions) SDGALink(onPressed: () {}, child: Text(actionLabel)),
        ],
      );
    } else if (_kind == EmptyStateKind.error) {
      // The localized "Try again" button comes with the error preset.
      state = SDGAEmptyState.error(
        icon: Icon(icon),
        title: Text(title),
        description: _description ? Text(message) : null,
        onRetry: _actions ? () {} : null,
      );
    } else {
      state = SDGAEmptyState(
        icon: Icon(icon),
        title: Text(title),
        description: _description ? Text(message) : null,
        actions: [
          if (_actions)
            SDGAButton(
              style: SDGAButtonStyle.secondary,
              onPressed: () {},
              child: Text(actionLabel),
            ),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SDGANumbers.spacingXL),
      child: state,
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.propType,
        value: _kindLabel(_kind),
        values: EmptyStateKind.values,
        getText: _kindLabel,
        onSelected: (kind) => setState(() => _kind = kind),
      ),
      buildSwitchProperty(
        title: l10n.propCompact,
        value: _compact,
        onChanged: (value) => setState(() => _compact = value),
      ),
      buildSwitchProperty(
        title: l10n.propDescription,
        value: _description,
        onChanged: (value) => setState(() => _description = value),
      ),
      buildSwitchProperty(
        title: l10n.propActions,
        value: _actions,
        onChanged: (value) => setState(() => _actions = value),
      ),
    ];
  }

  String _kindLabel(EmptyStateKind kind) => switch (kind) {
    EmptyStateKind.empty => l10n.emptyStateKindEmpty,
    EmptyStateKind.noResults => l10n.emptyStateKindNoResults,
    EmptyStateKind.error => l10n.emptyStateKindError,
  };
}
