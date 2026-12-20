// Derived from material_ui 1.14.0: `CalendarDatePicker`, `_MonthPicker` and `_DayPicker`
// (lib/src/calendar_date_picker.dart).

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/src/src.dart';
import 'package:sdga_design_system/src/widgets/date_pickers/calendar_day_format.dart';
import 'package:sdga_icons/sdga_icons.dart';

const Duration _monthScrollDuration = Duration(milliseconds: 200);

const double _dayPickerRowHeight = 48.0;

const int _maxDayPickerRowCount = 6; // A 31 day month that starts on Saturday.
// One extra row for the day-of-week header.
const double _maxDayPickerHeight =
    _dayPickerRowHeight * (_maxDayPickerRowCount + 1);

const double _monthPickerHorizontalPaddingPortrait = SDGANumbers.spacingXL;
const double _monthPickerHorizontalPaddingOther = SDGANumbers.spacingMD;

const double _subHeaderHeight = 40.0;
const double _monthNavButtonsWidth = 80.0;

// 3.0 is the maximum scale factor on mobile phones. As of 07/30/24, iOS goes up
// to a max of 3.0 text scale factor, and Android goes up to 2.0. This is the
// default used for non-range date pickers. This default is changed to a lower
// value at different parts of the date pickers depending on content, and device
// orientation.
const double _kMaxTextScaleFactor = 3.0;

const double _kModeToggleButtonMaxScaleFactor = 2.0;

// The max scale factor of the day picker grid. This affects the size of the
// individual days in calendar view. Due to them filling a majority of the modal,
// which covers most of the screen, there's a limit in how large they can grow.
// There is also less room vertically in landscape orientation.
const double _kDayPickerGridPortraitMaxScaleFactor = 2.0;
const double _kDayPickerGridLandscapeMaxScaleFactor = 1.5;

// 14 is a common font size used to compute the effective text scale.
const double _fontSizeToScale = 14.0;

/// The signature of a function that builds a widget for a day in an
/// [SDGACalendarDatePicker].
///
/// The [details] contain the date, its current [WidgetState]s, and the default
/// widget built by the date picker.
///
/// The date picker's semantics, focus, and tap handling are applied to the
/// widget returned by this function, and it is drawn on top of the day's
/// SDGA background and border.
typedef SDGACalendarDatePickerDayBuilder = Widget Function(
  BuildContext context,
  SDGACalendarDatePickerDayDetails details,
);

/// Details for building a day in a [SDGACalendarDatePickerDayBuilder].
final class SDGACalendarDatePickerDayDetails {
  const SDGACalendarDatePickerDayDetails._({
    required this.day,
    required this.states,
    required this.child,
  });

  /// The date represented by the widget.
  ///
  /// For a picker made with [SDGACalendarDatePicker.hijri] this is a
  /// [HijriDateTime].
  final DateTime day;

  /// An unmodifiable snapshot of the current states of the day, such as
  /// [WidgetState.disabled], [WidgetState.selected], or [WidgetState.hovered].
  final Set<WidgetState> states;

  /// The default widget built by the date picker: the day number.
  final Widget child;
}

/// The signature of a function that builds a weekday header in an
/// [SDGACalendarDatePicker].
///
/// The [details] contain the weekday and the default localized weekday header
/// built by the date picker.
typedef SDGACalendarDatePickerWeekdayBuilder = Widget Function(
  BuildContext context,
  SDGACalendarDatePickerWeekdayDetails details,
);

/// Details for building a weekday header in a
/// [SDGACalendarDatePickerWeekdayBuilder].
final class SDGACalendarDatePickerWeekdayDetails {
  const SDGACalendarDatePickerWeekdayDetails._({
    required this.weekday,
    required this.child,
  });

  /// The weekday, using the same numbering as [DateTime.weekday], from
  /// [DateTime.monday] through [DateTime.sunday].
  final int weekday;

  /// The default localized weekday header built by the date picker.
  final Widget child;
}

/// An SDGA calendar date picker widget following the SDGA design system.
///
/// The [SDGACalendarDatePicker] displays a calendar grid for selecting dates.
/// Days are arranged in a rectangular grid with one column for each day of the
/// week. Navigation controls allow changing the displayed month and year.
///
/// ## Features
///
/// * **Calendar view**: Select a specific day from a visual calendar grid
/// * **Year selection**: Toggle between day/month view and year selection view
/// * **Month navigation**: Previous/next month buttons to browse through months
/// * **Disabled dates**: Visual indication of dates outside the valid range
/// * **Selectable day predicate**: Custom logic to disable specific days
/// * **Hijri calendar support**: Use Islamic calendar via [SDGACalendarDatePicker.hijri]
/// * **SDGA styling**: Fully integrated with SDGA colors, typography, and interactions
///
/// ## Examples
///
/// Basic Gregorian calendar picker:
///
/// ```dart
/// SDGACalendarDatePicker(
///   initialDate: DateTime(2024, 1, 15),
///   firstDate: DateTime(2024, 1, 1),
///   lastDate: DateTime(2024, 12, 31),
///   onDateChanged: (DateTime newDate) {
///     setState(() => selectedDate = newDate);
///   },
/// )
/// ```
///
/// Hijri calendar picker with Arabic numerals:
///
/// ```dart
/// SDGACalendarDatePicker.hijri(
///   // HijriDateTime(...) takes Gregorian components; use fromHijri for
///   // Hijri ones.
///   initialDate: HijriDateTime.fromHijri(1445, 6, 10),
///   firstDate: HijriDateTime.fromHijri(1445, 1, 1),
///   lastDate: HijriDateTime.fromHijri(1446, 12, 29),
///   useArabicNumerals: true,
///   onDateChanged: (HijriDateTime newDate) {
///     setState(() => selectedHijriDate = newDate);
///   },
/// )
/// ```
///
/// With custom selectable days:
///
/// ```dart
/// SDGACalendarDatePicker(
///   initialDate: DateTime.now(),
///   firstDate: DateTime(2024, 1, 1),
///   lastDate: DateTime(2024, 12, 31),
///   selectableDayPredicate: (DateTime day) {
///     // Only allow Mondays and Fridays
///     return day.weekday == DateTime.monday || day.weekday == DateTime.friday;
///   },
///   onDateChanged: (DateTime newDate) {},
/// )
/// ```
///
/// ## Calendar Systems
///
/// By default, this widget uses the Gregorian calendar. To use the Hijri
/// (Islamic) calendar instead, use the [SDGACalendarDatePicker.hijri] factory
/// constructor and pass [HijriDateTime] instances.
///
/// ## Integration with Dialogs
///
/// Typically used within [showSDGADatePicker] to display in a dialog with
/// optional text input for direct date entry.
///
/// See also:
///
///  * [showSDGADatePicker], which shows a dialog containing this picker.
///  * [SDGACupertinoDatePicker], for iOS-style date/time selection.
///  * [HijriDateTime], for working with Islamic calendar dates.
///  * [HijriCalendarDelegate], for Hijri calendar calculations.
///
class SDGACalendarDatePicker extends StatefulWidget {
  /// Creates an SDGA calendar date picker widget.
  ///
  /// Use the [SDGACalendarDatePicker.hijri] factory to create a picker that uses
  /// the Hijri (Islamic) calendar instead of Gregorian.
  SDGACalendarDatePicker({
    super.key,
    required DateTime? initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
    DateTime? currentDate,
    required this.onDateChanged,
    this.onDisplayedMonthChanged,
    this.initialCalendarMode = DatePickerMode.day,
    this.selectableDayPredicate,
    this.dayBuilder,
    this.weekdayBuilder,
    this.calendarDelegate = const SDGAGregorianCalendarDelegate(),
  }) : initialDate = initialDate == null
           ? null
           : calendarDelegate.dateOnly(initialDate),
       firstDate = calendarDelegate.dateOnly(firstDate),
       lastDate = calendarDelegate.dateOnly(lastDate),
       currentDate = calendarDelegate.dateOnly(
         currentDate ?? calendarDelegate.now(),
       ) {
    assert(
      !this.lastDate.isBefore(this.firstDate),
      'lastDate ${this.lastDate} must be on or after firstDate ${this.firstDate}.',
    );
    assert(
      this.initialDate == null || !this.initialDate!.isBefore(this.firstDate),
      'initialDate ${this.initialDate} must be on or after firstDate ${this.firstDate}.',
    );
    assert(
      this.initialDate == null || !this.initialDate!.isAfter(this.lastDate),
      'initialDate ${this.initialDate} must be on or before lastDate ${this.lastDate}.',
    );
    assert(
      selectableDayPredicate == null ||
          this.initialDate == null ||
          selectableDayPredicate!(this.initialDate!),
      'Provided initialDate ${this.initialDate} must satisfy provided selectableDayPredicate.',
    );
  }

