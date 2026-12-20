import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

enum _ButtonType {
  button,
  icon,
  destructiveButton,
  destructiveIcon,
  menu,
  fab,
  close;

  String label(AppLocalizations l10n) => switch (this) {
    _ButtonType.button => l10n.buttonsTypeButton,
    _ButtonType.icon => l10n.buttonsTypeIcon,
    _ButtonType.destructiveButton => l10n.buttonsTypeDestructive,
    _ButtonType.destructiveIcon => l10n.buttonsTypeDestructiveIcon,
    _ButtonType.menu => l10n.buttonsTypeMenu,
    _ButtonType.fab => l10n.buttonsTypeFab,
    _ButtonType.close => l10n.buttonsTypeClose,
  };

  bool get hasLabel =>
      this == _ButtonType.button ||
      this == _ButtonType.destructiveButton ||
      this == _ButtonType.menu ||
      this == _ButtonType.fab;

  bool get destructive =>
      this == _ButtonType.destructiveButton ||
      this == _ButtonType.destructiveIcon;
}

String _styleLabel(AppLocalizations l10n, SDGAButtonStyle style) =>
    switch (style) {
      SDGAButtonStyle.primaryBrand => l10n.buttonsStylePrimaryBrand,
      SDGAButtonStyle.primaryNeutral => l10n.buttonsStylePrimaryNeutral,
      SDGAButtonStyle.secondary => l10n.optSecondary,
      SDGAButtonStyle.secondaryOutline => l10n.buttonsStyleSecondaryOutline,
      SDGAButtonStyle.subtle => l10n.buttonsStyleSubtle,
      SDGAButtonStyle.transparent => l10n.buttonsStyleTransparent,
    };

String _destructiveStyleLabel(
  AppLocalizations l10n,
  SDGADestructiveButtonStyle style,
) => switch (style) {
  SDGADestructiveButtonStyle.primary => l10n.optPrimary,
  SDGADestructiveButtonStyle.secondary => l10n.optSecondary,
  SDGADestructiveButtonStyle.secondaryOutline =>
    l10n.buttonsStyleSecondaryOutline,
  SDGADestructiveButtonStyle.subtle => l10n.buttonsStyleSubtle,
  SDGADestructiveButtonStyle.transparent => l10n.buttonsStyleTransparent,
};

String _closeSizeLabel(AppLocalizations l10n, SDGACloseButtonSize size) =>
    switch (size) {
      SDGACloseButtonSize.xSmall => l10n.optExtraSmall,
      SDGACloseButtonSize.small => l10n.optSmall,
      SDGACloseButtonSize.medium => l10n.optMedium,
      SDGACloseButtonSize.large => l10n.optLarge,
    };

class ButtonsPage extends BaseComponentsPage {
  const ButtonsPage({super.key});

  @override
  State<ButtonsPage> createState() => _ButtonsPageState();
}

class _ButtonsPageState extends BaseComponentsPageState<ButtonsPage> {
  _ButtonType _type = _ButtonType.button;
  SDGAWidgetSize _size = SDGAWidgetSize.large;
  SDGACloseButtonSize _closeSize = SDGACloseButtonSize.large;
  SDGAButtonStyle _style = SDGAButtonStyle.primaryBrand;
  SDGAFabButtonStyle _fabStyle = SDGAFabButtonStyle.primaryBrand;
  SDGADestructiveButtonStyle _destructiveStyle =
      SDGADestructiveButtonStyle.primary;
  bool _allStyles = false;
  bool _disabled = false;
  bool _onColor = false;
  bool _leadingIcon = true;
  bool _trailingIcon = false;
  bool _showLabel = true;
  bool _longLabel = false;
  bool _singleLine = false;
  bool _loading = false;
  bool _badge = false;

  /// Menu and close buttons have no loading state.
  bool get _canLoad => _type != _ButtonType.menu && _type != _ButtonType.close;

  int? get _maxLines => _longLabel && _singleLine ? 1 : null;

  VoidCallback? get _onPressed => _disabled ? null : () {};

  @override
  Key? get contentKey => ValueKey(_type);

  @override
  bool get wrapWithFill => !_allStyles;

  @override
  Color? get backgroundColor =>
      _onColor ? SDGAColorScheme.of(context).backgrounds.saFlag : null;

