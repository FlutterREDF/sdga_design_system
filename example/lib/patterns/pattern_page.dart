import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// A catalog page that shows a whole screen built from SDGA widgets: live in
/// a phone-sized frame, and full screen from a button above it.
///
/// Subclasses override [BasePatternPageState.buildScreen], and
/// [BasePatternPageState.buildProperties] for the options that change the
/// screen (its state, a variant).
abstract class BasePatternPage extends BaseComponentsPage {
  const BasePatternPage({super.key});
}

abstract class BasePatternPageState<T extends BasePatternPage>
    extends BaseComponentsPageState<T> {
  /// The screen, configured from the page's properties.
  Widget buildScreen(BuildContext context);

  /// The properties the screen is built from. When one changes, the framed
  /// screen starts over, so it picks up the new values.
  List<Object?> get screenConfig => const [];

  /// The name of the screen's route, e.g. so the screens it opens can pop
  /// back to it.
  String? get routeName => null;

  @override
  bool get wrapWithFill => false;

  @override
  Key? get contentKey => ValueKey(Object.hashAll(screenConfig));

  void _openFullScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: routeName),
        builder: (context) => buildScreen(context),
      ),
    );
  }

  @override
  Widget buildContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
            top: SDGANumbers.spacingXL,
            start: SDGANumbers.spacingXL,
            end: SDGANumbers.spacingXL,
          ),
          child: SDGAButton(
            style: SDGAButtonStyle.secondary,
            leadingIcon: const Icon(SDGAIconsStroke.maximizeScreen),
            onPressed: _openFullScreen,
            child: Text(l10n.patternOpenFullScreen),
          ),
        ),
        PreviewFrame(
          width: 390,
          height: 720,
          child: _FramedScreen(routeName: routeName, builder: buildScreen),
        ),
      ],
    );
  }
}

/// The screen inside the frame, with its own [Navigator] so the screens it
/// opens stay in the frame, and a [MediaQuery] the size of the frame so its
/// layout decisions see a phone.
class _FramedScreen extends StatelessWidget {
  const _FramedScreen({required this.routeName, required this.builder});

  final String? routeName;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => MediaQuery(
        data: MediaQuery.of(context).copyWith(size: constraints.biggest),
        child: HeroControllerScope.none(
          child: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              settings: RouteSettings(name: routeName),
              builder: builder,
            ),
          ),
        ),
      ),
    );
  }
}