  /// Creates a Hijri calendar date picker.
  ///
  /// This factory creates a calendar picker using the Hijri (Islamic) calendar
  /// system instead of Gregorian. All date parameters should be [HijriDateTime]
  /// instances. The [useArabicNumerals] parameter controls numeral display.
  ///
  /// The [locale] (such as `'ar'` or `'en'`) sets the language of the month
  /// and weekday names. When it is null, the app's current locale is used.
  ///
  /// Hijri dates from 1343 to 1500 AH (1924–2077) follow the Umm al-Qura
  /// table; a [firstDate] or [lastDate] outside it works, but the dates out
  /// there use the arithmetic Islamic calendar and can be a day or two off
  /// the official ones.
  factory SDGACalendarDatePicker.hijri({
    Key? key,
    required HijriDateTime? initialDate,
    required HijriDateTime firstDate,
    required HijriDateTime lastDate,
    HijriDateTime? currentDate,
    required ValueChanged<HijriDateTime> onDateChanged,
    ValueChanged<HijriDateTime>? onDisplayedMonthChanged,
    DatePickerMode initialCalendarMode = DatePickerMode.day,
    SelectableDayPredicate? selectableDayPredicate,
    SDGACalendarDatePickerDayBuilder? dayBuilder,
    SDGACalendarDatePickerWeekdayBuilder? weekdayBuilder,
    bool useArabicNumerals = false,
    String? locale,
  }) {
    return SDGACalendarDatePicker(
      key: key,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: currentDate,
      selectableDayPredicate: selectableDayPredicate,
      dayBuilder: dayBuilder,
      weekdayBuilder: weekdayBuilder,
      initialCalendarMode: initialCalendarMode,
      onDateChanged: (date) => onDateChanged(HijriDateTime.fromDatetime(date)),
      onDisplayedMonthChanged: onDisplayedMonthChanged != null
          ? (date) => onDisplayedMonthChanged(HijriDateTime.fromDatetime(date))
          : null,
      calendarDelegate: locale == null
          ? _AppLocaleHijriCalendarDelegate(
              useArabicNumerals: useArabicNumerals,
            )
          : HijriCalendarDelegate(
              locale: locale,
              useArabicNumerals: useArabicNumerals,
            ),
    );
  }

  /// The initially selected date to display.
  ///
  /// When null, displays the [currentDate]'s month instead. The selected day
  /// will be highlighted in the calendar grid.
  ///
  /// **Note:** Changing this after the initial build has no effect, as with
  /// Flutter's [CalendarDatePicker]. To update the selection, create a new
  /// picker instance by changing its [key]: for example
  /// `key: ValueKey(branchId)` starts a fresh picker, at the new
  /// [initialDate], whenever another branch is chosen.
  final DateTime? initialDate;

  /// The earliest selectable date.
  ///
  /// The user cannot select a date before this, though they can scroll to view
  /// earlier months. Must be on or before [lastDate].
  final DateTime firstDate;

  /// The latest selectable date.
  ///
  /// The user cannot select a date after this, though they can scroll to view
  /// later months. Must be on or after [firstDate].
  final DateTime lastDate;

  /// The current date (today).
  ///
  /// This date is highlighted with a visual indicator in the day grid to help
  /// the user orient themselves. Defaults to [DateTime.now] if not specified.
  final DateTime currentDate;

  /// Called when the user selects a date in the picker.
  ///
  /// The callback receives the complete selected [DateTime] with time set to
  /// 00:00:00 on the selected day.
  final ValueChanged<DateTime> onDateChanged;

  /// Called when the user navigates to a different month or year.
  ///
  /// Useful for tracking which month is currently displayed or updating related
  /// UI elements. Called with the first day of the newly displayed month.
  ///
  /// Defaults to null (no callback).
  final ValueChanged<DateTime>? onDisplayedMonthChanged;

  /// The initial mode for displaying the calendar.
  ///
  /// [DatePickerMode.day] shows the day grid (default), while
  /// [DatePickerMode.year] shows the year selection view.
  ///
  /// **Note:** Changing this after the initial build has no effect.
  final DatePickerMode initialCalendarMode;

  /// Optional predicate to control which individual days are selectable.
  ///
  /// Return true if a day should be selectable, false to disable it. Disabled
  /// days appear grayed out but can still be scrolled to. Only dates between
  /// [firstDate] and [lastDate] can be selected regardless of this predicate.
  ///
  /// If both this and [initialDate] are provided, this must return true for
  /// the [initialDate].
  ///
  /// Defaults to null (all dates within range are selectable).
  final SelectableDayPredicate? selectableDayPredicate;

  /// {@template sdga.calendar_date_picker.dayBuilder}
  /// An optional builder for the individual days in the calendar's day grid,
  /// for example to mark days that have events.
  ///
  /// The builder is only used when the picker is displaying the day selection
  /// interface. The SDGA background and border of the day stay as they are;
  /// the builder replaces what is drawn inside them.
  /// {@endtemplate}
  final SDGACalendarDatePickerDayBuilder? dayBuilder;

