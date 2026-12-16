import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

enum _Placement { preferred, beside }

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
  _Placement _placement = _Placement.preferred;
  SDGATooltipPosition _position = SDGATooltipPosition.bottom;

  @override
  Widget buildContent() {
    // Targets at the start, centre and end, to see how the bubble keeps
    // within the screen.
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _wrapWithTooltip(child: _target()),
              const Spacer(),
              _wrapWithTooltip(key: _key, child: _target()),
              const Spacer(),
              _wrapWithTooltip(child: _target()),
            ],
          ),
          const SizedBox(height: SDGANumbers.spacing3XL),
          buildHintText(l10n.tooltipHint),
        ],
      ),
    );
  }

  Widget _target() => const SDGAFeedbackIcon(
    type: SDGAFeedbackIconType.confirmation,
    color: SDGAWidgetColor.neutral,
  );

  /// Places the bubble beside the target, vertically centred on it, after
  /// the target if it fits there and before it otherwise (in reading order).
  Offset _placeBesideTarget(TooltipPositionContext position) {
    // verticalOffset is half the target's height plus the beak's length.
    final double gap = position.verticalOffset - position.targetSize.height / 2;
    final double halfWidth = position.targetSize.width / 2;
    final Size bubble = position.tooltipSize;
    final double after = position.target.dx + halfWidth + gap;
    final double before = position.target.dx - halfWidth - gap - bubble.width;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    double x = rtl ? before : after;
    if (x < 0 || x + bubble.width > position.overlaySize.width) {
      x = rtl ? after : before;
    }
    final double maxY = position.overlaySize.height - bubble.height;
    final double y = (position.target.dy - bubble.height / 2).clamp(
      0.0,
      maxY < 0 ? 0.0 : maxY,
    );
    return Offset(x, y);
  }

  Widget _wrapWithTooltip({Key? key, required Widget child}) {
    final String message = _wide ? l10n.tooltipWideBody : l10n.tooltipBody;
    return SDGATooltip(
      key: key,
      inverted: _inverted,
      showBeak: _showBeak,
      triggerMode: TooltipTriggerMode.tap,
      preferredPosition: _position,
      constraints: _wide ? const BoxConstraints(maxWidth: 320) : null,
      positionDelegate: _placement == _Placement.beside
          ? _placeBesideTarget
          : null,
      semanticMessage: message,
      title: _showTitle ? Text(l10n.tooltipTitle) : null,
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
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: SDGANumbers.spacingSM),
        child: SDGAListTile(
          title: Text(l10n.tooltipShow),
          onTap: () {
            // On phones the properties are in a sheet that covers the
            // targets: close it first.
            final route = ModalRoute.of(context);
            if (route != null && !route.isCurrent) {
              Navigator.of(context).pop();
            }
            _key.currentState?.ensureTooltipVisible();
          },
        ),
      ),
      buildSelectionProperty(
        title: l10n.tooltipPlacement,
        value: _placementLabel(_placement),
        values: _Placement.values,
        getText: _placementLabel,
        onSelected: (item) => setState(() => _placement = item),
      ),
      if (_placement == _Placement.preferred)
        buildSelectionProperty(
          title: l10n.tooltipPreferredPosition,
          value: _positionLabel(_position),
          values: SDGATooltipPosition.values,
          getText: _positionLabel,
          onSelected: (item) => setState(() => _position = item),
        ),
      _switch(l10n.tooltipShowIcon, _showIcon, (v) => _showIcon = v),
      _switch(l10n.tooltipShowTitle, _showTitle, (v) => _showTitle = v),
      _switch(l10n.tooltipShowBeak, _showBeak, (v) => _showBeak = v),
      _switch(l10n.tooltipInverted, _inverted, (v) => _inverted = v),
      _switch(l10n.tooltipWide, _wide, (v) => _wide = v),
    ];
  }

  Widget _switch(String title, bool value, void Function(bool) update) {
    return buildSwitchProperty(
      title: title,
      value: value,
      onChanged: (v) => setState(() => update(v)),
    );
  }

  String _placementLabel(_Placement placement) => switch (placement) {
    _Placement.preferred => l10n.tooltipPlacementAuto,
    _Placement.beside => l10n.tooltipPlacementBeside,
  };

  String _positionLabel(SDGATooltipPosition position) => switch (position) {
    SDGATooltipPosition.top => l10n.tooltipPositionTop,
    SDGATooltipPosition.bottom => l10n.tooltipPositionBottom,
    SDGATooltipPosition.left => l10n.tooltipPositionLeft,
    SDGATooltipPosition.right => l10n.tooltipPositionRight,
  };
}
