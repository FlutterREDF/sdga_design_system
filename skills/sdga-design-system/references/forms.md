# Forms reference (sdga_design_system)

Covers text inputs, dropdowns, autocomplete, file upload, rating, sliders, number inputs, checkbox/radio/switch and list tiles.
Every signature here was taken from `lib/src/widgets/{inputs,toggleables,lists}`. Import everything with:

```dart
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart'; // SDGAIconsStroke, SDGAIconsSolid (IconData for Icon)
```

## Table of contents
1. [Setup and shared rules](#1-setup-and-shared-rules)
2. [SDGAInputDecoration and SDGAInputDecorationStyle](#2-sdgainputdecoration)
3. [SDGALabel and SDGAInputHelper](#3-sdgalabel-and-sdgainputhelper)
4. [SDGATextField](#4-sdgatextfield)
5. [SDGATextFormField](#5-sdgatextformfield)
6. [Affixes: SDGAInputAffix, SDGAInputTextAffix, SDGAInputDropdownAffix](#6-affixes)
7. [SDGADropdownInput, SDGADropdownItem and SDGADropdownFormField](#7-sdgadropdowninput)
8. [SDGAAutocomplete](#8-sdgaautocomplete)
9. [SDGAFileInput, SDGAFile, SDGAFileState and SDGAFileInputFormField](#9-sdgafileinput)
10. [SDGARatingBar](#10-sdgaratingbar)
11. [SDGACheckbox](#11-sdgacheckbox)
12. [SDGARadio](#12-sdgaradio)
13. [SDGASwitch](#13-sdgaswitch)
14. [SDGAToggleableLayout](#14-sdgatoggleablelayout)
15. [List tiles: SDGAListTile, SDGACheckboxListTile, SDGARadioListTile, SDGASwitchListTile, SDGAListGroup](#15-list-tiles)
16. [SDGAInputDecorator (advanced)](#16-sdgainputdecorator-advanced)
17. [Recipe: a validated form](#17-recipe-a-validated-form)
18. [SDGASlider and SDGARangeSlider](#18-sdgaslider-and-sdgarangeslider)
19. [SDGANumberInput and SDGANumberFormField](#19-sdganumberinput-and-sdganumberformfield)
20. [SDGAOtpInput and SDGAOtpFormField](#20-sdgaotpinput-and-sdgaotpformfield) (+ `SDGAOtpResend`, the resend countdown)
21. [Saudi inputs: national ID, mobile and IBAN](#21-saudi-inputs-national-id-mobile-and-iban)

---

## 1. Setup and shared rules

- **Theme:** apply the theme with `ThemeData.from(...).applySDGATheme()` on both `theme` and `darkTheme`. If you skip this, `SDGAColorScheme.of(context)` throws a FlutterError in debug.
- **Material ancestor:** text fields and toggleables call `debugCheckHasMaterial`, so they need a `Material` ancestor (a `Scaffold` is enough). `SDGATextField` also needs `MaterialLocalizations`.
- **Labels:** pass the label in the decoration, either as `label: SDGALabel('Name', required: true)` or as `labelText:`. Do not put a separate `Text` above the field.
- **Errors:** `errorText` (or `error`) turns on the red border and the error colors, and it replaces the helper text. In forms, let `validator` supply it.
- **Disabled vs readOnly:**
  - Text field: `enabled: false` shows the field as disabled. `readOnly: true` keeps it focusable and selectable but not editable.
  - Checkbox and switch: `onChanged: null` means disabled. Radios get their value and callback from a `RadioGroup<T>` ancestor and are disabled with `enabled: false` (§12). Checkbox and radio also accept `readonly: true`, spelled with a lowercase "o".
- **Hidden from the public API:** `SDGAInputAffixWrapper`, `SDGAInputDecoratorWrapper`, `RenderDropdownItem`, `SDGAToggleablePainter`, `SDGAToggleableStateMixin`. Do not import them.
- **Shared enums:**
  - `SDGAAlertType { neutral, success, info, warning, error }`
  - `SDGAWidgetSize { small, medium, large }`
  - `SDGAToggleableStyle { neutral, brand }`

## 2. SDGAInputDecoration

Use it to configure every field: `SDGATextField`, `SDGATextFormField` and `SDGAAutocomplete`. It is immutable.

```dart
const SDGAInputDecoration({
  SDGAInputDecorationStyle style = SDGAInputDecorationStyle.filledDefault,
  Widget? label, String? labelText,          // only one of the two
  Widget? helper, String? helperText, int? helperMaxLines,   // only one of helper/helperText
  String? hintText, TextDirection? hintTextDirection, int? hintMaxLines, Duration? hintFadeDuration,
  bool maintainHintSize = true,    // false: a hidden hint (field has text) doesn't size the field
  bool maintainLabelSize = false,  // true: intrinsic width is at least the label's width
  Widget? error, String? errorText, int? errorMaxLines,      // only one of error/errorText
  Widget? prefixIcon, Widget? prefix, String? prefixText,    // only one of prefix/prefixText
  Widget? suffixIcon, Widget? suffix, String? suffixText,    // only one of suffix/suffixText
  Widget? counter, String? counterText,
  EdgeInsetsGeometry? supportingTextPadding, // around the helper/error/counter row; default 8 above and below, 0 at the sides (since 2.0.0)
  TextDirection? labelTextDirection,  // e.g. an English labelText on an Arabic screen (since 2.0.0)
  bool enabled = true,
  String? semanticCounterText,
  SDGAInputSize size = SDGAInputSize.large,   // large 40px / medium 32px
})
SDGAInputDecoration copyWith({...same params...})
```

`enum SDGAInputSize { medium, large }` (DGA "Size" of the text, number and dropdown inputs):

| Size | Height | Input, hint and affix text | Affix padding / icon |
|---|---|---|---|
| `large` (default) | 40px | `textMediumRegular` (16/24) | 16px / 24px |
| `medium` | 32px | `textSmallRegular` (14/20) | 12px / 20px |

The label, helper and error text and the 20px field icons are the same in both. Affixes (§6) and `SDGANumberInput`'s buttons (§19) follow the decoration's `size`; there is no size on the affix itself. `SDGADropdownInput` (§7) and `SDGAInputDatePickerFormField` take their own `size:`; `SDGADatePickerFormField` (the tap-to-pick date field, [dates.md §7](dates.md#7-date-form-fields-sdgadatepickerformfield-and-sdgainputdatepickerformfield)) follows its decoration's `size`. Use `large` by default (it is the closer one to the 44 px touch target); `medium` is for dense desktop layouts such as filter panels.

`enum SDGAInputDecorationStyle { filledDefault, filledLighter, filledDarker }`:
- `filledDefault` has a stroke.
- `filledLighter` and `filledDarker` have no stroke until the field is hovered, focused or in error.

**Gotchas**
- Each "only one of" pair is checked by an assert.
- `copyWith` uses `x ?? this.x`, so it **cannot clear** a field to null. To remove a value, build a new decoration.
- When there is an error, the helper is hidden. The label shakes each time a new non-null `errorText` appears.
- `prefix` and `suffix` are attached boxes (see §6). `prefixIcon` and `suffixIcon` are 24px icons inside the field.
- `prefixIcon`/`suffixIcon` turn gray when the field is disabled and keep their normal color in error. Each gets its own semantics node.
- `maintainHintSize`/`maintainLabelSize` only matter when the field is sized by its content (e.g. inside `IntrinsicWidth`) or has a long/multi-line hint. The defaults keep the existing layout.
- A custom `error:` widget takes precedence over a validator message or a `maxLength` overflow (no assert). In forms, `errorText` via `validator` is still simpler.

## 3. SDGALabel and SDGAInputHelper

```dart
const SDGALabel(String text, {Key? key, SDGALabelSize size = SDGALabelSize.medium,
  bool required = false, bool semiBold = false, bool? disabled})
enum SDGALabelSize { medium, large }   // medium = textSmall, large = textMedium

const SDGAInputHelper(String text, {Key? key, bool? error})
```

- `SDGALabel` adds a red `* ` prefix when `required: true`. Inside a decoration it picks up the disabled color automatically, so leave `disabled` null.
- `SDGAInputHelper` draws DGA's "?" help icon (`SDGAIconsStroke.helpCircle`, 20 px) followed by the text, in the normal and the error state. It turns red when `error` is true, or when it is inside an error decoration.
- For a prominent form label use `SDGALabel('Label', required: true, semiBold: true, size: SDGALabelSize.large)`.

## 4. SDGATextField

Use it for free-text entry outside a `Form`, or when you manage the controller and errors yourself. Inside a `Form`, use `SDGATextFormField` instead.

Key parameters from `const SDGATextField({...})`. Everything else mirrors Flutter's `TextField`.

| Param | Default | Notes |
|---|---|---|
| `controller` | null | If null, an internal restorable controller is used, seeded from `initialValue`. |
| `initialValue` (String?) | null | Ignored when `controller` is set. |
| `focusNode` | null | |
| `decoration` | `const SDGAInputDecoration()` | |
| `keyboardType` | text, or multiline when `maxLines != 1` | |
| `textInputAction`, `textCapitalization` = none, `textAlign` = start | | |
| `readOnly` | false | |
| `enabled` (bool?) | null | Overrides `decoration.enabled`. |
| `obscureText` | false | Requires `maxLines == 1` (assert). There is no built-in show/hide toggle; add one as a `suffixIcon`. |
| `enableInlinePrediction` (bool?) | null | The platform's inline text prediction (iOS). Also on `SDGATextFormField`. Since 2.0.0. |
| `scrollPadding` (EdgeInsets) | `EdgeInsets.all(20)` | The room kept around a focused field when it's scrolled into view. The default is enough above a fixed `SDGABottomActionBar` in `SDGAScaffold.bottomNavigationBar`: the body ends at the top of the bar, or of the keyboard, so a focused field never scrolls behind it. Raise the bottom by a widget's height only when it's drawn over the scroll view (`extendBody: true`, a bar in a `Stack`). Also on `SDGATextFormField`, `SDGANumberInput`/`SDGANumberFormField` (`.amount` too) and the Saudi mobile and IBAN fields. Since 2.0.0. |
| `maxLines` = 1, `minLines`, `expands` = false | | `expands` needs both line counts to be null. |
| `maxLength` | null | Shows an `n/max` counter. Going over the limit sets an error state with an empty `errorText`. `SDGATextField.noMaxLength` (-1) shows only the count. |
| `onChanged`, `onEditingComplete`, `onSubmitted`, `onTap`, `onTapOutside` | | |
| `onFocusChanged` (ValueChanged<bool>) | | Package-specific. Fires on every focus change. |
| `onTapUpOutside` (TapRegionUpCallback) | null | Called when a tap that started outside the focused field ends. |
| `selectAllOnFocus` (bool?) | null | null keeps the platform default (true on web/desktop, false on mobile). |
| `hintLocales` (List<Locale>?) | null | Asks the keyboard to open in these languages, e.g. `const [Locale('ar', 'SA')]` in bilingual forms. |
| `stylusHandwritingEnabled` | `EditableText.defaultStylusHandwritingEnabled` (true) | false turns off Android Scribe / iOS Scribble. |
| `inputFormatters`, `autofillHints` (default `const []`), `statesController`, `canRequestFocus` = true | | |
| `buildCounter`, `scrollController`, `restorationId`, `contextMenuBuilder`, `spellCheckConfiguration` | | |

```dart
SDGATextField(
  controller: _search,
  onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
  decoration: const SDGAInputDecoration(
    label: SDGALabel('Search', size: SDGALabelSize.large),
    hintText: 'Enter text',
    helperText: 'Name or ID number',
    prefixIcon: Icon(SDGAIconsStroke.search01),
  ),
)
```

**Gotchas**
- The field has no own validation. Set `decoration.errorText` from your own state.
- Dispose any controller or focus node you pass in. Swapping `focusNode` at runtime (node to null, null to node, or A to B) is safe.
- `enabled: false` blocks pointer input (`IgnorePointer`) and makes the field non-focusable. `readOnly` still allows focus and text selection.
- For multi-line input, set `maxLines: 4` and do not use `prefixIcon`/`suffixIcon` or affixes.

#### DGA usage

Applies to `SDGATextField`, `SDGATextFormField` and their `SDGAInputDecoration` (DGA "Input", checklist #34).
- Every field needs a visible label (`label: SDGALabel(...)` or `labelText:`). The placeholder (`hintText`) is only a hint or example of the expected value, such as `'name@example.com'` or `'05XXXXXXXX'`; never use it as the label.
- Put format rules, limits and the reason for asking in `helperText` ("8 إلى 20 حرفًا"). Show placeholders and helper text the same way on every field of a screen (checklist #34).
- DGA types map to: standard input → plain decoration; input with icon → `prefixIcon` that shows the field's purpose (search, email); input with prefix/suffix → `prefix`/`suffix` affixes (§6) for context like a country code before a phone number or a currency after an amount; read-only input → `readOnly: true` (still focusable and selectable, unlike `enabled: false`).
- Filled styles map to `SDGAInputDecorationStyle`: Default → `filledDefault`, Lighter → `filledLighter`, Darker → `filledDarker`. Pick one per screen and keep it; don't restyle the field's shape, radius, colors or spacing (checklist #34).
- Errors go in `errorText` (via `validator` in forms) as text that says how to fix the input, not only a red border. The DGA "success feedback" icon is not exposed by the package.
- Required states (Default, Hovered, Pressed, Focused, Read-only, Disabled) are built in. Don't remove the focus border; keyboard users need it.
- Set `keyboardType` (`emailAddress`, `phone`, `number`) and `autofillHints` so the right keyboard opens.
- **Digits from an Arabic keyboard:** a number pad set to Arabic types ٠-٩, which `FilteringTextInputFormatter.digitsOnly` (or a `[0-9]` filter) silently drops. Put `const SDGAWesternDigitsFormatter()` first in `inputFormatters`: it converts Eastern Arabic, Persian and full-width digits to 0-9 (and `٫` to `.`) as they are typed or pasted and keeps everything else, e.g. `inputFormatters: [const SDGAWesternDigitsFormatter(), FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)]` for a national ID. Since 2.0.0, `SDGAInputFormatters.digits(maxLength: 10)` returns that list; for national IDs, mobile numbers and IBANs see §21. `SDGANumberInput`, `SDGAOtpInput` and `SDGAFilterSection.textRange` already convert digits themselves. Fields must be reachable with Tab and Shift+Tab; use `textInputAction: TextInputAction.next` to move through a form.
- Keep the touch target and text size; don't shrink the field height (see [design-guidelines.md §4.5](design-guidelines.md#45-touch-targets)).

#### DGA usage: multi-line (textarea)

DGA "Textarea" (checklist #24) is a multi-line `SDGATextField`/`SDGATextFormField`.
- Use it for longer free text: comments, descriptions, messages. For a single value (name, email, ID), use a one-line field.
- Set `maxLines` (and `minLines`) for the visible height; the field scrolls when the text is longer. The DGA resize handle and the non-resizable/no-scrollbar variants are not exposed by the package.
- Same anatomy as an input: label, placeholder as a hint of the expected content, helper text for limits or why the information is needed.
- For a character limit, set `maxLength` so the counter shows, and say the limit in `helperText`.
- Show an error when forbidden characters are entered: reject them in the `validator` with a message naming the allowed characters, or block them with `inputFormatters`.
- Use `readOnly: true` for content the user can read but not edit, `enabled: false` when the field does not apply.

## 5. SDGATextFormField

Use it for text input inside a `Form`. It extends `FormField<String>`.

```dart
SDGATextFormField({
  Key? key, Object groupId = EditableText, TextEditingController? controller,
  String? initialValue,            // assert: not together with controller
  FocusNode? focusNode, String? forceErrorText,
  SDGAInputDecoration decoration = const SDGAInputDecoration(),
  TextInputType? keyboardType, TextCapitalization textCapitalization = TextCapitalization.none,
  TextInputAction? textInputAction, TextDirection? textDirection, TextAlign textAlign = TextAlign.start,
  bool autofocus = false, bool readOnly = false, bool obscureText = false, bool autocorrect = true,
  int? maxLines = 1, int? minLines, bool expands = false, int? maxLength,
  ValueChanged<String>? onChanged, GestureTapCallback? onTap, TapRegionCallback? onTapOutside,
  TapRegionUpCallback? onTapUpOutside, VoidCallback? onEditingComplete, ValueChanged<String>? onFieldSubmitted,
  ValueChanged<bool>? onFocusChanged,
  FormFieldSetter<String>? onSaved, FormFieldValidator<String>? validator,
  List<TextInputFormatter>? inputFormatters, bool? enabled,
  AutovalidateMode? autovalidateMode,     // null -> AutovalidateMode.disabled
  FormFieldErrorBuilder? errorBuilder,    // Widget Function(BuildContext, String errorText)
  bool? selectAllOnFocus, List<Locale>? hintLocales,
  bool stylusHandwritingEnabled = EditableText.defaultStylusHandwritingEnabled,
  Iterable<String>? autofillHints, String? restorationId, ... // the remaining TextField passthroughs
})
```

- The validator's message is written into `decoration.errorText`. If the validator passes, any `errorText` you set yourself still shows, because `copyWith` cannot clear it.
- `reset()` (and `FormState.reset()`) restores `initialValue`, or the controller's text from construction time (also when a `controller` is passed), and then calls `onChanged`.
- `forceErrorText` shows an error without running the validator, for example a server-side error.
- In a lazily built `ListView`, pass a `controller` so the text survives scrolling.
- **Text held by a parent (cubit/bloc), such as a looked-up national ID:** unlike the dropdown, radio, checkbox and number fields, the text field has no `value` that it follows, because the text the user types lives in a `TextEditingController` (with the cursor and selection). As with Flutter's `TextFormField`, own a `controller` in a `State` and set `controller.text` when the cubit emits, for example in a `BlocListener`. `initialValue` applies only when the field is created, and changing the field's `key` instead throws away the user's typing, focus and error.

```dart
final _idController = TextEditingController();   // in the State; dispose() it

BlocListener<ApplicantCubit, ApplicantState>(
  listenWhen: (a, b) => a.nationalId != b.nationalId,
  listener: (context, state) {
    final id = state.nationalId ?? '';
    // Skip the user's own typing coming back, which would move the cursor.
    if (_idController.text != id) _idController.text = id;
  },
  child: SDGATextFormField(
    controller: _idController,
    decoration: const SDGAInputDecoration(labelText: 'رقم الهوية الوطنية'),
    onChanged: context.read<ApplicantCubit>().nationalIdChanged,
  ),
)
```
- `errorBuilder` replaces the validator's error widget (it goes into `decoration.error`). The field keeps its red border and error colors, an `SDGAInputHelper` you return turns red by itself, and the error is still announced. It asserts if combined with `decoration.errorText`.

```dart
SDGATextFormField(
  decoration: const SDGAInputDecoration(
    label: SDGALabel('Email', required: true),
    hintText: 'name@example.com',
    helperText: 'We will send the confirmation here',
  ),
  keyboardType: TextInputType.emailAddress,
  autofillHints: const [AutofillHints.email],
  textDirection: TextDirection.ltr,
  autovalidateMode: AutovalidateMode.onUserInteraction,
  validator: SDGAValidators.email(context, errorRequiredText: 'Enter your email'), // §21
  onSaved: (v) => _email = v?.trim(),
)
```

```dart
SDGATextFormField(
  hintLocales: const [Locale('en')],        // keyboard opens in English in an Arabic app
  decoration: const SDGAInputDecoration(label: SDGALabel('Email', required: true)),
  validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
  errorBuilder: (context, errorText) => SDGAInputHelper('$errorText. See the guide.'),
)
```

#### DGA usage
- The DGA input and textarea rules in §4 apply here too. In a form, let `validator` produce the error text and use the wording rules in §17.

## 6. Affixes

Use these as `decoration.prefix` or `decoration.suffix`. They render as attached boxes with corners rounded on the side next to the field edge, and they flip for RTL. Their padding, text and icon size follow `SDGAInputDecoration.size` (§2). In the decoration, `prefixText: 'https://'` creates an `SDGAInputTextAffix` for you. For an amount field, use `SDGANumberInput.amount` / `SDGANumberFormField.amount` (§19), or `SDGARiyalAffix` below on another field.

```dart
enum SDGAInputAffixStyle { solid, subtle }   // solid = neutral background, subtle = transparent

const SDGAInputAffix({Key? key, required Widget child, bool padded = true, bool center = true,
  SDGAInputAffixStyle style = SDGAInputAffixStyle.solid})
const SDGAInputTextAffix(String text, {Key? key, SDGAInputAffixStyle style = SDGAInputAffixStyle.solid})
const SDGARiyalAffix({Key? key, SDGAInputAffixStyle style = SDGAInputAffixStyle.solid,
  String? semanticsLabel})   // since 2.0.0; default SDGALocalizations: "Saudi riyal" / "ريال سعودي"
SDGAInputDropdownAffix<T>({Key? key, required String hint, required List<SDGADropdownItem<T>> items,
  Widget? icon, String Function(T?)? customizeSelectionText, T? selectedItem,
  ValueChanged<T?>? onSelected, double? maxTextWidth,
  SDGAInputAffixStyle style = SDGAInputAffixStyle.solid})
```

```dart
SDGATextField(decoration: SDGAInputDecoration(
  labelText: 'Phone',
  prefix: SDGAInputDropdownAffix<String>(
    hint: 'Code',
    items: const [SDGADropdownItem(value: '+966', label: '+966'), SDGADropdownItem(value: '+971', label: '+971')],
    selectedItem: _code,
    onSelected: (v) => setState(() => _code = v),
  ),
  suffix: const SDGAInputTextAffix('ext.', style: SDGAInputAffixStyle.subtle),
))
```

**The Riyal sign (`SDGARiyalAffix`, since 2.0.0).** Put `const SDGARiyalAffix()` as the `prefix` (or `suffix`) of any field. It shows the sign (U+20C1, bundled font) and **places itself on the left of the field in both directions**, as SAMA puts the sign left of the number: in Arabic a prefix moves to the suffix side, unless that side already has an affix (then it stays where you put it). Screen readers hear "Saudi riyal" / "ريال سعودي" (`SDGALocalizations.riyalAffixSemanticLabel`), not the symbol; `semanticsLabel` overrides it. Don't write `isRtl ? suffix : prefix` around an `SDGAInputAffix(child: Text(SDGARiyal.symbol))` any more.

```dart
SDGATextFormField(
  keyboardType: const TextInputType.numberWithOptions(decimal: true),
  decoration: const SDGAInputDecoration(
    label: SDGALabel('المبلغ'),
    prefix: SDGARiyalAffix(),   // on the left in Arabic and English
  ),
)
```

**Gotchas**
- `prefixText` and `suffixText` follow the field's `textDirection`. A mobile number field is `SDGATextField(textDirection: TextDirection.ltr, decoration: SDGAInputDecoration(prefixText: '+966'))` (with the digit formatters of [screen-patterns.md](screen-patterns.md)): under Arabic the prefix reads "+966" and sits on the left of the number, so it needs no bidi marks or isolates. Without `textDirection` the field and its affix text follow the screen, and in Arabic `'+966'` shows as "966+" on the right. Next to a `prefixText`/`suffixText`, a `prefix`/`suffix` widget changes sides with it; on their own, `prefix`/`suffix` widgets (the dropdown affix below) stay on the screen's start/end, except `SDGARiyalAffix`, which goes to the left. `SDGANumberInput` keeps all its affixes on the screen's sides.
- `SDGAInputDropdownAffix` is **controlled only**. It shows `selectedItem`, so you must `setState` inside `onSelected`.
- Keyboard: with the menu open, Up/Down move a highlight (skipping titles, dividers and disabled items, wrapping), Enter selects and Escape closes; the text field keeps focus.
- It is disabled when every item is disabled or when the field is disabled.
- Its menu width follows the size of the field container.
- Item values must be unique (assert). Only real items are compared, so any number of `groupTitle`/`divider` entries is fine.

## 7. SDGADropdownInput

Use it to pick one or more values from a known list, with optional type-to-filter search. It is not a `FormField`; inside a `Form`, use `SDGADropdownFormField<T>` (single selection) or `SDGAMultiselectDropdownFormField<T>` (multiple selection), below and §17.

```dart
SDGADropdownInput<T>({ ...common })                // single selection
SDGADropdownInput<T>.multiselect({ ...common })    // multiple selection

// common:
Key? key, bool enabled = true, bool readOnly = false, bool addClearButton = false,
bool autofocus = false, bool canRequestFocus = true, FocusNode? focusNode,
WidgetStatesController? statesController,
SDGAInputDecorationStyle style = SDGAInputDecorationStyle.filledDefault,
Widget? label, String? labelText, Widget? helper, String? helperText, int? helperMaxLines,
String? hintText, TextDirection? hintTextDirection, int? hintMaxLines, Duration? hintFadeDuration,
Widget? error, String? errorText, int? errorMaxLines,
List<SDGADropdownItem<T>>? items,
List<SDGADropdownItem<T>> Function(String value)? onFilter,   // non-null => searchable
bool useBuilder = false,           // lazy menu (fixed 36px rows unless wrapMenuItems)
Widget? customSuffixIcon, TextOverflow? overflow = TextOverflow.ellipsis,
int? maxLines = 1, bool wrapMenuItems = false,
SDGAInputSize size = SDGAInputSize.large,   // §2

// single only:   T? initialSelection, T? value, ValueChanged<T?>? onSelected,
//                String Function(T? selectedItem)? customizeSelectionText
// multi only:    List<T>? initialSelections, List<T>? values, ValueChanged<List<T>>? onMultiSelected,
//                String Function(List<T> selectedItems)? customizeSelectionsText
```

`SDGADropdownItem<T>` constructors:
- `const SDGADropdownItem({required T value, required String label, bool enabled = true})`
- `const SDGADropdownItem.groupTitle({required String label})`
- `const SDGADropdownItem.divider()`

Items compare by value equality on value, label, enabled and type.

```dart
SDGADropdownInput<String>(
  label: const SDGALabel('City', required: true),
  hintText: 'Select',
  helperText: 'Where you currently live',
  errorText: _cityError,
  value: _city,                               // controlled
  onSelected: (v) => setState(() => _city = v),
  addClearButton: true,
  useBuilder: true,                            // for long lists
  onFilter: (q) => _cities.where((c) => c.label!.toLowerCase().contains(q.toLowerCase())).toList(),
  items: _cities,
)
```

**Keyboard** (no parameters): with the field focused and the menu open, Up/Down move a highlight that skips group titles, dividers and disabled items and wraps; the first press lands on the current selection if there is one. Enter selects the highlighted item (multiselect toggles it and keeps the menu open), Escape closes the menu. With `onFilter`, typing filters and highlights the first match. Focus stays in the field, so typing keeps working. Screen readers announce items as menu items with enabled/selected state (multiselect: checkbox menu items with checked state).

**Modes**
- Uncontrolled: pass `initialSelection` or `initialSelections`, and keep the result with `onSelected: (v) => _selection = v`.
- Controlled: pass `value` or `values`, and `setState` in the callback.

**Gotchas**
- The dropdown becomes **controlled the first time it gets a non-null `value`** (or `values`) and stays controlled for the life of its `State`. After that, setting `value: null` (or pressing the clear button) empties the field. Until the first non-null value, `value: null` behaves as uncontrolled, so a parent that ignores the very first selection still sees it displayed.
- If `items` is null or empty, or every item is disabled, the dropdown renders as **disabled**.
- Item values must be unique (assert). `groupTitle` and `divider` entries are not compared, so use as many as you need.
- `onFilter` must return a subset of `items`, at most `items.length` long. Item keys are allocated per index.
- `readOnly: true` keeps the field focusable but never opens the menu (tap or keyboard) and never changes the value; the searchable variant's text field is read-only too.
- Selecting in multiselect leaves the menu open and keeps values in the same order as `items`.
- Unlike the text-field decoration, the label, helper and error are **direct parameters** here.

**SDGADropdownFormField** (`lib/src/widgets/inputs/sdga_dropdown_form_field.dart`) wraps a single-selection dropdown in a `FormField<T>`. It takes the same parameters as `SDGADropdownInput<T>()` except `initialSelection`/`error`/`errorText` (its `value` is its own: a value the parent holds, below), plus the form ones:

```dart
SDGADropdownFormField<T>({Key? key,   // not const; extends FormField<T>
  T? value,                            // held by a parent; followed when it changes
  T? initialValue,                     // not with value
  required List<SDGADropdownItem<T>>? items,
  ValueChanged<T?>? onSelected,        // user picks only, after the field's value changes
  /* ...the SDGADropdownInput parameters: label, labelText, helper, helperText, hintText,
     style, size, readOnly, addClearButton, onFilter, customizeSelectionText, ... */
  FormFieldSetter<T>? onSaved, FormFieldValidator<T>? validator,
  FormFieldErrorBuilder? errorBuilder,   // its widget goes to SDGADropdownInput.error
  String? forceErrorText, bool enabled = true,   // false also disables the dropdown
  AutovalidateMode? autovalidateMode, String? restorationId})
```

- The dropdown is driven by the field's value, so `reset()` shows `initialValue` again and clears the field when it is null (no need for the `Key` trick).
- **Value held by a parent (cubit/bloc):** pass `value: state.city` instead of `initialValue`, and report picks in `onSelected`. The field follows `value` when it changes (`!=` the previous one): it takes it like `FormFieldState.setValue` and shows it, `null` clears it, `onSelected` is not called and it is not user interaction. Don't sync with `didChange` after the frame. If the parent doesn't change `value`, the user's pick stays; `reset()` returns to the current `value`. Unlike Material's deprecated `DropdownButtonFormField.value` (only an initial value), this one follows the parent.

```dart
BlocBuilder<AddressCubit, AddressState>(
  builder: (context, state) => SDGADropdownFormField<String>(
    labelText: 'المدينة',
    items: cities,
    value: state.city,
    onSelected: context.read<AddressCubit>().citySelected,
  ),
)
```
- The validator's error replaces `helperText` and turns the border red, like `errorText`.

**SDGAMultiselectDropdownFormField** (`lib/src/widgets/inputs/sdga_multiselect_dropdown_form_field.dart`) does the same for `SDGADropdownInput<T>.multiselect`, as a `FormField<List<T>>`. It takes the `.multiselect` parameters except `values`/`initialSelections`/`error`/`errorText` (it has its own `value` list: a value the parent holds, below), plus the form ones:

```dart
SDGAMultiselectDropdownFormField<T>({Key? key,   // not const; extends FormField<List<T>>
  List<T>? value,                      // held by a parent; followed when its elements change
  List<T>? initialValue,               // null is the same as []; not with value
  required List<SDGADropdownItem<T>>? items,
  ValueChanged<List<T>>? onMultiSelected,   // after the field's value changes
  /* ...the SDGADropdownInput.multiselect parameters: label, labelText, helper, helperText, hintText,
     style, size, readOnly, addClearButton, onFilter, customizeSelectionsText, ... */
  FormFieldSetter<List<T>>? onSaved, FormFieldValidator<List<T>>? validator,
  FormFieldErrorBuilder? errorBuilder, String? forceErrorText, bool enabled = true,
  AutovalidateMode? autovalidateMode, String? restorationId})
```

```dart
SDGAMultiselectDropdownFormField<String>(
  label: const SDGALabel('اللغات', required: true),
  hintText: 'اختر',
  items: const [
    SDGADropdownItem(value: 'ar', label: 'العربية'),
    SDGADropdownItem(value: 'en', label: 'الإنجليزية'),
  ],
  validator: (v) => v == null || v.isEmpty ? 'الرجاء اختيار لغة واحدة على الأقل' : null,
)
```

- Its value is never null: an empty (unmodifiable) list when nothing is selected, in the order of `items`. Still write validators as `v == null || v.isEmpty`, since the `FormFieldValidator` type is nullable.
- `reset()` shows `initialValue` again (or clears the field); the error replaces `helperText` like the single-selection field.
- `value: state.languages` follows a parent the same way as the single-selection field: a list whose elements differ (`listEquals`) replaces the field's value without calling `onMultiSelected`, `null` or `[]` clears it, and `reset()` returns to the current `value`.

#### DGA usage

DGA "Dropdown" (checklist #13).
- Use it to pick one option (default constructor) or several (`.multiselect`) from a known list. For a few options the user should see at once, use radios (§12) or checkboxes (§11). For free text with suggestions, use `SDGAAutocomplete` (§8).
- Variants map to `style`: Default → `SDGAInputDecorationStyle.filledDefault`, Filled Lighter → `filledLighter`, Filled Darker → `filledDarker`.
- The label tells the user what the list contains ("المدينة"); `hintText` is a short prompt such as "اختر".
- Use `helperText` for guidance and `errorText` for a failed selection, written as text ("الرجاء اختيار المدينة"), never color alone.
- Required states (Default, Hovered, Pressed, Focused, Read-only, Disabled) are built in: `readOnly: true` for a value that can be seen but not changed, `enabled: false` when the field does not apply (checklist #13).
- Menu rows are at least 36 tall in every mode, the DGA menu item height: an accepted exception to the 44 px target, since a full-width row is far above WCAG 2.5.8's 24 px minimum. With `useBuilder: true` they are exactly 36, so a label that doesn't fit is cut short; add `wrapMenuItems: true` when labels are long or the text is large.
- Only the list items are yours to change; keep the field's shape, radius, colors and spacing (checklist #13). Group long lists with `SDGADropdownItem.groupTitle`/`.divider`, and add `onFilter` (plus `useBuilder: true`) when the list is long enough to need search.
- Keyboard and screen-reader behavior (Up/Down, Enter, Escape, focus on the current selection, items announced with selected state) is built in; don't wrap the field in your own focus or key handlers.

## 8. SDGAAutocomplete

Use it for a text field with suggestions computed from what the user types. It wraps `RawAutocomplete`, and the options open in an overlay under the field, as wide as the field.

```dart
const SDGAAutocomplete<T extends Object>({
  Key? key,
  required AutocompleteOptionsBuilder<T> optionsBuilder,   // FutureOr<Iterable<T>> Function(TextEditingValue)
  AutocompleteOptionToString<T> displayStringForOption = RawAutocomplete.defaultStringForOption,
  AutocompleteOnSelected<T>? onSelected,
  double optionsMaxHeight = 254.0,
  TextEditingController? textEditingController, FocusNode? focusNode,   // both or neither
  TextEditingValue? initialValue,                                        // not with a controller
  SDGAInputDecoration decoration = const SDGAInputDecoration(),
  TextInputType? keyboardType, TextInputAction? textInputAction,
  TextCapitalization textCapitalization = TextCapitalization.none,
  bool autofocus = false, bool readOnly = false, bool? enabled,
  ValueChanged<String>? onChanged, VoidCallback? onEditingComplete,
  ValueChanged<String>? onSubmitted, ValueChanged<bool>? onFocusChanged,
})
```

```dart
SDGAAutocomplete<String>(
  decoration: const SDGAInputDecoration(labelText: 'Country', hintText: 'Type to search'),
  optionsBuilder: (v) => v.text.isEmpty
      ? const Iterable<String>.empty()
      : _countries.where((c) => c.toLowerCase().contains(v.text.toLowerCase())),
  onSelected: (c) => _country = c,
)
```

**Gotchas**
- RawAutocomplete asserts that you pass `textEditingController` and `focusNode` **together or not at all**, and that you never pass `initialValue` together with a controller.
- Pressing Enter (`onSubmitted`) selects the highlighted option, then calls your `onSubmitted`.
- There is no `validator` or Form integration. Set `decoration.errorText` yourself.
- The field (cursor, selection, keyboard) survives parent rebuilds, so `setState` from `onChanged` is fine.
- Option rows are keyed by position, so equal or duplicate options are allowed.

## 9. SDGAFileInput

Use it to show an upload control and the list of chosen files. It is **presentation only**: you run the file picker in `onBrowseFile` and the upload yourself.

```dart
const SDGAFileInput<T>.single({Key? key, required Widget label, Widget? helperText,
  String? browseText,                       // default SDGALocalizations: "Browse Files" / "تصفح الملفات"
  String? removeButtonTooltip,              // default MaterialLocalizations.deleteButtonTooltip
  String? cancelUploadButtonTooltip,        // while uploading; default MaterialLocalizations.cancelButtonLabel
  String? reuploadButtonTooltip,            // default SDGALocalizations: "Upload again" / "إعادة الرفع"
  SDGAFile<T>? file,
  void Function(SDGAFile<T>)? onFilePressed, onRemoveFile, onReuploadFile,
  void Function(SDGAFile<T>)? onCancelUpload,   // the X while uploading; falls back to onRemoveFile
  void Function()? onBrowseFile,
  Widget Function(BuildContext, SDGAFile<T>, WidgetBuilder)? fileWrapperBuilder,
  String? errorText, Widget? error})       // an error with the whole input, shown below it
const SDGAFileInput<T>.multiple({...same, Widget? icon, required List<SDGAFile<T>>? files})

const SDGAFile<T>({required T file, required String filename, String? errorMessage,
  bool isUploading = false, double? uploadProgress,   // 0.0-1.0, clamped
  bool canDelete = true, bool showReuploadButton = true,
  SDGAFileReupload? reupload})                        // what "Upload again" does in the form field
const SDGAFile<T>.advanced({required T file, required String filename,
  required SDGAFileState Function(BuildContext) getFileState})   // compute state from context or a provider
const SDGAFileState({String? errorMessage, bool isUploading = false, double? uploadProgress,
  bool canDelete = true, bool showReuploadButton = true, SDGAFileReupload? reupload})
enum SDGAFileReupload { retry, pick }   // retry: onReuploadFile (same file); pick: the field's picker (another file)
```

```dart
SDGAFileInput<String>.multiple(
  label: const Text('Upload files'),
  helperText: const Text('Max 2MB: .jpg, .png, .pdf'),
  onBrowseFile: _pick,                                        // null => disabled look
  onRemoveFile: (f) => setState(() => _files.remove(f)),
  onCancelUpload: _cancelUpload,   // stop the request, then remove the file
  files: _files,   // e.g. SDGAFile(file: path, filename: 'id.pdf', isUploading: true)
)
```

**Gotchas**
- Setting `onBrowseFile: null` grays the whole control.
- `.single` swaps the Browse button for the file row once `file` is non-null.
- When a file has an error and `onReuploadFile` is set (and `showReuploadButton` is true), the re-upload button **replaces** the remove button, except while the file `isUploading` (then the cancel X shows).
- `SDGAFile.reupload` only matters in `SDGAFileInputFormField`. A plain `SDGAFileInput` calls `onReuploadFile` for every mode; read `file.reupload` there to decide between retrying and asking for another file.
- `SDGAFile` has no `==`/`hashCode` or `copyWith`: files are compared by identity (`remove`, `indexOf`, the form field's `value`). Keep the same objects in your state.
- While a file `isUploading`, its X calls `onCancelUpload`, or `onRemoveFile` when that is null. With `onCancelUpload` set, the X shows on uploading files even without `onRemoveFile`; `canDelete: false` still hides it. Set `onCancelUpload` to actually stop the upload (cancel the request), not just drop the row.
- Status icon: a spinner while `isUploading`, a red icon when there is an `errorMessage`, a green check otherwise.
- `uploadProgress` adds an `SDGAProgressBar` under the file name: the value and a percentage while `isUploading`, then a full green bar (or red with `errorMessage`) once the upload ends. Set it back to `null` to drop the bar after the upload. Without it, an uploading file shows only the spinner (the DGA default). Screen readers hear the value labeled with the file name.
- The remove, cancel-upload and upload-again buttons have tooltips that double as their accessible labels; override them with the `*Tooltip` parameters.
- `label` and `helperText` are **widgets**, not strings.
- `errorText` (or a custom `error` widget, not both) is for the input as a whole (a missing required file, too many files). It shows below the input in the `SDGAInputHelper` error style and turns `.multiple`'s dashed border red. A problem with one file goes in that file's `errorMessage`.

**SDGAFileInputFormField** (`lib/src/widgets/inputs/sdga_file_input_form_field.dart`) wraps the input in a `FormField<List<SDGAFile<T>>>` and keeps the files itself:

```dart
SDGAFileInputFormField<T>.single({Key? key, SDGAFile<T>? value, SDGAFile<T>? initialValue, required Widget label,
  Widget? helperText, String? browseText,
  FutureOr<SDGAFile<T>?> Function()? pickFile,          // run your picker; null result = canceled
  /* + the shared parameters below */})
SDGAFileInputFormField<T>.multiple({Key? key, List<SDGAFile<T>>? value, List<SDGAFile<T>>? initialValue, required Widget label,
  Widget? icon, Widget? helperText, String? browseText,
  FutureOr<List<SDGAFile<T>>?> Function()? pickFiles,   // picked files are added after the current ones
  /* + the shared parameters below */})

// shared:
ValueChanged<List<SDGAFile<T>>>? onChanged,   // after a file is added, replaced (reupload) or removed
void Function(SDGAFile<T>)? onFilePressed, onRemoveFile, onCancelUpload, onReuploadFile,
fileWrapperBuilder, removeButtonTooltip, cancelUploadButtonTooltip, reuploadButtonTooltip,
FormFieldSetter<List<SDGAFile<T>>>? onSaved, FormFieldValidator<List<SDGAFile<T>>>? validator,
FormFieldErrorBuilder? errorBuilder, String? forceErrorText, bool enabled = true,
AutovalidateMode? autovalidateMode, String? restorationId
```

```dart
SDGAFileInputFormField<Uint8List>.multiple(
  label: const SDGALabel('Supporting documents', required: true),
  helperText: const Text('Up to 3 files, 2 MB each: PDF, JPG or PNG'),
  pickFiles: _pickFiles,                                  // e.g. file_picker, mapped to SDGAFile
  validator: (files) {
    if (files == null || files.isEmpty) return 'الرجاء إرفاق مستند';
    if (files.length > 3) return 'يمكنك إرفاق 3 ملفات كحد أقصى';
    if (files.any((f) => f.file.lengthInBytes > 2 * 1024 * 1024)) {
      return 'حجم الملف يتجاوز 2 ميجابايت، الرجاء اختيار ملف أصغر';
    }
    return null;
  },
  onSaved: (files) => _documents = files ?? const [],
)
```

- The remove (and, while uploading, cancel) button removes the file from the field, then calls `onRemoveFile` (or `onCancelUpload`). `.single` replaces its file on each pick.
- To show upload progress or an upload error on a file, give it `SDGAFile.advanced(getFileState: ...)`, whose state can change without replacing the file. To change the list yourself, call `didChange` through a `GlobalKey<FormFieldState<List<SDGAFile<T>>>>`.
- `pickFile`/`pickFiles: null` or `enabled: false` disables the input.
- "Upload again" works out of the box: when `onReuploadFile` is null, the reupload button of a failed file (`errorMessage` set, not uploading, `showReuploadButton: true`) opens `pickFile`/`pickFiles`, and the picked file replaces the failed one at the same position (`.multiple` puts all picked files there), then `onChanged` runs, so start the upload where you start it for the browse button. A canceled pick keeps the failed file. Pass `onReuploadFile` only to handle it yourself (e.g. retry the same file's upload); then the field opens no picker (unless the file has `reupload: SDGAFileReupload.pick`) and changes nothing.
- Choose per file with `reupload:` on the `SDGAFile` (or `SDGAFileState` for `.advanced`): `SDGAFileReupload.retry` for a network failure (calls `onReuploadFile`; no button without it), `SDGAFileReupload.pick` for a wrong type or too large a file (opens the picker even when `onReuploadFile` is set; no button without a picker). `null` keeps the behavior above.
- **Files held by a parent (cubit/bloc, a restored draft):** pass `value:` instead of `initialValue:` (asserts if both). A later build with a different `value` (`==` for `.single`, `listEquals` for `.multiple`) replaces the field's files without calling `onChanged` and without counting as user interaction; `null` clears. User changes call `onChanged` and stay until `value` changes; `reset()` returns to the current `value`. Because `SDGAFile` compares by identity, keep the same `SDGAFile` objects in state (don't map them in `build`, or each rebuild replaces the user's files).
- A pick still open when `value` changes is applied to the new value (added to it, or for `.single`/reupload replacing a file) and calls `onChanged`; a reupload whose failed file left the new `value` is dropped. A pick open during `reset()`, after `enabled: false` or after the field is removed is dropped. While the picker is open, the browse and reupload buttons don't open it again.

#### DGA usage

DGA "File uploader" (checklist #20).
- Variants map to the constructors: single file uploader → `.single`, multi files uploader → `.multiple`. When the upload size is known, report it with `uploadProgress` so long uploads show progress (checklist #46).
- `helperText` must list the accepted file types and the maximum size ("الحد الأقصى 2 ميجابايت، الصيغ المسموحة: PDF أو JPG أو PNG").
- Show each file's name with its extension in `filename` ("الهوية.pdf"), and its status: Uploading → `isUploading: true`, Failed → `errorMessage`, Completed → neither. Keep the remove action (`onRemoveFile`, `canDelete: true`) available for uploaded files and a cancel action for uploading ones (`onCancelUpload`, which should stop the upload) (checklist #20).
- Check size and type when the user picks a file and, if it fails, still add it with an `errorMessage` that says what went wrong and how to fix it: "حجم الملف يتجاوز 2 ميجابايت، الرجاء اختيار ملف أصغر", "نوع الملف غير مدعوم، الملفات المسموحة: PDF أو JPG". For a failed upload, say so and offer `onReuploadFile` (checklist #20).
- Disabled state → `onBrowseFile: null`. The DGA "Drag + Hovered" state and the drag-and-drop area are not exposed by the package; files are picked only through the browse button.
- `browseText` defaults to "Browse Files", or "تصفح الملفات" in an Arabic locale (from `SDGALocalizations`, foundations.md §2.3).
- `label` describes what to upload ("صورة الهوية الوطنية"), not just "Upload".

## 10. SDGARatingBar

Use it to show or collect a 0–5 star rating.

```dart
const SDGARatingBar({Key? key, SDGAWidgetSize size = SDGAWidgetSize.large,  // 32/40/48 px stars
  bool useBrandColors = false, bool allowFractions = true,
  ValueChanged<double>? onChanged,          // null => read-only display
  required double value,                    // assert 0..5
  ValueChanged<bool>? onFocusChange, FocusNode? focusNode, bool autofocus = false,
  SemanticFormatterCallback? semanticFormatterCallback})  // screen-reader value text; default "3.0"
```

```dart
SDGARatingBar(value: _rating, onChanged: (r) => setState(() => _rating = r))
```

**Gotchas**
- It is controlled: rebuild with the new `value`.
- With `allowFractions`, taps snap to 0.5 steps. The arrow keys and the accessibility increase/decrease actions go no lower than 0.5 (1 with `allowFractions: false`), and from no rating there is nothing to decrease. Arrow direction follows RTL.
- Pass `semanticFormatterCallback` so screen readers hear words instead of "3.0", for the value and the increase/decrease previews: `(v) => '${v.round()} من 5 نجوم'` (`showSDGARatingSheet` does this already).
- It uses tap and horizontal-drag recognizers: tapping or sliding across the stars rates, and a vertical page scroll that starts on the stars does not.
- Swapping `focusNode` between a node and null at runtime is safe.

#### DGA usage

DGA "Rating" (checklist #32).
- Use it to collect or show satisfaction, for example in feedback forms and service reviews. To show an existing score, pass `onChanged: null`.
- Types map to `useBrandColors`: default → `false`, brand → `true`. Sizes map to `size`: `SDGAWidgetSize.small`, `.medium`, `.large`.
- States: Normal and Pressed are built in; Selected is the filled stars from `value`; Half needs `allowFractions: true` (checklist #32). Set `allowFractions: false` when only whole stars make sense.
- Tab focuses the bar as one stop and the arrow keys change the value; this is built in.
- The bar has no label of its own. Put a visible question next to it ("ما مدى رضاك عن الخدمة؟") and merge them for screen readers: `MergeSemantics(child: Column(children: [Text(question), SDGARatingBar(...)]))`.

## 11. SDGACheckbox

Use a checkbox for an independent boolean, an "agree to terms" box, or a multi-select list. Use `.layout` to get the label, helper and alert row.

```dart
const SDGACheckbox({Key? key, required bool? value, required ValueChanged<bool?>? onChanged,
  bool tristate = false, bool readonly = false, FocusNode? focusNode, bool autofocus = false,
  SDGAToggleableStyle style = SDGAToggleableStyle.brand,
  SDGACheckBoxSize size = SDGACheckBoxSize.medium,
  String? semanticLabel, bool disableRipple = false, bool disableFocusBorder = false})
const SDGACheckbox.layout({...same, Widget? label, String? labelText, String? helperText,
  String? alertMessage, SDGAAlertType alertType = SDGAAlertType.error})   // label or labelText required

enum SDGACheckBoxSize { medium(24.0), small(20.0), extraSmall(16.0) }   // .size gives px
```

```dart
SDGACheckbox.layout(
  value: _agree,
  labelText: 'I agree to the terms',
  helperText: 'You can withdraw at any time',
  alertMessage: _agreeError,                 // null hides the alert row
  onChanged: (v) => setState(() => _agree = v!),
)
```

**Gotchas**
- `value` may be null only when `tristate` is true. Tapping cycles false → true → null.
- In `.layout`, the **whole row is tappable**, and the focus border wraps the row rather than the box.
- Every size works with `alertMessage`; on small/extraSmall the 24px alert icon slightly overhangs the box.
- Long alert messages wrap. Helper and alert text start where the label does (8px after the control).
- `readonly: true` shows the value in a muted control style but keeps the normal label color. It has no tap action; semantics report it as enabled and read-only, not disabled. The same applies to `SDGARadio`.

**SDGACheckboxFormField** (`lib/src/widgets/toggleables/sdga_checkbox_form_field.dart`) is a `FormField<bool>` around `SDGACheckbox.layout`, for a checkbox that must be validated, such as accepting the terms. The validator's error is shown as the checkbox's `alertMessage` (error type).

```dart
SDGACheckboxFormField({Key? key,
  bool? value,                           // held by a parent; followed when it changes
  bool? initialValue = false,            // null only with tristate; not with value
  ValueChanged<bool?>? onChanged, bool tristate = false, bool readonly = false,
  FocusNode? focusNode, bool autofocus = false, SDGAToggleableStyle style = SDGAToggleableStyle.brand,
  SDGACheckBoxSize size = SDGACheckBoxSize.medium, String? semanticLabel,
  bool disableRipple = false, bool disableFocusBorder = false,
  Widget? label, String? labelText, String? helperText,   // label or labelText required
  FormFieldSetter<bool>? onSaved, FormFieldValidator<bool>? validator,
  FormFieldErrorBuilder? errorBuilder,   // shown below the checkbox instead of the alert row
  String? forceErrorText, bool enabled = true,   // false also disables the checkbox
  AutovalidateMode? autovalidateMode, String? restorationId})
```

```dart
SDGACheckboxFormField(
  labelText: 'أوافق على الشروط والأحكام',
  validator: (v) => v == true ? null : 'الرجاء الموافقة على الشروط والأحكام',
)
```

- **Agreement right above the actions** (an "I reviewed the offer" checkbox over Reject / Accept): put it in `SDGABottomActionBar(header: SDGACheckboxFormField(...), children: [...])` ([actions-and-display.md §27](actions-and-display.md#27-sdgabottomactionbar)) with the `Form` around the `SDGAScaffold`, and validate in Accept's `onPressed` instead of disabling Accept: the error then shows under the checkbox inside the bar.
- **Value held by a parent (cubit/bloc):** pass `value: state.agreed` instead of `initialValue`, and report checks in `onChanged`. The field follows `value` when it changes (`!=` the previous one): it takes it like `FormFieldState.setValue`, `null` unchecks it (indeterminate when `tristate`), `onChanged` is not called and it is not user interaction. Use it to uncheck an agreement when another field changes; don't sync with `didChange` after the frame. If the parent doesn't change `value`, the user's choice stays; `reset()` returns to the current `value`.

**SDGACheckboxGroupFormField** (`lib/src/widgets/toggleables/sdga_checkbox_group_form_field.dart`) is a `FormField<Set<T>>` for a multiple-choice question ("select all that apply"): it builds one `SDGACheckbox.layout` per option, with one error for the whole group below them (the same alert row as `SDGARadioGroupFormField`, lined up with the labels).

```dart
SDGACheckboxGroupFormField<T>({Key? key,   // not const; extends FormField<Set<T>>
  required List<SDGACheckboxGroupOption<T>> options,   // values must be unique
  Set<T>? value,                         // held by a parent; followed when its elements change
  Set<T>? initialValue,                  // null is the same as {}; not with value
  ValueChanged<Set<T>>? onChanged,       // after the field's value changes
  Widget? label, String? labelText,      // the group's label, shown above (only one)
  String? semanticLabel,                 // the group's announced name; defaults to labelText or SDGALabel.text
  String? helperText,                    // help for the whole group, below the label, read as its hint
  bool readonly = false, SDGAToggleableStyle style = SDGAToggleableStyle.brand,
  SDGACheckBoxSize size = SDGACheckBoxSize.medium, bool disableRipple = false,
  Axis direction = Axis.vertical,        // horizontal: side by side, wrapping
  EdgeInsetsGeometry errorPadding = const EdgeInsets.all(SDGANumbers.spacingXS),
  FormFieldSetter<Set<T>>? onSaved, FormFieldValidator<Set<T>>? validator,
  FormFieldErrorBuilder? errorBuilder,   // replaces the alert row
  String? forceErrorText, bool enabled = true,   // false also disables every checkbox
  AutovalidateMode? autovalidateMode, String? restorationId})

const SDGACheckboxGroupOption<T>({required T value, Widget? label, String? labelText,
  String? helperText, bool enabled = true})   // label or labelText required
```

```dart
SDGACheckboxGroupFormField<Service>(
  label: const SDGALabel('الخدمات المطلوبة', required: true),
  options: [
    for (final s in Service.values) SDGACheckboxGroupOption(value: s, labelText: s.label),
  ],
  validator: (v) => v == null || v.isEmpty ? 'الرجاء اختيار خدمة واحدة على الأقل' : null,
)
```

- The value is never null: an unmodifiable set in the order of `options`, empty when nothing is checked.
- Screen readers announce the group by its label (the visible label is not read twice), then each checkbox with its own label and checked state. Tab moves between the checkboxes and Space toggles them.
- A disabled option (`enabled: false`) keeps its value in the set.
- `direction: Axis.horizontal` puts a few short options side by side, like `SDGARadioGroupFormField.options` (§12): each as wide as its label, from the start edge, wrapping onto more lines.
- `value: state.services` follows a parent the same way as `SDGACheckboxFormField`: a set whose elements differ (`setEquals`) replaces the field's value without calling `onChanged`, `null` or `{}` unchecks every option, and `reset()` returns to the current `value`.
- It takes options rather than checkbox children so the group owns every checkbox's `value` and `onChanged`; for a custom layout of checkboxes, wrap them in your own `FormField<Set<T>>`.

#### DGA usage

DGA "Checkbox" (checklist #21).
- Use a checkbox for one binary choice ("أوافق على الشروط والأحكام") or for picking any number of options from a group. For exactly one choice from a group, use `SDGARadio`; for a setting that applies immediately, use `SDGASwitch`.
- Contextual states (checklist #21): Checked → `value: true`, Unchecked → `value: false`, Indeterminate → `tristate: true` with `value: null`. Use Indeterminate only on a parent checkbox whose child options are partly selected.
- Interactive states: Default, Hovered and Focused are built in; Read-only → `readonly: true`; Disabled → `onChanged: null`.
- Always give it a label. Prefer `.layout` with `labelText`, which makes the whole row the tap target; a bare `SDGACheckbox` needs `semanticLabel`.
- Anatomy maps to `.layout`: helper text → `helperText` (what selecting it means), alert message → `alertMessage` with `alertType`.
- Space toggles the focused checkbox and Tab moves between them; this is built in.

## 12. SDGARadio

Use it for one choice from a small set (2–5 options). Put the radios inside Flutter's `RadioGroup<T>`, which holds the selected value and the callback; render one `SDGARadio.layout` per option.

```dart
const SDGARadio<T>({Key? key, required T value,
  bool readonly = false, bool toggleable = false, FocusNode? focusNode, bool autofocus = false,
  SDGAToggleableStyle style = SDGAToggleableStyle.brand, bool disableFocusBorder = false,
  RadioGroupRegistry<T>? groupRegistry,   // instead of a RadioGroup ancestor
  bool? enabled,                           // null: enabled when a group (or groupRegistry) exists
  /* groupValue and onChanged were removed in 2.0.0: use a RadioGroup<T> */})
const SDGARadio<T>.layout({...same, Widget? label, String? labelText, String? helperText,
  String? alertMessage, SDGAAlertType alertType = SDGAAlertType.error})

// from Flutter (package:flutter/widgets.dart):
const RadioGroup<T>({Key? key, T? groupValue, required ValueChanged<T?> onChanged, required Widget child})
```

```dart
RadioGroup<Gender>(
  groupValue: _gender,
  onChanged: (g) => setState(() => _gender = g),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final g in Gender.values)
        SDGARadio<Gender>.layout(value: g, labelText: g.label),
    ],
  ),
)
```

**Keyboard and semantics** (from `RadioGroup`): Tab enters the group on the selected radio (the first one if none) and Tab/Shift+Tab leave it. The arrow keys move selection and focus in reading order, wrap around, and skip disabled and read-only radios. Space selects the focused radio (or clears a `toggleable` one). The group is announced with the radio-group role.

**Gotchas**
- **Removed in 2.0.0** (deprecated since 1.2.0): `SDGARadio.groupValue`/`onChanged`, and `SDGARadioListTile.groupValue`/`onChanged`/`checked`. Code that passes them no longer compiles: wrap the radios in a `RadioGroup<T>` (or an `SDGARadioGroupFormField<T>`) that holds the selected value and the `onChanged`. A radio with no group (and no `groupRegistry`) is unselected and disabled.
- The group's `T` must match the radio's `T` exactly (`RadioGroup<Gender>` + `SDGARadio<Gender>`), or the radio doesn't find the group and renders disabled.
- `enabled: false` disables one option. `enabled: true` without a group, `groupRegistry` or `onChanged` asserts. `readonly: true` is never interactive.
- `groupRegistry` takes the place of a `RadioGroup` ancestor, for custom group logic (a `RadioGroupRegistry<T>`).
- The group's `onChanged` is not called when the radio is already selected, unless `toggleable: true`; then a second tap calls it with `null`.
- The radio is a fixed 32px. It has no `semanticLabel` parameter.

**SDGARadioGroupFormField** (`lib/src/widgets/toggleables/sdga_radio_group_form_field.dart`) is a `FormField<T>` that puts `child` in a `RadioGroup<T>` holding the field's value, so the radios join `Form` validation. The validator's error is shown once for the group, below `child`, in the same alert style as `SDGARadio.layout`'s `alertMessage`.

```dart
SDGARadioGroupFormField<T>({Key? key, required Widget child,
  T? value,                     // held by a parent; followed when it changes
  T? initialValue,              // not with value
  ValueChanged<T?>? onChanged,   // after the field's value changes
  Widget? label, String? labelText,   // the group's label above the radios; one of the two
  String? semanticLabel,              // the group's name for screen readers (default: labelText / SDGALabel.text)
  String? helperText,                 // help for the whole group, below the label, read as the group's hint
  EdgeInsetsGeometry errorPadding = const EdgeInsets.all(SDGANumbers.spacingXS),
  FormFieldSetter<T>? onSaved, FormFieldValidator<T>? validator,
  FormFieldErrorBuilder? errorBuilder, String? forceErrorText,
  bool enabled = true,   // false disables every SDGARadio/SDGARadioListTile in child + stops autovalidation
  AutovalidateMode? autovalidateMode, String? restorationId})
```

```dart
SDGARadioGroupFormField<Delivery>(
  label: const SDGALabel('طريقة الاستلام', required: true),
  helperText: 'يمكنك تغييرها حتى اعتماد الطلب.',
  validator: (v) => v == null ? 'الرجاء اختيار طريقة الاستلام' : null,
  onSaved: (v) => _delivery = v,
  child: Column(children: [
    for (final d in Delivery.values) SDGARadio<Delivery>.layout(value: d, labelText: d.label),
  ]),
)
```

For a plain list of options, `SDGARadioGroupFormField.options` builds the radios for you: one `SDGARadio<T>.layout` per `SDGARadioGroupOption<T>` (`value`, `label`/`labelText`, `helperText`, `enabled = true`; one of `label`/`labelText` required). It takes the same parameters as the default constructor minus `child`, plus `bool readonly = false`, `SDGAToggleableStyle style = SDGAToggleableStyle.brand` and `bool toggleable = false` for every radio, and `Axis direction = Axis.vertical`. Option values must be unique (asserted).

```dart
SDGARadioGroupFormField<Delivery>.options(
  label: const SDGALabel('طريقة الاستلام', required: true),
  options: [
    for (final d in Delivery.values)
      SDGARadioGroupOption(value: d, labelText: d.label, enabled: d != Delivery.mail),
  ],
  validator: (v) => v == null ? 'الرجاء اختيار طريقة الاستلام' : null,
  onSaved: (v) => _delivery = v,
)
```

- Prefer `.options` unless you need `SDGARadioListTile`s or a custom layout in `child`.
- **Side by side:** for a short question (yes/no) pass `direction: Axis.horizontal` to `.options`. Each radio is as wide as its label, they start at the start edge (right in RTL) in a `Wrap` and go onto more lines when there is no room (narrow screens, large text), and a long label wraps inside its radio. The gap is 24 from one label to the next radio (16 between the options plus their 4px focus padding) and 8 between lines, like stacked radios. The error still lines up with the first label; keyboard and screen reader order is the order of `options`. Keep it to 2–3 short options; stack longer ones.
- **Value held by a parent (cubit/bloc):** pass `value: state.answer` (either constructor) instead of `initialValue`, and report selections in `onChanged`. The field follows `value` when it changes (`!=` the previous one): it takes it like `FormFieldState.setValue`, `null` clears the selection (for example when a toggle elsewhere makes the question moot), `onChanged` is not called and it is not user interaction. If the parent doesn't change `value`, the user's selection stays; `reset()` returns to the current `value`.
- Don't add your own `RadioGroup` inside `child`; the radios take no `groupValue`/`onChanged`.
- Give the group its question in `label`/`labelText`, not in an `SDGALabel` above the field: the field's label names the group for screen readers and lines up with the radios. Each radio keeps its own label and helper text (`SDGARadio.layout(labelText:, helperText:)`).
- `enabled: false` disables every `SDGARadio` and `SDGARadioListTile` in `child` (grayed out, not focusable, announced as disabled), whatever their own `enabled`. To disable only some options, set their own `enabled: false`.
- The default `errorPadding` lines the message up with `SDGARadio.layout` labels. Under `SDGARadioListTile`s, use `EdgeInsets.symmetric(horizontal: SDGANumbers.spacingMD, vertical: SDGANumbers.spacingXS)`.
- **Radios in cards** (one option per card, such as choosing a license or a delivery method with a fee): use `SDGARadioGroupFormField.cards` (since 2.0.0). It builds one `SDGACard.selectable(indicator: SDGASelectableIndicator.radio)` per `SDGARadioCardOption<T>` and makes the cards real members of the `RadioGroup`: Tab goes to the selected card (or the first) and then out of the group, the arrow keys select the next/previous enabled card (wrapping), Space selects the focused card, and screen readers hear radio buttons in a radio group named by `label`. The error starts at the cards' edge.

```dart
SDGARadioGroupFormField<T>.cards({Key? key,
  required List<SDGARadioCardOption<T>> options, // values distinct under == (asserted)
  T? value, T? initialValue, ValueChanged<T?>? onChanged,
  Widget? label, String? labelText, String? semanticLabel, String? helperText,
  SDGACardEffect effect = SDGACardEffect.stroke,
  double spacing = SDGANumbers.spacingMD,
  EdgeInsetsGeometry errorPadding = const EdgeInsets.symmetric(vertical: SDGANumbers.spacingXS),
  onSaved, validator, errorBuilder, forceErrorText, bool enabled = true,
  AutovalidateMode? autovalidateMode, String? restorationId})

SDGARadioCardOption<T>({Key? key, required T value,
  Widget? title, Widget? description, // one of title, description, semanticLabel (asserted)
  Widget? icon, Widget? child, Widget? headerAction, bool enabled = true,
  String? semanticLabel})             // names the radio in place of title and description
```

```dart
SDGARadioGroupFormField<License>.cards(
  label: const SDGALabel('نوع الرخصة', required: true),
  options: [
    for (final l in License.values)
      SDGARadioCardOption(value: l, title: Text(l.label), description: Text(l.description)),
  ],
  validator: (v) => v == null ? 'الرجاء اختيار نوع الرخصة' : null,
)
```

  `value`/`initialValue`/`onChanged` work as in the default constructor (follow a cubit's value). `SDGARadioCardOption.child` (a fee, tags) is part of the card's radio node, so it mustn't hold buttons or links: put a "View details" `SDGALink` (or a small subtle `SDGAButton`) in `headerAction`. It sits at the end of the title row, before the radio, and keeps its own tap, focus (Tab: selected card, then its action) and link/button node; tapping it doesn't select the card (see `SDGACard.selectable` `headerAction` in actions-and-display.md). With an action, the radio node is named by `title` and `description` only. `title` is optional when there is a `description` (a contract with no number): the description then comes first, beside the radio, and names the card for screen readers. `key` goes on the option's `SDGACard`, so widget tests can keep `find.byKey(ValueKey(...))`. Options built from data that may have no text: give `semanticLabel` a fallback (`item.title ?? 'الخيار ${i + 1} من ${items.length}'`), never `description: Text('')`, which leaves the radio unnamed. Option values must be distinct under `==` (the group selects by `==`): a data class whose `==` compares one nullable or non-unique id makes two options equal and fails the assert, so use the item itself or a unique key as the value. `enabled: false` on the field or an option disables the cards.

```dart
SDGARadioCardOption<License>(
  key: ValueKey(license.id),
  value: license,
  title: license.number != null ? Text(license.number!) : null,
  description: Text(license.activity),
  headerAction: SDGALink(
    onPressed: () => _showLicence(license),
    child: const Text('عرض التفاصيل'),
  ),
)
```
- **Custom radio cards** (a layout `.cards` doesn't cover): make each option an `SDGACard.selectable(indicator: SDGASelectableIndicator.radio, ...)` (not an `SDGARadio.layout` inside an `SDGACard`) and read the group's `groupValue`/`onChanged` with `RadioGroup.maybeOf<T>(context)` in a `Builder` inside `child`. The card is announced as a radio button, tapping the selected card does nothing, and the cards are disabled with the field (`enabled: false`); the arrow keys don't move between such cards. Use `errorPadding: EdgeInsets.symmetric(vertical: SDGANumbers.spacingXS)`: the error row starts at the cards' edge (its icon is centered in a 32px box, so it sits 4px in).

```dart
SDGARadioGroupFormField<License>(
  label: const SDGALabel('نوع الرخصة', required: true),
  errorPadding: const EdgeInsets.symmetric(vertical: SDGANumbers.spacingXS),
  validator: (v) => v == null ? 'الرجاء اختيار نوع الرخصة' : null,
  child: Builder(builder: (context) {
    final group = RadioGroup.maybeOf<License>(context)!;
    return Column(spacing: SDGANumbers.spacingMD, children: [
      for (final l in License.values)
        SDGACard.selectable(
          indicator: SDGASelectableIndicator.radio,
          effect: SDGACardEffect.stroke,
          title: Text(l.label),
          description: Text(l.description),
          isSelected: group.groupValue == l,
          onSelectionChanged: (_) => group.onChanged(l),
        ),
    ]);
  }),
)
```

#### DGA usage

DGA "Radio" (checklist #22).
- Use radios when the user must pick exactly one option and should see all options at once. For several selections use checkboxes; for a long list use `SDGADropdownInput`.
- Don't preselect an option by default: start the `RadioGroup` with `groupValue: null` unless there is a safe, expected default.
- Contextual states: Selected / Unselected come from `RadioGroup.groupValue`. Interactive states: Default, Hovered and Focused are built in; Read-only → `readonly: true`; Disabled → `enabled: false` (checklist #22).
- Label every option with `.layout(labelText: ...)`, since the radio has no `semanticLabel`. Use `helperText` for an option that needs explanation and `alertMessage` for a problem with the choice.
- Give the group a visible label above it (for example `SDGALabel('الجنس', required: true)`) so users know what the options answer.
- Keyboard behavior (one Tab stop for the group, arrow keys to move the selection) comes from `RadioGroup`; don't add focus nodes per option to change it.

## 13. SDGASwitch

Use a switch for an on/off setting that takes effect immediately. Inside a form that is submitted later, prefer a checkbox.

```dart
const SDGASwitch({Key? key, required bool value, required ValueChanged<bool>? onChanged,
  DragStartBehavior dragStartBehavior = DragStartBehavior.start, FocusNode? focusNode,
  bool autofocus = false})
const SDGASwitch.layout({...same, Widget? label, String? labelText, String? helperText,
  String? alertMessage, SDGAAlertType alertType = SDGAAlertType.error,
  bool trailSwitch = false})          // true puts the switch after the label
```

```dart
SDGASwitch.layout(value: _notify, labelText: 'Notifications', trailSwitch: true,
  onChanged: (v) => setState(() => _notify = v))
```

**Gotchas**
- The switch is 52×32 and supports dragging, which follows RTL.
- It has no `readonly`, `style` or `semanticLabel`.
- `onChanged` receives a `bool`, not a `bool?`.

#### DGA usage

DGA "Switch" (checklist #23).
- Use a switch only for a binary on/off action that takes effect as soon as it is flipped (settings such as notifications or dark mode). If the choice is applied later by a submit button, use `SDGACheckbox`.
- Contextual states: On / Off → `value`. A switch is off by default, so start new settings with `value: false` unless the setting is already on. Interactive states: Default, Hovered and Focused are built in; Disabled → `onChanged: null` (checklist #23).
- The label names the setting ("الإشعارات"), not its state; don't write "تشغيل/إيقاف" in the label. Use `.layout(labelText: ...)`.
- Helper text → `helperText` to explain what the setting does; alert message → `alertMessage` when flipping it has a consequence the user must know.
- Update `value` in `onChanged` straight away so the visual state matches the real state. If the change can fail (a network call), revert `value` and show the error.
- Space toggles and Tab focuses the switch; screen readers announce it as a toggle. Both are built in.

## 14. SDGAToggleableLayout

This is the public layout behind the `.layout` constructors. Use it only to put a custom control in the same label, helper and alert arrangement. **Prefer the `.layout` constructors.**

```dart
const SDGAToggleableLayout({Key? key, required Widget toggleable, Widget? label, String? labelText,
  String? helperText, String? alertMessage, SDGAAlertType alertType = SDGAAlertType.error,
  double toggleableWidth = 32, bool trailToggleable = false,
  required Set<WidgetState> states})   // disabled -> gray label, focused -> border
```

- `alertType` defaults to `error` and `toggleableWidth` to `32`.
- Helper and alert text align with the label (`toggleableWidth + 8`). With `trailToggleable`, the alert text sits 8px after its icon. A toggleable narrower than 24px lets the alert icon overhang its box.

## 15. List tiles

Use these for settings lists or option lists where the whole row is the tap target. The control always sits at the **trailing** end. `leading` is a free slot, usually an `Icon(SDGAIconsStroke.x)`.

```dart
const SDGAListTile({Key? key, Widget? leading, Widget? title, Widget? subtitle, Widget? trailing,
  bool enabled = true, GestureTapCallback? onTap, GestureLongPressCallback? onLongPress,
  ValueChanged<bool>? onFocusChange, FocusNode? focusNode, bool autofocus = false,
  bool? enableFeedback, WidgetStatesController? statesController,
  bool internalAddSemanticForOnTap = true})   // false: don't announce the tappable tile as a button
const SDGACheckboxListTile({Key? key, required bool? value, required ValueChanged<bool?>? onChanged,
  Widget? leading, Widget? title, Widget? subtitle, ValueChanged<bool>? onFocusChange,
  FocusNode? focusNode, bool autofocus = false, bool? enableFeedback, bool tristate = false,
  String? checkboxSemanticLabel, SDGAToggleableStyle style = SDGAToggleableStyle.brand,
  WidgetStatesController? statesController})
const SDGARadioListTile<T>({Key? key, required T value, bool toggleable = false,
  Widget? leading, Widget? title, Widget? subtitle, ...focus params,
  SDGAToggleableStyle style = SDGAToggleableStyle.brand,
  bool? enabled,                     // null: enabled inside a RadioGroup<T>
  /* groupValue, onChanged and checked were removed in 2.0.0: use a RadioGroup<T> */})
const SDGASwitchListTile({Key? key, required bool value, required ValueChanged<bool>? onChanged,
  Widget? leading, Widget? title, Widget? subtitle, ...focus params,
  WidgetStatesController? statesController})
```

Radio tiles go in a `RadioGroup<T>` exactly like `SDGARadio` (§12), with the same arrow-key navigation:

```dart
RadioGroup<Gender>(
  groupValue: _gender,
  onChanged: (g) => setState(() => _gender = g),
  child: Column(
    children: [
      for (final g in Gender.values)
        SDGARadioListTile<Gender>(value: g, title: Text(g.label)),
    ],
  ),
)
```

```dart
SDGASwitchListTile(
  value: _darkMode,
  title: const Text('Dark mode'),
  subtitle: const Text('Use the dark theme'),
  leading: const Icon(SDGAIconsStroke.settingsError01),
  onChanged: (v) => setState(() => _darkMode = v),
)
```

**Tiles in a card: `SDGAListGroup`** (since 2.0.3). For a group of settings, attachments, or any short list of rows in a card:

```dart
const SDGAListGroup({Key? key, Widget? title,   // an SDGASectionHeading above the card
  SDGACardEffect effect = SDGACardEffect.stroke, required List<Widget> children})
```

```dart
SDGAListGroup(
  title: const Text('التفضيلات'),
  children: [
    SDGASwitchListTile(title: const Text('الإشعارات'), value: _on,
        onChanged: (v) => setState(() => _on = v)),
    SDGAListTile(title: const Text('اللغة'), subtitle: const Text('العربية'),
        trailing: const Icon(SDGAIconsStroke.arrowRight01), onTap: _chooseLanguage),
  ],
)
```

- It draws the card, the dividers and the corners. Don't put tiles in an `SDGACard` (its padding leaves an empty band around them), and don't add `SDGADivider`s or padding.
- Each tile is a child of its own (spread lists with `...` or `for`), not a `Column` of tiles. Radio tiles: `RadioGroup<T>(…, child: SDGAListGroup(children: [...]))`.
- A child that isn't a tile gets the full width without padding: give it `SDGANumbers.spacingXL` at the sides.
- With no children it shows nothing, not even the title; show an `SDGAEmptyState.compact` instead if the user expects the section.
- It builds all rows at once: for long lists use `.builder` or `.sliver` (below). Leave `spacing4XL` between two groups.
- For a heading with an action or a description, leave `title` null and put an `SDGASectionHeading` before the group.

Long lists (hundreds of agents, customers, cities): two constructors build only the rows on screen.

| | `SDGAListGroup.builder` | `SDGAListGroup.sliver` |
|---|---|---|
| Scrolls | inside its card; the border and `title` stay in place | with the page, card and `title` included |
| Height | limited by `maxHeight:` or the parent | none to set |
| Goes in | any box: a sheet, a `Column`, a dialog (with `maxHeight:`; it asks for 400 wide, for another width wrap it in a `SizedBox(width:)`) | `SDGAPageBody.slivers`, `CustomScrollView` |
| Use for | pickers in a sheet, under a search field | a page that is mostly the list |

```dart
const SDGAListGroup.builder({Key? key, Widget? title, SDGACardEffect effect = SDGACardEffect.stroke,
  required int itemCount, required IndexedWidgetBuilder itemBuilder,
  ChildIndexGetter? findItemIndexCallback, double? maxHeight, ScrollController? controller,
  ScrollPhysics? physics, ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior,
  String? restorationId})
const SDGAListGroup.sliver({Key? key, Widget? title, SDGACardEffect effect = SDGACardEffect.stroke,
  required int itemCount, required IndexedWidgetBuilder itemBuilder,
  ChildIndexGetter? findItemIndexCallback})
```

```dart
// A picker in an SDGAModal, under a search field.
SDGAListGroup.builder(
  maxHeight: 400,
  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
  itemCount: agents.length,
  itemBuilder: (context, i) => SDGAListTile(
    title: Text(agents[i].name),
    onTap: () => Navigator.pop(context, agents[i]),
  ),
)

// A page.
SDGAPageBody.slivers(
  slivers: [
    SDGAListGroup.sliver(
      title: const Text('الموظفون'),
      itemCount: agents.length,
      itemBuilder: (context, i) => SDGAListTile(title: Text(agents[i].name), onTap: () => _open(agents[i])),
    ),
  ],
)
```

- `.builder` without `maxHeight` needs a parent that limits its height (`Expanded`, `SizedBox`); in a `Column` or scroll view it throws an error that says so. It is as tall as its rows up to the limit (title included), so two search results give a short card.
- Don't put a `.builder` in a page that scrolls when the list is the page's main content: use `.sliver`, so there is one scroll.
- To scroll a picker with its whole sheet, return a `CustomScrollView(controller: controller, slivers: [SliverToBoxAdapter(child: SDGAModal(title: …, child: searchField)), SliverPadding(padding: …, sliver: SDGAListGroup.sliver(…))])` from the `showSDGAModal` builder. The search field then scrolls away; prefer `.builder` to keep it in view.
- With `itemCount: 0` both show nothing: show an `SDGAEmptyState` for "no results".
- `.sliver` doesn't clip rows that aren't list tiles to the card's corners.

**Gotchas**
- `onChanged: null` disables a checkbox or switch tile and grays the text and icons. For a radio tile use `enabled: false`; for a plain `SDGAListTile`, use `enabled:`.
- `title`, `subtitle` and `leading` take **widgets**.
- Tiles merge their semantics (`MergeSemantics`). The inner control is excluded from focus, so the tile is the only focus stop. An `SDGAListTile` with `onTap`/`onLongPress` is announced as a button; the checkbox, radio and switch tiles pass `internalAddSemanticForOnTap: false` because they already announce their control. Set it to false yourself only when the merged child already describes the role.
- The minimum row height is 44. Since 2.0.3 a tile has 8 above and below its text (title + subtitle: 60 high), so don't wrap it in vertical `Padding`.
- `statesController` (on `SDGAListTile`, `SDGACheckboxListTile`, `SDGASwitchListTile`; not the radio tile) reports hovered, pressed, focused and disabled, and states you set on it drive the tile's styling. There is no selected styling.
- The list tiles have no `.layout`-style helper or alert row. For per-option errors, use `SDGACheckbox.layout`.

#### DGA usage
- The checkbox, radio and switch rules in §11–§13 apply to their tiles: switch tiles for settings that apply immediately, checkbox tiles for multiple selection, radio tiles in a `RadioGroup` for one choice.
- Every interactive row needs a clear `title`. If a `leading` icon or a `trailing` widget is the only cue for an action, give it a label (`Icon(..., semanticLabel: ...)` or a `tooltip:` on an icon button).
- Keep the built-in 44 minimum row height; don't force tiles into a shorter `SizedBox` in dense lists.
- Every row must be reachable with Tab/Shift+Tab with a visible focus state. This is built in; don't wrap tiles in `ExcludeFocus`.

## 16. SDGAInputDecorator (advanced)

This is the public widget that draws the field chrome. Use it only to build a custom input that looks like a text field.

```dart
const SDGAInputDecorator({Key? key, required SDGAInputDecoration decoration, TextAlign? textAlign,
  TextAlignVertical? textAlignVertical, bool isFocused = false, bool isHovering = false,
  bool expands = false, bool isEmpty = false, WidgetStatesController? statesController,
  Widget? child, Widget? container, bool withinDecorator = false})
```

- `isEmpty` controls whether the hint is shown.
- `container` is drawn behind the child. The dropdown uses it for its menu anchor.

## 17. Recipe: a validated form

Every field type has a form field that joins `Form` validation and shows its error in its own DGA style:

| Field | Form field | Value | Error shown as |
|---|---|---|---|
| `SDGATextField` | `SDGATextFormField` (§5) | `String` | decoration `errorText` |
| `SDGANumberInput` | `SDGANumberFormField` (§19) | `num?` | decoration `errorText` |
| `SDGADropdownInput` (single) | `SDGADropdownFormField<T>` (§7) | `T?` | `errorText` (replaces the helper) |
| `SDGADropdownInput.multiselect` | `SDGAMultiselectDropdownFormField<T>` (§7) | `List<T>` (empty when none) | `errorText` (replaces the helper) |
| `SDGARadio` / `SDGARadioListTile` | `SDGARadioGroupFormField<T>` (§12) | `T?` | one alert row under the group |
| `SDGACheckbox.layout` | `SDGACheckboxFormField` (§11) | `bool?` | the checkbox `alertMessage` |
| a group of `SDGACheckbox.layout`s (select all that apply) | `SDGACheckboxGroupFormField<T>` (§11) | `Set<T>` (empty when none) | one alert row under the group |
| `SDGAFileInput` | `SDGAFileInputFormField<T>` (§9) | `List<SDGAFile<T>>` | `errorText` under the input |
| `SDGAOtpInput` | `SDGAOtpFormField` (§20) | `String` | decoration `errorText` |
| date (tap to pick, Gregorian or Hijri) | `SDGADatePickerFormField<T>` ([dates.md §7](dates.md#7-date-form-fields-sdgadatepickerformfield-and-sdgainputdatepickerformfield)) | `T` (`DateTime` or `HijriDateTime`) | decoration `errorText` |

All of them extend `FormField` and take `initialValue`, `validator`, `onSaved`, `errorBuilder`, `forceErrorText`, `enabled`, `autovalidateMode` and `restorationId` like Flutter's `FormField`, and `FormState.reset()` puts `initialValue` back on screen. The exception is `SDGADatePickerFormField`: it takes `initialDate` instead of `initialValue` and has no `restorationId`. When the date lives in a cubit or bloc, pass it as `value:` instead of `initialDate` (not both) rather than calling `didChange` after the frame: the field follows `value` when it changes (compared with `==`, null included), without calling `onChanged` or counting as a user interaction, keeps a picked date until `value` changes again, and `reset()` returns to the current `value`. Its value may be outside `firstDate`–`lastDate` (an old record is shown and validated as is; the picker then opens on the closest date it accepts); `validateRange: SDGADateRangeCheck.both` makes such a value (or one `selectableDayPredicate` refuses) fail with `errorInvalidText` or a localized "Choose a date between … and …." before `validator` runs; `.first`/`.last` check one end only ("… on or after …." / "… on or before …."), e.g. `.last` for a birth date that must not be after today. `readOnly: true` shows the value like a read-only text field: focusable and read by screen readers (not as a button), still validated and saved, never opens the picker. Both `value` and `readOnly` are on `SDGADatePickerFormField.hijri` too, and `SDGADropdownFormField` (`value`) and `SDGAMultiselectDropdownFormField` (`value` list) follow a parent the same way (§7), as do `SDGARadioGroupFormField` (§12), `SDGACheckboxFormField` and `SDGACheckboxGroupFormField` (§11), `SDGAFileInputFormField` (§9) and, since 2.0.0, `SDGANumberFormField` (§19).

**Invalid without a message.** A validator that returns an empty string (`''`) marks the field invalid (`FormState.validate()` is false, the field shows its error state: a red border on inputs and the file input, the helper text hidden) but shows **no message and leaves no space for one**. Use it when the message is shown elsewhere: a file row that already shows its own `errorMessage`, a group of fields with one message under the last, a summary above the form. Don't use `errorBuilder: (_, _) => const SizedBox.shrink()` for this. An `errorBuilder` still gets the empty string, so it decides what to show.

For anything else (a slider, a rating bar, a custom layout of checkboxes), wrap it in `FormField<T>`, pass `state.errorText` into its error slot and call `state.didChange` from its callback.

`SDGAInputDatePickerFormField` (a typed date) follows Flutter's `InputDatePickerFormField` instead: `initialDate`, `onDateSaved`, `errorFormatText`, `errorInvalidText`.

**Validate and reveal** (since 2.0.0). `FormState.validate()` shows every error but doesn't scroll. On any form that can be longer than the screen, submit with `validateAndReveal()` instead: it validates like `validate()`, returns the same bool, and brings the first invalid field to the user.

```dart
// extension SDGAFormStateReveal on FormState
bool validateAndReveal({
  Duration duration = const Duration(milliseconds: 300), // Duration.zero jumps
  Curve curve = Curves.easeInOut,
  bool focus = true,                                     // false: don't open the keyboard
})
```

```dart
void _submit() {
  if (!_formKey.currentState!.validateAndReveal()) return; // scrolled to and focused
  _formKey.currentState!.save();
  // send …
}
```

- **Which field:** the first invalid one in the order `validateGranularly()` gives (the order the fields were first built: top to bottom in a column), preferring a field inside a scroll view over one outside it. So with the `Form` around an `SDGAScaffold` whose fixed `SDGABottomActionBar` has a consent checkbox in its `header`, an invalid field in the content is revealed first (the checkbox is always on screen and shows its own error). A lazy list (`ListView.builder`, `SDGAPageBody.builder`) only validates the fields it has built.
- **Scrolling:** after the next frame (once the error texts are laid out), every scroll view around the field scrolls just enough to show the whole field (label, input and error) with 24 px to spare; a field already in view doesn't move, a field taller than the view shows its top. Works in `SDGAPageBody` (all constructors), `SingleChildScrollView`, `ListView`, `CustomScrollView` and a modal's scroll view. Pinned slivers (a pinned `SliverAppBar`) are taken into account; the `SDGAPageBody.header` and a fixed `SDGABottomActionBar` are outside the scroll view and never cover it.
- **Focus:** once the scroll ends, the field's first focusable control gets the focus: the text input of text, number, OTP and typed date fields (the keyboard opens), the first radio or checkbox of a group, the dropdown, the file input's button. Pass `focus: false` to only scroll.
- **Screen readers:** the `Form` itself announces the first error message on platforms that support announcements (iOS, web, desktop), and on Android the SDGA error texts are live regions, so `validateAndReveal` adds no announcement of its own. Keep error messages self-explanatory ("الرجاء إدخال رقم الهوية الوطنية"), since they are heard without the label.
- It runs the validators of hidden fields too (see "Hidden fields still validate" below); a multi-step form validates only the current step's `Form`.

```dart
// Delivery is an enum with a `label` getter; _pickFiles runs your file picker and
// returns the picked files as List<SDGAFile<String>>? (null when canceled).
class SignupForm extends StatefulWidget {
  const SignupForm({super.key});
  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  String? _city;
  Delivery? _delivery;
  List<SDGAFile<String>> _documents = const [];

  static const _cities = [
    SDGADropdownItem(value: 'RUH', label: 'Riyadh'),
    SDGADropdownItem(value: 'JED', label: 'Jeddah'),
    SDGADropdownItem(value: 'DMM', label: 'Dammam'),
  ];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    // validate() plus: scroll to the first invalid field and focus it.
    if (_formKey.currentState!.validateAndReveal()) {
      _formKey.currentState!.save();
      // send _name.text, _city, _delivery, _documents
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SDGATextFormField(
            controller: _name,
            textInputAction: TextInputAction.next,
            decoration: const SDGAInputDecoration(
              label: SDGALabel('Full name', required: true, size: SDGALabelSize.large),
              hintText: 'As shown on your ID',
              helperText: 'Arabic or English letters',
            ),
            validator: (v) => (v == null || v.trim().length < 3) ? 'Enter your full name' : null,
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          SDGADropdownFormField<String>(
            label: const SDGALabel('City', required: true, size: SDGALabelSize.large),
            hintText: 'Select',
            helperText: 'Where you currently live',   // the error replaces it while invalid
            items: _cities,
            validator: (v) => v == null ? 'Select a city' : null,
            onSaved: (v) => _city = v,
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          const SDGALabel('Delivery method', required: true, size: SDGALabelSize.large),
          const SizedBox(height: SDGANumbers.spacingMD),
          SDGARadioGroupFormField<Delivery>(
            validator: (v) => v == null ? 'Choose a delivery method' : null,
            onSaved: (v) => _delivery = v,
            child: Column(children: [
              for (final d in Delivery.values)
                SDGARadio<Delivery>.layout(value: d, labelText: d.label),
            ]),
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          SDGAFileInputFormField<String>.multiple(
            label: const SDGALabel('Supporting documents', required: true),
            helperText: const Text('Up to 3 files'),
            pickFiles: _pickFiles,                 // your picker, returns List<SDGAFile<String>>?
            validator: (files) => files == null || files.isEmpty
                ? 'Attach a document'
                : files.length > 3 ? 'Attach up to 3 files' : null,
            onSaved: (files) => _documents = files ?? const [],
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          SDGACheckboxFormField(
            labelText: 'I accept the terms and conditions',
            helperText: 'Read the terms before continuing',
            validator: (v) => v == true ? null : 'You must accept the terms',   // shown as alertMessage
          ),
          const SizedBox(height: SDGANumbers.spacing2XL),
          SDGAButton(onPressed: _submit, child: const Text('Submit')),
        ],
      ),
    );
  }
}
```

Notes on the recipe:
- **`Form` around the scaffold when the submit button is in a fixed bar.** An `SDGABottomActionBar` in `SDGAScaffold.bottomNavigationBar` is outside `body`, so a `Form` in `body` doesn't cover a field in the bar's `header` (a consent checkbox), and a button there can't reach the form through `Form.of(context)`. Wrap the whole `SDGAScaffold` in the `Form` (`Form(key: _formKey, child: SDGAScaffold(body: ..., bottomNavigationBar: SDGABottomActionBar(...)))`) and validate with `_formKey.currentState!.validate()`. With the actions at the end of the content (`SDGAPageBody(actions:, actionsHeader:)`), a `Form` in `body` is enough.
- **Hidden fields still validate.** `FormState.validate()` runs the validator of every field in the tree, including fields that are built but not shown: the previous or next step kept by an `AnimatedSwitcher`, `AnimatedCrossFade` or cross-fade during or after its animation, an `IndexedStack`, `Offstage`, `Visibility(maintainState: true)` or the pages a `PageView` keeps alive. A multi-step form under one `Form` then fails on a step the user can't see. Build only the current step (`switch (_step) { ... }` as the child, with a `ValueKey(_step)` when an `AnimatedSwitcher` fades between them, and keep the answers in the screen's state), or make the hidden steps' validators return null (`validator: (v) => _step != 1 ? null : ...`), or give each step its own `Form` and validate only the current one.
- `SDGANumbers` spacing tokens: XS = 4, SM = 6, MD = 8, LG = 12, XL = 16, 2XL = 20, 3XL = 24. Use them for gaps between fields.
- `FormState.reset()` resets every field above, on screen too. (If you wrap a bare `SDGADropdownInput` in your own `FormField`, drive it with `value: state.value`, not `initialSelection`, or reset won't clear it.)
- For a server-side error on any of these fields, pass `forceErrorText:`.
- To mark a field as required, use `SDGALabel(required: true)`. This only draws the red `*`; you still need a validator.

**DGA error messages** (checklist #43 error handling, #42 terminology):
- Show every field error the same way and in the same place: in the field's own slot (the form fields above do this; `errorText` for text fields, dropdowns and file inputs, `alertMessage` for toggleables). Don't report some field errors in a toast or dialog and others under the field.
- Keep the field's error text non-empty. A `maxLength` overflow sets an empty error, so add a validator message for the length too.
- Write messages clear, short and in one consistent style that says what to do, for example "الرجاء إدخال البريد الإلكتروني" (Please enter your email address).
- Use one pattern per kind of error across the app: missing text → "الرجاء إدخال …", missing selection → "الرجاء اختيار …", consent → "الرجاء الموافقة على الشروط والأحكام", wrong format → name the format and give an example ("صيغة البريد الإلكتروني غير صحيحة، مثال: name@example.com").
- Confirm a successful submit with the same style everywhere, for example "تم حفظ البيانات بنجاح" in an `SDGANotificationToast`. Use `SDGAInlineAlert` above the form for a problem that stays until fixed, such as a server error that isn't tied to one field.
- Use the same term for the same thing in the label, the hint, the error and the button. If the label says "رقم الهوية الوطنية", the error says "الرجاء إدخال رقم الهوية الوطنية", not a different word for it. Don't use two expressions for one meaning.
- Button and message wording must match the action: a "إرسال" button leads to "تم إرسال الطلب بنجاح". Follow the agency's language guide if it has one.

## 18. SDGASlider and SDGARangeSlider

Use `SDGASlider` to pick one value from a range by dragging a thumb (volume, brightness, a distance radius), and `SDGARangeSlider` to pick a start and an end (a price range). They are Flutter's `Slider` and `RangeSlider` with the DGA styling plus the DGA field parts: a label above, the current value(s) beside the track and a helper text below. The shared parameter names and types (`value`/`values`, `onChanged`, `onChangeStart`, `onChangeEnd`, `min`, `max`, `divisions`, `label`/`labels`, `semanticFormatterCallback`) match Flutter's, so one can replace the other directly. Source: `lib/src/widgets/inputs/sdga_slider.dart`.

```dart
const SDGASlider({Key? key,
  required double value,                    // assert min <= value <= max
  required ValueChanged<double>? onChanged, // null => disabled
  ValueChanged<double>? onChangeStart, ValueChanged<double>? onChangeEnd,
  double min = 0.0, double max = 1.0,
  int? divisions,                           // null => continuous; assert > 0
  String? label,                            // value-indicator bubble text (discrete only)
  SemanticFormatterCallback? semanticFormatterCallback,
  FocusNode? focusNode, bool autofocus = false,
  SDGAWidgetSize size = SDGAWidgetSize.small,   // small or medium; large asserts
  String? labelText, String? helperText,
  bool showValue = true,
  String Function(double value)? valueFormatter})

SDGARangeSlider({Key? key,                  // not const
  required RangeValues values,              // assert min <= start <= end <= max
  required ValueChanged<RangeValues>? onChanged,   // null => disabled
  ValueChanged<RangeValues>? onChangeStart, ValueChanged<RangeValues>? onChangeEnd,
  double min = 0.0, double max = 1.0, int? divisions,
  RangeLabels? labels,
  SemanticFormatterCallback? semanticFormatterCallback,
  SDGAWidgetSize size = SDGAWidgetSize.small,
  String? labelText, String? helperText,
  bool showValues = true,
  String Function(double value)? valueFormatter})
```

| Param | Notes |
|---|---|
| `label` / `labels` | The bubble above the thumb while dragging, as in `Slider.label`. Shown only when `divisions` is set (`ShowValueIndicator.onlyForDiscrete`). It is not the field label; use `labelText` for that. |
| `labelText` | Field label above the track, drawn with `SDGALabel` (medium for small, large for medium size). Screen readers announce it as the slider's label (for the range slider, as the label of the group of thumbs). |
| `helperText` | Hint below the track, after DGA's "?" help icon (`SDGAIconsStroke.helpCircle`, 16 px). |
| `showValue` / `showValues` | The current value after the track (single), or the start value before and the end value after it (range). The text reserves the width of the formatted `min`/`max` so the track doesn't change length while dragging. It is hidden from screen readers because the slider announces its value. |
| `valueFormatter` | Formats the side value(s). Default: as many decimals as the step needs (up to 2) when `divisions` is set; otherwise 0 for a range of 100 or more, 1 for 10 or more, else 2. Pass one to add units ("٥٠ كم"); for amounts, `SDGAAmount.formatWithSymbol` ("⃁ 200", the sign on the left in both languages). |
| `semanticFormatterCallback` | What accessibility tools announce. Defaults to `valueFormatter`'s text, not Flutter's percentage. |
| `size` | `small`: 4 px track, 12 px thumb. `medium`: 8 px track, 16 px thumb, larger label and helper text. `SDGAWidgetSize.large` fails an assert (renders as medium in release). |

```dart
SDGASlider(
  labelText: 'مستوى الصوت',
  helperText: 'يُطبَّق على جميع الأجهزة',
  min: 0, max: 100,
  value: _volume,
  onChanged: (v) => setState(() => _volume = v),
)

SDGARangeSlider(
  labelText: 'نطاق السعر',
  min: 0, max: 1000, divisions: 20,
  values: _price,                       // RangeValues(200, 600)
  labels: RangeLabels(SDGAAmount.formatWithSymbol(_price.start.round()),
      SDGAAmount.formatWithSymbol(_price.end.round())),
  valueFormatter: (v) => SDGAAmount.formatWithSymbol(v.round()),  // "⃁ 200"
  // Read as "200 ريال سعودي", not the sign.
  semanticFormatterCallback: (v) => SDGAAmount.semanticsLabelOf(context, v.round()),
  onChanged: (r) => setState(() => _price = r),
)
```

**Gotchas**
- Controlled only: the parent owns `value`/`values` and rebuilds with what `onChanged` reports. The asserts fire if the value is outside `min`..`max` (clamp it yourself when `min`/`max` change).
- Disabled when `onChanged` is null, and also when `max == min`. Disabled tracks and thumb use `globals.backgroundDisabledPrimary`/`backgroundDisabled`; the label, value and helper text switch to `globals.textDefaultDisabled`.
- It fills the width it's given, like a `TextField`, so it needs a bounded width (not directly in a `Row` without `Expanded`). The touch row is 24 px tall.
- Flutter's `Slider`/`RangeSlider` need a `Material` ancestor (a `Scaffold` is enough), as in §1.
- RTL: the track, thumbs and arrow keys follow `Directionality`; in Arabic the minimum is on the right and the right arrow decreases.
- Keyboard: `SDGASlider` uses `Slider`'s own focus and arrow-key handling (`focusNode`, `autofocus`). `SDGARangeSlider` uses `material_ui`'s `RangeSlider` key handling: each thumb is its own Tab stop, the arrows move the focused thumb by one division (or 5% when continuous, 10% on iOS), and the thumbs stop where they meet; under `NavigationMode.directional` (TV, D-pad) the arrows move focus until Enter starts editing. A keyboard or screen-reader change calls `onChangeStart`, `onChanged` and `onChangeEnd`, like a drag, so a filter applied in `onChangeEnd` sees it. `SDGARangeSlider` has no `focusNode` or `autofocus`. Home, End, Page Up and Page Down are not handled by either.
- The focus ring (2 px, black token) and hover halo appear in keyboard/mouse highlight mode only, not after touch.
- Every shape is custom, so the slider looks the same under Material 2, Material 3 and `year2023: false`. Theme `SliderThemeData` overrides from the app are replaced by the package's.
- No parameter needs a Flutter newer than the package minimum (3.50).

#### DGA usage

DGA "Slider".
- Use a slider when an approximate value within a known range is enough and seeing the position matters (volume, brightness, a price or distance filter). When the user needs an exact number (an amount, an age, a quantity), use `SDGANumberInput` / `SDGANumberFormField` (§19) instead. For a few named options, use `SDGAContentSwitcher` or radios (§12), not a slider with divisions.
- Variants: single-value → `SDGASlider`; range → `SDGARangeSlider`. Sizes: small (default) and medium.
- Anatomy: label → `labelText`; helper text → `helperText`; value label → `showValue`/`showValues` with `valueFormatter`; the bubble while dragging → `label`/`labels` (discrete only). Separate min/max labels at the track ends are not exposed by the package; put the range in `helperText` ("من ٠ إلى ١٠٠") if users need it.
- Always give a visible `labelText` that names what is adjusted ("مستوى الصوت"), so screen readers announce it with the value. Without one, wrap the slider in `Semantics(label: ...)`.
- Format values with units in `valueFormatter`; the same text is announced, so it reads naturally (for example "٥٠ كم" rather than a bare number or a percentage).
- Use `divisions` when only certain values are valid (steps of 50 riyals); it also makes each arrow press one step and enables the value bubble.
- States: Default, Hovered, Focused and Dragged are built in; Disabled → `onChanged: null`. There is no error or read-only state.
- Accessibility: each thumb is focusable with a visible focus ring, and the range slider's thumbs are separate nodes that announce their own values. The 24 px row meets the WCAG 2.2 minimum target size; give the slider room above and below on touch screens (design-guidelines.md §4.5).

## 19. SDGANumberInput and SDGANumberFormField

Use it for an exact number the user types or nudges up and down: a quantity, a number of guests, an age, a count of dependants. It is an `SDGATextField` with a + button as the prefix and a - button as the suffix, as in the DGA design. Both follow the reading direction, so Arabic shows "− 2 +" (+ on the right) and English "+ 2 −" (+ on the left). This order is DGA's, not a bug: don't swap the buttons for English. `SDGANumberFormField` wraps it in a `FormField<num>`, the way `SDGATextFormField` wraps `SDGATextField` (its source is derived from Flutter's `TextFormField`). Source: `lib/src/widgets/inputs/sdga_number_input.dart` and `sdga_number_form_field.dart`.

```dart
const SDGANumberInput({Key? key,
  num? value,                               // null => empty field
  ValueChanged<num?>? onChanged,            // null value => field is empty
  ValueChanged<num?>? onSubmitted,          // called with the clamped value
  num? min, num? max,                       // null => unbounded; assert min <= max
  bool clampOnBlur = true,                  // since 2.0.2: false keeps a typed value outside min/max (validate it)
  num step = 1,                             // assert > 0; whole number when decimalPlaces is 0
  int decimalPlaces = 0,                    // 0 => ints; > 0 => doubles rounded to this many places
  SDGAInputDecoration decoration = const SDGAInputDecoration(),
  bool? enabled,                            // overrides decoration.enabled
  bool readOnly = false,
  FocusNode? focusNode, bool autofocus = false,
  TextInputAction? textInputAction, TextAlign textAlign = TextAlign.start,
  bool showButtons = true,
  SDGAInputAffixStyle? buttonStyle,         // null => subtle for filledLighter, solid otherwise
  String? increaseButtonLabel,              // default SDGALocalizations: "Increase" / "زيادة"
  String? decreaseButtonLabel,              // default "Decrease" / "إنقاص"
  bool groupDigits = false,                 // since 2.0.0: "1,234,567" as the user types
  EdgeInsets scrollPadding = const EdgeInsets.all(20.0)})   // since 2.0.0; see §4

// Since 2.0.0: an amount in Saudi riyals. The Riyal sign on the left (both
// directions), groupDigits on, no step buttons, step 1.
const SDGANumberInput.amount({Key? key, num? value, ValueChanged<num?>? onChanged,
  ValueChanged<num?>? onSubmitted, num? min = 0, num? max, bool clampOnBlur = true, int decimalPlaces = 2,
  SDGAInputDecoration decoration = const SDGAInputDecoration(),   // no prefix/suffix (assert)
  bool? enabled, bool readOnly = false, FocusNode? focusNode, bool autofocus = false,
  TextInputAction? textInputAction, TextAlign textAlign = TextAlign.start,
  EdgeInsets scrollPadding = const EdgeInsets.all(20.0)})

SDGANumberFormField({Key? key,              // not const; extends FormField<num>
  num? value,                               // held by a parent; followed when it changes (2.0.0)
  num? initialValue,                        // assert: not together with value
  ValueChanged<num?>? onChanged, ValueChanged<num?>? onSubmitted,
  num? min, num? max, bool clampOnBlur = true, num step = 1, int decimalPlaces = 0,
  SDGAInputDecoration decoration = const SDGAInputDecoration(),
  bool? enabled, bool readOnly = false, FocusNode? focusNode, bool autofocus = false,
  TextInputAction? textInputAction, TextAlign textAlign = TextAlign.start,
  bool showButtons = true, SDGAInputAffixStyle? buttonStyle,
  String? increaseButtonLabel, String? decreaseButtonLabel,
  bool groupDigits = false,                // since 2.0.0
  EdgeInsets scrollPadding = const EdgeInsets.all(20.0),   // since 2.0.0
  FormFieldSetter<num>? onSaved, FormFieldValidator<num>? validator,
  FormFieldErrorBuilder? errorBuilder,     // assert: not together with decoration.errorText
  String? forceErrorText,
  AutovalidateMode? autovalidateMode,      // null -> AutovalidateMode.disabled
  String? restorationId})

// Since 2.0.0: the form field of SDGANumberInput.amount. Same params as
// SDGANumberInput.amount plus value/initialValue, onSaved, validator,
// errorBuilder, forceErrorText, autovalidateMode, restorationId.
// No controller: the field holds a num, not text. Set it from outside
// through value (a parent's state or a cubit), and read it in onChanged
// or onSaved.
SDGANumberFormField.amount({...})

enum SDGAInputAffixStyle { solid, subtle }
```

| Param | Notes |
|---|---|
| `value` / `onChanged` | The field keeps its own value, starting from `value`, and reports every change. When the parent passes a different `value`, the field shows it and replaces what was typed. So it works with a parent that stores the value and without one. |
| `min` / `max` | The buttons and arrow keys never step past them, and the button that would is disabled. A typed number is reported as typed (it can be out of range) and is clamped when the field loses focus or is submitted; `onChanged` fires again if clamping changed it. So a button that reads the value while the field still has focus ("Go" in a dialog) can get an out-of-range number: clamp it there, or check `min`/`max` in `SDGANumberFormField.validator`. A minus sign can only be typed when `min` is null or negative. |
| `step` | What one button press or arrow key adds or subtracts. From an empty field, a step starts at 0 and is clamped into `min`..`max`. |
| `decimalPlaces` | 0 accepts whole numbers and reports `int`s. A positive value accepts up to that many digits after the separator, reports `double`s rounded to that many places, and pads the text to exactly that many places on blur (`2.5` → `2.50`). |
| `decoration` | Label, hint, helper and error as for any input (§2). It must not have `prefix`, `prefixText`, `suffix` or `suffixText` while `showButtons` is true (assert); the buttons take those places. |
| `readOnly` | Focusable and selectable, but typing, the buttons and the arrow keys do nothing. The buttons keep their normal look, as in DGA. |
| `showButtons` | `false` hides both buttons; the arrow keys still step. |
| `groupDigits` | Since 2.0.0. Groups the whole part in thousands with commas as the user types and after blur ("1,234,567.5"); the caret stays after the digit just typed, and a backspace over a comma deletes the digit before it. The commas are display only: `onChanged` gets the number. A typed `,` is still the decimal point; a pasted "1,234" is read as grouped. |
| `buttonStyle` | `solid` buttons are filled with `buttons.backgroundNeutralDefault`; `subtle` ones have no fill. Hover and press use `buttons.backgroundNeutralHovered` / `backgroundNeutralPressed`. |

```dart
SDGANumberInput(
  value: _quantity,
  min: 1, max: 10,
  decoration: const SDGAInputDecoration(
    label: SDGALabel('الكمية'),
    hintText: '0',
    helperText: 'من ١ إلى ١٠',
  ),
  onChanged: (v) => setState(() => _quantity = v),
)

SDGANumberFormField(
  initialValue: 2,
  min: 1, max: 8,
  autovalidateMode: AutovalidateMode.onUserInteraction,
  decoration: const SDGAInputDecoration(
    label: SDGALabel('عدد المرافقين', required: true),
    helperText: 'من ١ إلى ٨',
  ),
  validator: (v) {
    if (v == null) return 'الرجاء إدخال عدد المرافقين';
    if (v < 1 || v > 8) return 'يجب أن يكون العدد من ١ إلى ٨';
    return null;
  },
  onSaved: (v) => _guests = v,
)

// An amount of money (since 2.0.0): "⃁ 75,000.00", sign on the left in Arabic too.
SDGANumberFormField.amount(
  decoration: const SDGAInputDecoration(label: SDGALabel('المبلغ', required: true)),
  validator: (v) => v == null || v == 0 ? 'أدخل المبلغ' : null,
  onSaved: (v) => _amount = v,   // a double, or an int with decimalPlaces: 0
)

// Not more than what is owed: a rule to explain, so not clamped (see the gotchas).
SDGANumberFormField.amount(
  max: owed,
  clampOnBlur: false,   // since 2.0.2; before, leave max off
  decoration: const SDGAInputDecoration(label: SDGALabel('المبلغ', required: true)),
  validator: (v) => v == null || v == 0
      ? 'أدخل المبلغ'
      : v > owed ? 'المبلغ أكبر من المبلغ المستحق' : null,
  onSaved: (v) => _amount = v,
)

// Whole riyals for an API that takes a string: no decimals, then the int's text.
SDGANumberFormField.amount(
  decimalPlaces: 0,
  decoration: const SDGAInputDecoration(label: SDGALabel('المبلغ', required: true)),
  onSaved: (v) => _request.amount = v?.toInt().toString(), // "75000"
)

// A number with two decimals, stepping by 0.25
SDGANumberInput(value: _hours, min: 0, step: 0.25, decimalPlaces: 2,
  decoration: const SDGAInputDecoration(labelText: 'عدد الساعات'),
  onChanged: (v) => setState(() => _hours = v))
```

**Gotchas**
- Values are `num?`: an `int` when `decimalPlaces` is 0, a `double` otherwise. Convert with `.toInt()` / `.toDouble()` where you need one type. Null means the field is empty, so a required field needs a validator.
- Input filtering: the field shows a numeric keyboard (`TextInputType.numberWithOptions`, signed when negatives are allowed, decimal when `decimalPlaces > 0`) and rejects anything that isn't a number: letters, a second separator, extra decimals, a minus sign when `min >= 0`, or a number too long to parse. Eastern Arabic (٠-٩), Persian (۰-۹) and full-width digits are accepted and shown as Western digits; the Arabic decimal separator `٫` (and `,` used as a decimal comma) becomes `.`; bidi marks and spaces are dropped. Don't rely on exact handling of pasted thousands separators. The field always displays Western digits.
- The validator sees the number as typed, before clamping, so it can explain the bounds ("من ١ إلى ٨"). After blur the value is clamped, so an out-of-range error clears itself on the next validation.
- `max` (and `min`) **change a typed value** on blur: 2,000 against `max: 1500` becomes 1,500 without a word. Use them for the range a value can physically have (a quantity's stepper limits). When the limit is a rule the user must be told about, such as "not more than the amount owed", pass `clampOnBlur: false` (since 2.0.2; or leave `max` off) and report it in the `validator`, so the user reads why and corrects the number they typed (DGA: explain a wrong value, don't change it silently). With `clampOnBlur: false` the value is only rounded to `decimalPlaces` on blur; the buttons and arrow keys still stop at `min`/`max`.
- A lone `-` becomes empty on blur.
- Hold to repeat: a long press on a button repeats its step every 100 ms until release or until it hits `min`/`max`. The long press wins over the text field's own long press, so it doesn't select the text.
- Keyboard: while the field has focus, Up and Down step the value (also through the bounds rule). The buttons are not in the Tab order and tapping one doesn't move the focus, like a native spin button. Enter submits and clamps.
- Semantics: the text field's node gets `onIncrease` / `onDecrease` (with the next and previous values), so screen readers can adjust it like a slider (swipe up/down on Android). Each button is labeled ("Increase" / "Decrease", or "زيادة" / "إنقاص" when the app locale is Arabic); pass `increaseButtonLabel` / `decreaseButtonLabel` to be specific ("زيادة عدد المرافقين").
- Layout: at `SDGAInputSize.large` (the default) the field is 40 px high with 56×40 px buttons and 24 px icons; at `medium` it is 32 px high with 44×32 px buttons and 20 px icons. Like any text field it needs a bounded width and a `Material` ancestor (§1).
- `SDGANumberFormField.reset()` restores `initialValue` (or the current `value`) and then calls `onChanged`, as `SDGATextFormField` does. Without a `Form`, use a `GlobalKey<FormFieldState<num>>`.
- **Number held by a parent (cubit/bloc):** pass `value: state.guests` to `SDGANumberFormField` instead of `initialValue` (asserts if both), and report changes in `onChanged`. The field follows `value` when it changes (`!=` the previous one): it takes it like `FormFieldState.setValue`, rounded to `decimalPlaces` like `initialValue` (not clamped to `min`/`max`, so the validator can report it), and the input shows it in place of the typed text; `null` empties it. `onChanged` is not called and it is not user interaction. If the parent doesn't change `value`, what the user typed stays; `reset()` returns to the current `value`. Don't swap the field's `key` or call `didChange` after the frame for this.
- **With a bloc or cubit, no controllers:** the number fields, the date and dropdown fields, the radio, checkbox and file fields all take `value:`. Drive them from the state and drop the `TextEditingController`s and any "sync the controllers after the server fills a value" code:
  ```dart
  BlocBuilder<SalaryCubit, SalaryState>(
    builder: (context, state) => SDGANumberFormField.amount(
      value: state.salary,                                    // filled by GOSI, or typed
      onChanged: (v) => context.read<SalaryCubit>().salaryChanged(v),
      decoration: const SDGAInputDecoration(label: SDGALabel('الراتب', required: true)),
    ),
  )
  ```
  A new `value` that equals what the user typed doesn't replace their text (no cursor jump while typing), and a different one replaces it: the user's edits survive the state echoing them back, and a value set by the bloc shows at once.
- `errorBuilder` and `forceErrorText` work as in `SDGATextFormField` (§5). A custom `decoration.error` wins over the validator's text.

#### DGA usage

DGA "Number Input".
- Use it when the user needs an exact number in a small or bounded range and adjusting by a fixed step helps (quantity, number of guests, years of experience). For an approximate value where the position matters (a distance radius, a price range), use `SDGASlider` / `SDGARangeSlider` (§18). For numbers that are really identifiers (national ID, phone, IBAN), use `SDGATextField` / `SDGATextFormField` with `keyboardType: TextInputType.number`; +/- steps make no sense there. For a verification code or a PIN, use `SDGAOtpInput` / `SDGAOtpFormField` (§20). For an amount of money, use `SDGANumberInput.amount` / `SDGANumberFormField.amount` (no step buttons, the Riyal sign as the affix, grouped thousands).
- Anatomy: label → `decoration.label`/`labelText`; input field → the typed text; increment (+) and decrement (-) buttons → built in (`showButtons`); placeholder → `hintText` (an example such as "0", not a label); helper text → `helperText`, used to state the allowed range ("من ١ إلى ٨").
- Set `step` to the increment DGA describes (+1 by default); use `decimalPlaces` only when fractions are meaningful.
- States: Default, Hovered, Pressed and Focused are built in; Read-only → `readOnly: true`; Disabled → `enabled: false`. The error state comes from `errorText` or, in a form, `validator`.
- Validation: tell the user the limits before they make a mistake (helper text), and when the value is out of range, say what is allowed rather than "invalid" (see the wording rules in §17). Clamping on blur fixes the value, but the message should still explain why it changed.
- Accessibility: always give a visible label; it is announced with the value. DGA's spinbutton role is covered by the increase/decrease semantics actions and the Up/Down keys; `aria-valuemin`/`max` have no Flutter equivalent, so put the range in `helperText`. Keep the focus border (built in).
- Touch: the default (`SDGAInputSize.large`) 56×40 px buttons meet the WCAG 2.2 minimum target size; keep that size on phones rather than `medium` (44×32) (design-guidelines.md §4.5).

## 20. SDGAOtpInput and SDGAOtpFormField

Use it for a one-time verification code sent by SMS (sign in, confirming a phone number or an action) and for a short numeric PIN. It shows one cell per digit, drawn with the text field's tokens (fill, border, focus line, error, disabled; §2), over a single invisible `EditableText` that holds the whole code. So SMS autofill, paste, the numeric keyboard, backspace and screen readers work as for one text field. `SDGAOtpFormField` wraps it in a `FormField<String>`. There is no DGA component for it; the look follows the DGA text input. Source: `lib/src/widgets/inputs/sdga_otp_input.dart`.

```dart
const SDGAOtpInput({Key? key,
  int length = 6,                           // number of digits and cells; assert > 0
  TextEditingController? controller,        // text = digits entered so far; clear() empties the cells
  FocusNode? focusNode,
  SDGAInputDecoration decoration = const SDGAInputDecoration(),
  bool? enabled,                            // overrides decoration.enabled
  bool readOnly = false, bool autofocus = false,
  bool obscureText = false, String obscuringCharacter = '•',   // PIN
  TextInputAction? textInputAction = TextInputAction.done,
  Iterable<String>? autofillHints = const [AutofillHints.oneTimeCode],
  ValueChanged<String>? onChanged,
  ValueChanged<String>? onCompleted,        // the user filled the last cell
  ValueChanged<String>? onSubmitted,        // keyboard action button
  String? semanticLabel,                    // default: labelText, else "Verification code" / "رمز التحقق"
  TextAlign textAlign = TextAlign.start})   // lines up label, cells and helper/error; center when the screen centers its content

SDGAOtpFormField({Key? key,                 // not const; extends FormField<String>
  TextEditingController? controller, String? initialValue,   // not both
  int length = 6, FocusNode? focusNode,
  SDGAInputDecoration decoration = const SDGAInputDecoration(),
  bool? enabled, bool readOnly = false, bool autofocus = false,
  bool obscureText = false, String obscuringCharacter = '•',
  TextInputAction? textInputAction = TextInputAction.done,
  Iterable<String>? autofillHints = const [AutofillHints.oneTimeCode],
  ValueChanged<String>? onChanged, ValueChanged<String>? onCompleted,
  ValueChanged<String>? onSubmitted, String? semanticLabel,
  TextAlign textAlign = TextAlign.start,
  FormFieldSetter<String>? onSaved, FormFieldValidator<String>? validator,
  FormFieldErrorBuilder? errorBuilder,     // assert: not together with decoration.errorText
  String? forceErrorText, AutovalidateMode? autovalidateMode,
  String? restorationId})                  // restores the code, like TextFormField

static String SDGAOtpInput.normalize(String text, int length)  // what the field keeps of a text
```

| Param | Notes |
|---|---|
| `length` | 6 by default (SMS codes); 4 for most PINs. Match what the backend sends. |
| `decoration` | `labelText`/`label`, `helperText`/`helper`, `errorText`/`error` (+ `*MaxLines`), `size`, `style` and `enabled` apply. `hintText`, prefixes, suffixes and the counter don't (assert). |
| `onCompleted` | Called once the last cell is filled (typed, pasted or autofilled). Use it to verify the code without a button tap; keep a Verify button too, for users who correct a digit. |
| `obscureText` | Filled cells show `obscuringCharacter`; screen readers don't read the digits. Pass `autofillHints: const []` for a PIN the user makes up. |
| `textAlign` | `start` (default) lines the label, cells and helper/error up at the start, like the other fields of a form; `center` centers all three (the icon and text of the helper move together; custom `label`/`helper`/`error` widgets too), for a screen that centers its content. Not `justify`. |
| `controller` | Text set on it is cleaned up like typed text. Call `clear()` after a wrong code if the user should retype it. |

```dart
// Verification code step: verify on completion, show the error under the cells.
SDGAOtpInput(
  controller: _code,
  autofocus: true,
  textAlign: TextAlign.center, // only if the screen centers its content
  decoration: SDGAInputDecoration(errorText: _codeError, errorMaxLines: 2),
  onChanged: (_) {
    if (_codeError != null) setState(() => _codeError = null); // clear on edit
  },
  onCompleted: (code) {
    if (!_verifying) _verify(code); // not sent twice while it is checked
  },
)
SDGAButton(
  onPressed: _verifying ? null : () {
    if (_code.text.length < 6) {
      setState(() => _codeError = 'أدخل الرمز المكوّن من 6 أرقام');
    } else {
      _verify(_code.text); // sets _verifying while waiting; _codeError = 'الرمز غير صحيح…' when rejected
    }
  },
  child: const Text('تحقق'),
)

// A 4-digit PIN in a form.
SDGAOtpFormField(
  length: 4,
  obscureText: true,
  autofillHints: const [],
  decoration: const SDGAInputDecoration(label: SDGALabel('الرقم السري', required: true)),
  validator: (v) => (v?.length ?? 0) < 4 ? 'أدخل الأرقام الأربعة' : null,
  onSaved: (v) => _pin = v,
)
```

**Gotchas**
- Input: digits only, up to `length`. Eastern Arabic (٠-٩), Persian (۰-۹) and full-width digits become Western digits; everything else is dropped, so pasting "رمزك: ١٢٣٤٥٦" fills `123456`. A paste or autofill that brings a whole code replaces the digits already entered; a shorter one is appended (up to `length`); text with no digit leaves the code as it was.
- Paste: long-press (or right-click) the cells for a Paste menu (shown only when the clipboard has text), or Ctrl/Cmd+V; both paste the same way. The keyboard's own clipboard and "From Messages" suggestions also work.
- The caret always stays after the last digit: the next digit goes into the first empty cell, which shows the focus border and focus line. Tapping a cell doesn't move it; backspace clears from the last digit. A keyboard selection (Shift+arrow keys) collapses to the end; only a select-all (Ctrl/Cmd+A) is kept, shown as focus on every filled cell, and the next digit, a paste or a backspace replaces the whole code.
- While the code is being checked, pass `onPressed: null` to Verify and ignore `onCompleted`, so the code isn't sent twice.
- Direction: the cells are always laid out left to right (a code is read like a number), also in Arabic. The label and the helper/error text follow the reading direction.
- Layout: each cell is a square as high as a text field of the same `size` (40 px large, 32 px medium) with 8 px between cells; the cells shrink to fit a narrow width and grow with the text scale. The widget takes the full available width, so an error appearing never moves or resizes it, and the label, helper and error texts get that whole width however short the code is (one line with an ellipsis unless `helperMaxLines`/`errorMaxLines` is set, like every SDGA input). Don't wrap it in `Center` to center the cells: the field already fills the width, so use `textAlign: TextAlign.center`. Only taps on the cells focus the field. In an unbounded width (a horizontal scroll view, a `Row` child without `Expanded`) it is as wide as its cells or its texts, whichever is wider. It answers intrinsic sizes, so it works as an `AlertDialog`'s `content` and inside `IntrinsicWidth`/`IntrinsicHeight`.
- Semantics: one text field, labeled with `semanticLabel` / `labelText` / "Verification code" and with the hint "6 digits" ("6 أرقام"), from `SDGALocalizations.otpInputLabel` and `otpInputDigitCount`. The cells themselves are hidden from screen readers. An error marks the field invalid and the error text is a live region, as for text fields.
- `SDGAOtpFormField`: its value is the code the cells show, so an `initialValue` (or controller text) like "١٢٣٤٥" with `length: 4` gives `1234` to the validator and `onSaved`. `reset()` restores that initial value and then calls `onChanged`. With a `restorationId`, the code is restored with the app (in a restoration scope). Changes made through its `controller` (such as `clear()`) update the form value. `errorBuilder` and `forceErrorText` work as in `SDGATextFormField` (§5).

**Resend countdown: `SDGAOtpResend`** (since 2.0.0). Put it under the code field: "Resend code in 0:45" ("إعادة إرسال الرمز بعد 0:45"), then a small `SDGALink` "Resend code" ("إعادة إرسال الرمز"). Don't build it with a `Timer`.

```dart
const SDGAOtpResend({Key? key,
  required FutureOr<bool> Function()? onResend, // true: sent, count down again; false: keep the link; null: link disabled
  SDGAOtpResendController? controller,          // not both with duration
  Duration? duration,                           // without a controller; default 60 s, starts when first built
  String? resendLabel,                          // default SDGALocalizations.otpResendLabel
  String Function(String time)? countdownLabel, // gets 'm:ss'; default SDGALocalizations.otpResendCountdown
  TextAlign textAlign = TextAlign.start})       // center under a centered SDGAOtpInput; not justify
static String SDGAOtpResend.formatTime(Duration remaining)   // '0:45', '1:05', Western digits

SDGAOtpResendController({Duration duration = const Duration(seconds: 60), bool start = true})
  Duration get remaining; bool get canResend;
  void restart([Duration? duration]);   // count down again (another duration, e.g. what the server says)
  void stop();                          // resend available now
  // a ChangeNotifier: dispose() it
```

```dart
SDGAOtpInput(controller: _code, textAlign: TextAlign.center, /* … */),
const SizedBox(height: SDGANumbers.spacingXL),
SDGAOtpResend(
  textAlign: TextAlign.center,
  onResend: () async {
    final bool sent = await cubit.sendCode();
    if (!context.mounted) return false;
    showSDGANotificationToast(context: context, toast: /* "تم إرسال رمز جديد" or the error */);
    if (sent) _code.clear();
    return sent;
  },
)
```

- **Countdown:** starts when the widget is first built (the code was just sent), for `duration`; without a controller, a widget built again (the step shown again) starts again. Use a controller (created with the screen state, disposed with it) to restart it from outside, set a wait the server returns (`restart(Duration(seconds: retryAfter))`), or start ready (`start: false`). The time follows the wall clock, so it keeps its pace while the app is in the background.
- **Tap:** calls `onResend`; while a returned future is pending the link is disabled, so the code isn't requested twice. Return `false` (not throw) when the code wasn't sent: the link stays for another try. Say what happened with a toast either way.
- **Screen readers:** the countdown text isn't announced every second (it is read when the user reaches it). When the link becomes available, "You can resend the code now" / "يمكنك الآن إعادة إرسال الرمز" (`SDGALocalizations.otpResendAvailableAnnouncement`) is announced politely; on Android the link is a polite live region instead.
- Texts: `SDGALocalizations.otpResendLabel`, `otpResendCountdown(time)`, `otpResendAvailableAnnouncement` in English and Arabic; override per widget with `resendLabel`/`countdownLabel`, or app-wide in an `SDGALocalizations` subclass.

#### Usage

- Say where the code was sent above the field (a heading and the masked destination, see screen-patterns.md §3), and offer a resend action with a countdown below it (`SDGAOtpResend`).
- Error: say what to do ("الرمز غير صحيح. تحقق منه وحاول مرة أخرى."), clear the error as soon as the user edits the code, and don't clear the digits unless the code expired. After several failures, say how long to wait (DGA wording rules in §17).
- Don't set a short timeout on the screen without warning, and don't move the focus away when the code is complete; let `onCompleted` submit, and keep the Verify button for corrections.
- Accessibility: the field is one control with one label, so give it a visible label or a heading right above it. Keep `AutofillHints.oneTimeCode` for SMS codes (WCAG 2.2 accessible authentication: the user doesn't have to transcribe the code).

## 21. Saudi inputs: national ID, mobile and IBAN

E-mail: `SDGAValidators.email` is here too.

**Validating elsewhere** (in a bloc, with your own messages such as "wrong length" vs "not a mobile number"): pass the message as `forceErrorText` on `SDGASaudiMobileFormField`/`SDGASaudiIbanFormField`. The fields' built-in check runs only when the `Form` (or the field) validates, so outside a `Form`, or without `autovalidateMode`, it stays quiet and doesn't compete with yours.

Since 2.0.0. Formatters, validators and two ready-made form fields for the Saudi values most services ask for. All of them accept Eastern Arabic digits (٠-٩) and give Western digits. Sources: `lib/src/widgets/inputs/sdga_input_formatters.dart`, `sdga_validators.dart`, `sdga_saudi_form_fields.dart`.

```dart
// Formatters
static List<TextInputFormatter> SDGAInputFormatters.digits({int? maxLength})
  // [SDGAWesternDigitsFormatter(), FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(maxLength)?]
const SDGASaudiMobileFormatter()        // "5X XXX XXXX" after a +966 prefix; drops a leading 0 and a pasted +966/00966/966; 9 digits max
static String SDGASaudiMobileFormatter.format(String text)      // '0501234567' -> '50 123 4567' (for controller text)
static String? SDGASaudiMobileFormatter.canonical(String text)  // E.164 '+966501234567', or null when not a valid mobile
static String? SDGASaudiMobileFormatter.local(String text)      // '0501234567', or null when not a valid mobile
static String SDGASaudiMobileFormatter.display(String text)     // since 2.0.2: '+966 50 123 4567' as the field shows it, or text as is; show in SDGALtrText
const SDGASaudiIbanFormatter()          // 'SA03 8000 0000 6080 1016 7519': upper case, groups of 4, SA added to bare digits, 24 chars max
static String SDGASaudiIbanFormatter.format(String text)
static String? SDGASaudiIbanFormatter.canonical(String text)    // 'SA0380000000608010167519', or null when not a valid IBAN
static String? SDGASaudiIbanFormatter.bankCode(String text)     // 'SA03 80…' -> '80' (SAMA bank code), null before 6 characters; not validated

// Validators: FormFieldValidator<String>; call them in build (they read SDGALocalizations from context)
static FormFieldValidator<String> SDGAValidators.nationalId(BuildContext context,
    {SDGASaudiIdType type = SDGASaudiIdType.any, String? errorInvalidText, String? errorRequiredText})
static FormFieldValidator<String> SDGAValidators.saudiMobile(BuildContext context, {String? errorInvalidText, String? errorRequiredText})
static FormFieldValidator<String> SDGAValidators.saudiIban(BuildContext context, {String? errorInvalidText, String? errorRequiredText, bool digitsOnly = false})
static FormFieldValidator<String> SDGAValidators.email(BuildContext context, {String? errorInvalidText, String? errorRequiredText})
static bool SDGAValidators.isNationalId(String value, {SDGASaudiIdType type = SDGASaudiIdType.any})
  // 10 digits, starts with 1 or 2 (type: citizen -> 1 only, resident -> 2 only), Luhn check digit
static bool SDGAValidators.isSaudiMobile(String value)  // 05XXXXXXXX, 5XXXXXXXX, +9665…, 9665…, 009665…, +96605…; spaces, -, () ignored
static bool SDGAValidators.isSaudiIban(String value, {bool digitsOnly = false})    // SA + 2 check digits + 2-digit bank code + 18 characters, ISO 13616 mod-97
static bool SDGAValidators.isEmail(String value)        // local@domain.tld, trimmed; '+' and "'" allowed; Latin only
enum SDGASaudiIdType { any, citizen, resident }

// Form fields: SDGATextFormField subclasses (not const)
SDGASaudiMobileFormField({Key? key, TextEditingController? controller, String? initialValue,
  FocusNode? focusNode, String? forceErrorText, SDGAInputDecoration decoration = const SDGAInputDecoration(),
  TextInputAction? textInputAction, bool autofocus = false, bool readOnly = false,
  ValueChanged<String>? onChanged, GestureTapCallback? onTap, TapRegionCallback? onTapOutside,
  VoidCallback? onEditingComplete, ValueChanged<String>? onFieldSubmitted, ValueChanged<bool>? onFocusChanged,
  FormFieldSetter<String>? onSaved, FormFieldValidator<String>? validator, FormFieldErrorBuilder? errorBuilder,
  bool? enabled, AutovalidateMode? autovalidateMode, String? restorationId,
  EdgeInsets scrollPadding = const EdgeInsets.all(20.0),
  Iterable<String> autofillHints = const [AutofillHints.telephoneNumber],
  String? errorInvalidText, String? errorRequiredText})
SDGASaudiIbanFormField({...the same..., Iterable<String>? autofillHints,
  List<Locale> hintLocales = const [Locale('en')], String? errorInvalidText, String? errorRequiredText,
  bool digitsOnly = false})   // refuse letters in the account number; no extra saudiIban validator needed
```

```dart
// National ID or Iqama
SDGATextFormField(
  keyboardType: TextInputType.number,
  textInputAction: TextInputAction.next,
  inputFormatters: SDGAInputFormatters.digits(maxLength: 10),
  decoration: const SDGAInputDecoration(
    label: SDGALabel('رقم الهوية الوطنية', required: true),
    hintText: '10 أرقام تبدأ بـ 1 أو 2',
  ),
  validator: SDGAValidators.nationalId(context,
      errorRequiredText: 'الرجاء إدخال رقم الهوية الوطنية'),
)

// Mobile: '+966' on the left, '50 123 4567' while typing
SDGASaudiMobileFormField(
  textInputAction: TextInputAction.next,
  decoration: const SDGAInputDecoration(label: SDGALabel('رقم الجوال', required: true)),
  errorRequiredText: 'الرجاء إدخال رقم الجوال',
  onSaved: (v) => _mobile = SDGASaudiMobileFormatter.canonical(v ?? ''),   // '+966501234567'
)

// IBAN
SDGASaudiIbanFormField(
  decoration: const SDGAInputDecoration(label: SDGALabel('رقم الآيبان', required: true)),
  errorRequiredText: 'الرجاء إدخال رقم الآيبان',
  onSaved: (v) => _iban = SDGASaudiIbanFormatter.canonical(v ?? ''),       // 'SA0380000000608010167519'
)
```

| Field | Direction | Keyboard | Decoration added | Default error (en / ar) |
|---|---|---|---|---|
| `SDGASaudiMobileFormField` | LTR, `+966` (`prefixText`) on its left in Arabic too | `phone`, autofill `telephoneNumber` | `prefixText: '+966'` unless the decoration has a `prefix`/`prefixText`; hint `5X XXX XXXX` unless it has a `hintText` | "Enter a valid mobile number, for example 512345678." / "الرجاء إدخال رقم جوال صحيح، مثال: 512345678." |
| `SDGASaudiIbanFormField` | LTR | text, upper case, no autocorrect/suggestions, Latin keyboard (`hintLocales`) | hint `SA00 0000 0000 0000 0000 0000` unless it has a `hintText` | "Enter a valid IBAN: SA followed by 22 digits." / "الرجاء إدخال رقم آيبان صحيح يبدأ بـ SA ويليه 22 رقمًا." |

`SDGAValidators.nationalId` says "Enter a valid ID number: 10 digits starting with 1 or 2." / "الرجاء إدخال رقم هوية صحيح من 10 أرقام يبدأ بـ 1 أو 2."; with `type: SDGASaudiIdType.citizen` "… national ID number: 10 digits starting with 1." / "الرجاء إدخال رقم هوية وطنية صحيح من 10 أرقام يبدأ بـ 1.", with `resident` "Enter a valid Iqama number: 10 digits starting with 2." / "الرجاء إدخال رقم إقامة صحيح من 10 أرقام يبدأ بـ 2.". `saudiMobile` gives the example `0512345678`, while `SDGASaudiMobileFormField`'s own message gives `512345678`: the field shows `+966` before the number, so its example leaves out the 0, and the validator is used on plain fields where users type the 0. Keep the two different. `saudiIban(context, digitsOnly: true)` / `isSaudiIban(v, digitsOnly: true)` refuses letters in the account number, which the IBAN registry allows and the default accepts. On `SDGASaudiIbanFormField` pass `digitsOnly: true` to the field itself rather than adding a `saudiIban` validator, which would check the IBAN twice.

**Stricter than most app checks.** `nationalId` checks the check digit, so a mistyped ID that a "10 digits, starts with 1 or 2" regex let through now fails on the device; `type:` narrows it to citizens or residents. Tell the service's team when you replace their regex. `email` says "Enter a valid email address, for example name@example.com." / "الرجاء إدخال بريد إلكتروني صحيح، مثال: name@example.com.". The messages come from `SDGALocalizations` (`nationalIdErrorText`, `citizenIdErrorText`, `iqamaErrorText`, `saudiMobileErrorText(example)`, `saudiIbanErrorText`, `emailErrorText`); override them there or per call with `errorInvalidText`.

```dart
// A service only citizens can use
validator: SDGAValidators.nationalId(context, type: SDGASaudiIdType.citizen,
    errorRequiredText: 'الرجاء إدخال رقم الهوية الوطنية'),

// Show the bank under the IBAN field as soon as its code is typed
SDGASaudiIbanFormField(
  decoration: SDGAInputDecoration(
    label: const SDGALabel('رقم الآيبان', required: true),
    helperText: _bank == null ? null : 'البنك: ${_bank!.name}',
  ),
  onChanged: (v) => setState(() => _bank = banks.byCode(SDGASaudiIbanFormatter.bankCode(v))), // your own bank list
)
```

**Gotchas**
- **Empty values pass** unless you give `errorRequiredText`: the "missing" message should repeat the field's label ("الرجاء إدخال رقم الجوال", §17), which only the app knows. On the two fields, an empty value without `errorRequiredText` goes to your `validator`.
- On the fields, the built-in check runs first; your `validator` runs only when it passes, for extra rules (a number already registered). For "citizens only" or "Iqama only", use `nationalId(type:)`.
- **Show a saved mobile the way the field showed it**: `SDGALtrText(SDGASaudiMobileFormatter.display(mobile))` (since 2.0.2) in a review step or profile row gives `+966 50 123 4567`, not `0501234567`. It has no bidi marks, so keep it in `SDGALtrText` (or `.isolate` in a sentence): in Arabic the groups would otherwise draw in reverse order. `SDGASaudiIbanFormatter.format` does the same for IBANs.
- **The field's value is the text it shows** (`50 123 4567`, `SA03 8000 …`) in `onChanged`, `onSaved` and the controller, as for any `SDGATextFormField`. Send `canonical(value)` (`+966501234567`), or `SDGASaudiMobileFormatter.local(value)` when the API wants `05XXXXXXXX` (`local(v)?.substring(1)` for the 9 digits alone).
- `initialValue` is formatted for you (`'0501234567'` shows `50 123 4567`). Text you put in a `controller` isn't (formatters only run on typing): `controller.text = SDGASaudiMobileFormatter.format(serverValue)`.
- The mobile field drops a typed leading `0` (users type `05…` out of habit), so `+966` is never followed by `0`. A tenth digit is refused rather than pushing one out. `isSaudiMobile` accepts the `0` kept after the country code (`+966 050 123 4567`), as the formatter reads it. Every second digit (`50`-`59`) is accepted on purpose: some apps refuse `52`, but a number refused by mistake blocks the user while an unassigned one fails at the OTP anyway.
- The IBAN field adds `SA` when the user types or pastes the digits alone, and a paste such as `IBAN: SA03 8000 …` (with its label, dashes or bidi marks) keeps only the IBAN. The cursor stays after the character typed, also in the middle of the text. The account part (the last 18 characters) also takes letters, as the IBAN registry allows; Saudi banks use digits, and the checksum rejects typos.
- Backspace right after a space between groups deletes the digit before it, so the key is never swallowed.
- Tests: `find.byType(SDGATextFormField)` matches the exact type only, so it doesn't find the two Saudi fields; use `find.byType(SDGASaudiMobileFormField)` or `find.byWidgetPredicate((w) => w is SDGATextFormField)`. Their inner `SDGATextField` is found as usual.
- `SDGAValidators.is…` are plain checks for values that don't come from a field (a deep link, a server response); they ignore spaces and accept Eastern Arabic digits.
- A Saudi value in a plain field needs `SDGAInputFormatters.digits(…)` rather than `FilteringTextInputFormatter.digitsOnly` alone: `digitsOnly` drops the ٠-٩ an Arabic keyboard types, so the field looks dead.
- Numbers that arrive as text (`"1,234.50"`, `"١٬٢٣٤٫٥"`, `"⃁ 3,000"`): `SDGANumberFormat.tryParse` ([actions-and-display.md](actions-and-display.md#numbers-and-percentages-sdganumberformat-since-200)). For a field the user types an amount in, use `SDGANumberInput.amount` (§19): it groups as they type and clamps to `min`/`max` when the field loses focus, not on each key (a clamp on each key makes "15" impossible to type when `min` is 2).
- To show a mobile number or IBAN inside Arabic text, use `SDGALtrText` (on its own), `SDGALtrText.span(...)` (in a `Text.rich`) or `SDGALtrText.isolate(...)` (in a string, e.g. `Text('أُرسل الرمز إلى ${SDGALtrText.isolate(phone)}')`), or an `SDGADescriptionItem` ([actions-and-display.md §29](actions-and-display.md#29-sdgadescriptionlist-and-sdgadescriptionitem)).
