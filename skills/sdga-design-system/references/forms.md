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
15. [List tiles: SDGAListTile, SDGACheckboxListTile, SDGARadioListTile, SDGASwitchListTile](#15-list-tiles)
16. [SDGAInputDecorator (advanced)](#16-sdgainputdecorator-advanced)
17. [Recipe: a validated form](#17-recipe-a-validated-form)
18. [SDGASlider and SDGARangeSlider](#18-sdgaslider-and-sdgarangeslider)
19. [SDGANumberInput and SDGANumberFormField](#19-sdganumberinput-and-sdganumberformfield)
20. [SDGAOtpInput and SDGAOtpFormField](#20-sdgaotpinput-and-sdgaotpformfield)

---

## 1. Setup and shared rules

- **Theme:** apply the theme with `ThemeData.from(...).applySDGATheme()` on both `theme` and `darkTheme`. If you skip this, `SDGAColorScheme.of(context)` throws a FlutterError in debug.
- **Material ancestor:** text fields and toggleables call `debugCheckHasMaterial`, so they need a `Material` ancestor (a `Scaffold` is enough). `SDGATextField` also needs `MaterialLocalizations`.
- **Labels:** pass the label in the decoration, either as `label: SDGALabel('Name', required: true)` or as `labelText:`. Do not put a separate `Text` above the field.
- **Errors:** `errorText` (or `error`) turns on the red border and the error colours, and it replaces the helper text. In forms, let `validator` supply it.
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
- `prefixIcon`/`suffixIcon` turn grey when the field is disabled and keep their normal colour in error. Each gets its own semantics node.
- `maintainHintSize`/`maintainLabelSize` only matter when the field is sized by its content (e.g. inside `IntrinsicWidth`) or has a long/multi-line hint. The defaults keep the existing layout.
- A custom `error:` widget takes precedence over a validator message or a `maxLength` overflow (no assert). In forms, `errorText` via `validator` is still simpler.

## 3. SDGALabel and SDGAInputHelper

```dart
const SDGALabel(String text, {Key? key, SDGALabelSize size = SDGALabelSize.medium,
  bool required = false, bool semiBold = false, bool? disabled})
enum SDGALabelSize { medium, large }   // medium = textSmall, large = textMedium

const SDGAInputHelper(String text, {Key? key, bool? error})
```

- `SDGALabel` adds a red `* ` prefix when `required: true`. Inside a decoration it picks up the disabled colour automatically, so leave `disabled` null.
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
- Filled styles map to `SDGAInputDecorationStyle`: Default → `filledDefault`, Lighter → `filledLighter`, Darker → `filledDarker`. Pick one per screen and keep it; don't restyle the field's shape, radius, colours or spacing (checklist #34).
- Errors go in `errorText` (via `validator` in forms) as text that says how to fix the input, not only a red border. The DGA "success feedback" icon is not exposed by the package.
- Required states (Default, Hovered, Pressed, Focused, Read-only, Disabled) are built in. Don't remove the focus border; keyboard users need it.
- Set `keyboardType` (`emailAddress`, `phone`, `number`) and `autofillHints` so the right keyboard opens.
- **Digits from an Arabic keyboard:** a number pad set to Arabic types ٠-٩, which `FilteringTextInputFormatter.digitsOnly` (or a `[0-9]` filter) silently drops. Put `const SDGAWesternDigitsFormatter()` first in `inputFormatters`: it converts Eastern Arabic, Persian and full-width digits to 0-9 (and `٫` to `.`) as they are typed or pasted and keeps everything else, e.g. `inputFormatters: [const SDGAWesternDigitsFormatter(), FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)]` for a national ID. `SDGANumberInput`, `SDGAOtpInput` and `SDGAFilterSection.textRange` already convert digits themselves. Fields must be reachable with Tab and Shift+Tab; use `textInputAction: TextInputAction.next` to move through a form.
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
- `errorBuilder` replaces the validator's error widget (it goes into `decoration.error`). The field keeps its red border and error colours, an `SDGAInputHelper` you return turns red by itself, and the error is still announced. It asserts if combined with `decoration.errorText`.

```dart
SDGATextFormField(
  decoration: const SDGAInputDecoration(
    label: SDGALabel('Email', required: true),
    hintText: 'name@example.com',
    helperText: 'We will send the confirmation here',
  ),
  keyboardType: TextInputType.emailAddress,
  autovalidateMode: AutovalidateMode.onUserInteraction,
  validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
  onSaved: (v) => _email = v,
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

Use these as `decoration.prefix` or `decoration.suffix`. They render as attached boxes with corners rounded on the side next to the field edge, and they flip for RTL. Their padding, text and icon size follow `SDGAInputDecoration.size` (§2). In the decoration, `prefixText: 'https://'` creates an `SDGAInputTextAffix` for you. For an amount field, show the Riyal sign as the affix on its left: `SDGAInputAffix(child: Text(SDGARiyal.symbol))` as the `suffix` in Arabic and the `prefix` in English ([actions-and-display.md §28](actions-and-display.md#28-sdgaamount-and-the-riyal-sign)).

```dart
enum SDGAInputAffixStyle { solid, subtle }   // solid = neutral background, subtle = transparent

const SDGAInputAffix({Key? key, required Widget child, bool padded = true, bool center = true,
  SDGAInputAffixStyle style = SDGAInputAffixStyle.solid})
const SDGAInputTextAffix(String text, {Key? key, SDGAInputAffixStyle style = SDGAInputAffixStyle.solid})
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

**Gotchas**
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
- Use `helperText` for guidance and `errorText` for a failed selection, written as text ("الرجاء اختيار المدينة"), never colour alone.
- Required states (Default, Hovered, Pressed, Focused, Read-only, Disabled) are built in: `readOnly: true` for a value that can be seen but not changed, `enabled: false` when the field does not apply (checklist #13).
- Only the list items are yours to change; keep the field's shape, radius, colours and spacing (checklist #13). Group long lists with `SDGADropdownItem.groupTitle`/`.divider`, and add `onFilter` (plus `useBuilder: true`) when the list is long enough to need search.
- Keyboard and screen-reader behaviour (Up/Down, Enter, Escape, focus on the current selection, items announced with selected state) is built in; don't wrap the field in your own focus or key handlers.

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
  bool canDelete = true, bool showReuploadButton = true})
const SDGAFile<T>.advanced({required T file, required String filename,
  required SDGAFileState Function(BuildContext) getFileState})   // compute state from context or a provider
const SDGAFileState({String? errorMessage, bool isUploading = false, double? uploadProgress,
  bool canDelete = true, bool showReuploadButton = true})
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
- Setting `onBrowseFile: null` greys the whole control.
- `.single` swaps the Browse button for the file row once `file` is non-null.
- When a file has an error and `onReuploadFile` is set (and `showReuploadButton` is true), the re-upload button **replaces** the remove button, except while the file `isUploading` (then the cancel X shows).
- While a file `isUploading`, its X calls `onCancelUpload`, or `onRemoveFile` when that is null. With `onCancelUpload` set, the X shows on uploading files even without `onRemoveFile`; `canDelete: false` still hides it. Set `onCancelUpload` to actually stop the upload (cancel the request), not just drop the row.
- Status icon: a spinner while `isUploading`, a red icon when there is an `errorMessage`, a green check otherwise.
- `uploadProgress` adds an `SDGAProgressBar` under the file name: the value and a percentage while `isUploading`, then a full green bar (or red with `errorMessage`) once the upload ends. Set it back to `null` to drop the bar after the upload. Without it, an uploading file shows only the spinner (the DGA default). Screen readers hear the value labelled with the file name.
- The remove, cancel-upload and upload-again buttons have tooltips that double as their accessible labels; override them with the `*Tooltip` parameters.
- `label` and `helperText` are **widgets**, not strings.
- `errorText` (or a custom `error` widget, not both) is for the input as a whole (a missing required file, too many files). It shows below the input in the `SDGAInputHelper` error style and turns `.multiple`'s dashed border red. A problem with one file goes in that file's `errorMessage`.

**SDGAFileInputFormField** (`lib/src/widgets/inputs/sdga_file_input_form_field.dart`) wraps the input in a `FormField<List<SDGAFile<T>>>` and keeps the files itself:

```dart
SDGAFileInputFormField<T>.single({Key? key, SDGAFile<T>? initialValue, required Widget label,
  Widget? helperText, String? browseText,
  FutureOr<SDGAFile<T>?> Function()? pickFile,          // run your picker; null result = cancelled
  /* + the shared parameters below */})
SDGAFileInputFormField<T>.multiple({Key? key, List<SDGAFile<T>>? initialValue, required Widget label,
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
- "Upload again" works out of the box: when `onReuploadFile` is null, the reupload button of a failed file (`errorMessage` set, not uploading, `showReuploadButton: true`) opens `pickFile`/`pickFiles`, and the picked file replaces the failed one at the same position (`.multiple` puts all picked files there), then `onChanged` runs, so start the upload where you start it for the browse button. A cancelled pick keeps the failed file. Pass `onReuploadFile` only to handle it yourself (e.g. retry the same file's upload); then the field opens no picker and changes nothing.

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
- It uses tap and horizontal-drag recognisers: tapping or sliding across the stars rates, and a vertical page scroll that starts on the stars does not.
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
- `readonly: true` shows the value in a muted control style but keeps the normal label colour. It has no tap action; semantics report it as enabled and read-only, not disabled. The same applies to `SDGARadio`.

**SDGACheckboxFormField** (`lib/src/widgets/toggleables/sdga_checkbox_form_field.dart`) is a `FormField<bool>` around `SDGACheckbox.layout`, for a checkbox that must be validated, such as accepting the terms. The validator's error is shown as the checkbox's `alertMessage` (error type).

```dart
SDGACheckboxFormField({Key? key, bool? initialValue = false,   // null only with tristate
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

**SDGACheckboxGroupFormField** (`lib/src/widgets/toggleables/sdga_checkbox_group_form_field.dart`) is a `FormField<Set<T>>` for a multiple-choice question ("select all that apply"): it builds one `SDGACheckbox.layout` per option, with one error for the whole group below them (the same alert row as `SDGARadioGroupFormField`, lined up with the labels).

```dart
SDGACheckboxGroupFormField<T>({Key? key,   // not const; extends FormField<Set<T>>
  required List<SDGACheckboxGroupOption<T>> options,   // values must be unique
  Set<T>? initialValue,                  // null is the same as {}
  ValueChanged<Set<T>>? onChanged,       // after the field's value changes
  Widget? label, String? labelText,      // the group's label, shown above (only one)
  String? semanticLabel,                 // the group's announced name; defaults to labelText or SDGALabel.text
  String? helperText,                    // help for the whole group, below the label, read as its hint
  bool readonly = false, SDGAToggleableStyle style = SDGAToggleableStyle.brand,
  SDGACheckBoxSize size = SDGACheckBoxSize.medium, bool disableRipple = false,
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
  /* deprecated since 1.2.0: T? groupValue, ValueChanged<T?>? onChanged */})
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
- **Deprecated since 1.2.0:** `SDGARadio.groupValue`/`onChanged`, and `SDGARadioListTile.groupValue`/`onChanged`/`checked`. They still work without a group, but don't use them in new code. When a `RadioGroup<T>` ancestor exists, `SDGARadio` ignores them; `SDGARadioListTile` uses `RadioGroup.groupValue ?? groupValue` and calls both callbacks.
- The group's `T` must match the radio's `T` exactly (`RadioGroup<Gender>` + `SDGARadio<Gender>`), or the radio doesn't find the group and renders disabled.
- `enabled: false` disables one option. `enabled: true` without a group, `groupRegistry` or `onChanged` asserts. `readonly: true` is never interactive.
- `groupRegistry` takes the place of a `RadioGroup` ancestor, for custom group logic (a `RadioGroupRegistry<T>`).
- The group's `onChanged` is not called when the radio is already selected, unless `toggleable: true`; then a second tap calls it with `null`.
- The radio is a fixed 32px. It has no `semanticLabel` parameter.

**SDGARadioGroupFormField** (`lib/src/widgets/toggleables/sdga_radio_group_form_field.dart`) is a `FormField<T>` that puts `child` in a `RadioGroup<T>` holding the field's value, so the radios join `Form` validation. The validator's error is shown once for the group, below `child`, in the same alert style as `SDGARadio.layout`'s `alertMessage`.

```dart
SDGARadioGroupFormField<T>({Key? key, required Widget child, T? initialValue,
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

For a plain list of options, `SDGARadioGroupFormField.options` builds the radios for you: one `SDGARadio<T>.layout` per `SDGARadioGroupOption<T>` (`value`, `label`/`labelText`, `helperText`, `enabled = true`; one of `label`/`labelText` required). It takes the same parameters as the default constructor minus `child`, plus `bool readonly = false`, `SDGAToggleableStyle style = SDGAToggleableStyle.brand` and `bool toggleable = false` for every radio. Option values must be unique (asserted).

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
- Don't add your own `RadioGroup` inside `child`; the radios take no `groupValue`/`onChanged`.
- Give the group its question in `label`/`labelText`, not in an `SDGALabel` above the field: the field's label names the group for screen readers and lines up with the radios. Each radio keeps its own label and helper text (`SDGARadio.layout(labelText:, helperText:)`).
- `enabled: false` disables every `SDGARadio` and `SDGARadioListTile` in `child` (greyed out, not focusable, announced as disabled), whatever their own `enabled`. To disable only some options, set their own `enabled: false`.
- The default `errorPadding` lines the message up with `SDGARadio.layout` labels. Under `SDGARadioListTile`s, use `EdgeInsets.symmetric(horizontal: SDGANumbers.spacingMD, vertical: SDGANumbers.spacingXS)`.

#### DGA usage

DGA "Radio" (checklist #22).
- Use radios when the user must pick exactly one option and should see all options at once. For several selections use checkboxes; for a long list use `SDGADropdownInput`.
- Don't preselect an option by default: start the `RadioGroup` with `groupValue: null` unless there is a safe, expected default.
- Contextual states: Selected / Unselected come from `RadioGroup.groupValue`. Interactive states: Default, Hovered and Focused are built in; Read-only → `readonly: true`; Disabled → `enabled: false` (checklist #22).
- Label every option with `.layout(labelText: ...)`, since the radio has no `semanticLabel`. Use `helperText` for an option that needs explanation and `alertMessage` for a problem with the choice.
- Give the group a visible label above it (for example `SDGALabel('الجنس', required: true)`) so users know what the options answer.
- Keyboard behaviour (one Tab stop for the group, arrow keys to move the selection) comes from `RadioGroup`; don't add focus nodes per option to change it.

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
  required Set<WidgetState> states})   // disabled -> grey label, focused -> border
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
  /* deprecated since 1.2.0: T? groupValue, ValueChanged<T?>? onChanged, bool get checked */})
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

**Gotchas**
- `onChanged: null` disables a checkbox or switch tile and greys the text and icons. For a radio tile use `enabled: false`; for a plain `SDGAListTile`, use `enabled:`.
- `title`, `subtitle` and `leading` take **widgets**.
- Tiles merge their semantics (`MergeSemantics`). The inner control is excluded from focus, so the tile is the only focus stop. An `SDGAListTile` with `onTap`/`onLongPress` is announced as a button; the checkbox, radio and switch tiles pass `internalAddSemanticForOnTap: false` because they already announce their control. Set it to false yourself only when the merged child already describes the role.
- The minimum row height is 44.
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

All of them extend `FormField` and take `initialValue`, `validator`, `onSaved`, `errorBuilder`, `forceErrorText`, `enabled`, `autovalidateMode` and `restorationId` like Flutter's `FormField`, and `FormState.reset()` puts `initialValue` back on screen. The exception is `SDGADatePickerFormField`: it takes `initialDate` instead of `initialValue` and has no `restorationId`. When the date lives in a cubit or bloc, pass it as `value:` instead of `initialDate` (not both) rather than calling `didChange` after the frame: the field follows `value` when it changes (compared with `==`, null included), without calling `onChanged` or counting as a user interaction, keeps a picked date until `value` changes again, and `reset()` returns to the current `value`. Its value may be outside `firstDate`–`lastDate` (an old record is shown and validated as is; the picker then opens on the closest date it accepts). `readOnly: true` shows the value like a read-only text field: focusable and read by screen readers (not as a button), still validated and saved, never opens the picker. Both `value` and `readOnly` are on `SDGADatePickerFormField.hijri` too, and `SDGADropdownFormField` (`value`) and `SDGAMultiselectDropdownFormField` (`value` list) follow a parent the same way (§7).

**Invalid without a message.** A validator that returns an empty string (`''`) marks the field invalid (`FormState.validate()` is false, the field shows its error state: a red border on inputs and the file input, the helper text hidden) but shows **no message and leaves no space for one**. Use it when the message is shown elsewhere: a file row that already shows its own `errorMessage`, a group of fields with one message under the last, a summary above the form. Don't use `errorBuilder: (_, _) => const SizedBox.shrink()` for this. An `errorBuilder` still gets the empty string, so it decides what to show.

For anything else (a slider, a rating bar, a custom layout of checkboxes), wrap it in `FormField<T>`, pass `state.errorText` into its error slot and call `state.didChange` from its callback.

`SDGAInputDatePickerFormField` (a typed date) follows Flutter's `InputDatePickerFormField` instead: `initialDate`, `onDateSaved`, `errorFormatText`, `errorInvalidText`.

`FormState.validate()` shows every error but doesn't scroll. On a long form, bring the first invalid field into view: `validateGranularly()` validates like `validate()` and returns the failing fields in the order they were first built (top to bottom in a `SingleChildScrollView` column; a lazy `ListView` only knows the fields it has built).

```dart
final Set<FormFieldState<Object?>> invalid = _formKey.currentState!.validateGranularly();
if (invalid.isNotEmpty) {
  Scrollable.ensureVisible(invalid.first.context, alignment: 0.1, duration: const Duration(milliseconds: 300));
  return;
}
```

```dart
// Delivery is an enum with a `label` getter; _pickFiles runs your file picker and
// returns the picked files as List<SDGAFile<String>>? (null when cancelled).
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
    if (_formKey.currentState!.validate()) {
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
- Keyboard: `SDGASlider` uses `Slider`'s own focus and arrow-key handling (`focusNode`, `autofocus`). Flutter's `RangeSlider` doesn't handle arrow keys, so `SDGARangeSlider` adds them: each thumb is its own Tab stop, the arrows move the focused thumb by one division (or 5% / 10% on Apple platforms when continuous), and the thumbs stop where they meet. `SDGARangeSlider` has no `focusNode` or `autofocus`. Home, End, Page Up and Page Down are not handled by either.
- The focus ring (2 px, black token) and hover halo appear in keyboard/mouse highlight mode only, not after touch.
- Every shape is custom, so the slider looks the same under Material 2, Material 3 and `year2023: false`. Theme `SliderThemeData` overrides from the app are replaced by the package's.
- No parameter needs a Flutter newer than the package minimum (3.41).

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

Use it for an exact number the user types or nudges up and down: a quantity, a number of guests, an age, a count of dependants. It is an `SDGATextField` with a + button as the prefix and a - button as the suffix. Both follow the reading direction, so in Arabic the + button is on the right. `SDGANumberFormField` wraps it in a `FormField<num>`, the way `SDGATextFormField` wraps `SDGATextField` (its source is derived from Flutter's `TextFormField`). Source: `lib/src/widgets/inputs/sdga_number_input.dart` and `sdga_number_form_field.dart`.

```dart
const SDGANumberInput({Key? key,
  num? value,                               // null => empty field
  ValueChanged<num?>? onChanged,            // null value => field is empty
  ValueChanged<num?>? onSubmitted,          // called with the clamped value
  num? min, num? max,                       // null => unbounded; assert min <= max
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
  String? decreaseButtonLabel})             // default "Decrease" / "إنقاص"

SDGANumberFormField({Key? key,              // not const; extends FormField<num>
  num? initialValue, ValueChanged<num?>? onChanged, ValueChanged<num?>? onSubmitted,
  num? min, num? max, num step = 1, int decimalPlaces = 0,
  SDGAInputDecoration decoration = const SDGAInputDecoration(),
  bool? enabled, bool readOnly = false, FocusNode? focusNode, bool autofocus = false,
  TextInputAction? textInputAction, TextAlign textAlign = TextAlign.start,
  bool showButtons = true, SDGAInputAffixStyle? buttonStyle,
  String? increaseButtonLabel, String? decreaseButtonLabel,
  FormFieldSetter<num>? onSaved, FormFieldValidator<num>? validator,
  FormFieldErrorBuilder? errorBuilder,     // assert: not together with decoration.errorText
  String? forceErrorText,
  AutovalidateMode? autovalidateMode,      // null -> AutovalidateMode.disabled
  String? restorationId})

enum SDGAInputAffixStyle { solid, subtle }
```

| Param | Notes |
|---|---|
| `value` / `onChanged` | The field keeps its own value, starting from `value`, and reports every change. When the parent passes a different `value`, the field shows it and replaces what was typed. So it works with a parent that stores the value and without one. |
| `min` / `max` | The buttons and arrow keys never step past them, and the button that would is disabled. A typed number is reported as typed (it can be out of range) and is clamped when the field loses focus or is submitted; `onChanged` fires again if clamping changed it. A minus sign can only be typed when `min` is null or negative. |
| `step` | What one button press or arrow key adds or subtracts. From an empty field, a step starts at 0 and is clamped into `min`..`max`. |
| `decimalPlaces` | 0 accepts whole numbers and reports `int`s. A positive value accepts up to that many digits after the separator, reports `double`s rounded to that many places, and pads the text to exactly that many places on blur (`2.5` → `2.50`). |
| `decoration` | Label, hint, helper and error as for any input (§2). It must not have `prefix`, `prefixText`, `suffix` or `suffixText` while `showButtons` is true (assert); the buttons take those places. |
| `readOnly` | Focusable and selectable, but typing, the buttons and the arrow keys do nothing. The buttons keep their normal look, as in DGA. |
| `showButtons` | `false` hides both buttons; the arrow keys still step. |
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

// An amount with two decimals, stepping by 0.25
SDGANumberInput(value: _hours, min: 0, step: 0.25, decimalPlaces: 2,
  decoration: const SDGAInputDecoration(labelText: 'عدد الساعات'),
  onChanged: (v) => setState(() => _hours = v))
```

**Gotchas**
- Values are `num?`: an `int` when `decimalPlaces` is 0, a `double` otherwise. Convert with `.toInt()` / `.toDouble()` where you need one type. Null means the field is empty, so a required field needs a validator.
- Input filtering: the field shows a numeric keyboard (`TextInputType.numberWithOptions`, signed when negatives are allowed, decimal when `decimalPlaces > 0`) and rejects anything that isn't a number: letters, a second separator, extra decimals, a minus sign when `min >= 0`, or a number too long to parse. Eastern Arabic (٠-٩), Persian (۰-۹) and full-width digits are accepted and shown as Western digits; the Arabic decimal separator `٫` (and `,` used as a decimal comma) becomes `.`; bidi marks and spaces are dropped. Don't rely on exact handling of pasted thousands separators. The field always displays Western digits.
- The validator sees the number as typed, before clamping, so it can explain the bounds ("من ١ إلى ٨"). After blur the value is clamped, so an out-of-range error clears itself on the next validation. A lone `-` becomes empty on blur.
- Hold to repeat: a long press on a button repeats its step every 100 ms until release or until it hits `min`/`max`. The long press wins over the text field's own long press, so it doesn't select the text.
- Keyboard: while the field has focus, Up and Down step the value (also through the bounds rule). The buttons are not in the Tab order and tapping one doesn't move the focus, like a native spin button. Enter submits and clamps.
- Semantics: the text field's node gets `onIncrease` / `onDecrease` (with the next and previous values), so screen readers can adjust it like a slider (swipe up/down on Android). Each button is labelled ("Increase" / "Decrease", or "زيادة" / "إنقاص" when the app locale is Arabic); pass `increaseButtonLabel` / `decreaseButtonLabel` to be specific ("زيادة عدد المرافقين").
- Layout: at `SDGAInputSize.large` (the default) the field is 40 px high with 56×40 px buttons and 24 px icons; at `medium` it is 32 px high with 44×32 px buttons and 20 px icons. Like any text field it needs a bounded width and a `Material` ancestor (§1).
- `SDGANumberFormField.reset()` restores `initialValue` and then calls `onChanged`, as `SDGATextFormField` does. Without a `Form`, use a `GlobalKey<FormFieldState<num>>`.
- `errorBuilder` and `forceErrorText` work as in `SDGATextFormField` (§5). A custom `decoration.error` wins over the validator's text.

#### DGA usage

DGA "Number Input".
- Use it when the user needs an exact number in a small or bounded range and adjusting by a fixed step helps (quantity, number of guests, years of experience). For an approximate value where the position matters (a distance radius, a price range), use `SDGASlider` / `SDGARangeSlider` (§18). For numbers that are really identifiers (national ID, phone, IBAN), use `SDGATextField` / `SDGATextFormField` with `keyboardType: TextInputType.number`; +/- steps make no sense there. For a verification code or a PIN, use `SDGAOtpInput` / `SDGAOtpFormField` (§20). For a large unbounded amount, a plain text field with a currency suffix (§6) is often clearer.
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
- Semantics: one text field, labelled with `semanticLabel` / `labelText` / "Verification code" and with the hint "6 digits" ("6 أرقام"), from `SDGALocalizations.otpInputLabel` and `otpInputDigitCount`. The cells themselves are hidden from screen readers. An error marks the field invalid and the error text is a live region, as for text fields.
- `SDGAOtpFormField`: its value is the code the cells show, so an `initialValue` (or controller text) like "١٢٣٤٥" with `length: 4` gives `1234` to the validator and `onSaved`. `reset()` restores that initial value and then calls `onChanged`. With a `restorationId`, the code is restored with the app (in a restoration scope). Changes made through its `controller` (such as `clear()`) update the form value. `errorBuilder` and `forceErrorText` work as in `SDGATextFormField` (§5).

#### Usage

- Say where the code was sent above the field (a heading and the masked destination, see screen-patterns.md §3), and offer a resend action with a countdown below it.
- Error: say what to do ("الرمز غير صحيح. تحقق منه وحاول مرة أخرى."), clear the error as soon as the user edits the code, and don't clear the digits unless the code expired. After several failures, say how long to wait (DGA wording rules in §17).
- Don't set a short timeout on the screen without warning, and don't move the focus away when the code is complete; let `onCompleted` submit, and keep the Verify button for corrections.
- Accessibility: the field is one control with one label, so give it a visible label or a heading right above it. Keep `AutofillHints.oneTimeCode` for SMS codes (WCAG 2.2 accessible authentication: the user doesn't have to transcribe the code).
