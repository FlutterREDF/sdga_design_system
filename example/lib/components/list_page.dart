import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

enum _ListType { tile, switchTile, radioTile, checkboxTile, group, longGroup }

class ListPage extends BaseComponentsPage {
  const ListPage({super.key});

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends BaseComponentsPageState<ListPage> {
  _ListType _type = _ListType.tile;
  SDGAToggleableStyle _style = SDGAToggleableStyle.brand;
  bool _disabled = false;
  bool _trailingIcon = true;
  bool _leadingIcon = true;
  bool _showDescription = true;
  bool _selected = false;
  int? _radioValue = 0;
  bool _tristate = false;
  bool? _checked = false;

  @override
  Key? get contentKey => ValueKey(_type);

  @override
  Widget buildContent() {
    final Widget child = switch (_type) {
      _ListType.tile => SDGAListTile(
        title: Text(l10n.listTileTitle),
        focusNode: focusNode,
        enabled: !_disabled,
        onTap: () {},
        subtitle: _showDescription ? Text(l10n.listTileSubtitle) : null,
        leading: _leadingIcon ? const Icon(SDGAIconsStroke.userAccount) : null,
        trailing: _trailingIcon
            ? const Icon(SDGAIconsStroke.arrowRight01)
            : null,
      ),
      _ListType.radioTile => _buildRadioTiles(),
      _ListType.checkboxTile => SDGACheckboxListTile(
        title: Text(l10n.listCheckboxTitle),
        focusNode: focusNode,
        value: _checked,
        tristate: _tristate,
        style: _style,
        subtitle: _showDescription ? Text(l10n.listCheckboxSubtitle) : null,
        leading: _leadingIcon
            ? const Icon(SDGAIconsStroke.fileValidation)
            : null,
        onChanged: _disabled
            ? null
            : (value) => setState(() => _checked = value),
      ),
      _ListType.switchTile => SDGASwitchListTile(
        title: Text(l10n.listSwitchTitle),
        focusNode: focusNode,
        value: _selected,
        subtitle: _showDescription ? Text(l10n.listSwitchSubtitle) : null,
        leading: _leadingIcon ? const Icon(SDGAIconsStroke.mail01) : null,
        onChanged: _disabled
            ? null
            : (value) => setState(() => _selected = value),
      ),
      _ListType.group => _buildGroup(),
      _ListType.longGroup => _buildLongGroup(),
    };
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingLG),
      child: child,
    );
  }

  Widget _buildGroup() {
    return SDGAListGroup(
      title: Text(l10n.listGroupTitle),
      children: [
        SDGAListTile(
          title: Text(l10n.listTileTitle),
          focusNode: focusNode,
          enabled: !_disabled,
          onTap: () {},
          subtitle: _showDescription ? Text(l10n.listTileSubtitle) : null,
          leading: _leadingIcon
              ? const Icon(SDGAIconsStroke.userAccount)
              : null,
          trailing: _trailingIcon
              ? const Icon(SDGAIconsStroke.arrowRight01)
              : null,
        ),
        SDGASwitchListTile(
          title: Text(l10n.listSwitchTitle),
          value: _selected,
          subtitle: _showDescription ? Text(l10n.listSwitchSubtitle) : null,
          leading: _leadingIcon ? const Icon(SDGAIconsStroke.mail01) : null,
          onChanged: _disabled
              ? null
              : (value) => setState(() => _selected = value),
        ),
      ],
    );
  }

  Widget _buildLongGroup() {
    // Scrolls inside its card and builds only the rows on screen.
    return SDGAListGroup.builder(
      maxHeight: 320,
      itemCount: 300,
      itemBuilder: (context, index) => SDGAListTile(
        title: Text(l10n.dropdownOption(index + 1)),
        focusNode: index == 0 ? focusNode : null,
        enabled: !_disabled,
        onTap: () {},
        subtitle: _showDescription ? Text(l10n.listTileSubtitle) : null,
        leading: _leadingIcon ? const Icon(SDGAIconsStroke.userAccount) : null,
        trailing: _trailingIcon
            ? const Icon(SDGAIconsStroke.arrowRight01)
            : null,
      ),
    );
  }

  Widget _buildRadioTiles() {
    final titles = [l10n.cityRiyadh, l10n.cityJeddah, l10n.cityDammam];
    // Several tiles in one RadioGroup, so the arrow keys can move the
    // selection between them.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RadioGroup<int>(
          groupValue: _radioValue,
          onChanged: (value) => setState(() => _radioValue = value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < titles.length; i++)
                SDGARadioListTile<int>(
                  title: Text(titles[i]),
                  focusNode: i == 0 ? focusNode : null,
                  value: i,
                  toggleable: true,
                  enabled: !_disabled,
                  style: _style,
                  subtitle: _showDescription
                      ? Text(l10n.listRadioSubtitle)
                      : null,
                  leading: _leadingIcon
                      ? const Icon(SDGAIconsStroke.location01)
                      : null,
                ),
            ],
          ),
        ),
        const SizedBox(height: SDGANumbers.spacingXL),
        buildHintText(l10n.radioKeyboardHint),
      ],
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.propType,
        value: _typeLabel(_type),
        values: _ListType.values,
        getText: _typeLabel,
        onSelected: (item) => setState(() => _type = item),
      ),
      if (_type == _ListType.radioTile || _type == _ListType.checkboxTile)
        buildSelectionProperty(
          title: l10n.propStyle,
          value: _styleLabel(_style),
          values: SDGAToggleableStyle.values,
          getText: _styleLabel,
          onSelected: (item) => setState(() => _style = item),
        ),
      _switch(l10n.propDisabled, _disabled, (v) => _disabled = v),
      _switch(
        l10n.listShowDescription,
        _showDescription,
        (v) => _showDescription = v,
      ),
      _switch(l10n.propLeadingIcon, _leadingIcon, (v) => _leadingIcon = v),
      if (_type == _ListType.tile ||
          _type == _ListType.group ||
          _type == _ListType.longGroup)
        _switch(l10n.propTrailingIcon, _trailingIcon, (v) => _trailingIcon = v),
      if (_type == _ListType.switchTile || _type == _ListType.group)
        _switch(l10n.propSelected, _selected, (v) => _selected = v),
      if (_type == _ListType.radioTile)
        _switch(
          l10n.propSelected,
          _radioValue != null,
          (v) => _radioValue = v ? 0 : null,
        ),
      if (_type == _ListType.checkboxTile) ...[
        _switch(l10n.listChecked, _checked ?? false, (v) => _checked = v),
        _switch(l10n.listIndeterminate, _tristate && _checked == null, (v) {
          _tristate = v;
          _checked = v ? null : false;
        }),
      ],
    ];
  }

  Widget _switch(String title, bool value, void Function(bool) update) {
    return buildSwitchProperty(
      title: title,
      value: value,
      onChanged: (v) => setState(() => update(v)),
    );
  }

  String _typeLabel(_ListType type) => switch (type) {
    _ListType.tile => l10n.listTypeTile,
    _ListType.switchTile => l10n.listTypeSwitch,
    _ListType.radioTile => l10n.listTypeRadio,
    _ListType.checkboxTile => l10n.listTypeCheckbox,
    _ListType.group => l10n.listTypeGroup,
    _ListType.longGroup => l10n.listTypeLongGroup,
  };

  String _styleLabel(SDGAToggleableStyle style) => switch (style) {
    SDGAToggleableStyle.neutral => l10n.optNeutral,
    SDGAToggleableStyle.brand => l10n.optBrand,
  };
}