  /// {@template sdga.calendar_date_picker.weekdayBuilder}
  /// An optional builder for the weekday headers in the calendar's day grid.
  ///
  /// The builder is only used when the picker is displaying the day selection
  /// interface.
  /// {@endtemplate}
  final SDGACalendarDatePickerWeekdayBuilder? weekdayBuilder;

  /// The calendar system to use for date calculations and display.
  ///
  /// Determines how dates are formatted and calculated.
  /// [SDGAGregorianCalendarDelegate] (the default) is the Gregorian calendar
  /// with Western digits whatever the locale; pass
  /// `SDGAGregorianCalendarDelegate(useArabicNumerals: true)` for Eastern
  /// Arabic digits. Flutter's own `GregorianCalendarDelegate()` is replaced
  /// by the default. Use [HijriCalendarDelegate] for the Hijri (Islamic)
  /// calendar.
  final CalendarDelegate<DateTime> calendarDelegate;

  @override
  State<SDGACalendarDatePicker> createState() => _SDGACalendarDatePickerState();
}

/// A [HijriCalendarDelegate] whose language is taken from the app's locale
/// by [_SDGACalendarDatePickerState].
class _AppLocaleHijriCalendarDelegate extends HijriCalendarDelegate {
  const _AppLocaleHijriCalendarDelegate({super.useArabicNumerals});
}

class _SDGACalendarDatePickerState extends State<SDGACalendarDatePicker> {
  bool _announcedInitialDate = false;
  String _announcementText = '';
  late DatePickerMode _mode;
  late DateTime _currentDisplayedMonthDate;
  DateTime? _selectedDate;
  final GlobalKey _monthPickerKey = GlobalKey();
  final GlobalKey _yearPickerKey = GlobalKey();
  late MaterialLocalizations _localizations;
  late TextDirection _textDirection;
  CalendarDelegate<DateTime>? _localizedHijriDelegate;

  /// [SDGACalendarDatePicker.calendarDelegate], with the app's language
  /// filled in when a [SDGACalendarDatePicker.hijri] picker has no `locale`.
  CalendarDelegate<DateTime> get _calendarDelegate {
    final CalendarDelegate<DateTime> delegate =
        SDGAGregorianCalendarDelegate.resolve(widget.calendarDelegate);
    if (delegate is! _AppLocaleHijriCalendarDelegate) return delegate;
    final String locale =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    final CalendarDelegate<DateTime>? cached = _localizedHijriDelegate;
    if (cached is HijriCalendarDelegate &&
        cached.locale == locale &&
        cached.useArabicNumerals == delegate.useArabicNumerals) {
      return cached;
    }
    return _localizedHijriDelegate = HijriCalendarDelegate(
      locale: locale,
      useArabicNumerals: delegate.useArabicNumerals,
    );
  }

  @override
  void initState() {
    super.initState();
    _mode = widget.initialCalendarMode;
    final DateTime currentDisplayedDate =
        widget.initialDate ?? widget.currentDate;
    _currentDisplayedMonthDate = widget.calendarDelegate.getMonth(
      currentDisplayedDate.year,
      currentDisplayedDate.month,
    );
    if (widget.initialDate != null) {
      _selectedDate = widget.initialDate;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    assert(debugCheckHasMaterial(context));
    assert(debugCheckHasMaterialLocalizations(context));
    assert(debugCheckHasDirectionality(context));
    _localizations = MaterialLocalizations.of(context);
    _textDirection = Directionality.of(context);
    if (!_announcedInitialDate && widget.initialDate != null) {
      assert(_selectedDate != null);
      _announcedInitialDate = true;
      final bool isToday = _calendarDelegate.isSameDay(
        widget.currentDate,
        _selectedDate,
      );
      final String semanticLabelSuffix = isToday
          ? ', ${_localizations.currentDateLabel}'
          : '';
      _announce(
        '${_calendarDelegate.formatFullDate(_selectedDate!, _localizations)}$semanticLabelSuffix',
      );
    }
  }

  // Auxiliary method for handling the difference between platforms
  void _announce(String message) {
    if (MediaQuery.maybeSupportsAnnounceOf(context) ?? false) {
      SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      ).catchError(_reportAnnouncementError);
    } else {
      // If SemanticsService.sendAnnouncement is not supported,
      // we use live region to achieve the announcement effect instead.
      _announcementText = message;
    }
  }

  void _vibrate() {
    switch (Theme.of(context).platform) {
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        HapticFeedback.vibrate();
        break;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        break;
    }
  }

  void _handleModeChanged(DatePickerMode mode) {
    _vibrate();
    setState(() {
      _mode = mode;
      final selected = _selectedDate;
      if (selected != null) {
        final String message;
        switch (mode) {
          case DatePickerMode.day:
            message = _calendarDelegate.formatMonthYear(
              selected,
              _localizations,
            );
            break;
          case DatePickerMode.year:
            message = _calendarDelegate.formatYear(
              selected.year,
              _localizations,
            );
            break;
        }
        _announce(message);
      }
    });
  }

  void _handleMonthChanged(DateTime date) {
    setState(() {
      if (_currentDisplayedMonthDate.year != date.year ||
          _currentDisplayedMonthDate.month != date.month) {
        _currentDisplayedMonthDate = _calendarDelegate.getMonth(
          date.year,
          date.month,
        );
        widget.onDisplayedMonthChanged?.call(_currentDisplayedMonthDate);
      }
    });
  }

  void _handleYearChanged(DateTime value) {
    _vibrate();

    final int daysInMonth = _calendarDelegate.getDaysInMonth(
      value.year,
      value.month,
    );
    final int preferredDay = math.min(_selectedDate?.day ?? 1, daysInMonth);
    value = _calendarDelegate.getDay(value.year, value.month, preferredDay);

    if (value.isBefore(widget.firstDate)) {
      value = widget.firstDate;
    } else if (value.isAfter(widget.lastDate)) {
      value = widget.lastDate;
    }

    setState(() {
      _mode = DatePickerMode.day;
      _handleMonthChanged(value);

      if (_isSelectable(value)) {
        _selectedDate = value;
        widget.onDateChanged(_selectedDate!);
      }
    });
  }

  void _handleDayChanged(DateTime value) {
    _vibrate();
    setState(() {
      _selectedDate = value;
      widget.onDateChanged(_selectedDate!);
      switch (Theme.of(context).platform) {
        case TargetPlatform.linux:
        case TargetPlatform.macOS:
        case TargetPlatform.windows:
          final bool isToday = _calendarDelegate.isSameDay(
            widget.currentDate,
            _selectedDate,
          );
          final String semanticLabelSuffix = isToday
              ? ', ${_localizations.currentDateLabel}'
              : '';
          SemanticsService.sendAnnouncement(
            View.of(context),
            '${_localizations.selectedDateLabel} ${_calendarDelegate.formatFullDate(_selectedDate!, _localizations)}$semanticLabelSuffix',
            _textDirection,
          ).catchError(_reportAnnouncementError);
          break;
        case TargetPlatform.android:
        case TargetPlatform.iOS:
        case TargetPlatform.fuchsia:
          break;
      }
    });
  }

