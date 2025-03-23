## 0.0.8
* Added `customSuffixIcon` property in `SDGADropdownInput`
* Some style enhancements

## 0.0.7
* Added core widgets: `SDGAAlertDialog` (modal alerts), `SDGATextFormField` (form input), `SDGADivider` and `SDGAVerticalDivider` (separators)
* Enhanced `SDGATextField` with `onFocusChanged` callback and `initialValue` property
* Added `SDGAFile.advanced` constructor for dynamic file state management with provider support
* Added file handling properties to `SDGAFileInput`: `fileWrapperBuilder`, `onFilePressed`, `onReuploadFile`
* Added file control options `canDelete` and `showReuploadButton` to `SDGAFile`
* Fixed `SDGAStepper` scroll behavior when currentIndex changes with non-null selectedIndex
* Fixed positioning issues in `SDGAMenu`

## 0.0.6
> Note: This release has breaking changes.


* **Breaking**: Changed label type from String to Widget in `SDGAToggleableLayout`, `SDGACheckbox`, `SDGARadio`, `SDGASwitch`. Added `labelText` for simple text labels
* Added comprehensive code documentation

## 0.0.5
* Added dialog widgets: `SDGADialog`, `SDGASimpleDialog`, and `showSDGAModal` utility
* Added navigation widgets: `SDGAAppBar`, `SDGANavigationBar`, `SDGAScaffold`
* Added RTL (Right-to-Left) support for `SDGAStepper`

## 0.0.4
* Added builder constructor for efficient long list handling in `SDGADropdownInput`
* Added filtering capability to `SDGADropdownInput`
* Improved menu widget scroll and web compatibility

## 0.0.3
* Added `SDGADropdownInput` and `SDGAInputDropdownAffix` widgets
* Renamed `SDGAInputAffix.custom` to `SDGAInputAffix`
* Renamed `SDGAInputAffix.text` to `SDGAInputTextAffix`
* Added automatic highlighting of selected item in `SDGADrawer` when opened

## 0.0.2
* Improved pub.dev score optimizations.

## 0.0.1
* Initial release of the `sdga_design_system` package.