  Widget _label() {
    if (_longLabel) return Text(l10n.buttonsLongText);
    return Text(switch (_type) {
      _ButtonType.destructiveButton => l10n.delete,
      _ButtonType.menu => l10n.buttonsMenuLabel,
      _ButtonType.fab => l10n.buttonsFabLabel,
      _ => l10n.buttonsLabel,
    });
  }

  @override
  Widget buildContent() {
    final bool canShowAll = _canShowAllStyles;
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: _allStyles && canShowAll
          ? Wrap(
              spacing: SDGANumbers.spacingXL,
              runSpacing: SDGANumbers.spacingXL,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (index, style) in _styles.indexed)
                  _buildButton(style: style, focus: index == 0),
              ],
            )
          : _buildButton(focus: true),
    );
  }

  bool get _canShowAllStyles => _type != _ButtonType.close;

  List<Object> get _styles => switch (_type) {
    _ButtonType.destructiveButton ||
    _ButtonType.destructiveIcon => SDGADestructiveButtonStyle.values,
    _ButtonType.fab => SDGAFabButtonStyle.values,
    _ => SDGAButtonStyle.values,
  };

  /// [style] overrides the selected style (for "show all styles").
  Widget _buildButton({Object? style, required bool focus}) {
    final FocusNode? node = focus ? focusNode : null;
    final SDGAButtonStyle buttonStyle = style is SDGAButtonStyle
        ? style
        : _style;
    final SDGADestructiveButtonStyle destructiveStyle =
        style is SDGADestructiveButtonStyle ? style : _destructiveStyle;
    final SDGAFabButtonStyle fabStyle = style is SDGAFabButtonStyle
        ? style
        : _fabStyle;
    final Widget? leading = _leadingIcon
        ? Icon(
            _type.destructive
                ? SDGAIconsStroke.delete02
                : SDGAIconsStroke.add01,
          )
        : null;
    final Widget? trailing = _trailingIcon
        ? const Icon(SDGAIconsStroke.checkmarkCircle02)
        : null;

    switch (_type) {
      case _ButtonType.button:
        return SDGAButton(
          loading: _loading,
          size: _size,
          style: buttonStyle,
          onColor: _onColor,
          leadingIcon: leading,
          trailingIcon: trailing,
          onPressed: _onPressed,
          focusNode: node,
          maxLines: _maxLines,
          child: _label(),
        );
      case _ButtonType.icon:
        return SDGAButton.icon(
          loading: _loading,
          badge: _badge ? const SDGABadge(count: 3) : null,
          icon: const Icon(SDGAIconsStroke.share08),
          tooltip: l10n.buttonsShare,
          size: _size,
          style: buttonStyle,
          onColor: _onColor,
          onPressed: _onPressed,
          focusNode: node,
        );
      case _ButtonType.destructiveButton:
        return SDGAButton.destructive(
          loading: _loading,
          size: _size,
          style: destructiveStyle,
          onColor: _onColor,
          leadingIcon: leading,
          trailingIcon: trailing,
          onPressed: _onPressed,
          focusNode: node,
          maxLines: _maxLines,
          child: _label(),
        );
      case _ButtonType.destructiveIcon:
        return SDGAButton.destructiveIcon(
          loading: _loading,
          icon: const Icon(SDGAIconsStroke.delete02),
          tooltip: l10n.delete,
          size: _size,
          style: destructiveStyle,
          onColor: _onColor,
          onPressed: _onPressed,
          focusNode: node,
        );
      case _ButtonType.menu:
        return SDGAButton.menu(
          size: _size,
          style: buttonStyle,
          leadingIcon: leading,
          onPressed: _onPressed,
          focusNode: node,
          maxLines: _maxLines,
          tooltip: _showLabel ? null : l10n.buttonsMenuLabel,
          child: _showLabel ? _label() : null,
        );
      case _ButtonType.close:
        return SDGAButton.close(
          size: _closeSize,
          onColor: _onColor,
          onPressed: _onPressed,
          focusNode: node,
        );
      case _ButtonType.fab:
        return SDGAButton.fab(
          loading: _loading,
          style: fabStyle,
          onColor: _onColor,
          icon: const Icon(SDGAIconsStroke.add01),
          onPressed: _onPressed,
          focusNode: node,
          maxLines: _maxLines,
          tooltip: _showLabel ? null : l10n.buttonsFabLabel,
          child: _showLabel ? _label() : null,
        );
    }
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.propType,
        value: _type.label(l10n),
        values: _ButtonType.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _type = item),
      ),
      if (_type == _ButtonType.close)
        buildSelectionProperty(
          title: l10n.propSize,
          value: _closeSizeLabel(l10n, _closeSize),
          values: SDGACloseButtonSize.values,
          getText: (item) => _closeSizeLabel(l10n, item),
          onSelected: (item) => setState(() => _closeSize = item),
        )
      else if (_type != _ButtonType.fab)
        buildSelectionProperty(
          title: l10n.propSize,
          value: _size.label(l10n),
          values: SDGAWidgetSize.values,
          getText: (item) => item.label(l10n),
          onSelected: (item) => setState(() => _size = item),
        ),
      ..._buildStyleProperties(),
      buildSwitchProperty(
        title: l10n.propDisabled,
        value: _disabled,
        onChanged: (v) => setState(() => _disabled = v),
      ),
      if (_canLoad)
        buildSwitchProperty(
          title: l10n.buttonsLoading,
          value: _loading,
          onChanged: (v) => setState(() => _loading = v),
        ),
      if (_type == _ButtonType.icon)
        buildSwitchProperty(
          title: l10n.buttonsBadge,
          value: _badge,
          onChanged: (v) => setState(() => _badge = v),
        ),
      if (_type != _ButtonType.menu)
        buildSwitchProperty(
          title: l10n.propOnColor,
          value: _onColor,
          onChanged: (v) => setState(() => _onColor = v),
        ),
      if (_type == _ButtonType.menu || _type == _ButtonType.fab)
        buildSwitchProperty(
          title: l10n.buttonsShowLabel,
          value: _showLabel,
          onChanged: (v) => setState(() => _showLabel = v),
        ),
      if (_type == _ButtonType.button ||
          _type == _ButtonType.destructiveButton ||
          _type == _ButtonType.menu)
        buildSwitchProperty(
          title: l10n.propLeadingIcon,
          value: _leadingIcon,
          onChanged: (v) => setState(() => _leadingIcon = v),
        ),
      if (_type == _ButtonType.button || _type == _ButtonType.destructiveButton)
        buildSwitchProperty(
          title: l10n.propTrailingIcon,
          value: _trailingIcon,
          onChanged: (v) => setState(() => _trailingIcon = v),
        ),
      if (_type.hasLabel) ...[
        buildSwitchProperty(
          title: l10n.controlsLongLabel,
          value: _longLabel,
          onChanged: (v) => setState(() => _longLabel = v),
        ),
        if (_longLabel)
          buildSwitchProperty(
            title: l10n.buttonsSingleLine,
            value: _singleLine,
            onChanged: (v) => setState(() => _singleLine = v),
          ),
      ],
    ];
  }

  List<Widget> _buildStyleProperties() {
    if (_type == _ButtonType.close) return const [];
    final Widget allStyles = buildSwitchProperty(
      title: l10n.buttonsAllStyles,
      value: _allStyles,
      onChanged: (v) => setState(() => _allStyles = v),
    );
    final Widget style = switch (_type) {
      _ButtonType.destructiveButton ||
      _ButtonType.destructiveIcon => buildSelectionProperty(
        title: l10n.propStyle,
        value: _destructiveStyleLabel(l10n, _destructiveStyle),
        values: SDGADestructiveButtonStyle.values,
        getText: (item) => _destructiveStyleLabel(l10n, item),
        onSelected: (item) => setState(() => _destructiveStyle = item),
      ),
      _ButtonType.fab => buildSelectionProperty(
        title: l10n.propStyle,
        value: _styleLabel(l10n, _fabStyle.normalStyle),
        values: SDGAFabButtonStyle.values,
        getText: (item) => _styleLabel(l10n, item.normalStyle),
        onSelected: (item) => setState(() => _fabStyle = item),
      ),
      _ => buildSelectionProperty(
        title: l10n.propStyle,
        value: _styleLabel(l10n, _style),
        values: SDGAButtonStyle.values,
        getText: (item) => _styleLabel(l10n, item),
        onSelected: (item) => setState(() => _style = item),
      ),
    };
    return [allStyles, if (!_allStyles) style];
  }
}