  bool _isSelectable(DateTime date) {
    return widget.selectableDayPredicate?.call(date) ?? true;
  }

  Widget _buildPicker() {
    switch (_mode) {
      case DatePickerMode.day:
        return _MonthPicker(
          key: _monthPickerKey,
          calendarDelegate: _calendarDelegate,
          initialMonth: _currentDisplayedMonthDate,
          currentDate: widget.currentDate,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          selectedDate: _selectedDate,
          onChanged: _handleDayChanged,
          onDisplayedMonthChanged: _handleMonthChanged,
          selectableDayPredicate: widget.selectableDayPredicate,
          dayBuilder: widget.dayBuilder,
          weekdayBuilder: widget.weekdayBuilder,
        );
      case DatePickerMode.year:
        return Padding(
          padding: const EdgeInsets.only(top: _subHeaderHeight),
          child: SDGAYearPicker(
            key: _yearPickerKey,
            calendarDelegate: _calendarDelegate,
            currentDate: widget.currentDate,
            firstDate: widget.firstDate,
            lastDate: widget.lastDate,
            selectedDate: _currentDisplayedMonthDate,
            onChanged: _handleYearChanged,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasMaterial(context));
    assert(debugCheckHasMaterialLocalizations(context));
    assert(debugCheckHasDirectionality(context));
    final double textScaleFactor =
        MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: _kMaxTextScaleFactor)
            .scale(_fontSizeToScale) /
        _fontSizeToScale;

    // Scale the height of the picker area up with larger text. The size of the
    // picker has room for larger text, up until a scale factor of 1.3. After
    // after which, we increase the height to add room for content to continue
    // to scale the text size.
    final double scaledMaxDayPickerHeight = textScaleFactor > 1.3
        ? _maxDayPickerHeight +
              ((_maxDayPickerRowCount + 1) * ((textScaleFactor - 1) * 8))
        : _maxDayPickerHeight;
    final Widget picker = SizedBox(
      height: _subHeaderHeight + scaledMaxDayPickerHeight,
      child: _buildPicker(),
    );
    return Stack(
      children: <Widget>[
        if (MediaQuery.maybeSupportsAnnounceOf(context) ?? false)
          picker
        else
          Semantics(
            container: true,
            liveRegion: true,
            accessibilityFocusBlockType: AccessibilityFocusBlockType.blockNode,
            label: _announcementText,
            child: picker,
          ),
        // Put the mode toggle button on top so that it won't be covered up by the _MonthPicker
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: _kModeToggleButtonMaxScaleFactor,
          child: _DatePickerModeToggleButton(
            mode: _mode,
            title: _calendarDelegate.formatMonthYear(
              _currentDisplayedMonthDate,
              _localizations,
            ),
            onTitlePressed: () => _handleModeChanged(
              _mode == DatePickerMode.day
                  ? DatePickerMode.year
                  : DatePickerMode.day,
            ),
          ),
        ),
      ],
    );
  }
}

/// A button that used to toggle the [DatePickerMode] for a date picker.
///
/// This appears above the calendar grid and allows the user to toggle the
/// [DatePickerMode] to display either the calendar view or the year list.
class _DatePickerModeToggleButton extends StatefulWidget {
  const _DatePickerModeToggleButton({
    required this.mode,
    required this.title,
    required this.onTitlePressed,
  });

  /// The current display of the calendar picker.
  final DatePickerMode mode;

  /// The text that displays the current month/year being viewed.
  final String title;

  /// The callback when the title is pressed.
  final VoidCallback onTitlePressed;

  @override
  _DatePickerModeToggleButtonState createState() =>
      _DatePickerModeToggleButtonState();
}

