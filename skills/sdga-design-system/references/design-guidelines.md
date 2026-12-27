# SDGA design guidelines: the DGA foundations, mapped to tokens

`foundations.md` says *how* to read a token. This file says *which* token to pick and why, following the DGA Platforms Code foundations (design.dga.gov.sa → Guidelines → Foundations: Color system, Typography, Layout and spacing, Iconography, Elevation). Each rule is restated in Flutter terms with the matching `SDGA*` token. Contrast figures were computed from the `SDGAColors` palette in this package, not copied from the site.

**Desktop vs mobile.** The DGA website documents the desktop/web Figma kit. This package's widgets were designed from the DGA mobile Figma kit. The foundations (palette, type scale, spacing scale, icon set) are shared, but component sizes, shadows and some variants differ. Where this file and the package disagree, follow the package in app code; the maintainer decides whether the package should change.

Use this when choosing colors, type, spacing or elevation for app screens, when reviewing a design for accessibility, or when a user asks "what does the DGA guideline say about X".

## Contents
1. [Color](#1-color) (palettes and their roles, the neutral-first rule, semantic colors, gradients)
2. [Contrast and accessible color pairs](#2-contrast-and-accessible-color-pairs)
3. [Typography](#3-typography) (display vs text, weights, the Saudi Font)
4. [Layout, spacing and breakpoints](#4-layout-spacing-and-breakpoints)
5. [Iconography](#5-iconography)
6. [Elevation and blur](#6-elevation-and-blur)
7. [Accessibility checklist for Flutter](#7-accessibility-checklist-for-flutter)
8. [Where the package differs from the site](#8-where-the-package-differs-from-the-site)

---

## 1. Color

### 1.1 Principles
- **Color serves a purpose.** Every use of color should support a message or status the user can identify. Color for decoration only is discouraged.
- **Start neutral.** Build surfaces from neutrals (`backgrounds.white`, `.body`, `.card`) so that the few colored elements (primary action, status) stand out. Large colored areas make a screen confusing and harder to scan.
- **Don't overuse dark colors** on unimportant elements; it makes the interface crowded.
- **Be consistent.** The same color must mean the same thing across the app.

### 1.2 Palettes and what they are for

| DGA palette | Meaning / use | Package swatch | Typical tokens |
|---|---|---|---|
| Neutral (black, white, grays) | Surfaces, text, layout, borders, state changes | `SDGAColors.neutral`, `.black`, `.white` | `backgrounds.white/body/card`, `texts.*Paragraph`, `borders.neutral*` |
| Primary (green) | Brand identity: primary actions, selected states, links, key highlights. Symbolizes growth, unity and the Saudi flag. | `SDGAColors.primary` (base 600 `#1B8354`) | `backgrounds.primary`, `texts.primary`, `buttons.backgroundPrimary*`, `links.primary*` |
| Secondary: Gold | Accent for emphasis, prestige, exclusivity. Use sparingly. | `SDGAColors.secondaryGold` | `backgrounds.secondary*`, `texts.secondary*` |
| Secondary: Lavender | Soft accent for contrast or elegance. Use judiciously. | `SDGAColors.tertiaryLavender` (base **500**) | `backgrounds.tertiary*`, `texts.tertiary*` |
| Semantic: Error (red) | Errors, validation failures, destructive actions | `SDGAColors.red` | `texts.error`, `backgrounds.error/error50`, `borders.error`, `SDGAAlertType.error` |
| Semantic: Warning (yellow) | Caution; needs careful attention | `SDGAColors.yellow` | `texts.warning`, `backgrounds.warning50`, `SDGAAlertType.warning` |
| Semantic: Info (blue) | Neutral information, tips, notices | `SDGAColors.blue` | `texts.info`, `backgrounds.info50`, `SDGAAlertType.info` |
| Semantic: Success (green) | Completed actions, positive outcomes | `SDGAColors.green` | `texts.success`, `backgrounds.success50`, `SDGAAlertType.success` |

Rules for semantic colors:
- **Match the meaning exactly.** A critical failure is `error`, never `info`; an informational note is never red. Prefer `SDGAAlertType` / `SDGAWidgetColor` on alert, toast, card and icon widgets over picking colors by hand.
- **Never use semantic colors for decoration**, e.g. a green card background just because it looks nice. Use primary/secondary for brand accents.
- **Pair color with another cue** (icon, text, shape). `SDGAInlineAlert`, `SDGANotificationToast` and `SDGAFeedbackIcon` already do this; keep their icons on.
- Success green (`SDGAColors.green`, `#079455`) is **not** the brand green (`SDGAColors.primary`, `#1B8354`). Use `primary` for brand, `success` for status.

### 1.3 Gradients
The DGA palette includes gradients for hero and marketing backgrounds. The package ships no gradient tokens. If a design needs one, build it from palette shades (for example `SDGAColors.primary.shade800` → `SDGAColors.primary.shade600`) and keep text on it at ≥ 4.5:1 against the *lightest* stop.

### 1.4 Tokens over hex
The DGA site says every palette value is a global token and every contextual use is an alias token. In this package: `SDGAColors.*` = global tokens (static, ignore dark mode); `SDGAColorScheme.of(context).*` = alias tokens (light/dark aware). App code should use alias tokens.

## 2. Contrast and accessible color pairs

### 2.1 Required ratios (WCAG 2.1, which the DGA targets at level AA)

| Content | AA (required) | AAA (enhanced) |
|---|---|---|
| Normal text | 4.5:1 | 7:1 |
| Large text: ≥ 24 px regular, or ≥ 18.5 px bold (the DGA wording) | 3:1 | 4.5:1 |
| UI components and meaningful graphics (borders of inputs, icons that carry meaning, focus rings) | 3:1 | – |

Disabled controls (`globals.textDefaultDisabled`, neutral 400) are exempt, which is why they look faint.

In `SDGATextStyles` terms, "large" means `display*` styles and `textExtraLarge*`/`textLarge*` in `Bold` or `SemiBold`. Every `textMedium*` and smaller style counts as **normal text** and needs 4.5:1.

### 2.2 The DGA rule of thumb
- On backgrounds of shade **≤ 400**, use dark text (the DGA lists gray 500, 600, 700, 950).
- On backgrounds of shade **≥ 500**, use white text.
- Example of a fail from the site: shade 300 background with 50% white text = 1.68:1.

The rule of thumb is too loose at the edges. Computed against this package's palette:

**Gray text on light surfaces** (ratio vs white | neutral 50 | neutral 100 | neutral 200 | neutral 300)
- neutral 500 (`texts.secondaryParagraph` in light): 4.78 | 4.57 | **4.34** | **3.86** | **3.27**. Passes only on white and neutral 50. On `neutral100` or darker, step up to neutral 600 or 700.
- neutral 600: 7.36 | 7.05 | 6.69 | 5.95 | 5.04. Safe on every light neutral.
- neutral 700 (`texts.primaryParagraph`) and darker: ≥ 6.9:1 everywhere up to neutral 300.

**White text on colored fills.** `backgrounds.primary/secondary/tertiary/error/info/success/warning` are the 600 shade (lavender 500) in **both** light and dark modes:

| Fill (token) | White text | Verdict |
|---|---|---|
| `backgrounds.primary` (green 600) | 4.75 | AA ✓ |
| `backgrounds.tertiary` (lavender 500) | 5.84 | AA ✓ |
| `backgrounds.error` (red 600) | 4.83 | AA ✓ |
| `backgrounds.info` (blue 600) | 4.57 | AA ✓ (barely) |
| `backgrounds.success` (green 600) | **3.91** | large text only |
| `backgrounds.warning` (yellow 600) | **3.49** | large text only |
| `backgrounds.secondary` (gold 600) | **2.30** | fails; use dark text (neutral 950 or `texts.defaultColor` in light) |

So white body text belongs on primary, tertiary, error and info fills. For a solid success or warning fill with small text, use the 700 shade (white on green 700 = 5.69, yellow 700 = 5.43) or use dark text. Gold needs dark text at every shade up to 700.

**Colored text on light surfaces.** `texts.error/info/success/warning` are shade 700 in light mode: all ≥ 5.4:1 on white and ≥ 4.9:1 on neutral 100 ✓. `texts.primary` (green 600) is 4.75 on white but **4.32 on neutral 100**, so on gray surfaces use `SDGAColors.primary.shade700` for small text or keep the text on white/body. Don't use any color's 500 shade as small text on white (green 500 = 2.76, yellow 500 = 2.35, blue 500 = 3.24).

**Tinted status surfaces** (alerts, tags): 700 text on its own 50 background is 5.2–6.3:1, and 800 on 100 is 6.5–7.5:1. Both pass. In dark mode the subtle tags are 300 text on a 900 tint (since 2.0.3), at least 5:1.

**Text on a tappable card.** In light mode, hover and press darken an `SDGACard` (`backgrounds.cardHovered`, `cardPressed`): `texts.secondaryParagraph` and `texts.primary` go from 4.8 to 4.1 hovered and 3.6 pressed. That is brief, but where it matters use `texts.primaryParagraph` in the card.

**Dark mode.** Light text tokens (`texts.*` shade 400, `texts.secondaryParagraph` = neutral 200) on `backgrounds.white` (neutral 950), `.body` (neutral 900) and `.card` (neutral 800) all pass. Avoid neutral 500 and lavender 500 as text in dark (≤ 3.9:1).

When in doubt, compute it. In a widget test: `(a.computeLuminance() + 0.05) / (b.computeLuminance() + 0.05)` with the lighter color first, and assert ≥ 4.5. Tools named by the DGA: WebAIM Contrast Checker, EightShapes Contrast Grid.

### 2.3 Don't rely on color alone
Errors need a message (`errorText` on `SDGAInputDecoration`), status needs an icon or label, links need an underline or icon besides the color, and selected states need a check, indicator or weight change. This matters for color-blind users and in high-contrast modes.

## 3. Typography

### 3.1 Two style families
- **Display** (`SDGATextStyles.display*`, 24–72 px): headings only, for attention and impact. Never use display styles for body copy, labels or UI controls.
- **Text** (`SDGATextStyles.text*`, 10–20 px): everything else, including body, labels, buttons, inputs and captions. The DGA says text styles should cover "the majority of informational copy".

Scale (size/line height, px): display 2XL 72/90, XL 60/72, L 48/60, M 36/44 (these four with −2% tracking), S 30/38, XS 24/32; text XL 20/30, L 18/28, M 16/24, S 14/20, XS 12/18, 2XS 10/14. This matches `SDGATextStyles` exactly.

A sensible mobile hierarchy:

| Role | Style |
|---|---|
| Screen title in content (not the app bar) | `displayExtraSmallBold` or `displaySmallBold` (`SDGAPageHeading` uses `displayExtraSmallSemiBold`) |
| Section heading | `textExtraLargeSemiBold` or `textLargeSemiBold` |
| Body | `textMediumRegular` (16/24) |
| Secondary / helper text | `textSmallRegular` (14/20) with `texts.secondaryParagraph` |
| Caption, metadata | `textExtraSmallRegular` (12/18) |
| Large-screen hero | `displayMedium*` and up; rarely right on phones |

### 3.2 Weights
IBM Plex Sans Arabic in four weights: Regular 400, Medium 500, SemiBold 600, Bold 700. The package bundles 100–700, but the DGA type system uses only these four. Don't use `w100`–`w300`.

### 3.3 Readability rules
- Body text no smaller than 14 px. Keep 16 px (`textMedium*`) as the default for reading. Avoid `textExtraExtraSmall` (10 px) for anything users must read.
- Line height ≥ 1.5× font size for body text (WCAG). `textMedium` 24/16 = 1.5 and `textSmall` 20/14 ≈ 1.43 are fine. Don't override `height` downwards.
- **Line length:** cap paragraphs at about **720 px** (the DGA paragraph max width). A screen body in `SDGAPageBody` gets this by default (`maxWidth: SDGAPageBody.formWidth`); elsewhere, on tablets and desktop, wrap long text in `ConstrainedBox(constraints: BoxConstraints(maxWidth: 720))`.
- Spacing between text blocks should be consistent and come from `SDGANumbers` (see §4).
- Respect the user's text scale. Don't clamp `MediaQuery.textScaler` to 1.0; test layouts at 200%.

### 3.4 The Saudi Font
The DGA also documents the **Saudi Font** (Ministry of Culture; Regular and Bold). It is **reserved for national and seasonal occasions** (National Day, Founding Day), and **for main headings only**, never for paragraphs or long text. It is **not bundled** in this package and requires a license from the Ministry of Culture. If a user wants it, add it to the app's own pubspec and apply it to display headings on the occasion screens only. Everything else stays IBM Plex Sans Arabic.

## 4. Layout, spacing and breakpoints

### 4.1 Spacing scale
The DGA scale (16 px base) is exactly `SDGANumbers.spacing*`: none 0, XXS 2, XS 4, SM 6, MD 8, LG 12, XL 16, 2XL 20, 3XL 24, 4XL 32, 5XL 40, 6XL 48, 7XL 64, 8XL 80, 9XL 96, 10XL 128, 11XL 160. Never type raw numbers for padding or gaps.

Practical defaults:
- Gap between a label and its control, or icon and text: `spacingXS`–`spacingMD` (4–8)
- Between related fields in a form: `spacingLG`–`spacingXL` (12–16)
- Between groups or sections: `spacing3XL`–`spacing4XL` (24–32)
- Screen padding: see containers below

Group related items with proximity and dividers (`SDGADivider`) or cards, not with color alone. Use whitespace generously; the DGA calls it out as reducing cognitive load.

### 4.2 Containers and widths

| Token (DGA) | Value | Flutter |
|---|---|---|
| container-padding-mobile | 16 | `EdgeInsetsDirectional.symmetric(horizontal: SDGANumbers.spacingXL)` |
| container-padding-desktop | 32 | `SDGANumbers.spacing4XL` |
| container-max-width-desktop | 1280 | `ConstrainedBox(constraints: BoxConstraints(maxWidth: 1280))`, centered |
| paragraph-max-width | 720 | max width for running text |

`SDGAPageBody` applies both: the side padding by breakpoint (`SDGAPageBody.horizontalPadding(context)`) and the content centered at `compactWidth` 480, `formWidth` 720 or `wideWidth` 1280 ([actions-and-display.md §30](actions-and-display.md#30-sdgapagebody-and-sdgapageheading)).

The DGA width scale for panels, dialogs and sheets (px): xxs 320, xs 384, sm 480, md 560, lg 640, xl 768, 2xl 1024, 3xl 1280, 4xl 1440, 5xl 1600, 6xl 1920. Useful as `maxWidth` for dialogs on tablets (e.g. 480 or 560) so they don't stretch edge to edge.

### 4.3 Breakpoints and grid

| Name | Width range | Columns (DGA guidance) | Screen padding |
|---|---|---|---|
| Small: mobile | 0–599 | 4 (2–4) | 16 |
| Medium: tablet | 600–959 | 8 | 16–32 |
| Large: desktop | 960–1279 | 12 | 32 |
| X-Large: desktop | ≥ 1280 | 12, content capped at 1280 | 32 |

Since 2.0.0 the package has the breakpoint tokens: `SDGABreakpoints.medium` (600), `.large` (960), `.extraLarge` (1280), all `static const double`, and the enum `SDGABreakpoint` (`small`, `medium`, `large`, `extraLarge`; `.minWidth`, `isAtLeast(other)`, `SDGABreakpoint.of(context)` from `MediaQuery.sizeOf`, `SDGABreakpoint.fromWidth(width)` for a `LayoutBuilder`). The widgets switch to their phone layout below `SDGABreakpoints.medium`. Don't type 600/960/1280 in app code:

```dart
final twoColumns = SDGABreakpoint.of(context).isAtLeast(SDGABreakpoint.large);
// or, in a const context:
const double kTwoColumnWidth = SDGABreakpoints.large;
```

Use `MediaQuery.sizeOf` (rebuilds only on size changes), or `LayoutBuilder` when the decision depends on the parent's width rather than the screen's. Design mobile-first, then add columns. A typical adaptation: `SDGANavigationBar` on small, `SDGADrawer` (or a rail) on large; single-column forms on small, two columns on large.

### 4.4 Alignment
- Align elements to a shared edge. In RTL the start edge is the right; use `AlignmentDirectional`, `EdgeInsetsDirectional`, `CrossAxisAlignment.start`.
- Mixed media and text: center the object (image, illustration, featured icon) and start-align the text.
- Use centered alignment deliberately to draw attention to one focal point, such as empty states, success screens and splash.
- Visual order must equal reading/focus order. Don't reorder with `Stack`/`Positioned` in ways that break traversal; use `FocusTraversalGroup`/`OrdinalSortKey` if you must.

### 4.5 Touch targets
WCAG (as quoted by the DGA) asks for interactive targets of at least **44 × 44**. In this package only `SDGAWidgetSize.large` buttons (min 44) meet that; `medium` is 40, `small` 32, and icon buttons are 24 (small) and 32 (medium). On touch screens:
- Prefer `size: SDGAWidgetSize.large` (the default) for primary actions.
- If a compact control is needed (dense toolbars, table rows), keep at least `spacingMD` between neighboring targets. Wrapping a small button in a larger `SizedBox` does **not** enlarge its hit area; the button only reacts inside its own constraints. When space allows, use the `large` size instead.
- Check with Flutter's built-in guideline in widget tests: `await expectLater(tester, meetsGuideline(androidTapTargetGuideline));` (48 × 48) or `iOSTapTargetGuideline` (44 × 44), and `meetsGuideline(textContrastGuideline)` for contrast.

## 5. Iconography

- **Icon set:** the DGA "Platforms Code Icons" = the `sdga_icons` package (`SDGAIconsStroke`, `SDGAIconsSolid`). Don't mix in Material `Icons.*` or other sets; mixed sets are the inconsistency the guideline is meant to prevent.
- **Sizes:**
  - Extra small 10, 14, 16: inside small buttons, badges, tags
  - Small 18, 20: small/medium components
  - **Medium 24: the default** for most UI
  - Large 28, 32: sparingly, for emphasis or spacious areas

  SDGA widgets already size their icons (e.g. button icons 16/20/24 for small/medium/large). Don't override `size:` on icons inside SDGA widgets; set it only on standalone `Icon`s, with the tokens (since 2.0.0) `SDGAIconSizes.extraExtraSmall` 12, `.extraSmall` 16, `.small` 20, `.medium` 24 (default), `.large` 28, `.extraLarge` 32: `Icon(SDGAIconsStroke.calendar03, size: SDGAIconSizes.small)`.
- **Icon containers** (DGA types → package):
  - Item icon → icon inside a component (button, link, list tile)
  - Featured icon → `SDGAFeaturedIcon` (sizes 32/40/48/56 with 16/20/24/28 glyphs)
  - Feedback response icon → `SDGAFeedbackIcon`
  - Rating stars → `SDGARatingBar`
  - Help icon → paired with `SDGATooltip`

  National flags, social, payment and integration logos are brand assets, not glyphs. Use the official artwork and never recolor it.
- **Meaning:** use an icon only for its established meaning (a trash can deletes; it doesn't "clear filters"). If the meaning isn't obvious, add a text label.
- **Accessibility:**
  - Icons that carry meaning on their own (icon-only buttons) need a label: `SDGAButton.icon(..., tooltip: 'حذف')`, or `Semantics(label: …)` / `Icon(semanticLabel: …)` for a standalone icon.
  - Decorative icons next to text should be excluded: `ExcludeSemantics` or leave `semanticLabel` null so they aren't announced twice.
  - Interactive icons need the 44 × 44 target (§4.5) and spacing around them.
  - Icons that convey state need 3:1 contrast against their background.

## 6. Elevation and blur

- **Purpose:** elevation shows hierarchy and distance from the surface. Use it to lift what is temporarily above the page (menus, dropdowns, dialogs, sheets, toasts) or to separate a card from a busy background.
- **Be subtle.** Prefer light shadows and small heights. Many stacked shadows or very large ones overwhelm the interface. On a plain `backgrounds.body`, a card often needs only a border (`borders.neutralSecondary`) or `shadowXS`/`shadowSmall`.
- **Scale** (`SDGAShadows`, color `#101828` at low opacity): `shadowXS` → `shadowSmall` → `shadowMedium` → `shadowLarge` → `shadowXL` → `shadow2XL` → `shadow3XL`, plus `shadowDrawer`. Rough mapping: XS/Small = cards and hovered rows; Medium = dropdowns, menus, popovers; Large/XL = floating panels, toasts; 2XL/3XL = dialogs and bottom sheets (the package's modal uses `shadow3XL`). Don't use `BoxShadow`s with other values; the DGA defines exactly these.
- **Shadows aren't theme-aware.** They are nearly invisible on dark surfaces. In dark mode, separate layers with surface color (`backgrounds.card` vs `.body`) and borders rather than heavier shadows.
- **Backdrop blur:** DGA blur levels are 8, 16, 24 and 40 (`ImageFilter.blur(sigmaX: …)` in a `BackdropFilter`). Use blur to push a background back behind a foreground layer, but check that text over or near it stays readable. `SDGADrawer` already applies its own blur. Blur is expensive on low-end devices; don't animate it on long lists.
- **Accessibility:** depth alone isn't a reliable cue. Give elevated or interactive surfaces a border or outline as well, and signal hover/focus/pressed with color or an outline change, not only a shadow change. Text on elevated surfaces still needs 4.5:1.

## 7. Accessibility checklist for Flutter

The DGA foundations' accessibility rules, in Flutter terms:

- [ ] Text contrast ≥ 4.5:1 (≥ 3:1 for large text); meaningful icons, input borders and focus indicators ≥ 3:1 (§2).
- [ ] Information never conveyed by color alone: errors have text, statuses have icons or labels (§2.3).
- [ ] Body text 14–16 px or larger with line height ≥ 1.5; layouts survive 200% text scale (§3.3).
- [ ] Touch targets ≥ 44 × 44 with spacing between them (§4.5).
- [ ] Reading order = visual order = focus order; works with TalkBack/VoiceOver and keyboard (§4.4).
- [ ] Related controls grouped (sections, `SDGACard`, `MergeSemantics` for label + control).
- [ ] Icon-only actions have labels; decorative icons are excluded from semantics (§5).
- [ ] Layout adapts to screen size and orientation (§4.3).
- [ ] Theme supports dark mode via tokens; respect the platform's high-contrast and reduce-motion settings (`MediaQuery.highContrastOf`, `MediaQuery.disableAnimationsOf`) where you add custom styling or animation.

## 8. Where the package differs from the site

Mention these if a user compares against the DGA site or the desktop Figma kit. Differences in component values are expected: the package was built from the mobile kit.
- **Shadows:** the website's shadow table has errors (`shadow-sm` listed as 10% + 6%, `shadow-lg` spread −6, `shadow-2xl` y-offset 240). The DGA Figma kit's effect styles (xs to 3xl) match `SDGAShadows` exactly; trust the package.
- **Site typos to ignore:** `spacing-7xl` is shown as "5rem" next to 64 px (it's 4rem/64 px, matching `spacing7XL`), and `width-xs` as "34rem" next to 384 px (24rem).
- **The DGA web guidance mentions CSS/HTML** (rem units, media queries, `aria-*`). The Flutter equivalents are logical pixels, `MediaQuery`/`LayoutBuilder`, and `Semantics`.
- **Not in the package:** gradient tokens, breakpoint constants, the Saudi Font, the paragraph max-width constant. Define these in the app as shown above.
