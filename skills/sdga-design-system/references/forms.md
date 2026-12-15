# Forms reference (sdga_design_system)

Covers text inputs, dropdowns, autocomplete, file upload, rating, checkbox/radio/switch and list tiles.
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
7. [SDGADropdownInput and SDGADropdownItem](#7-sdgadropdowninput)
8. [SDGAAutocomplete](#8-sdgaautocomplete)
9. [SDGAFileInput, SDGAFile and SDGAFileState](#9-sdgafileinput)
10. [SDGARatingBar](#10-sdgaratingbar)
11. [SDGACheckbox](#11-sdgacheckbox)
12. [SDGARadio](#12-sdgaradio)
13. [SDGASwitch](#13-sdgaswitch)
14. [SDGAToggleableLayout](#14-sdgatoggleablelayout)
15. [List tiles: SDGAListTile, SDGACheckboxListTile, SDGARadioListTile, SDGASwitchListTile](#15-list-tiles)
16. [SDGAInputDecorator (advanced)](#16-sdgainputdecorator-advanced)
17. [Recipe: a validated form](#17-recipe-a-validated-form)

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
})
SDGAInputDecoration copyWith({...same params...})
```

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
- `SDGAInputHelper` draws an info icon followed by the text. It turns red when `error` is true, or when it is inside an error decoration.
- The example app uses `SDGALabel('Label', required: true, semiBold: true, size: SDGALabelSize.large)`.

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
- For multi-line input, set `maxLines: 4` and do not use `prefixIcon`/`suffixIcon`. The example app hides affixes in multi-line mode.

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

## 6. Affixes

Use these as `decoration.prefix` or `decoration.suffix`. They render as attached boxes with corners rounded on the side next to the field edge, and they flip for RTL. In the decoration, `prefixText: 'SAR'` creates an `SDGAInputTextAffix` for you.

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
  suffix: const SDGAInputTextAffix('SAR', style: SDGAInputAffixStyle.subtle),
))
```

**Gotchas**
- `SDGAInputDropdownAffix` is **controlled only**. It shows `selectedItem`, so you must `setState` inside `onSelected`.
- Keyboard: with the menu open, Up/Down move a highlight (skipping titles, dividers and disabled items, wrapping), Enter selects and Escape closes; the text field keeps focus.
- It is disabled when every item is disabled or when the field is disabled.
- Its menu width follows the size of the field container.
- Item values must be unique (assert). Only real items are compared, so any number of `groupTitle`/`divider` entries is fine.

## 7. SDGADropdownInput

Use it to pick one or more values from a known list, with optional type-to-filter search. It is **not a FormField**; wrap it in `FormField<T>` to use it with `Form` validation (see §17).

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
- Uncontrolled: pass `initialSelection` or `initialSelections`. The example app uses this together with `onSelected: (v) => _selection = v`.
- Controlled: pass `value` or `values`, and `setState` in the callback.

**Gotchas**
- The dropdown becomes **controlled the first time it gets a non-null `value`** (or `values`) and stays controlled for the life of its `State`. After that, setting `value: null` (or pressing the clear button) empties the field. Until the first non-null value, `value: null` behaves as uncontrolled, so a parent that ignores the very first selection still sees it displayed.
- If `items` is null or empty, or every item is disabled, the dropdown renders as **disabled**.
- Item values must be unique (assert). `groupTitle` and `divider` entries are not compared, so use as many as you need.
- `onFilter` must return a subset of `items`, at most `items.length` long. Item keys are allocated per index.
- `readOnly: true` keeps the field focusable but never opens the menu (tap or keyboard) and never changes the value; the searchable variant's text field is read-only too.
- Selecting in multiselect leaves the menu open and keeps values in the same order as `items`.
- Unlike the text-field decoration, the label, helper and error are **direct parameters** here.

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
  String browseText = "Browse Files", SDGAFile<T>? file,
  void Function(SDGAFile<T>)? onFilePressed, onRemoveFile, onReuploadFile,
  void Function()? onBrowseFile,
  Widget Function(BuildContext, SDGAFile<T>, WidgetBuilder)? fileWrapperBuilder})
const SDGAFileInput<T>.multiple({...same, Widget? icon, required List<SDGAFile<T>>? files})

const SDGAFile<T>({required T file, required String filename, String? errorMessage,
  bool isUploading = false, bool canDelete = true, bool showReuploadButton = true})
const SDGAFile<T>.advanced({required T file, required String filename,
  required SDGAFileState Function(BuildContext) getFileState})   // compute state from context or a provider
const SDGAFileState({String? errorMessage, bool isUploading = false, bool canDelete = true,
  bool showReuploadButton = true})
```

```dart
SDGAFileInput<String>.multiple(
  label: const Text('Upload files'),
  helperText: const Text('Max 2MB: .jpg, .png, .pdf'),
  onBrowseFile: _pick,                                        // null => disabled look
  onRemoveFile: (f) => setState(() => _files.remove(f)),
  files: _files,   // e.g. SDGAFile(file: path, filename: 'id.pdf', isUploading: true)
)
```

**Gotchas**
- Setting `onBrowseFile: null` greys the whole control.
- `.single` swaps the Browse button for the file row once `file` is non-null.
- When a file has an error and `onReuploadFile` is set (and `showReuploadButton` is true), the re-upload button **replaces** the remove button.
- Status icon: a spinner while `isUploading`, a red icon when there is an `errorMessage`, a green check otherwise.
- `label` and `helperText` are **widgets**, not strings.

## 10. SDGARatingBar

Use it to show or collect a 0–5 star rating.

```dart
const SDGARatingBar({Key? key, SDGAWidgetSize size = SDGAWidgetSize.large,  // 32/40/48 px stars
  bool useBrandColors = false, bool allowFractions = true,
  ValueChanged<double>? onChanged,          // null => read-only display
  required double value,                    // assert 0..5
  ValueChanged<bool>? onFocusChange, FocusNode? focusNode, bool autofocus = false})
```

```dart
SDGARatingBar(value: _rating, onChanged: (r) => setState(() => _rating = r))
```

**Gotchas**
- It is controlled: rebuild with the new `value`.
- With `allowFractions`, taps snap to 0.5 steps. The arrow keys and the accessibility increase/decrease actions go no lower than 0.5. Arrow direction follows RTL.
- It uses tap and horizontal-drag recognisers: tapping or sliding across the stars rates, and a vertical page scroll that starts on the stars does not.
- Swapping `focusNode` between a node and null at runtime is safe.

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

- `SDGATextFormField` is the only form field type in this area.
- Wrap the dropdown and the checkbox in `FormField<T>` and pass `state.errorText` into their own error slots:
  - Dropdown: `errorText`.
  - Checkbox: `alertMessage`.
- Call `didChange` from their callbacks.

```dart
class SignupForm extends StatefulWidget {
  const SignupForm({super.key});
  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  String? _city;
  bool _agree = false;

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
      // send _name.text, _city, _agree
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
          FormField<String>(
            initialValue: _city,
            validator: (v) => v == null ? 'Select a city' : null,
            onSaved: (v) => _city = v,
            builder: (state) => SDGADropdownInput<String>(
              label: const SDGALabel('City', required: true, size: SDGALabelSize.large),
              hintText: 'Select',
              helperText: 'Where you currently live',
              errorText: state.errorText,          // replaces helperText while invalid
              items: _cities,
              initialSelection: state.value,       // uncontrolled; see the gotcha in §7
              onSelected: state.didChange,
            ),
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          FormField<bool>(
            initialValue: _agree,
            validator: (v) => v == true ? null : 'You must accept the terms',
            onSaved: (v) => _agree = v ?? false,
            builder: (state) => SDGACheckbox.layout(
              value: state.value ?? false,
              labelText: 'I accept the terms and conditions',
              helperText: 'Read the terms before continuing',
              alertMessage: state.errorText,       // wraps when long
              alertType: SDGAAlertType.error,
              onChanged: (v) => state.didChange(v),
            ),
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
- `FormState.reset()` resets the `FormField` values, but the uncontrolled dropdown (`initialSelection`) keeps its internal selection. To reset it visually, drive it controlled (`value: state.value`; it clears once it has had a non-null value) or give it a new `Key`.
- For a server-side error on a text field, pass `forceErrorText:` to `SDGATextFormField`. For the dropdown, pass your own `errorText`.
- To mark a field as required, use `SDGALabel(required: true)`. This only draws the red `*`; you still need a validator.