class _DatePickerModeToggleButtonState
    extends State<_DatePickerModeToggleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      value: widget.mode == DatePickerMode.year ? 0.5 : 0,
      upperBound: 0.5,
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(_DatePickerModeToggleButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode == widget.mode) {
      return;
    }

    if (widget.mode == DatePickerMode.year) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final Color transparent = colors.backgrounds.white.withAlpha(0);

    return SizedBox(
      height: _subHeaderHeight,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: SDGANumbers.spacingXL,
          end: SDGANumbers.spacingXL,
        ),
        child: Row(
          children: <Widget>[
            Flexible(
              child: Semantics(
                label: MaterialLocalizations.of(context)
                    .selectYearSemanticsLabel,
                expanded: widget.mode == DatePickerMode.year,
                button: true,
                container: true,
                child: SizedBox(
                  height: _subHeaderHeight,
                  child: SDGAAction(
                    onTap: widget.onTitlePressed,
                    backgroundColor: WidgetStateProperty.resolveWith(
                      (states) => SDGAUtils.resolveWidgetState(
                        states,
                        fallback: transparent,
                        disabled: transparent,
                        focused: transparent,
                        pressed: colors.buttons.backgroundNeutralPressed,
                        selected: colors.buttons.backgroundNeutralSelected,
                        hovered: colors.buttons.backgroundNeutralHovered,
                      ),
                    ),
                    border: WidgetStateProperty.resolveWith(
                      (states) => SDGAUtils.resolveWidgetState(
                        states,
                        fallback: null,
                        focused: Border.all(
                          color: colors.borders.black,
                          width: 2,
                        ),
                      ),
                    ),
                    textColor: WidgetStateProperty.resolveWith(
                      (states) => SDGAUtils.resolveWidgetState(
                        states,
                        fallback: colors.texts.defaultColor,
                        disabled: colors.globals.textDefaultDisabled,
                      ),
                    ),
                    borderRadius: const BorderRadius.all(
                      Radius.circular(SDGANumbers.radiusSmall),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SDGANumbers.spacingXL,
                      ),
                      child: Row(
                        spacing: SDGANumbers.spacingMD,
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              widget.title,
                              overflow: TextOverflow.ellipsis,
                              style: SDGATextStyles.textMediumRegular,
                            ),
                          ),
                          RotationTransition(
                            turns: _controller,
                            child: const Icon(
                              SDGAIconsStroke.arrowDown01,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.mode == DatePickerMode.day)
              // Give space for the prev/next month buttons that are underneath this row
              const SizedBox(width: _monthNavButtonsWidth),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _MonthPicker extends StatefulWidget {
  /// Creates a month picker.
  _MonthPicker({
    super.key,
    required this.initialMonth,
    required this.currentDate,
    required this.firstDate,
    required this.lastDate,
    required this.selectedDate,
    required this.onChanged,
    required this.onDisplayedMonthChanged,
    required this.calendarDelegate,
    this.selectableDayPredicate,
    this.dayBuilder,
    this.weekdayBuilder,
  }) : assert(!firstDate.isAfter(lastDate)),
       assert(selectedDate == null || !selectedDate.isBefore(firstDate)),
       assert(selectedDate == null || !selectedDate.isAfter(lastDate));

  /// The initial month to display.
  ///
  /// Subsequently changing this has no effect. To change the selected month,
  /// change the [key] to create a new instance of the [_MonthPicker], and
  /// provide that widget the new [initialMonth]. This will reset the widget's
  /// interactive state.
  final DateTime initialMonth;

  /// The current date.
  ///
  /// This date is subtly highlighted in the picker.
  final DateTime currentDate;

  /// The earliest date the user is permitted to pick.
  ///
  /// This date must be on or before the [lastDate].
  final DateTime firstDate;

  /// The latest date the user is permitted to pick.
  ///
  /// This date must be on or after the [firstDate].
  final DateTime lastDate;

  /// The currently selected date.
  ///
  /// This date is highlighted in the picker.
  final DateTime? selectedDate;

  /// Called when the user picks a day.
  final ValueChanged<DateTime> onChanged;

  /// Called when the user navigates to a new month.
  final ValueChanged<DateTime> onDisplayedMonthChanged;

  /// Optional user supplied predicate function to customize selectable days.
  final SelectableDayPredicate? selectableDayPredicate;

  /// An optional builder for the individual days in the calendar's day grid.
  final SDGACalendarDatePickerDayBuilder? dayBuilder;

  /// An optional builder for the weekday headers in the calendar's day grid.
  final SDGACalendarDatePickerWeekdayBuilder? weekdayBuilder;

  /// {@macro material_ui.calendar_date_picker.calendarDelegate}
  final CalendarDelegate<DateTime> calendarDelegate;

  @override
  _MonthPickerState createState() => _MonthPickerState();
}

class _MonthPickerState extends State<_MonthPicker> {
  final GlobalKey _pageViewKey = GlobalKey();
  String _announcementText = '';
  late DateTime _currentMonth;
  late PageController _pageController;
  late MaterialLocalizations _localizations;
  Map<ShortcutActivator, Intent>? _shortcutMap;
  Map<Type, Action<Intent>>? _actionMap;
  late FocusNode _dayGridFocus;
  DateTime? _focusedDay;

  @override
  void initState() {
    super.initState();
    _currentMonth = widget.initialMonth;
    _pageController = PageController(
      initialPage: widget.calendarDelegate.monthDelta(
        widget.firstDate,
        _currentMonth,
      ),
    );
    _shortcutMap = const <ShortcutActivator, Intent>{
      SingleActivator(LogicalKeyboardKey.arrowLeft): DirectionalFocusIntent(
        TraversalDirection.left,
      ),
      SingleActivator(LogicalKeyboardKey.arrowRight): DirectionalFocusIntent(
        TraversalDirection.right,
      ),
      SingleActivator(LogicalKeyboardKey.arrowDown): DirectionalFocusIntent(
        TraversalDirection.down,
      ),
      SingleActivator(LogicalKeyboardKey.arrowUp): DirectionalFocusIntent(
        TraversalDirection.up,
      ),
    };
    _actionMap = <Type, Action<Intent>>{
      NextFocusIntent: CallbackAction<NextFocusIntent>(
        onInvoke: _handleGridNextFocus,
      ),
      PreviousFocusIntent: CallbackAction<PreviousFocusIntent>(
        onInvoke: _handleGridPreviousFocus,
      ),
      DirectionalFocusIntent: CallbackAction<DirectionalFocusIntent>(
        onInvoke: _handleDirectionFocus,
      ),
    };
    _dayGridFocus = FocusNode(debugLabel: 'Day Grid');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _localizations = MaterialLocalizations.of(context);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _dayGridFocus.dispose();
    super.dispose();
  }

  void _handleDateSelected(DateTime selectedDate) {
    _focusedDay = selectedDate;
    widget.onChanged(selectedDate);
  }

  // Auxiliary method for handling the difference between platforms
  void _announce(String message) {
    if (MediaQuery.maybeSupportsAnnounceOf(context) ?? false) {
      SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      ).catchError(_reportAnnouncementError);
    } else {
      // If SemanticsService.sendAnnouncement is not supported,
      // we use live region to achieve the announcement effect instead.
      _announcementText = message;
    }
  }

  void _handleMonthPageChanged(int monthPage) {
    setState(() {
      final DateTime monthDate = widget.calendarDelegate.addMonthsToMonthDate(
        widget.firstDate,
        monthPage,
      );
      if (!widget.calendarDelegate.isSameMonth(_currentMonth, monthDate)) {
        _currentMonth = widget.calendarDelegate.getMonth(
          monthDate.year,
          monthDate.month,
        );
        widget.onDisplayedMonthChanged(_currentMonth);
        if (_focusedDay != null &&
            !widget.calendarDelegate.isSameMonth(_focusedDay, _currentMonth)) {
          // We have navigated to a new month with the grid focused, but the
          // focused day is not in this month. Choose a new one trying to keep
          // the same day of the month.
          _focusedDay = _focusableDayForMonth(_currentMonth, _focusedDay!.day);
        }
        _announce(
          widget.calendarDelegate.formatMonthYear(
            _currentMonth,
            _localizations,
          ),
        );
      }
    });
  }

  /// Returns a focusable date for the given month.
  ///
  /// If the preferredDay is available in the month it will be returned,
  /// otherwise the first selectable day in the month will be returned. If
  /// no dates are selectable in the month, then it will return null.
  DateTime? _focusableDayForMonth(DateTime month, int preferredDay) {
    final int daysInMonth = widget.calendarDelegate.getDaysInMonth(
      month.year,
      month.month,
    );

    // Can we use the preferred day in this month?
    if (preferredDay <= daysInMonth) {
      final DateTime newFocus = widget.calendarDelegate.getDay(
        month.year,
        month.month,
        preferredDay,
      );
      if (_isSelectable(newFocus)) {
        return newFocus;
      }
    }

    // Start at the 1st and take the first selectable date.
    for (int day = 1; day <= daysInMonth; day++) {
      final DateTime newFocus = widget.calendarDelegate.getDay(
        month.year,
        month.month,
        day,
      );
      if (_isSelectable(newFocus)) {
        return newFocus;
      }
    }
    return null;
  }

  /// Navigate to the next month.
  void _handleNextMonth() {
    if (!_isDisplayingLastMonth) {
      _pageController.nextPage(
        duration: _monthScrollDuration,
        curve: Curves.ease,
      );
    }
  }

  /// Navigate to the previous month.
  void _handlePreviousMonth() {
    if (!_isDisplayingFirstMonth) {
      _pageController.previousPage(
        duration: _monthScrollDuration,
        curve: Curves.ease,
      );
    }
  }

  /// Navigate to the given month.
  void _showMonth(DateTime month, {bool jump = false}) {
    final int monthPage = widget.calendarDelegate.monthDelta(
      widget.firstDate,
      month,
    );
    if (jump) {
      _pageController.jumpToPage(monthPage);
    } else {
      _pageController.animateToPage(
        monthPage,
        duration: _monthScrollDuration,
        curve: Curves.ease,
      );
    }
  }

  /// True if the earliest allowable month is displayed.
  bool get _isDisplayingFirstMonth {
    return !_currentMonth.isAfter(
      widget.calendarDelegate.getMonth(
        widget.firstDate.year,
        widget.firstDate.month,
      ),
    );
  }

  /// True if the latest allowable month is displayed.
  bool get _isDisplayingLastMonth {
    return !_currentMonth.isBefore(
      widget.calendarDelegate.getMonth(
        widget.lastDate.year,
        widget.lastDate.month,
      ),
    );
  }

  /// Handler for when the overall day grid obtains or loses focus.
  void _handleGridFocusChange(bool focused) {
    setState(() {
      if (focused && _focusedDay == null) {
        if (widget.calendarDelegate.isSameMonth(
          widget.selectedDate,
          _currentMonth,
        )) {
          _focusedDay = widget.selectedDate;
        } else if (widget.calendarDelegate.isSameMonth(
          widget.currentDate,
          _currentMonth,
        )) {
          _focusedDay = _focusableDayForMonth(
            _currentMonth,
            widget.currentDate.day,
          );
        } else {
          _focusedDay = _focusableDayForMonth(_currentMonth, 1);
        }
      }
    });
  }

  /// Move focus to the next element after the day grid.
  void _handleGridNextFocus(NextFocusIntent intent) {
    _dayGridFocus.requestFocus();
    _dayGridFocus.nextFocus();
  }

  /// Move focus to the previous element before the day grid.
  void _handleGridPreviousFocus(PreviousFocusIntent intent) {
    _dayGridFocus.requestFocus();
    _dayGridFocus.previousFocus();
  }

  /// Move the internal focus date in the direction of the given intent.
  ///
  /// This will attempt to move the focused day to the next selectable day in
  /// the given direction. If the new date is not in the current month, then
  /// the page view will be scrolled to show the new date's month.
  ///
  /// For horizontal directions, it will move forward or backward a day (depending
  /// on the current [TextDirection]). For vertical directions it will move up and
  /// down a week at a time.
  void _handleDirectionFocus(DirectionalFocusIntent intent) {
    assert(_focusedDay != null);
    setState(() {
      final DateTime? nextDate = _nextDateInDirection(
        _focusedDay!,
        intent.direction,
      );
      if (nextDate != null) {
        _focusedDay = nextDate;
        if (!widget.calendarDelegate.isSameMonth(_focusedDay, _currentMonth)) {
          _showMonth(_focusedDay!);
        }
      }
    });
  }

  static const Map<TraversalDirection, int> _directionOffset =
      <TraversalDirection, int>{
        TraversalDirection.up: -DateTime.daysPerWeek,
        TraversalDirection.right: 1,
        TraversalDirection.down: DateTime.daysPerWeek,
        TraversalDirection.left: -1,
      };

  int _dayDirectionOffset(
    TraversalDirection traversalDirection,
    TextDirection textDirection,
  ) {
    // Swap left and right if the text direction if RTL
    if (textDirection == TextDirection.rtl) {
      if (traversalDirection == TraversalDirection.left) {
        traversalDirection = TraversalDirection.right;
      } else if (traversalDirection == TraversalDirection.right) {
        traversalDirection = TraversalDirection.left;
      }
    }
    return _directionOffset[traversalDirection]!;
  }

  DateTime? _nextDateInDirection(DateTime date, TraversalDirection direction) {
    final TextDirection textDirection = Directionality.of(context);
    DateTime nextDate = widget.calendarDelegate.addDaysToDate(
      date,
      _dayDirectionOffset(direction, textDirection),
    );
    while (!nextDate.isBefore(widget.firstDate) &&
        !nextDate.isAfter(widget.lastDate)) {
      if (_isSelectable(nextDate)) {
        return nextDate;
      }
      nextDate = widget.calendarDelegate.addDaysToDate(
        nextDate,
        _dayDirectionOffset(direction, textDirection),
      );
    }
    return null;
  }

  bool _isSelectable(DateTime date) {
    return widget.selectableDayPredicate?.call(date) ?? true;
  }

  Widget _buildItems(BuildContext context, int index) {
    final DateTime month = widget.calendarDelegate.addMonthsToMonthDate(
      widget.firstDate,
      index,
    );
    return _DayPicker(
      key: ValueKey<DateTime>(month),
      calendarDelegate: widget.calendarDelegate,
      selectedDate: widget.selectedDate,
      currentDate: widget.currentDate,
      onChanged: _handleDateSelected,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      displayedMonth: month,
      selectableDayPredicate: widget.selectableDayPredicate,
      dayBuilder: widget.dayBuilder,
      weekdayBuilder: widget.weekdayBuilder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool supportsAnnounce =
        MediaQuery.maybeSupportsAnnounceOf(context) ?? false;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: !supportsAnnounce,
      accessibilityFocusBlockType: !supportsAnnounce
          ? AccessibilityFocusBlockType.blockNode
          : AccessibilityFocusBlockType.none,
      label: !supportsAnnounce ? _announcementText : null,
      child: Column(
        children: <Widget>[
          SizedBox(
            height: _subHeaderHeight,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: SDGANumbers.spacingXL,
                end: SDGANumbers.spacingSM,
              ),
              child: Row(
                children: <Widget>[
                  const Spacer(),
                  SDGAButton.icon(
                    style: SDGAButtonStyle.subtle,
                    icon: Icon(
                      SDGAIconsStroke.arrowLeft02,
                      semanticLabel: _isDisplayingFirstMonth
                          ? _localizations.previousMonthTooltip
                          : null,
                    ),
                    tooltip: _isDisplayingFirstMonth
                        ? null
                        : _localizations.previousMonthTooltip,
                    onPressed: _isDisplayingFirstMonth
                        ? null
                        : _handlePreviousMonth,
                  ),
                  SDGAButton.icon(
                    style: SDGAButtonStyle.subtle,
                    icon: Icon(
                      SDGAIconsStroke.arrowRight02,
                      semanticLabel: _isDisplayingLastMonth
                          ? _localizations.nextMonthTooltip
                          : null,
                    ),
                    tooltip: _isDisplayingLastMonth
                        ? null
                        : _localizations.nextMonthTooltip,
                    onPressed: _isDisplayingLastMonth ? null : _handleNextMonth,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: FocusableActionDetector(
              shortcuts: _shortcutMap,
              actions: _actionMap,
              focusNode: _dayGridFocus,
              onFocusChange: _handleGridFocusChange,
              child: _FocusedDate(
                calendarDelegate: widget.calendarDelegate,
                date: _dayGridFocus.hasFocus ? _focusedDay : null,
                child: PageView.builder(
                  key: _pageViewKey,
                  controller: _pageController,
                  itemBuilder: _buildItems,
                  itemCount:
                      widget.calendarDelegate.monthDelta(
                        widget.firstDate,
                        widget.lastDate,
                      ) +
                      1,
                  onPageChanged: _handleMonthPageChanged,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// InheritedWidget indicating what the current focused date is for its children.
///
/// This is used by the [_MonthPicker] to let its children [_DayPicker]s know
/// what the currently focused date (if any) should be.
class _FocusedDate extends InheritedWidget {
  const _FocusedDate({
    required super.child,
    required this.calendarDelegate,
    this.date,
  });

  final CalendarDelegate<DateTime> calendarDelegate;
  final DateTime? date;

  @override
  bool updateShouldNotify(_FocusedDate oldWidget) {
    return !calendarDelegate.isSameDay(date, oldWidget.date);
  }

  static DateTime? maybeOf(BuildContext context) {
    final _FocusedDate? focusedDate = context
        .dependOnInheritedWidgetOfExactType<_FocusedDate>();
    return focusedDate?.date;
  }
}

/// Displays the days of a given month and allows choosing a day.
///
/// The days are arranged in a rectangular grid with one column for each day of
/// the week.
class _DayPicker extends StatefulWidget {
  /// Creates a day picker.
  _DayPicker({
    super.key,
    required this.currentDate,
    required this.displayedMonth,
    required this.firstDate,
    required this.lastDate,
    required this.selectedDate,
    required this.onChanged,
    required this.calendarDelegate,
    this.selectableDayPredicate,
    this.dayBuilder,
    this.weekdayBuilder,
  }) : assert(!firstDate.isAfter(lastDate)),
       assert(selectedDate == null || !selectedDate.isBefore(firstDate)),
       assert(selectedDate == null || !selectedDate.isAfter(lastDate));

  /// The currently selected date.
  ///
  /// This date is highlighted in the picker.
  final DateTime? selectedDate;

  /// The current date at the time the picker is displayed.
  final DateTime currentDate;

  /// Called when the user picks a day.
  final ValueChanged<DateTime> onChanged;

  /// The earliest date the user is permitted to pick.
  ///
  /// This date must be on or before the [lastDate].
  final DateTime firstDate;

  /// The latest date the user is permitted to pick.
  ///
  /// This date must be on or after the [firstDate].
  final DateTime lastDate;

  /// The month whose days are displayed by this picker.
  final DateTime displayedMonth;

  /// Optional user supplied predicate function to customize selectable days.
  final SelectableDayPredicate? selectableDayPredicate;

  /// An optional builder for the individual days in the calendar's day grid.
  final SDGACalendarDatePickerDayBuilder? dayBuilder;

  /// An optional builder for the weekday headers in the calendar's day grid.
  final SDGACalendarDatePickerWeekdayBuilder? weekdayBuilder;

  /// {@macro material_ui.calendar_date_picker.calendarDelegate}
  final CalendarDelegate<DateTime> calendarDelegate;

  @override
  _DayPickerState createState() => _DayPickerState();
}

class _DayPickerState extends State<_DayPicker> {
  /// List of [FocusNode]s, one for each day of the month.
  late List<FocusNode> _dayFocusNodes;

  @override
  void initState() {
    super.initState();
    final int daysInMonth = widget.calendarDelegate.getDaysInMonth(
      widget.displayedMonth.year,
      widget.displayedMonth.month,
    );
    _dayFocusNodes = List<FocusNode>.generate(
      daysInMonth,
      (int index) =>
          FocusNode(skipTraversal: true, debugLabel: 'Day ${index + 1}'),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check to see if the focused date is in this month, if so focus it.
    final DateTime? focusedDate = _FocusedDate.maybeOf(context);
    if (focusedDate != null &&
        widget.calendarDelegate.isSameMonth(
          widget.displayedMonth,
          focusedDate,
        )) {
      _dayFocusNodes[focusedDate.day - 1].requestFocus();
    }
  }

  @override
  void dispose() {
    for (final FocusNode node in _dayFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  /// Builds widgets showing abbreviated days of week. The first widget in the
  /// returned list corresponds to the first day of week for the current locale.
  ///
  /// Examples:
  ///
  ///     ┌ Sunday is the first day of week in the US (en_US)
  ///     |
  ///     S M T W T F S  ← the returned list contains these widgets
  ///     _ _ _ _ _ 1 2
  ///     3 4 5 6 7 8 9
  ///
  ///     ┌ But it's Monday in the UK (en_GB)
  ///     |
  ///     M T W T F S S  ← the returned list contains these widgets
  ///     _ _ _ _ 1 2 3
  ///     4 5 6 7 8 9 10
  ///
  List<Widget> _dayHeaders(
    BuildContext context,
    TextStyle? headerStyle,
    MaterialLocalizations localizations,
  ) {
    final List<Widget> result = <Widget>[];
    for (
      int i = localizations.firstDayOfWeekIndex;
      result.length < DateTime.daysPerWeek;
      i = (i + 1) % DateTime.daysPerWeek
    ) {
      final String weekday = localizations.narrowWeekdays[i];
      if (widget.weekdayBuilder != null) {
        final int dateTimeWeekday = i == 0 ? DateTime.sunday : i;
        final Widget weekdayWidget = widget.weekdayBuilder!(
          context,
          SDGACalendarDatePickerWeekdayDetails._(
            weekday: dateTimeWeekday,
            child: ExcludeSemantics(child: Text(weekday)),
          ),
        );
        result.add(
          DefaultTextStyle.merge(
            style: headerStyle,
            child: Center(child: weekdayWidget),
          ),
        );
      } else {
        result.add(
          ExcludeSemantics(
            child: Center(child: Text(weekday, style: headerStyle)),
          ),
        );
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    TextStyle weekdayStyle = SDGATextStyles.textMediumRegular.apply(
      color: colors.texts.secondaryParagraph,
    );

    final Orientation orientation = MediaQuery.orientationOf(context);
    final bool isLandscapeOrientation = orientation == Orientation.landscape;

    final int year = widget.displayedMonth.year;
    final int month = widget.displayedMonth.month;

    final int daysInMonth = widget.calendarDelegate.getDaysInMonth(year, month);
    final int dayOffset = widget.calendarDelegate.firstDayOffset(
      year,
      month,
      localizations,
    );

    final List<Widget> dayItems = _dayHeaders(
      context,
      weekdayStyle,
      localizations,
    );
    // 1-based day of month, e.g. 1-31 for January, and 1-29 for February on
    // a leap year.
    int day = -dayOffset;
    while (day < daysInMonth) {
      day++;
      if (day < 1) {
        dayItems.add(const SizedBox.shrink());
      } else {
        final DateTime dayToBuild = widget.calendarDelegate.getDay(
          year,
          month,
          day,
        );
        final bool isDisabled =
            dayToBuild.isAfter(widget.lastDate) ||
            dayToBuild.isBefore(widget.firstDate) ||
            (widget.selectableDayPredicate != null &&
                !widget.selectableDayPredicate!(dayToBuild));
        final bool isSelectedDay = widget.calendarDelegate.isSameDay(
          widget.selectedDate,
          dayToBuild,
        );
        final bool isToday = widget.calendarDelegate.isSameDay(
          widget.currentDate,
          dayToBuild,
        );

        dayItems.add(
          _Day(
            dayToBuild,
            key: ValueKey<DateTime>(dayToBuild),
            isDisabled: isDisabled,
            isSelectedDay: isSelectedDay,
            isToday: isToday,
            onChanged: widget.onChanged,
            focusNode: _dayFocusNodes[day - 1],
            calendarDelegate: widget.calendarDelegate,
            dayBuilder: widget.dayBuilder,
          ),
        );
      }
    }

    final double monthPickerHorizontalPadding = !isLandscapeOrientation
        ? _monthPickerHorizontalPaddingPortrait
        : _monthPickerHorizontalPaddingOther;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: monthPickerHorizontalPadding),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: isLandscapeOrientation
            ? _kDayPickerGridLandscapeMaxScaleFactor
            : _kDayPickerGridPortraitMaxScaleFactor,
        child: GridView.custom(
          physics: const ClampingScrollPhysics(),
          gridDelegate: _DayPickerGridDelegate(context),
          childrenDelegate: SliverChildListDelegate(
            dayItems,
            addRepaintBoundaries: false,
          ),
        ),
      ),
    );
  }
}

class _Day extends StatefulWidget {
  const _Day(
    this.day, {
    super.key,
    required this.isDisabled,
    required this.isSelectedDay,
    required this.isToday,
    required this.onChanged,
    required this.focusNode,
    required this.calendarDelegate,
    this.dayBuilder,
  });

  final DateTime day;
  final bool isDisabled;
  final bool isSelectedDay;
  final bool isToday;
  final ValueChanged<DateTime> onChanged;
  final FocusNode focusNode;
  final CalendarDelegate<DateTime> calendarDelegate;
  final SDGACalendarDatePickerDayBuilder? dayBuilder;

  @override
  State<_Day> createState() => _DayState();
}

class _DayState extends State<_Day> {
  final WidgetStatesController _statesController = WidgetStatesController();

  @override
  void dispose() {
    _statesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final String semanticLabelSuffix = widget.isToday
        ? ', ${localizations.currentDateLabel}'
        : '';
    final String dayText = formatCalendarDay(
      widget.calendarDelegate,
      widget.day,
      localizations,
    );

    final TextStyle itemStyle = widget.isToday
        ? SDGATextStyles.textMediumBold
        : SDGATextStyles.textMediumRegular;

    final WidgetStateProperty<Color> textColor = SDGADatePickerStyles.textColor(
      colors: colors,
      isCurrentDate: widget.isToday,
      isSelected: widget.isSelectedDay,
    );

    final WidgetStateProperty<Color> background =
        SDGADatePickerStyles.background(
          colors: colors,
          isCurrentDate: widget.isToday,
          isSelected: widget.isSelectedDay,
        );

    final WidgetStateProperty<BoxBorder?> border = SDGADatePickerStyles.border(
      colors: colors,
      isCurrentDate: widget.isToday,
      isSelected: widget.isSelectedDay,
    );

    // The label below already starts with the day number, so the number drawn
    // in the day is kept out of the semantics tree.
    Widget dayWidget = ExcludeSemantics(child: Text(dayText, style: itemStyle));
    if (widget.dayBuilder != null) {
      // Text the builder adds (a dot, a count) gets the day's size and weight
      // (bold for today), as the colour comes from the day's state.
      dayWidget = DefaultTextStyle.merge(
        style: itemStyle,
        child: ListenableBuilder(
          listenable: _statesController,
          builder: (BuildContext context, Widget? child) {
            return widget.dayBuilder!(
              context,
              SDGACalendarDatePickerDayDetails._(
                day: widget.day,
                states: Set<WidgetState>.unmodifiable(_statesController.value),
                child: child!,
              ),
            );
          },
          child: dayWidget,
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(1.0),
        child: AspectRatio(
          aspectRatio: 1,
          child: SDGAAction(
            key: ValueKey<DateTime>(widget.day),
            onTap: !widget.isDisabled
                ? () => widget.onChanged(widget.day)
                : null,
            selected: widget.isSelectedDay,
            focusNode: widget.focusNode,
            statesController: _statesController,
            borderRadius: const BorderRadius.all(
              Radius.circular(SDGANumbers.radiusFull),
            ),
            border: border,
            textColor: textColor,
            backgroundColor: background,
            child: Center(
              child: Semantics(
                // We want the day of month to be spoken first irrespective of the
                // locale-specific preferences or TextDirection. This is because
                // an accessibility user is more likely to be interested in the
                // day of month before the rest of the date, as they are looking
                // for the day of month. To do that we prepend day of month to the
                // formatted full date.
                label:
                    '$dayText, ${widget.calendarDelegate.formatFullDate(widget.day, localizations)}$semanticLabelSuffix',
                // Set button to true to make the date selectable.
                button: true,
                selected: widget.isSelectedDay,
                enabled: !widget.isDisabled,
                child: dayWidget,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayPickerGridDelegate extends SliverGridDelegate {
  const _DayPickerGridDelegate(this.context);

  final BuildContext context;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final double textScaleFactor =
        MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: 3.0)
            .scale(_fontSizeToScale) /
        _fontSizeToScale;
    final double scaledRowHeight = textScaleFactor > 1.3
        ? ((textScaleFactor - 1) * 30) + _dayPickerRowHeight
        : _dayPickerRowHeight;
    const int columnCount = DateTime.daysPerWeek;
    final double tileWidth = constraints.crossAxisExtent / columnCount;
    final double tileHeight = math.min(
      scaledRowHeight,
      constraints.viewportMainAxisExtent / (_maxDayPickerRowCount + 1),
    );
    return SliverGridRegularTileLayout(
      childCrossAxisExtent: tileWidth,
      childMainAxisExtent: tileHeight,
      crossAxisCount: columnCount,
      crossAxisStride: tileWidth,
      mainAxisStride: tileHeight,
      reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
    );
  }

  @override
  bool shouldRelayout(_DayPickerGridDelegate oldDelegate) => false;
}

void _reportAnnouncementError(Object exception, StackTrace stack) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: exception,
      stack: stack,
      library: 'sdga_design_system',
      context: ErrorDescription('while sending semantics announcement'),
    ),
  );
}
