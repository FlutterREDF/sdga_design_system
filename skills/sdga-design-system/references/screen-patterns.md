# Screen patterns: whole screens built from SDGA widgets

The other references describe one widget at a time. This one covers how the widgets are put together into the screens a government service app is made of: the app shell and home, sign in, the service page, a multi-step application, the result, a list with search and filters, a detail page with a timeline, and account settings. For each screen it gives the anatomy (which widget fills which region), the layout at each breakpoint, the states to design, the DGA checklist criteria the screen touches, and a code skeleton.

Every pattern is implemented in the example app, in the **Screen patterns** group of its catalog: live in a phone frame, full screen from a button, in light and dark, English and Arabic. The source is `example/lib/patterns/` in the package repository (one file per screen, plus `pattern_widgets.dart` for the small building blocks they share). Use it as the runnable version of the skeletons below.

Widget APIs are not repeated here; follow the links to the widget references.

## Contents

1. [Rules every screen follows](#1-rules-every-screen-follows)
2. [App shell and home](#2-app-shell-and-home)
3. [Sign in and verification code](#3-sign-in-and-verification-code)
4. [Service page (DGA template)](#4-service-page-dga-template)
5. [Multi-step application](#5-multi-step-application)
6. [Result: success or failure](#6-result-success-or-failure)
7. [List with search, filters and states](#7-list-with-search-filters-and-states)
8. [Detail page with status and timeline](#8-detail-page-with-status-and-timeline)
9. [Account and settings](#9-account-and-settings)
10. [Checklist for a new screen](#10-checklist-for-a-new-screen)

---

## 1. Rules every screen follows

**Frame**
- Every screen is an `SDGAScaffold` with an `SDGAAppBar`. Top-level destinations (the tabs of the shell) use `SDGAAppBar.main` (large title aligned to the start, no back button); screens pushed from them use the default constructor (small centred title, implied back arrow). The title names where the user is and is the same label as the navigation item that leads there (DGA #49). A subtitle can carry context, such as the request number or "New application".
- Page background: `SDGAScaffold` defaults to `backgrounds.white`. Screens built from cards (home, lists) read better on `backgrounds.body`, which the cards stand out from: `SDGAScaffold(backgroundColor: SDGAColorScheme.of(context).backgrounds.body, ...)`.
- Body: one scroll view, the DGA container padding on the sides (16 below 600 wide, 32 from 600), and the content centred with a maximum width: 480 for sign-in and result screens, 720 for forms, detail and reading pages (the DGA paragraph width), 1280 for the home and lists. `SDGAPageBody` does all of this ([actions-and-display.md §30](actions-and-display.md#30-sdgapagebody-and-sdgapageheading)); pick its `maxWidth` from `SDGAPageBody.compactWidth` (480), `formWidth` (720, the default) or `wideWidth` (1280). See [design-guidelines.md §4.2–4.3](design-guidelines.md#42-containers-and-widths).

```dart
SDGAScaffold(
  appBar: SDGAAppBar(title: const Text('تفاصيل الطلب')),
  body: SDGAPageBody( // side padding by breakpoint, 24 above and below, centred at most 720 wide
    children: [
      SDGAPageHeading(
        title: const Text('رخصة بناء'),
        description: const Text('قُدّم في 17 ديسمبر 2026'),
      ),
      const SizedBox(height: SDGANumbers.spacing3XL),
      // sections…
    ],
  ),
)
```

It builds its children at once, like a `SingleChildScrollView`. For a long or endless list (`ListView.builder`), use the same side padding with `SDGAPageBody.horizontalPadding(context)` and centre the rows yourself.

**Hierarchy**
- One screen heading in `SDGATextStyles.displayExtraSmallSemiBold` (`texts.display`) with an optional lead paragraph in `textMediumRegular` (`texts.secondaryParagraph`): `SDGAPageHeading(title:, description:)`, which also marks the title as a heading for screen readers. Leave `spacing3XL` below it. Section headings in `textLargeSemiBold`, marked `Semantics(header: true)`.
- Spacing: `spacingMD` between a heading and its paragraph, `spacingXL` between fields or cards, `spacing3XL`–`spacing4XL` between sections. Never raw numbers (DGA #4).
- Decorative icons larger than 24 px are `SDGAFeaturedIcon(color: SDGAWidgetColor.neutral)`; status colours only for status (DGA #6).

**Actions**
- One primary action per screen (`SDGAButton`, default `primaryBrand`); the others `secondaryOutline`, `secondary`, `subtle` or `transparent`. Cards in a list or grid get lower-emphasis actions.
- Put the screen's main actions in an `SDGABottomActionBar` ([actions-and-display.md §27](actions-and-display.md#27-sdgabottomactionbar)), secondary first and primary last: they share a row with the primary at the end, and stack at full width with the primary on top when they don't fit side by side (narrow window, long label, large text). Pick where it goes by the length of the screen:

| Screen | Where the actions go | Widget |
|---|---|---|
| **Long**: the action must stay visible while the content scrolls (service page, multi-step form, long details) | a bar fixed to the bottom | `SDGAScaffold(bottomNavigationBar: SDGABottomActionBar(children: [...]))`: white background (`backgrounds.white`), top border, clears the home indicator, at most 720 wide |
| **Short, single task**: sign in, verification code, result, a short confirmation | at the end of the content | `SDGAPageBody(actions: [...])`, which puts an `SDGABottomActionBar.inline` after the content (below) |

At the end of the content, the actions sit at the bottom of a phone screen, in thumb reach; they ride above the keyboard (the scaffold resizes the body and the sliver shrinks) and scroll after the content instead of overflowing when there is no room. From 600 wide they sit right under the content (a 480 column), not at the bottom of a tall window. Don't put a short screen's actions in the fixed bar: it takes height from the content and the keyboard pushes it up over the fields.

```dart
SDGAScaffold(
  appBar: SDGAAppBar(title: const Text('رمز التحقق')),
  body: Form(
    key: _formKey,
    child: SDGAPageBody(
      maxWidth: SDGAPageBody.compactWidth,
      actions: [
        SDGAButton(style: SDGAButtonStyle.secondaryOutline, onPressed: _changeAccount, child: const Text('استخدام حساب آخر')),
        SDGAButton(onPressed: _verify, child: const Text('تحقق')),
      ],
      children: [/* heading, fields */],
    ),
  ),
)
```

A long screen keeps `actions` empty and puts the fixed bar in the scaffold: `SDGAScaffold(body: SDGAPageBody(children: [...]), bottomNavigationBar: SDGABottomActionBar(children: [...]))`.

If you need your own slivers, build the same by hand: the content in a `SliverPadding` + `SliverToBoxAdapter`, then `SliverFillRemaining(hasScrollBody: false, child: SDGABottomActionBar.inline(maxWidth: 480, children: [...]))`. Keep the content in the `SliverToBoxAdapter` and only the actions in `SliverFillRemaining`: `SliverFillRemaining(hasScrollBody: false)` measures its child's intrinsic height, which `SDGABottomActionBar` answers but many widgets (anything with a `LayoutBuilder`) don't. Don't wrap it in a `SliverPadding` either (the padding ends up below the screen); the bar has its own padding (`padding:` to change it).

- Destructive or irreversible actions (cancel a request, delete the account, discard an application) are `SDGAButton.destructive` and open a confirmation `SDGAAlertDialog` first: a `SDGAButton.destructive` with the verb, then a `secondaryOutline` way back, `barrierDismissible: false` ([overlays-and-feedback.md §4](overlays-and-feedback.md#4-sdgaalertdialog)). Put them last on the screen, not in the bottom bar.

**Feedback**
- Field errors in the field (validators); a problem that stays (a server error, an action the user must take) in an `SDGAInlineAlert` at the top of the content; a passing confirmation in a toast through one helper, so it looks and times the same on every screen (DGA #18, #43, #56).
- Wording: one term per concept in the label, hint, error and button (DGA #42); errors say what to do ("الرجاء إدخال رقم الجوال"); the success message repeats the button's verb ("إرسال الطلب" → "تم إرسال الطلب بنجاح").

**Right to left**
- `EdgeInsetsDirectional`, `AlignmentDirectional`, `CrossAxisAlignment.start`. Arrows and chevrons from `sdga_icons` mirror on their own in RTL (sdga_icons 1.1.0): use `arrowRight01` for "forward" and `arrowLeft01` for "back" in both languages, and don't flip them yourself.
- Text that mixes a number with symbols ("+966 512345678", a masked ID "1•••••••89") is reordered in Arabic text. Wrap it in a left-to-right isolate: `'⁦+966 $mobile⁩'`.
- `MaterialLocalizations.formatMediumDate` gives localised dates: Western digits under `Locale('ar')`, Arabic-Indic under regional locales such as `ar_EG` ([dates.md §12](dates.md#12-western-vs-eastern-arabic-digits)). Request numbers and other codes stay as they are.

**States.** Design every screen that loads data in four states: loaded, loading (a skeleton of the loaded layout), empty (`SDGAEmptyState`: a neutral featured icon, a title, a line of help and the action that fills it) and error (`SDGAEmptyState` with a retry action when nothing could load; an `SDGAInlineAlert` with the retry when the problem sits next to content that did load). Each says what to do next; none is a dead end.

---

## 2. App shell and home

Example: `services_home_screen.dart`. DGA home template (#7): a service platform leads with its services.

| Region | Widget |
|---|---|
| Top bar | `SDGAAppBar.main(title: Text(currentTab.label))`, a notifications `SDGAAppBarAction.icon` with a dot `SDGABadge` and a `tooltip:` |
| Destinations | below 960: `SDGANavigationBar` (2–5 one-word items, a count `SDGABadge` on the item that needs attention); from 960: `SDGADrawer` as a side column |
| Body | `IndexedStack` with one child per destination, so each keeps its scroll and state |
| Home content | `SDGAPageBody(maxWidth: SDGAPageBody.wideWidth)`: `SDGAPageHeading` ("مرحبًا، محمد") → an `SDGAInlineAlert` for something the user must act on → search field → services grid of `SDGACard`s → "recent requests" with a "View all" `SDGALink` |

```dart
class AppShell extends StatefulWidget { /* … */ }

class _AppShellState extends State<AppShell> {
  HomeTab _tab = HomeTab.home;           // enum with icon and label(l10n)
  void _select(HomeTab tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bool wide = MediaQuery.sizeOf(context).width >= 960;
    Widget body = IndexedStack(
      index: _tab.index,
      children: [
        HomeView(onViewAllRequests: () => _select(HomeTab.requests)),
        const RequestListView(),
        const AccountView(),
      ],
    );
    if (wide) {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SDGADrawer(items: [
            for (final tab in HomeTab.values)
              SDGADrawerItem(
                label: tab.label(l10n),
                leading: Icon(tab.icon),
                selected: tab == _tab,
                onTap: () => _select(tab),
              ),
          ]),
          Expanded(child: body),
        ],
      );
    }
    return SDGAScaffold(
      backgroundColor: SDGAColorScheme.of(context).backgrounds.body,
      appBar: SDGAAppBar.main(title: Text(_tab.label(l10n)), actions: const [NotificationsAction()]),
      body: body,
      bottomNavigationBar: wide
          ? null
          : SDGANavigationBar(items: [
              for (final tab in HomeTab.values)
                SDGANavigationBarItem(
                  title: Text(tab.label(l10n)),
                  icon: Icon(tab.icon),
                  badge: tab == HomeTab.requests ? const SDGABadge(count: 1) : null,
                  selected: tab == _tab,
                  onPressed: () => _select(tab),
                ),
            ]),
    );
  }
}
```

**Services grid.** Pick the column count from the width *and* the text size, so cards don't get squeezed at 200 % text: `minWidth = MediaQuery.textScalerOf(context).scale(150)`, `columns = ((maxWidth + gap) / (minWidth + gap)).floor().clamp(1, 4)` inside a `LayoutBuilder`, then a `Wrap` of `SizedBox(width: …)` cards. Each card is `SDGACard(effect: SDGACardEffect.stroke, onTap: …, icon: SDGAFeaturedIcon(color: neutral, …), title: …, description: Text(…, maxLines: 3, overflow: ellipsis))`.

**Notification dot on an icon action:**

```dart
SDGAAppBarAction.icon(
  tooltip: 'الإشعارات، 2 جديدة',
  icon: const Stack(clipBehavior: Clip.none, children: [
    Icon(SDGAIconsStroke.notification01),
    PositionedDirectional(top: -2, end: -2, child: SDGABadge()),
  ]),
  onPressed: _openNotifications, // e.g. showSDGAModal with SDGAListTiles
)
```

Checklist: #5 (navigation usable at every size), #7, #29, #49.

---

## 3. Sign in and verification code

Example: `sign_in_screen.dart`.

| Region | Widget |
|---|---|
| Frame | `SDGAAppBar(title: Text('تسجيل الدخول'))`, `Form` around `SDGAPageBody(maxWidth: SDGAPageBody.compactWidth)` (480) |
| Heading | `SDGAPageHeading(title: Text('تسجيل الدخول'), description: Text('استخدم رقم الهوية الوطنية وكلمة المرور.'))` |
| Server error | `SDGAInlineAlert(type: error, onDismissPressed: …)` above the fields, only after a failed attempt |
| National ID | `SDGATextFormField`, `keyboardType: TextInputType.number`, `SDGAWesternDigitsFormatter()` + `FilteringTextInputFormatter.digitsOnly` + `LengthLimitingTextInputFormatter(10)` (the first converts the ٠-٩ an Arabic keypad types, which `digitsOnly` alone would drop), `autofillHints: [AutofillHints.username]`, `prefixIcon: Icon(SDGAIconsStroke.userIdVerification)` |
| Password | `obscureText`, a `suffixIcon: SDGAButton.icon(style: transparent, size: small, tooltip: 'إظهار كلمة المرور', …)` that toggles it |
| Options | a `Wrap(alignment: WrapAlignment.spaceBetween)` with `SDGACheckbox.layout(labelText: 'تذكرني')` and a "نسيت كلمة المرور؟" `SDGALink`, so they stack when there is no room |
| Privacy | the privacy policy after the fields, as a neutral small `SDGALink` with `icon: Icon(SDGAIconsStroke.linkSquare01)` and a `semanticsLabel` that says it opens outside the app (DGA #14, #41) |
| Actions | at the end of the content: `SDGAPageBody(actions: [...])` with "إنشاء حساب" (`secondaryOutline`) and "تسجيل الدخول" (primary) ([§1 Actions](#1-rules-every-screen-follows)) |

```dart
SDGATextFormField(
  keyboardType: TextInputType.number,
  textInputAction: TextInputAction.next,
  autofillHints: const [AutofillHints.username],
  // SDGAWesternDigitsFormatter first: digitsOnly alone drops the ٠-٩ an Arabic keypad types.
  inputFormatters: [
    const SDGAWesternDigitsFormatter(),
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(10),
  ],
  decoration: const SDGAInputDecoration(
    label: SDGALabel('رقم الهوية الوطنية', required: true),
    hintText: '10 أرقام تبدأ بـ 1 أو 2',
    prefixIcon: Icon(SDGAIconsStroke.userIdVerification),
  ),
  validator: (v) {
    if (v == null || v.isEmpty) return 'الرجاء إدخال رقم الهوية الوطنية';
    if (!RegExp(r'^[12]\d{9}$').hasMatch(v)) {
      return 'يجب أن يتكون رقم الهوية الوطنية من 10 أرقام تبدأ بـ 1 أو 2';
    }
    return null;
  },
)
```

**Verification code step.** Same screen, a second state: an `SDGAPageHeading` (centred, `liveRegion: true` so the new step is announced), the masked destination ("…المنتهي بـ 0123"), an `SDGAOtpInput` (forms.md §20; 6 digits, `AutofillHints.oneTimeCode` by default, `onCompleted` verifies, the wrong-code message in `decoration.errorText`), a resend countdown (a `Timer.periodic` cancelled in `dispose`; the text "يمكنك إعادة إرسال الرمز بعد 42 ث", then an `SDGALink` that restarts it inside `setState` and confirms with a toast), and the same `SDGAPageBody(maxWidth: SDGAPageBody.compactWidth, actions: [...])` with "استخدام حساب آخر" (`secondaryOutline`) and Verify (primary). The actions ride above the keyboard the code field opens, so the user can verify without closing it. Verify replaces the route with the app shell (`pushReplacement`), so back doesn't return to the code. Verify checks for all 6 digits first ("أدخل الرمز المكوّن من 6 أرقام" in `errorText`), and while the code is being checked it gets `onPressed: null` and `onCompleted` is ignored, so the code isn't sent twice.

Don't put sign-in fields in a dialog or bottom sheet (DGA #19).

---

## 4. Service page (DGA template)

Example: `service_page_screen.dart`. DGA checklist #8: keep the template's headings verbatim and include the rating and feedback section.

| Region | Widget |
|---|---|
| Frame | `SDGAAppBar(title: Text(service.title), actions: [share action])`; `SDGAPageBody()` (720, the default; no `actions`) |
| Header | `SDGAPageHeading(leading: SDGAFeaturedIcon(size: extraLarge, color: neutral), title:, description:)` → `SDGATag`s (neutral: "خدمة إلكترونية", the fee) |
| Service details | `SDGACard(effect: stroke, title: Text('تفاصيل الخدمة'), child: …)` of `SDGADescriptionItem`s in an `SDGADescriptionList`, with icons: مدة الإنجاز، الرسوم، قنوات تقديم الخدمة، المستفيدون |
| Template sections | `SDGAAccordionList` with **الخطوات** (numbered), **الشروط**, **المستندات المطلوبة** (bullets); first one open |
| Rating | `MergeSemantics(Column(question, SDGARatingBar(allowFractions: false)))`; once rated, an optional comment field and a `secondary` "إرسال التقييم" button; on send, a success toast and an inline success alert in place of the form (DGA #32, #40) |
| Primary action | "ابدأ الخدمة" in a fixed `SDGABottomActionBar` in `SDGAScaffold.bottomNavigationBar` (the page is long), with a trailing `arrowRight02` (it mirrors in RTL) |

```dart
SDGACard(
  effect: SDGACardEffect.stroke,
  title: const Text('تفاصيل الخدمة'),
  child: Padding(
    padding: const EdgeInsets.only(top: SDGANumbers.spacingMD),
    child: SDGADescriptionList(
      children: [
        SDGADescriptionItem.text(
          icon: const Icon(SDGAIconsStroke.clock01),
          label: 'مدة الإنجاز',
          value: '5 أيام عمل',
        ),
        SDGADescriptionItem.text(
          icon: const Icon(SDGAIconsStroke.money01),
          label: 'الرسوم',
          value: 'مجانية',
        ),
        // …
      ],
    ),
  ),
)
```

`SDGADescriptionList` puts the label at the start and the value at the end edge side by side, stacks them on narrow screens and with large text, keeps LTR values ("+966 5…", IBANs, request numbers) in order and at the right edge, and reads each row as "label, value" ([actions-and-display.md §29](actions-and-display.md#29-sdgadescriptionlist-and-sdgadescriptionitem)).

Numbered steps: a `Row` per item with the number in a `spacing3XL`-wide box (`MaterialLocalizations.of(context).formatDecimal(i + 1)`) and the text in `Expanded`, each wrapped in `MergeSemantics`.

---

## 5. Multi-step application

Example: `application_screen.dart`. Steps: details → documents → review.

| Region | Widget |
|---|---|
| Frame | `SDGAAppBar(title: Text(service.title), subtitle: Text('طلب جديد'))`; `Form` around `SDGAPageBody(controller: _scroll)` (720, no `actions`) |
| Progress | below 600: `SDGARadialStepper(currentStepIndex:, stepCount:, title:, nextStep: Text('التالي: …'))`; from 600: `SDGAStepper` in a horizontal `SingleChildScrollView`, `onStepSelected` going back to completed steps, plus a `Semantics(liveRegion: true)` line "الخطوة 2 من 3: المستندات" because the stepper doesn't announce the step ([navigation.md §1, §7, §12](navigation.md#7-sdgastepper)) |
| Step content | one `Form` around the step; text fields, `SDGADropdownFormField`, `SDGAFileInput.multiple` (or `SDGAFileInputFormField` when the files are validated with the form) |
| Review | a `SDGACard(effect: stroke)` per section with its rows and an "تعديل" `secondaryOutline` button (`primaryAction`) that jumps back; the fee; an `SDGACheckboxFormField` consent whose validator requires `true` (the error shows as its alert message) |
| Actions | a fixed `SDGABottomActionBar` in `SDGAScaffold.bottomNavigationBar`: "السابق" (`secondaryOutline`, not on the first step) and "التالي" / "إرسال الطلب" (primary) |

Rules:
- **All answers live in the screen's state** (controllers, fields), not in the step widgets, so going back and forth keeps them. Give text fields a `controller`; give the dropdown `initialSelection: state.value` and copy `onSelected` into your state too.
- **Advance only when the step validates** (`_formKey.currentState!.validate()`); the stepper's `currentStepIndex` means "done up to here" (DGA #47). After a step change, jump the scroll view to the top (`_scroll.jumpTo(0)` with the `controller` given to `SDGAPageBody`).
- **Errors that belong to no text field** (no file attached, files still uploading) go in the control's own helper slot: `SDGAFileInput(helperText: error == null ? Text(hint) : SDGAInputHelper(error, error: true))`.
- **Uploads**: show each file as `SDGAFile(isUploading: true, uploadProgress: p)` while it uploads, and don't let the user continue until all are done.
- **Mobile numbers**: `prefixText: '+966'`, `keyboardType: TextInputType.phone`, digits only (`[const SDGAWesternDigitsFormatter(), FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9)]`: the formatter first, so the ٠-٩ an Arabic keypad types are converted rather than dropped), 9 digits starting with 5, error with an example ("مثال: 512345678").
- **Leaving with answers** asks first. `PopScope.canPop` is read at build time, so rebuild when "has answers" flips (typing alone doesn't rebuild):

```dart
@override
void initState() {
  super.initState();
  _mobile.addListener(_updateDirty);
  _details.addListener(_updateDirty);
}

bool get _dirty => _mobile.text.isNotEmpty || _details.text.isNotEmpty || _city != null || _files.isNotEmpty;
bool _wasDirty = false;
void _updateDirty() {
  if (_dirty != _wasDirty) setState(() => _wasDirty = _dirty);
}

@override
Widget build(BuildContext context) {
  return PopScope(
    canPop: !_dirty,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _confirmDiscard(); // SDGAAlertDialog: destructive "تجاهل" + "متابعة التعبئة"; pops on confirm
    },
    child: SDGAScaffold(/* … */),
  );
}
```

- **Submit** replaces the form with the result screen (`Navigator.pushReplacement`), so back doesn't reopen a sent form.
- Long forms are screens, never dialogs or bottom sheets (DGA #19).

---

## 6. Result: success or failure

Example: `result_screen.dart`. The confirmation the DGA asks for after a submission (#40).

| Region | Widget |
|---|---|
| Frame | `SDGAAppBar(automaticallyImplyLeading: false, title: …)`: going back can't undo a submission; `SDGAPageBody(maxWidth: SDGAPageBody.compactWidth, actions: [...])` |
| Focal point | `SDGAPageHeading(leading: SDGAFeaturedIcon(size: extraLarge, circular: true, style: light), textAlign: TextAlign.center, liveRegion: true)`: `checkmarkCircle02` + `SDGAWidgetColor.success`, or `cancelCircle` + `error`. The status is also in the heading's words |
| Message | the heading's `title` ("تم إرسال الطلب بنجاح" / "تعذّر إرسال الطلب") and `description`, what happens next ("سنراجع طلبك خلال 5 أيام عمل ونبلغك بالقرار"); `liveRegion: true` announces them |
| Summary | a `SDGACard(effect: stroke)` with an `SDGADescriptionList`: request number, service, date, expected decision (failure: the service and an error code) |
| Extra | a `subtle` "نسخ رقم الطلب" button: `Clipboard.setData` + a success toast |
| Actions | at the end of the content (`SDGAPageBody(actions: [...])`, [§1](#1-rules-every-screen-follows)); success: "عرض الطلب" (`secondaryOutline`) + "العودة إلى الرئيسية" (primary); failure: "العودة إلى الرئيسية" + "حاول مرة أخرى" (primary; reopens the form at the review step with the answers kept) |
| Rating (success) | below the summary, a centred question ("كيف كانت تجربتك مع هذه الخدمة؟") and a `secondary` "قيّم الخدمة" button that opens `showSDGARatingSheet` ([overlays-and-feedback.md §14](overlays-and-feedback.md#14-showsdgaratingsheet-and-sdgaratingsheet)); when it returns a rating, the app sends it, shows a success toast and replaces the invite with a success `SDGAInlineAlert` (DGA #32, #40) |

Centre this screen (a single focal point, [design-guidelines.md §4.4](design-guidelines.md#44-alignment)); start-align everything else.

---

## 7. List with search, filters and states

Example: `request_list_screen.dart`. DGA search template (#10). The filter mechanics are in [filtration.md §8](filtration.md#8-recipe-a-filterable-list-screen); this is the screen around them.

| Region | Widget |
|---|---|
| Frame | `SDGAPageBody(maxWidth: SDGAPageBody.wideWidth)`; for a long list loaded as the user scrolls, a `ListView.builder` padded with `SDGAPageBody.horizontalPadding(context)` instead |
| Query | `SDGATextField` with a label, `prefixIcon: search01` and a clear `suffixIcon`, always visible above the results |
| Scope | `SDGAContentSwitcher(scrollable: false)` for 2–4 views of the same list (الكل / الجارية / المنتهية) |
| Filters | `SDGAFilterBar(button: Builder(builder: (c) => SDGAFilterButton(activeCount: …, onPressed: () => _open(c))), appliedFilters: …)`; the panel edits a draft, its Apply label shows the result count ("عرض النتائج (4)") |
| Count | `Semantics(liveRegion: true, child: Text('4 طلبات'))` above the results, so changes are announced |
| Results | one column of `SDGACard`s, two from 720 wide; each card: neutral featured icon, title, number, status `SDGATag.status(style: subtle)` and date, an `arrowRight01` chevron, `onTap` opens the detail |

States:

```dart
...switch (_state) {
  ListState.loading => [
    SDGASkeleton(
      semanticLabel: 'جارٍ تحميل طلباتك',
      child: Column(spacing: SDGANumbers.spacingLG, children: [
        for (var i = 0; i < 3; i++)
          const SDGACard(
            effect: SDGACardEffect.stroke,
            child: Row(children: [
              SDGASkeletonCircle(size: 40),
              SizedBox(width: SDGANumbers.spacingLG),
              Expanded(child: SDGASkeletonLine(size: SDGASkeletonLineSize.small, lines: 2, lastLineWidthFactor: 0.5)),
            ]),
          ),
      ]),
    ),
  ],
  ListState.error => [ // nothing loaded: say so in place of the list, with a retry
    SDGAEmptyState(
      icon: const Icon(SDGAIconsStroke.wifiDisconnected01),
      title: const Text('تعذّر تحميل طلباتك'),
      description: const Text('تحقق من اتصالك بالإنترنت وحاول مرة أخرى.'),
      actions: [
        SDGAButton(style: SDGAButtonStyle.secondary, leadingIcon: const Icon(SDGAIconsStroke.refresh),
            onPressed: _retry, child: const Text('حاول مرة أخرى')),
      ],
    ),
  ],
  ListState.empty => [
    SDGAEmptyState( // centred neutral featured icon, title, one line, an action
      icon: const Icon(SDGAIconsStroke.folderOpen),
      title: const Text('لا توجد لديك طلبات بعد'),
      description: const Text('تظهر هنا الطلبات التي تقدمها مع حالتها.'),
      actions: [
        SDGAButton(style: SDGAButtonStyle.secondary, onPressed: _browse, child: const Text('تصفح الخدمات')),
      ],
    ),
  ],
  ListState.loaded => results.isEmpty
      ? [/* SDGAEmptyState "لا توجد طلبات مطابقة" (icon fileSearch) with a "مسح البحث والفلاتر" button */]
      : [/* count + cards */],
},
```

- While loading or in error, disable the query, the switcher and the filter button (`enabled: false`, `onChanged: null`, `onPressed: null`) rather than hiding them, so the layout doesn't jump.
- "No results for this search" and "nothing here yet" are different empty states with different actions (clear the filters / start something).
- An error that leaves nothing to show replaces the list with an `SDGAEmptyState` and a retry; when some content did load (a page of results, a refresh that failed), keep it and put an `SDGAInlineAlert` with the retry above it.
- Over 20–30 items, page with `SDGAPagination(size: SDGAWidgetSize.large)` below the list, or load more as the user scrolls with skeleton rows at the end.

---

## 8. Detail page with status and timeline

Example: `request_details_screen.dart`.

| Region | Widget |
|---|---|
| Frame | `SDGAAppBar(title: Text('تفاصيل الطلب'), subtitle: Text(request.number))`; `SDGAPageBody()` (720) |
| Header | `SDGAPageHeading(title: Text(serviceName))`; a `Wrap` of the status `SDGATag.status` and the submission date |
| What now | one `SDGAInlineAlert` by status: warning + the action that unblocks it ("رفع"), error + the reason and "التقديم مجددًا", success + "تنزيل", neutral after a cancellation; none while it's simply in review |
| Timeline | a section heading, a text line "الخطوة 2 من 4: قيد المراجعة", then `SDGAStepper(direction: Axis.vertical, style: SDGAStepperStyle.dot, currentStepIndex: …, steps: …)` with the dates and "بانتظار إجراء منك" as step descriptions |
| Details | a `SDGACard(effect: stroke, title: …)` with an `SDGADescriptionList` of `SDGADescriptionItem.text`s (number, service, date, fee, city); LTR values such as the request number need no marks |
| Attachments | `SDGAListTile(leading: Icon(pdf01), title: name, subtitle: size, trailing: SDGAButton.icon(tooltip: 'تنزيل $name', …))` |
| Destructive | after a divider, at the end: `SDGAButton.destructive(style: SDGADestructiveButtonStyle.secondaryOutline)` "إلغاء الطلب" → confirmation dialog → update the status, success toast |

```dart
SDGAStepper(
  direction: Axis.vertical,
  style: SDGAStepperStyle.dot,
  currentStepIndex: current,
  steps: [
    SDGAStep(title: 'تم استلام الطلب', description: '17 ديسمبر 2026'),
    SDGAStep(title: 'قيد المراجعة', description: 'بانتظار إجراء منك'),
    SDGAStep(title: 'القرار'),
  ],
)
```

The page opens at the top: a stepper doesn't scroll the page to its current step when it is built (only its own scroll view when the step is hidden; [navigation.md §7](navigation.md#7-sdgastepper)). Package versions before 1.5.0 did: there, pass `scrollAlignment: 1`, and wrap the stepper in `Align(alignment: AlignmentDirectional.centerStart)` so its steps sit on the right in RTL.

A finished request (completed, rejected, cancelled) shows every step as completed (`currentStepIndex: steps.length`), with its outcome as the last step's title.

---

## 9. Account and settings

Example: `settings_screen.dart`. The body is an `SDGAPageBody()` (720). As a destination of the shell its app bar is `SDGAAppBar.main`; opened from elsewhere, the default constructor.

| Region | Widget |
|---|---|
| Profile | `SDGACard(effect: stroke, primaryAction: SDGAButton(style: secondaryOutline, size: medium, …))` with `SDGAAvatar.initials(size: SDGAAvatarSizes.large)`, the name and the masked national ID (in an LTR isolate) |
| Groups | a small `textSmallSemiBold` header (`Semantics(header: true)`) per group, then its tiles |
| Settings that apply at once | `SDGASwitchListTile` (notifications, dark mode, biometrics) |
| Settings that open a choice | `SDGAListTile(subtitle: current value, trailing: Icon(SDGAIconsStroke.arrowRight01), onTap: …)`; a short choice opens a `showSDGAModal` with a `RadioGroup` of `SDGARadioListTile`s (language: each name in its own language, "العربية" / "English") |
| Links that leave the app | `SDGAListTile(trailing: Icon(SDGAIconsStroke.linkSquare01))` with a `semanticsLabel` saying so (privacy policy, DGA #41) |
| Sign out | a full-width `secondaryOutline` button with a confirmation dialog (no destructive styling: it can be undone by signing in) |
| Delete account | last, `SDGAButton.destructive(style: SDGADestructiveButtonStyle.transparent)` → destructive confirmation → toast → back to sign in |

Language and dark-mode tiles must change the app itself (the locale and `themeMode` of the `MaterialApp`), not a local flag.

---

## 10. Checklist for a new screen

- [ ] `SDGAScaffold` + `SDGAAppBar` (`.main` for top-level destinations); the title matches the navigation label.
- [ ] Body in an `SDGAPageBody` with the right `maxWidth` (`compactWidth` 480 / `formWidth` 720 / `wideWidth` 1280), which gives the DGA side padding (16/32); spacing only from `SDGANumbers`.
- [ ] One `SDGAPageHeading`; section headings in `textLargeSemiBold` with `Semantics(header: true)`.
- [ ] One primary action in an `SDGABottomActionBar`: fixed to the bottom on long screens, at the end of the content (`SDGAPageBody(actions: [...])`) on short single-task ones; destructive actions confirm first and come last.
- [ ] Loaded, loading, empty and error states designed; none is a dead end.
- [ ] Errors in the field, persistent problems in an inline alert, passing confirmations in a toast; consistent wording.
- [ ] Works below 600, from 600 and from 960 (navigation bar → drawer, radial stepper → stepper, one column → two), and at 200 % text without overflow.
- [ ] Right to left: directional paddings and alignments, arrows from `sdga_icons` used as they are (not flipped again), LTR isolates around numbers with symbols.
- [ ] Every icon-only button has a `tooltip:`; external links have the external-link icon and say so to screen readers.
- [ ] Light and dark from tokens only. Then walk [dga-compliance.md](dga-compliance.md) for the criteria the screen touches.
