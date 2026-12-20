# DGA compliance: the Platforms Code assessment checklist, in SDGA terms

The DGA audits government platforms against an official checklist ("قائمة التحقق لتطبيق نظام التصميم الموحد (كود المنصات)"). It has 56 criteria: **1–43 are essential** (المعايير الأساسية, mandatory) and **44–56 are secondary** (المعايير الثانوية, recommended). This file restates every criterion and says how an app built on `sdga_design_system` meets it, plus what to look for in code when reviewing.

Use it when a user asks whether a screen or app "passes DGA", wants a compliance review, is preparing an assessment submission, or asks why a rule exists. For the design reasoning behind foundations rules, see `design-guidelines.md`; for per-widget usage, see the "DGA usage" blocks in the widget references.

## Contents
1. [How the assessment works](#1-how-the-assessment-works)
2. [Running a review](#2-running-a-review)
3. [Essential: foundations (1–6)](#3-essential-foundations-16)
4. [Essential: templates (7–11)](#4-essential-templates-711)
5. [Essential: components (12–36)](#5-essential-components-1236)
6. [Essential: experience (37–43)](#6-essential-experience-3743)
7. [Secondary (44–56)](#7-secondary-4456)
8. [Rules that recur across components](#8-rules-that-recur-across-components)
9. [Arabic copy checklist](#9-arabic-copy-checklist)

---

## 1. How the assessment works

- **Categories:** Accessibility (WCAG, assistive tech), Consistency (uniform tokens and guidelines), Design (UI kit fidelity, responsive), Usability (clarity, flow, task completion).
- **Levels:** essential criteria must be met for the project to proceed; failing one blocks deployment until fixed and resubmitted. Secondary criteria aren't required for approval but count toward the score.
- **Score (1–10)** = share of criteria met: 10 = 91–100%, 9 = 81–90%, 8 = 71–80%, 7 = 61–70%, 6 = 51–60%, 5 = 41–50%, 4 = 31–40%, 3 = 21–30%, 2 = 10–20%, 1 = under 10%.
- **Process:** teams self-assess with the checklist throughout development (marking "حالة التنفيذ"/status per row, with evidence links), submit at least two weeks before the desired review date, and go through screening (1–2 days), detailed design/accessibility/usability review (3–10), feedback (11–15) and final approval (16–20). Evidence means screenshots, references and code snippets per criterion. Questions go to DS-DGA@dga.gov.sa.
- The checklist is written for web platforms and the DGA desktop Figma kit. This package's widgets were designed from the DGA mobile Figma kit, so they differ from the desktop kit in places (sizes, hover states, some variants). For a mobile app, apply each row to the equivalent screen or pattern, and read "use the component as defined" as "as the SDGA widget renders it": in app code the widget is the reference. Rows about web-only templates and components (digital stamp, footer, breadcrumb, table, sitemap) are N/A for apps.

## 2. Running a review

When asked to review code for DGA compliance:
1. Walk sections 3–7 in order. For each criterion give **Pass / Fail / Partial / N/A**, with evidence as `file:line` and one line of reasoning. N/A needs a reason (e.g. "no search screen").
2. Check the code, not intentions: grep for hard-coded `Color(0x…)`, `Colors.`, raw `EdgeInsets` numbers, `fontFamily`, Material widgets that have an SDGA equivalent (`ElevatedButton`, `TextField`, `showDialog`, `Checkbox`, `Switch`, `AlertDialog`, `SnackBar`, `Tooltip`, `Chip`/`FilterChip`, `Slider`, `LinearProgressIndicator`, `CircularProgressIndicator`), `Icons.`, `TextStyle(` without `SDGATextStyles`.
3. Report essential failures first; they block approval. Then secondary items. Give an approximate score from the share of applicable criteria met.
4. Offer fixes using SDGA widgets and tokens; never suggest restyling an SDGA component to pass (the checklist forbids altering components).

## 3. Essential: foundations (1–6)

| # | Criterion | How to meet it with SDGA | What to check |
|---|---|---|---|
| 1 | Platforms Code v1.0 is correctly implemented | Use `sdga_design_system` widgets and `applySDGATheme()` on both themes | Theme installed; SDGA widgets used instead of Material equivalents |
| 2 | Approved colours only, via colour tokens (backgrounds, text, …) without modification; elements on coloured backgrounds use the component's **On Color** property for contrast | `SDGAColorScheme.of(context)` tokens. On brand/dark surfaces use each widget's on-colour variant: `onColor: true` on `SDGAButton` (also `.destructive`/`.destructiveIcon`) and `SDGAContentSwitcher`; `style: SDGAWidgetStyle.onColor` on `SDGALink`, `SDGASpinner`, `SDGAChip` and `SDGARadialStepper`; `color: SDGATagColor.onColor` on `SDGATag` | No hex colours, `Colors.*`, `.withOpacity` tweaks on tokens; contrast pairs per `design-guidelines.md` §2 |
| 3 | Approved font (IBM Plex Sans Arabic), proper heading weights, responsive typography; Display and Text typography tokens | `SDGATextStyles.display*` for headings, `text*` for everything else; set ThemeData `fontFamily` so plain Material text matches | No other `fontFamily`, no ad-hoc `TextStyle(fontSize:)`; display styles not used for body |
| 4 | Spacing from the Platforms Code scale (4, 8, 16 …) using **global** spacing tokens; no custom spacing on elements | `SDGANumbers.spacing*` for every padding, gap and margin | No raw numbers in `EdgeInsets`/`SizedBox`; don't pad inside SDGA components to change their internal spacing |
| 5 | Responsive across sizes and orientations; columns rearrange for mobile/tablet/desktop; fully usable on mobile (touch, viewport, navigation) | Breakpoints 600/960/1280, `MediaQuery.sizeOf`/`LayoutBuilder`, 44 px targets (`design-guidelines.md` §4) | Landscape and tablet layouts; no overflow at 200% text scale; nothing unreachable on small screens |
| 6 | Approved icons only, unmodified size and colour. Status colours (success/error/warning/info) only for status icons; general/classification icons in neutral or primary. Icons **> 24 px** use the Featured icon. Missing icon → design per guidelines and request approval | `sdga_icons` (`SDGAIconsStroke`/`SDGAIconsSolid`); `SDGAFeaturedIcon` for large icons; `SDGAFeedbackIcon` for status | No `Icons.*` or other icon packs; no `Icon(size: 32+)` standalone; no red/green/yellow icons for decoration |

The approval form for a new icon is linked from the checklist (survey.dga.gov.sa).

## 4. Essential: templates (7–11)

These target web platforms. Apply them when an app has the equivalent screen; otherwise mark N/A.

| # | Criterion | Notes for an SDGA app |
|---|---|---|
| 7 | **Home page** template: hero section in an approved type (image, colour background, object). Informational platform → news/info section directly under the hero; service platform → services section first. Template-like sections (e.g. partners) use the standard design; new sections use approved foundations and components | On an app home screen: lead with the platform's primary purpose (services list for service apps). Build new sections only from SDGA widgets and tokens |
| 8 | **Service page** template, keeping its exact terms and headings: Steps, Requirements, Required Documents, Service Details card, etc. Includes the **rating** section and **feedback** section unmodified | Keep the DGA headings verbatim, in Arabic first (الخطوات، الشروط، المستندات المطلوبة …). Rating: `SDGARatingBar`; steps: `SDGAStepper` or an ordered list; details: `SDGACard` |
| 9 | **e-Participation** template: the 8 main sections as given; without subpages, use the in-section links | Web platform requirement; N/A for most apps |
| 10 | **Search** template: search bar on the results page, relevant and fast results, results grouped by the platform's categories with user filters (type, date) | Keep the query field visible on the results screen; group results; filter with `showSDGAFilterPanel` + `SDGAFilterPanel`, show the trigger as `SDGAFilterButton` and applied filters as `SDGAFilterBar` (see `filtration.md`) |
| 11 | **Digital stamp** at the top of the page, certificate number linked to its page, at most two secondary elements beside it | Web-only; not planned for this package (N/A for apps) |

## 5. Essential: components (12–36)

Two rules apply to **every** component row below:
- **Use it as defined**: shape, radius, colour, spacing unchanged. In Flutter: don't wrap SDGA widgets to restyle them, don't override their internal padding or colours, don't rebuild them from Material parts.
- **Support its states.** SDGA widgets render the interactive states themselves (hover, pressed, focus ring); your job is to wire the inputs that drive them: a non-null callback for enabled, `null` for disabled, `readOnly`/`readonly` where listed, and the selection value.

| # | Component | Required states / extra rules | SDGA |
|---|---|---|---|
| 12 | Button | Default, Hovered, Pressed, Selected, Focused, Disabled | `SDGAButton` (+ named constructors); disabled = `onPressed: null` |
| 13 | Dropdown input | Default, Hovered, Pressed, Focused, Read-only, Disabled. Only the list items may change | `SDGADropdownInput` (`readOnly`) |
| 14 | Link | Default, Hovered, Pressed, Focused, **Visited**, Disabled. **External links carry the external-link icon** | `SDGALink(visited: …, icon: Icon(SDGAIconsStroke.linkSquare01))` for external targets |
| 15 | Accordion | Default, Hovered, Pressed, Focused, Disabled; Expanded/Collapsed | `SDGAAccordionList`/`SDGAAccordion` (`disabled`) |
| 16 | Menu | Default, Hovered, Pressed, Focused, Disabled; Selected | `SDGAMenu` |
| 17 | Content switcher | Normal, Hovered, Focused; Selected | `SDGAContentSwitcher` (controlled) |
| 18 | Notifications | **Temporary → Notification Toast. Persistent → Inline Alert. High-priority persistent at the top of the page → Notification.** Type matches context (success only for completed actions). Interactive alerts are dismissible | `SDGANotificationToast`, `SDGAInlineAlert`, `SDGABanner`; `SDGAAlertType` by meaning |
| 19 | Modal | For confirmations, feedback and important alerts only; **not for extensive data entry** (use a full form screen) | `showSDGADialog` + `SDGAAlertDialog`/`SDGAContentDialog`; `showSDGAModal` for short sheets |
| 20 | File upload | Default, Drag+Hover, Disabled; Uploaded/Not uploaded. Show file name, type and status (uploading/completed/failed) with a remove action. Clear messages for failure, oversize, unsupported type, with how to fix | `SDGAFileInput` |
| 21 | Checkbox | Default, Hovered, Focused, Read-only, Disabled; Checked/Unchecked/Indeterminate | `SDGACheckbox` (`readonly`, `tristate`) |
| 22 | Radio | Default, Hovered, Focused, Read-only, Disabled; Selected/Unselected | `SDGARadio` in `RadioGroup<T>` (`readonly`, `enabled`) |
| 23 | Switch | Default, Hovered, Focused, Disabled; On/Off | `SDGASwitch` (no read-only state; none is required) |
| 24 | Textarea | Default, Hovered, Pressed, Focused, Read-only, Disabled. Consistent placeholder and helper text; clear errors with how to resolve | Multi-line `SDGATextFormField` (`maxLines`), `SDGAInputDecoration(hintText, helperText, errorText)` |
| 25 | Tabs | Default, Hovered, Focused, Disabled; Selected/Unselected. Clear labels, balanced across tabs | `SDGATabBar` |
| 26 | Tags | Status colours only for status; general/classification tags in neutral or primary | `SDGATag` |
| 27 | Footer | Grouped links with headings; mandatory official links, logos, contact info, privacy policy | Web-only; not planned for this package (N/A for apps). In apps, put the privacy policy and contact info where users expect them (drawer, settings, about) |
| 28 | Card | Default, Hover, Focused, Disabled. Only internal alignment or inner spacing may change. Use the defined variants (content, image, shadow/no shadow). **Clickable cards need a clear CTA button**; informational cards don't. A card that only navigates (a service, a request in a list) may be tappable as a whole (`onTap`) with a trailing chevron as its affordance; a card with content plus an action needs a visible button or link | `SDGACard` (`effect: SDGACardEffect.shadow/noShadow`, `enabled`) |
| 29 | Navigation header | Tab/submenu states incl. Selected; responsive; external items show the external-link icon | `SDGAAppBar`, `SDGADrawer`, `SDGANavigationBar` |
| 30 | Breadcrumb | Current page disabled; matches sitemap hierarchy | Web-only; not planned for this package (N/A for apps) |
| 31 | Avatar | Only the three contexts: initials, image, icon | `SDGAAvatar.initials` / `.image` / `.icon` |
| 32 | Rating | Normal, Pressed; Selected, Half | `SDGARatingBar` (`allowFractions` for half stars); after a transaction, the ready-made `showSDGARatingSheet` (stars + optional comment, see `overlays-and-feedback.md` §14) |
| 33 | Tooltip | Placement top/bottom/right/left; alignment start/centre/end | `SDGATooltip(preferredPosition: SDGATooltipPosition.…)`; alignment isn't a separate parameter |
| 34 | Text input | Default, Hovered, Pressed, Focused, Read-only, Disabled; consistent placeholder/helper; clear errors | `SDGATextField`/`SDGATextFormField` (`readOnly`, `enabled`) |
| 35 | Table | As defined | Web-only; not planned for this package (N/A for apps) |
| 36 | Date picker | Default, Hovered, Pressed, Focused, Disabled; Selected, Today, Next/Prev | `showSDGADatePicker`, `SDGACalendarDatePicker` (see `dates.md`) |

## 6. Essential: experience (37–43)

| # | Criterion | How to meet it in an app |
|---|---|---|
| 37 | **Sitemap** built from the navigation (header, footer, breadcrumb), comprehensive and current | Web requirement. For apps, keep a documented screen map that matches the drawer/navigation bar structure |
| 38 | **Interaction feedback**: immediate visual response on buttons/links; natural gestures (swipe, long press, scroll) on touch; important buttons/content never hidden behind animation or requiring extra interaction | SDGA widgets give pressed/focus feedback; keep `onLongPress` where meaningful; don't fade in primary actions or hide them behind scroll-triggered animations |
| 39 | **Arabic first**: Arabic is the primary language with high-quality wording; other languages secondary; switching language changes all content with nothing lost | Default `locale: Locale('ar')`, RTL layouts (`EdgeInsetsDirectional`), every string localised in both languages, no hard-coded English |
| 40 | **User feedback mechanism**: a clear way to send feedback (standard evaluation form), with a confirmation after sending | `showSDGARatingSheet` after a transaction, or a feedback/rating screen using `SDGARatingBar` and `SDGATextFormField`; after submit call `showSDGANotificationToast(context: context, toast: SDGANotificationToast(type: SDGAAlertType.success, ...))` |
| 41 | **Privacy and security notices** visible without searching; linked at key points (login, registration, data collection); in familiar places (footer, first-visit popup) | Privacy link on login/registration and data-entry screens (`SDGALink`), in settings/drawer, and a first-launch notice |
| 42 | **Consistent terminology**: one term per concept across screens, following the approved language guide; clear, no synonyms for the same action | Centralise strings (ARB files); same label for the same action everywhere (don't mix "حفظ" and "تخزين") |
| 43 | **Consistent error handling**: same visual style and placement in the same context (e.g. every field shows errors the same way); clear, concise, unified wording that explains the fix (e.g. "تم حفظ البيانات بنجاح", "الرجاء إدخال البريد الإلكتروني") | Field errors through `SDGAInputDecoration.errorText`/validators only; screen-level errors through `SDGAInlineAlert`; transient results through toasts. One phrasing pattern for all messages |

## 7. Secondary (44–56)

| # | Criterion | SDGA notes |
|---|---|---|
| 44 | Navigation drawer follows the Platforms Code | `SDGADrawer` family |
| 45 | Pagination follows the Platforms Code | `SDGAPagination` |
| 46 | Loading follows the Platforms Code | `SDGASpinner` (indeterminate), `SDGAProgressBar`/`SDGACircularProgressBar` (determinate), `SDGASkeleton` (content with a known layout) |
| 47 | Steps follow the Platforms Code | `SDGAStepper` (linear), `SDGARadialStepper` (compact) |
| 48 | Clear visual hierarchy: important elements first | One primary button per screen; display style for the page heading; neutral surfaces with colour reserved for actions/status |
| 49 | Intuitive navigation: logical grouping and labelling | Group drawer items, label sections, keep navigation depth shallow |
| 50 | Common tasks done efficiently with minimal steps | Minimise screens and taps for the top tasks; prefill known data |
| 51 | Help resources accessible, clear, useful | Help/FAQ entry point in settings or drawer; contextual help via `SDGATooltip` |
| 52 | Clear, concise interface language suited to the audience; localisation assessed | Plain Arabic, short labels, reviewed translations |
| 53 | Predictable UI behaviour | Same gesture or button does the same thing everywhere; no surprise navigation |
| 54 | Consistent interaction patterns (gestures, taps, navigation) | Same back behaviour, same modal patterns across screens |
| 55 | Uniform content style and tone (text, images, video) | One voice; consistent imagery |
| 56 | Consistent feedback style and timing | Same toast type for the same kind of result, always via `showSDGANotificationToast` with its default position and duration; same inline-alert placement |

## 8. Rules that recur across components

Distilled from the rows above; these are the most common reasons for failing:
- **No restyling of components** (every component row). Use parameters the widget exposes; anything else is a modification.
- **Status colours mean status** (#6, #18, #26): success/error/warning/info on icons, tags and alerts only when the content is a status. Classification uses neutral or primary.
- **External destinations are marked** (#14, #29): external-link icon on links and navigation items that leave the app or open a browser.
- **The right notification for the lifetime of the message** (#18): toast for transient, inline alert for persistent, banner for high-priority page-level.
- **Modals stay small** (#19): confirmations and short input only; long forms get their own screen.
- **Clickable cards have a CTA** (#28). A card that only navigates may be tappable as a whole (`onTap`) with a trailing `arrowRight01` chevron as its affordance; a card with content plus an action needs a visible button or `SDGALink`.
- **Arabic first, consistent words, consistent errors** (#39, #42, #43). Proofread the Arabic with §9.
- **On Color on coloured surfaces** (#2): don't put default-styled components on brand or dark backgrounds.

## 9. Arabic copy checklist

High-quality Arabic wording is part of #39 and #52. These are the mistakes a proofreading pass finds most often in Arabic UI text:

- **Plurals follow the number.** Arabic has six plural forms: `zero` (0), `one` (1), `two` (2), `few` (3–10, and 103–110, …), `many` (11–99, and 111–199, …) and `other` (100–102, 200, …). Give every counted string all of them:
  - 3–10 take the plural: "3 أشهر" (not "3 شهور" or "3 شهر"), "5 أيام", "4 طلبات".
  - 11–99 take the singular in the accusative, so masculine nouns get alef and tanween: "15 يومًا", "337 شهرًا", "11 طلبًا"; nouns ending in ة get no alef: "12 ساعة".
  - 1 and 2 are words: "شهر واحد", "شهران" (or "شهرين" after a preposition or as an object); 100, 200, … take the singular: "100 يوم".
- **easy_localization ignores those forms by default.** `EasyLocalization(ignorePluralRules: true)` is the default, and then every language only gets `zero`, `one`, `two` and `other`, so Arabic shows "3 شهر" and "337 شهر". Set `ignorePluralRules: false`:
  ```dart
  EasyLocalization(
    supportedLocales: const [Locale('ar'), Locale('en')],
    path: 'assets/translations',
    ignorePluralRules: false, // Arabic few/many
    child: const App(),
  )
  ```
- **easy_localization and `material_ui` (2.x):** `context.localizationDelegates` returns `flutter_localizations`' Material and Cupertino delegates, which only feed `material.dart`. Put `material_ui`'s first: `localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...context.localizationDelegates]` (`GlobalMaterialLocalizations` from `package:material_ui`). Keeping easy_localization's list is harmless and still serves `material.dart` widgets inside other packages.
  ```json
  "months": {
    "one": "شهر واحد",
    "two": "شهران",
    "few": "{} أشهر",
    "many": "{} شهرًا",
    "other": "{} شهر"
  }
  ```
  `'months'.plural(n)`. With `false`, English follows its own rules (`one` and `other`), so its `zero` text is never used: test `n == 0` and show that text with its own key. With `flutter gen-l10n` (ARB), ICU `{count, plural, few{…} many{…}}` already follows the Arabic rules. (The package's own amount label, `SDGAAmount.semanticsLabelOf`, follows these forms: "3 ريالات سعودية", "15 ريالًا سعوديًا", "100 ريال سعودي".)
- **Status labels agree with the noun they describe.** A طلب (masculine) is "جديد", "مُسند", "معلّق", "مقبول", "مرفوض"; a فرصة or معاملة (feminine) is "جديدة", "مسندة", "معلّقة", "مقبولة", "مرفوضة". Don't share one status string between nouns of different genders: key the translation by the entity (`request.status.new`, `opportunity.status.new`).
- **Arabic punctuation in Arabic text:** "،" (comma), "؛" (semicolon) and "؟" (question mark), not "," ";" "?": "هل تريد حذف الطلب؟". Numbers, codes and English inside the text keep theirs.
- **Tanween on indefinite accusatives:** "اختر سببًا" (not "اختر سبب"), "أدخل رقمًا صحيحًا", "شكرًا". The fathatan goes on the letter before the alef (ـًا); write it the same way everywhere in the app.
- **Neutral, respectful words for people.** Marital status uses the civil-record terms in the person's gender: أعزب/عزباء، متزوج/متزوجة، مطلّق/مطلّقة، أرمل/أرملة. Never colloquial or pejorative words such as "عانس"; the same goes for disability (ذوو الإعاقة) and nationality labels.
