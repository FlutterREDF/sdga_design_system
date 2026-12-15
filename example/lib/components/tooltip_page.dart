import 'package:example/example.dart';
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

enum _TooltipPlacement {
  auto('Auto (Preferred Position)'),
  beside('Beside Target (Position Delegate)');

  final String text;

  const _TooltipPlacement(this.text);
}

class TooltipPage extends BaseComponentsPage {
  const TooltipPage({super.key});

  @override
  State<TooltipPage> createState() => _TooltipPageState();
}

class _TooltipPageState extends BaseComponentsPageState<TooltipPage> {
  final GlobalKey<SDGATooltipState> _key = GlobalKey();
  bool _showIcon = true;
  bool _showTitle = true;
  bool _showBeak = true;
  bool _inverted = true;
  bool _wide = false;
  _TooltipPlacement _placement = _TooltipPlacement.auto;

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SDGANumbers.spacingLG),
      child: Row(
        children: [
          _wrapWithTooltip(
            child: const SDGAFeedbackIcon(
              type: SDGAFeedbackIconType.confirmation,
              color: SDGAWidgetColor.neutral,
            ),
          ),
          const Spacer(),
          _wrapWithTooltip(
            key: _key,
            child: const SDGAFeedbackIcon(
              type: SDGAFeedbackIconType.confirmation,
              color: SDGAWidgetColor.neutral,
            ),
          ),
          const Spacer(),
          _wrapWithTooltip(
            child: const SDGAFeedbackIcon(
              type: SDGAFeedbackIconType.confirmation,
              color: SDGAWidgetColor.neutral,
            ),
          ),
        ],
      ),
    );
  }

  /// Places the bubble beside the target, vertically centred on it, on the
  /// right if it fits there and on the left otherwise.
  Offset _placeBesideTarget(TooltipPositionContext position) {
    // verticalOffset is half the target's height plus the beak's length.
    final double gap = position.verticalOffset - position.targetSize.height / 2;
    final double halfWidth = position.targetSize.width / 2;
    final Size bubble = position.tooltipSize;
    double x = position.target.dx + halfWidth + gap;
    if (x + bubble.width > position.overlaySize.width) {
      x = position.target.dx - halfWidth - gap - bubble.width;
    }
    final double maxY = position.overlaySize.height - bubble.height;
    final double y = (position.target.dy - bubble.height / 2).clamp(
      0.0,
      maxY < 0 ? 0.0 : maxY,
    );
    return Offset(x, y);
  }

  Widget _wrapWithTooltip({Key? key, required Widget child}) {
    final String message = _wide
        ? AppLocalizations.of(context)!.tooltipWideBody
        : "Max width of tooltips is 240px - text will wrap automatically";
    return SDGATooltip(
      key: key,
      inverted: _inverted,
      showBeak: _showBeak,
      triggerMode: TooltipTriggerMode.tap,
      constraints: _wide ? const BoxConstraints(maxWidth: 320) : null,
      positionDelegate: _placement == _TooltipPlacement.beside
          ? _placeBesideTarget
          : null,
      semanticMessage: message,
      title: _showTitle ? const Text("Tooltip title") : null,
      body: Text(message),
      icon: _showIcon
          ? const SDGAFeedbackIcon.customSize(
              size: 18,
              type: SDGAFeedbackIconType.confirmation,
              color: SDGAWidgetColor.neutral,
              iconFillColor: SDGAColors.white,
            )
          : null,
      child: child,
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      _buildShowTooltip(),
      _buildShowIconProperty(),
      _buildShowTitleProperty(),
      _buildShowBeakProperty(),
      _buildInvertedProperty(),
      _buildPlacementProperty(),
      _buildWideProperty(),
    ];
  }

  Widget _buildShowTooltip() {
    return SDGAListTile(
      title: const Text("Show Tooltip"),
      onTap: () {
        _key.currentState?.ensureTooltipVisible();
      },
    );
  }

  Widget _buildShowIconProperty() {
    return SDGASwitchListTile(
      value: _showIcon,
      title: const Text('Show Icon'),
      onChanged: (value) => setState(() => _showIcon = value),
    );
  }

  Widget _buildShowTitleProperty() {
    return SDGASwitchListTile(
      value: _showTitle,
      title: const Text('Show Title'),
      onChanged: (value) => setState(() => _showTitle = value),
    );
  }

  Widget _buildShowBeakProperty() {
    return SDGASwitchListTile(
      value: _showBeak,
      title: const Text('Show Beak (Small Arrow)'),
      onChanged: (value) => setState(() => _showBeak = value),
    );
  }

  Widget _buildInvertedProperty() {
    return SDGASwitchListTile(
      value: _inverted,
      title: const Text('Inverted'),
      onChanged: (value) => setState(() => _inverted = value),
    );
  }

  Widget _buildPlacementProperty() {
    return buildSelectionProperty(
      title: 'Placement',
      value: _placement.text,
      values: _TooltipPlacement.values,
      getText: (item) => item.text,
      onSelected: (item) => setState(() => _placement = item),
    );
  }

  Widget _buildWideProperty() {
    return SDGASwitchListTile(
      value: _wide,
      title: const Text('Wide Bubble (Constraints, max 320px)'),
      onChanged: (value) => setState(() => _wide = value),
    );
  }
}
