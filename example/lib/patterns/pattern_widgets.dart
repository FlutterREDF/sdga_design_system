import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

// Building blocks the screen patterns share. Each is a small composition of
// SDGA widgets and tokens, so the screens read as the layout they are.

/// Below this width a screen uses its phone layout (DGA "Small" breakpoint).
const double kCompactWidth = 600;

/// From this width a screen uses its desktop layout (DGA "Large").
const double kExpandedWidth = 960;

/// Whether the window is phone sized.
bool isCompactWidth(BuildContext context) =>
    MediaQuery.sizeOf(context).width < kCompactWidth;

/// [children] in rows of equal-width cells, as many columns as fit cells of
/// at least [minChildWidth] (up to [maxColumns]), [gap] apart.
///
/// Each row is as high as its tallest cell and the cells stretch to it, so a
/// card whose text wraps doesn't leave its neighbours shorter.
class EqualHeightGrid extends StatelessWidget {
  const EqualHeightGrid({
    super.key,
    required this.children,
    required this.minChildWidth,
    this.maxColumns = 4,
    this.gap = SDGANumbers.spacingLG,
  });

  final List<Widget> children;
  final double minChildWidth;
  final int maxColumns;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final int columns =
            ((constraints.maxWidth + gap) / (minChildWidth + gap))
                .floor()
                .clamp(1, maxColumns);
        final double width =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            for (int i = 0; i < children.length; i += columns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: [
                    for (final child in children.skip(i).take(columns))
                      SizedBox(width: width, child: child),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A section heading, with an optional link or action at its end.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    final Widget title = Semantics(
      header: true,
      child: Text(
        text,
        style: SDGATextStyles.textLargeSemiBold.copyWith(
          color: colors.texts.display,
        ),
      ),
    );
    if (trailing == null) return title;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: title),
        const SizedBox(width: SDGANumbers.spacingLG),
        trailing!,
      ],
    );
  }
}

/// A request's status as a status tag.
class RequestStatusTag extends StatelessWidget {
  const RequestStatusTag(this.status, {super.key});

  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    return SDGATag.status(
      status: status.tagStatus,
      style: SDGATagStyle.subtle,
      label: Text(status.label(context.l10n)),
    );
  }
}

/// A request in a list: its service, number, status and date. Tapping it
/// opens the request.
class RequestCard extends StatelessWidget {
  const RequestCard({super.key, required this.request, required this.onTap});

  final ServiceRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = SDGAColorScheme.of(context);
    final String date = MaterialLocalizations.of(
      context,
    ).formatMediumDate(request.submitted);
    return SDGACard(
      effect: SDGACardEffect.stroke,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SDGAFeaturedIcon(
                icon: Icon(request.kind.icon),
                circular: true,
                size: SDGAFeaturedIconSizes.medium,
                style: SDGAFeaturedIconStyle.light,
                color: SDGAWidgetColor.neutral,
              ),
              const SizedBox(width: SDGANumbers.spacingLG),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.kind.title(l10n),
                      style: SDGATextStyles.textMediumSemiBold.copyWith(
                        color: colors.texts.defaultColor,
                      ),
                    ),
                    const SizedBox(height: SDGANumbers.spacingXS),
                    Text(
                      request.number,
                      style: SDGATextStyles.textSmallRegular.copyWith(
                        color: colors.texts.secondaryParagraph,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SDGANumbers.spacingMD),
              const Icon(SDGAIconsStroke.arrowRight01),
            ],
          ),
          const SizedBox(height: SDGANumbers.spacingLG),
          Wrap(
            spacing: SDGANumbers.spacingMD,
            runSpacing: SDGANumbers.spacingSM,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RequestStatusTag(request.status),
              Text(
                l10n.patternSubmittedOn(date),
                style: SDGATextStyles.textSmallRegular.copyWith(
                  color: colors.texts.secondaryParagraph,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// [text] as a left-to-right run, so numbers like "+966 5…" keep their order
/// in Arabic text.
String ltr(String text) => '\u2066$text\u2069';

/// Shows a toast the same way on every screen (DGA checklist #56).
void showPatternToast(
  BuildContext context, {
  required SDGAAlertType type,
  required IconData icon,
  required String title,
  String? message,
}) {
  showSDGANotificationToast(
    context: context,
    toast: SDGANotificationToast(
      type: type,
      icon: Icon(icon),
      title: Text(title),
      helperText: message == null ? null : Text(message),
    ),
  );
}

/// The route name of [ServicesHomeScreen], so [openPatternHome] can find it.
const String kPatternHomeRoute = 'patternHome';

/// A route to [ServicesHomeScreen], named [kPatternHomeRoute].
Route<void> patternHomeRoute() => MaterialPageRoute<void>(
  settings: const RouteSettings(name: kPatternHomeRoute),
  builder: (context) => const ServicesHomeScreen(),
);

/// Goes back to the services home: pops to it when it is below this screen,
/// or else leaves the current flow and opens it.
void openPatternHome(BuildContext context) {
  final NavigatorState navigator = Navigator.of(context);
  var found = false;
  navigator.popUntil((route) {
    found = route.settings.name == kPatternHomeRoute;
    return found || route.isFirst;
  });
  if (!found) navigator.push(patternHomeRoute());
}
