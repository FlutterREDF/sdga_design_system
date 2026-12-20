import 'package:example/example.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

enum _Mode { calendar, year, wheel, timer, dialog, rangeDialog, field }

class DatePickerPage extends BaseComponentsPage {
  const DatePickerPage({super.key});

  @override
  State<DatePickerPage> createState() => _DatePickerPageState();
}

class _DatePickerPageState extends BaseComponentsPageState<DatePickerPage> {
  _Mode _mode = _Mode.calendar;
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  late final DateTime _firstDate = DateTime(
    DateTime.now().year - 12,
    DateTime.now().month,
    DateTime.now().day,
  );
  late final DateTime _lastDate = DateTime(
    DateTime.now().year + 12,
    DateTime.now().month,
    DateTime.now().day,
  );
  Duration _selectedTime = Duration.zero;
  CupertinoDatePickerMode _wheelMode = CupertinoDatePickerMode.date;
  CupertinoTimerPickerMode _timerMode = CupertinoTimerPickerMode.hms;
  DatePickerEntryMode _entryMode = DatePickerEntryMode.calendar;
  bool _useHijri = false;
  bool _markEvents = false;
  DateTimeRange? _selectedRange;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Key? get contentKey => ValueKey(_mode);

  @override
  bool get wrapWithFill => false;

  /// Formats Hijri dates in the app's language, like the pickers do.
  HijriCalendarDelegate get _hijri => HijriCalendarDelegate(
    locale: Localizations.localeOf(context).languageCode,
  );

  /// Formats Gregorian dates with Western digits, like the pickers do.
  String _gregorianText(DateTime date) => const SDGAGregorianCalendarDelegate()
      .formatFullDate(date, MaterialLocalizations.of(context));

  String _hijriText(DateTime date) => _hijri.formatFullDate(
    HijriDateTime.fromDatetime(date),
    MaterialLocalizations.of(context),
  );

