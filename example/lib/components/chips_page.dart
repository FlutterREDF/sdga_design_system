import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// How the chips react, i.e. which SDGAChip callbacks are set.
enum _Behavior {
  filter,
  action,
  removable,
  static;

  String label(AppLocalizations l10n) => switch (this) {
    _Behavior.filter => l10n.chipsBehaviorFilter,
    _Behavior.action => l10n.chipsBehaviorAction,
    _Behavior.removable => l10n.chipsBehaviorRemovable,
    _Behavior.static => l10n.chipsBehaviorStatic,
  };
}

/// The demo cities, by a stable id.
const List<String> _cityIds = ['riyadh', 'jeddah', 'makkah', 'dammam', 'abha'];

class ChipsPage extends BaseComponentsPage {
  const ChipsPage({super.key});

  @override
  State<ChipsPage> createState() => _ChipsPageState();
}

class _ChipsPageState extends BaseComponentsPageState<ChipsPage> {
  final Set<String> _selected = {'riyadh'};
  final List<String> _visible = List.of(_cityIds);
  String? _lastPressed;
  _Behavior _behavior = _Behavior.filter;
  SDGAWidgetStyle _style = SDGAWidgetStyle.brand;
  SDGAWidgetSize _size = SDGAWidgetSize.large;
  bool _rounded = true;
  bool _disabled = false;
  bool _leadingIcon = false;
  bool _trailingIcon = false;

  String _city(String id) => switch (id) {
    'riyadh' => l10n.cityRiyadh,
    'jeddah' => l10n.cityJeddah,
    'makkah' => l10n.cityMakkah,
    'dammam' => l10n.cityDammam,
    _ => l10n.cityAbha,
  };

  String get _listSeparator =>
      Localizations.localeOf(context).languageCode == 'ar' ? '، ' : ', ';

  bool get _onColor => _style == SDGAWidgetStyle.onColor;

  @override
  Color? get backgroundColor =>
      _onColor ? SDGAColorScheme.of(context).backgrounds.saFlag : null;

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    final String status = switch (_behavior) {
      _Behavior.filter =>
        _selected.isEmpty
            ? l10n.chipsNoneSelected
            : l10n.chipsSelectedCities(
                _cityIds
                    .where(_selected.contains)
                    .map(_city)
                    .join(_listSeparator),
              ),
      _Behavior.action =>
        _lastPressed == null ? '' : l10n.chipsLastPressed(_city(_lastPressed!)),
      _ => '',
    };
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: SDGANumbers.spacingMD,
            runSpacing: SDGANumbers.spacingMD,
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final (index, id) in _visible.indexed) _buildChip(index, id),
              if (_visible.length < _cityIds.length)
                SDGAButton(
                  style: SDGAButtonStyle.subtle,
                  size: SDGAWidgetSize.small,
                  onColor: _onColor,
                  onPressed: () => setState(() {
                    _visible
                      ..clear()
                      ..addAll(_cityIds);
                  }),
                  child: Text(l10n.reset),
                ),
            ],
          ),
          if (status.isNotEmpty) ...[
            const SizedBox(height: SDGANumbers.spacingXL),
            Text(
              status,
              textAlign: TextAlign.center,
              style: SDGATextStyles.textSmallRegular.copyWith(
                color: _onColor
                    ? colors.texts.onColorPrimary
                    : colors.texts.secondaryParagraph,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChip(int index, String id) {
    return SDGAChip(
      key: ValueKey(id),
      focusNode: index == 0 ? focusNode : null,
      style: _style,
      size: _size,
      rounded: _rounded,
      enabled: !_disabled,
      selected: _behavior == _Behavior.filter && _selected.contains(id),
      leadingIcon: _leadingIcon ? const Icon(SDGAIconsStroke.location01) : null,
      trailingIcon: _trailingIcon && _behavior != _Behavior.removable
          ? const Icon(SDGAIconsStroke.arrowDown01)
          : null,
      label: Text(_city(id)),
      onSelected: _behavior == _Behavior.filter
          ? (value) => setState(() {
              value ? _selected.add(id) : _selected.remove(id);
            })
          : null,
      onPressed: _behavior == _Behavior.action
          ? () => setState(() => _lastPressed = id)
          : null,
      onDeleted: _behavior == _Behavior.removable
          ? () => setState(() {
              _visible.remove(id);
              _selected.remove(id);
            })
          : null,
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.chipsBehavior,
        value: _behavior.label(l10n),
        values: _Behavior.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _behavior = item),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: SDGANumbers.spacingLG),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: buildHintText(l10n.chipsBehaviorHint),
        ),
      ),
      buildSelectionProperty(
        title: l10n.propStyle,
        value: _style.label(l10n),
        values: SDGAWidgetStyle.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _style = item),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _size.label(l10n),
        values: SDGAWidgetSize.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _size = item),
      ),
      buildSwitchProperty(
        title: l10n.propRounded,
        value: _rounded,
        onChanged: (v) => setState(() => _rounded = v),
      ),
      buildSwitchProperty(
        title: l10n.propLeadingIcon,
        value: _leadingIcon,
        onChanged: (v) => setState(() => _leadingIcon = v),
      ),
      if (_behavior != _Behavior.removable)
        buildSwitchProperty(
          title: l10n.propTrailingIcon,
          value: _trailingIcon,
          onChanged: (v) => setState(() => _trailingIcon = v),
        ),
      buildSwitchProperty(
        title: l10n.propDisabled,
        value: _disabled,
        onChanged: (v) => setState(() => _disabled = v),
      ),
    ];
  }
}
