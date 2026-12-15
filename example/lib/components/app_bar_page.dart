import 'package:example/example.dart';
import 'package:example/main.dart';
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

enum _SDGAAppBarType {
  normal('Default'),
  main('Main');

  final String text;

  const _SDGAAppBarType(this.text);
}

class AppBarPage extends BaseComponentsPage {
  const AppBarPage({super.key});

  @override
  State<AppBarPage> createState() => _AppBarPageState();
}

class _AppBarPageState extends BaseComponentsPageState<AppBarPage> {
  HomeAppBarOptions? _options;
  bool _isInitialized = false;

  void _onOptionsUpdated() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _options = HomeAppBarOptionsWrapper.of(context).options;
      _options!.addListener(_onOptionsUpdated);
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _options?.removeListener(_onOptionsUpdated);
    super.dispose();
  }

  @override
  Key? get contentKey => ValueKey(_options?.isMain);

  @override
  bool get wrapWithFill => false;

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Page Content',
            style: SDGATextStyles.textLargeSemiBold.copyWith(
              color: colors.texts.defaultColor,
            ),
          ),
          const SizedBox(height: SDGANumbers.spacingMD),
          Text(
            'The app bar above is live and interactive.\nUse the properties panel to customize it.',
            textAlign: TextAlign.center,
            style: SDGATextStyles.textSmallRegular.copyWith(
              color: colors.texts.secondaryParagraph,
            ),
          ),
          if (_options?.showEndDrawer ?? false) ...[
            const SizedBox(height: SDGANumbers.spacingMD),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SDGANumbers.spacingLG,
              ),
              child: buildHintText(AppLocalizations.of(context)!.endDrawerHint),
            ),
          ],
          const SizedBox(height: SDGANumbers.spacing3XL),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Builder(
                builder: (context) {
                  return SDGAButton(
                    style: SDGAButtonStyle.secondary,
                    size: SDGAWidgetSize.large,
                    trailingIcon: const SDGAIcon(SDGAIconsStroke.menu02),
                    child: const Text('Open Drawer'),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  );
                },
              ),
              const SizedBox(width: SDGANumbers.spacingMD),
              SDGAButton(
                style: SDGAButtonStyle.secondary,
                size: SDGAWidgetSize.large,
                trailingIcon: SDGAIcon(
                  isLight ? SDGAIconsSolid.moon02 : SDGAIconsSolid.sun02,
                ),
                child: const Text('Toggle Theme'),
                onPressed: () => AppSettings.of(context).toggleTheme(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    if (_options == null) return [];

    return [
      _buildTypeProperty(),
      if (!_options!.isMain) ...[
        _buildShowLeadingProperty(),
        if (!_options!.showLeading) _buildAutomaticallyImplyLeadingProperty(),
        _buildShowSubtitleProperty(),
      ],
      _buildShowActionsProperty(),
      if (_options!.showActions) _buildActionsCountProperty(),
      _buildShowTabBarProperty(),
      _buildShowEndDrawerProperty(),
      if (_options!.showEndDrawer) _buildAutomaticallyImplyActionsProperty(),
    ];
  }

  Widget _buildTypeProperty() {
    final type = _options!.isMain
        ? _SDGAAppBarType.main
        : _SDGAAppBarType.normal;
    return buildSelectionProperty(
      title: 'Type',
      value: type.text,
      values: _SDGAAppBarType.values,
      getText: (item) => item.text,
      onSelected: (item) => _options!.isMain = item == _SDGAAppBarType.main,
    );
  }

  Widget _buildShowLeadingProperty() {
    return SDGASwitchListTile(
      value: _options!.showLeading,
      title: const Text('Show Leading'),
      onChanged: (value) => _options!.showLeading = value,
    );
  }

  Widget _buildAutomaticallyImplyLeadingProperty() {
    return SDGASwitchListTile(
      value: _options!.automaticallyImplyLeading,
      title: const Text('Auto Imply Leading'),
      onChanged: (value) => _options!.automaticallyImplyLeading = value,
    );
  }

  Widget _buildShowSubtitleProperty() {
    return SDGASwitchListTile(
      value: _options!.showSubtitle,
      title: const Text('Show Subtitle'),
      onChanged: (value) => _options!.showSubtitle = value,
    );
  }

  Widget _buildShowActionsProperty() {
    return SDGASwitchListTile(
      value: _options!.showActions,
      title: const Text('Show Actions'),
      onChanged: (value) => _options!.showActions = value,
    );
  }

  Widget _buildActionsCountProperty() {
    return buildSelectionProperty(
      title: 'Actions Count',
      value: _options!.actionsCount.toString(),
      values: [1, 2, 3],
      getText: (item) => item.toString(),
      onSelected: (item) => _options!.actionsCount = item,
    );
  }

  Widget _buildShowEndDrawerProperty() {
    return SDGASwitchListTile(
      value: _options!.showEndDrawer,
      title: const Text('Show End Drawer'),
      onChanged: (value) => _options!.showEndDrawer = value,
    );
  }

  Widget _buildAutomaticallyImplyActionsProperty() {
    return SDGASwitchListTile(
      value: _options!.automaticallyImplyActions,
      title: const Text('Auto Imply Actions'),
      subtitle: const Text('Shown when Show Actions is off'),
      onChanged: (value) => _options!.automaticallyImplyActions = value,
    );
  }

  Widget _buildShowTabBarProperty() {
    return SDGASwitchListTile(
      value: _options!.showTabBar,
      title: const Text('Show TabBar'),
      onChanged: (value) => _options!.showTabBar = value,
    );
  }
}