  /// The timer's value as h:mm:ss.
  String _durationText(Duration duration) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${duration.inHours}:${two(duration.inMinutes % 60)}:'
        '${two(duration.inSeconds % 60)}';
  }

  String _modeLabel(_Mode mode) => switch (mode) {
    _Mode.calendar => l10n.datePickerModeCalendar,
    _Mode.year => l10n.datePickerModeYear,
    _Mode.wheel => l10n.datePickerModeWheel,
    _Mode.timer => l10n.datePickerModeTimer,
    _Mode.dialog => l10n.datePickerModeDialog,
    _Mode.rangeDialog => l10n.datePickerModeRangeDialog,
    _Mode.field => l10n.datePickerModeField,
  };

  String _wheelModeLabel(CupertinoDatePickerMode mode) => switch (mode) {
    CupertinoDatePickerMode.time => l10n.datePickerWheelTime,
    CupertinoDatePickerMode.date => l10n.datePickerWheelDate,
    CupertinoDatePickerMode.dateAndTime => l10n.datePickerWheelDateAndTime,
    CupertinoDatePickerMode.monthYear => l10n.datePickerWheelMonthYear,
  };

  String _timerModeLabel(CupertinoTimerPickerMode mode) => switch (mode) {
    CupertinoTimerPickerMode.hm => l10n.datePickerTimerHm,
    CupertinoTimerPickerMode.ms => l10n.datePickerTimerMs,
    CupertinoTimerPickerMode.hms => l10n.datePickerTimerHms,
  };

  String _entryModeLabel(DatePickerEntryMode mode) => switch (mode) {
    DatePickerEntryMode.calendar => l10n.datePickerEntryCalendar,
    DatePickerEntryMode.input => l10n.datePickerEntryInput,
    DatePickerEntryMode.calendarOnly => l10n.datePickerEntryCalendarOnly,
    DatePickerEntryMode.inputOnly => l10n.datePickerEntryInputOnly,
  };

  Widget _value(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: SDGATextStyles.textMediumMedium.copyWith(
        color: SDGAColorScheme.of(context).texts.defaultColor,
      ),
    );
  }

  @override
  Widget buildContent() {
    final String dateText = _useHijri
        ? _hijriText(_selectedDate)
        : _gregorianText(_selectedDate);

    final Widget content = switch (_mode) {
      _Mode.calendar => SizedBox(
        height: 350,
        child: _useHijri
            ? SDGACalendarDatePicker.hijri(
                key: const ValueKey('hijri_calendar'),
                initialDate: HijriDateTime.fromDatetime(_selectedDate),
                firstDate: HijriDateTime.fromDatetime(_firstDate),
                lastDate: HijriDateTime.fromDatetime(_lastDate),
                onDateChanged: _onDateChanged,
                dayBuilder: _markEvents ? _buildEventDay : null,
              )
            : SDGACalendarDatePicker(
                key: const ValueKey('gregorian_calendar'),
                initialDate: _selectedDate,
                firstDate: _firstDate,
                lastDate: _lastDate,
                onDateChanged: _onDateChanged,
                dayBuilder: _markEvents ? _buildEventDay : null,
              ),
      ),
      _Mode.year => SizedBox(
        height: 300,
        child: _useHijri
            ? SDGAYearPicker(
                firstDate: HijriDateTime.fromDatetime(_firstDate),
                lastDate: HijriDateTime.fromDatetime(_lastDate),
                selectedDate: HijriDateTime.fromDatetime(_selectedDate),
                calendarDelegate: _hijri,
                onChanged: _onDateChanged,
              )
            : SDGAYearPicker(
                firstDate: _firstDate,
                lastDate: _lastDate,
                selectedDate: _selectedDate,
                onChanged: _onDateChanged,
              ),
      ),
      _Mode.wheel => SizedBox(
        height: 216,
        child: SDGACupertinoDatePicker(
          key: ValueKey(_wheelMode),
          mode: _wheelMode,
          minimumDate: _firstDate,
          maximumDate: _lastDate,
          minimumYear: _firstDate.year,
          maximumYear: _lastDate.year,
          dateOrder: DatePickerDateOrder.dmy,
          initialDateTime: _selectedDate,
          onDateTimeChanged: _onDateChanged,
        ),
      ),
      _Mode.timer => SizedBox(
        height: 216,
        child: SDGACupertinoTimerPicker(
          key: ValueKey(_timerMode),
          initialTimerDuration: _selectedTime,
          mode: _timerMode,
          onTimerDurationChanged: (Duration value) {
            setState(() => _selectedTime = value);
          },
        ),
      ),
      _Mode.dialog => _buildDialogDemo(),
      _Mode.rangeDialog => _buildRangeDialogDemo(),
      _Mode.field => _buildFieldDemo(),
    };

    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: SDGANumbers.spacingXL,
        children: [
          if (_mode == _Mode.timer)
            _value(l10n.datePickerDuration(_durationText(_selectedTime)))
          else if (_mode != _Mode.dialog && _mode != _Mode.rangeDialog)
            _value(l10n.datePickerSelected(dateText)),
          content,
        ],
      ),
    );
  }

  Widget _openButtons({
    required VoidCallback onGregorian,
    required VoidCallback onHijri,
  }) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: SDGANumbers.spacingMD,
      runSpacing: SDGANumbers.spacingMD,
      children: [
        SDGAButton(
          focusNode: focusNode,
          onPressed: onGregorian,
          child: Text(l10n.datePickerOpenGregorian),
        ),
        SDGAButton(
          style: SDGAButtonStyle.secondaryOutline,
          onPressed: onHijri,
          child: Text(l10n.datePickerOpenHijri),
        ),
      ],
    );
  }

  Widget _buildDialogDemo() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: SDGANumbers.spacingMD,
      children: [
        _value(l10n.datePickerGregorianValue(_gregorianText(_selectedDate))),
        _value(l10n.datePickerHijriValue(_hijriText(_selectedDate))),
        const SizedBox(height: SDGANumbers.spacingMD),
        _openButtons(
          onGregorian: () async {
            final date = await showSDGADatePicker(
              context: context,
              firstDate: _firstDate,
              lastDate: _lastDate,
              initialDate: _selectedDate,
              initialEntryMode: _entryMode,
            );
            if (date != null) _onDateChanged(date);
          },
          onHijri: () async {
            final date = await showSDGADatePicker(
              context: context,
              firstDate: HijriDateTime.fromDatetime(_firstDate),
              lastDate: HijriDateTime.fromDatetime(_lastDate),
              initialDate: HijriDateTime.fromDatetime(_selectedDate),
              initialEntryMode: _entryMode,
              calendarDelegate: _hijri,
            );
            if (date != null) _onDateChanged(date);
          },
        ),
      ],
    );
  }

  /// A form with a tap-to-pick date field. Submitting validates the form and
  /// saves the picked date as the selected date.
  Widget _buildFieldDemo() {
    final decoration = SDGAInputDecoration(
      labelText: l10n.datePickerFieldLabel,
      helperText: l10n.datePickerFieldHelper,
    );
    final Widget field = _useHijri
        // Every date and callback of .hijri is a HijriDateTime, and its
        // month names follow the app's language.
        ? SDGADatePickerFormField.hijri(
            key: const ValueKey('hijri_field'),
            focusNode: focusNode,
            firstDate: HijriDateTime.fromDatetime(_firstDate),
            lastDate: HijriDateTime.fromDatetime(_lastDate),
            initialEntryMode: _entryMode,
            decoration: decoration,
            validator: (HijriDateTime? date) =>
                date == null ? l10n.datePickerFieldRequired : null,
            onSaved: (HijriDateTime? date) {
              if (date != null) _onDateChanged(date);
            },
          )
        : SDGADatePickerFormField(
            key: const ValueKey('gregorian_field'),
            focusNode: focusNode,
            firstDate: _firstDate,
            lastDate: _lastDate,
            initialEntryMode: _entryMode,
            decoration: decoration,
            validator: (DateTime? date) =>
                date == null ? l10n.datePickerFieldRequired : null,
            onSaved: (DateTime? date) {
              if (date != null) _onDateChanged(date);
            },
          );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SDGANumbers.spacingXL,
          children: [
            field,
            SDGAButton(
              onPressed: () {
                final FormState form = _formKey.currentState!;
                if (form.validate()) form.save();
              },
              child: Text(l10n.datePickerFieldSubmit),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRangeDialogDemo() {
    final DateTimeRange? range = _selectedRange;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: SDGANumbers.spacingMD,
      children: [
        _value(
          l10n.datePickerGregorianValue(
            range == null
                ? l10n.datePickerNoRange
                : l10n.datePickerRange(
                    _gregorianText(range.start),
                    _gregorianText(range.end),
                  ),
          ),
        ),
        _value(
          l10n.datePickerHijriValue(
            range == null
                ? l10n.datePickerNoRange
                : l10n.datePickerRange(
                    _hijriText(range.start),
                    _hijriText(range.end),
                  ),
          ),
        ),
        const SizedBox(height: SDGANumbers.spacingMD),
        _openButtons(
          onGregorian: () async {
            final picked = await showSDGADateRangePicker(
              context: context,
              firstDate: _firstDate,
              lastDate: _lastDate,
              initialDateRange: _selectedRange,
              initialEntryMode: _entryMode,
            );
            if (picked != null) setState(() => _selectedRange = picked);
          },
          onHijri: () async {
            final picked = await showSDGADateRangePicker(
              context: context,
              firstDate: HijriDateTime.fromDatetime(_firstDate),
              lastDate: HijriDateTime.fromDatetime(_lastDate),
              initialDateRange: range == null
                  ? null
                  : DateTimeRange<HijriDateTime>(
                      start: HijriDateTime.fromDatetime(range.start),
                      end: HijriDateTime.fromDatetime(range.end),
                    ),
              initialEntryMode: _entryMode,
              calendarDelegate: _hijri,
            );
            if (picked != null) {
              setState(() {
                _selectedRange = DateTimeRange(
                  start: (picked.start as HijriDateTime).toDateTime(),
                  end: (picked.end as HijriDateTime).toDateTime(),
                );
              });
            }
          },
        ),
      ],
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.datePickerMode,
        value: _modeLabel(_mode),
        values: _Mode.values,
        getText: _modeLabel,
        onSelected: (item) => setState(() => _mode = item),
      ),
      if (_mode == _Mode.wheel)
        buildSelectionProperty(
          title: l10n.datePickerWheelMode,
          value: _wheelModeLabel(_wheelMode),
          values: CupertinoDatePickerMode.values,
          getText: _wheelModeLabel,
          onSelected: (item) => setState(() => _wheelMode = item),
        ),
      if (_mode == _Mode.timer)
        buildSelectionProperty(
          title: l10n.datePickerTimerMode,
          value: _timerModeLabel(_timerMode),
          values: CupertinoTimerPickerMode.values,
          getText: _timerModeLabel,
          onSelected: (item) => setState(() => _timerMode = item),
        ),
      if (_mode == _Mode.dialog ||
          _mode == _Mode.rangeDialog ||
          _mode == _Mode.field) ...[
        buildFocusProperty(),
        buildSelectionProperty(
          title: l10n.datePickerEntryMode,
          value: _entryModeLabel(_entryMode),
          values: DatePickerEntryMode.values,
          getText: _entryModeLabel,
          onSelected: (item) => setState(() => _entryMode = item),
        ),
      ],
      if (_mode == _Mode.calendar ||
          _mode == _Mode.year ||
          _mode == _Mode.field)
        buildSwitchProperty(
          title: l10n.datePickerHijri,
          value: _useHijri,
          onChanged: (value) => setState(() => _useHijri = value),
        ),
      if (_mode == _Mode.calendar)
        buildSwitchProperty(
          title: l10n.datePickerMarkEvents,
          value: _markEvents,
          onChanged: (value) => setState(() => _markEvents = value),
        ),
    ];
  }

  // New in 2.0: dayBuilder. A dot under every fifth day of the month (in
  // the calendar shown, Gregorian or Hijri) marks a sample appointment;
  // screen readers hear it after the date. The dot adds no height, so the
  // cell doesn't overflow with large text, and takes the day's text colour,
  // so it follows the selected, disabled and dark states.
  Widget _buildEventDay(
    BuildContext context,
    SDGACalendarDatePickerDayDetails details,
  ) {
    if (details.day.day % 5 != 0) return details.child;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        details.child,
        Positioned(
          bottom: 2,
          child: Semantics(
            label: l10n.datePickerEventDay,
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: IconTheme.of(context).color,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _onDateChanged(DateTime date) {
    // Convert a Hijri date to its Gregorian DateTime first: a HijriDateTime's
    // year/month/day getters return Hijri values.
    final DateTime gregorian = date is HijriDateTime ? date.toDateTime() : date;
    final DateTime day = DateUtils.dateOnly(gregorian);
    if (day.isBefore(DateUtils.dateOnly(_firstDate)) ||
        day.isAfter(DateUtils.dateOnly(_lastDate))) {
      return;
    }
    setState(() => _selectedDate = gregorian);
  }
}
