import 'package:example/example.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

enum _DatePickerMode {
  calendar('Calendar Date Picker'),
  yearPicker('Year Picker'),
  cupertinoDate('Cupertino Date Picker'),
  cupertinoTimer('Cupertino Timer Picker'),
  dialog('Date Picker Dialog'),
  rangeDialog('Date Range Picker Dialog');

  final String text;
  const _DatePickerMode(this.text);
}

class DatePickerPage extends BaseComponentsPage {
  const DatePickerPage({super.key});

  @override
  State<DatePickerPage> createState() => _DatePickerPageState();
}

class _DatePickerPageState extends BaseComponentsPageState<DatePickerPage> {
  _DatePickerMode _mode = _DatePickerMode.calendar;
  DateTime _selectedDate = DateTime.now();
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
  CupertinoDatePickerMode _cupertinoMode = CupertinoDatePickerMode.date;
  CupertinoTimerPickerMode _timerMode = CupertinoTimerPickerMode.hms;
  DatePickerEntryMode _calendarMode = DatePickerEntryMode.calendar;
  bool _useHijri = false;
  DateTimeRange? _selectedRangeDate;

  @override
  Key? get contentKey => ValueKey(_mode);

  @override
  bool get wrapWithFill => false;

  @override
  Widget buildContent() {
    final formatter = HijriDateFormat('dd MMMM yyyy', 'en');
    final gFormatter = DateFormat('dd MMMM yyyy', 'en');
    final dateStr = _useHijri
        ? formatter.format(HijriDateTime.fromDatetime(_selectedDate))
        : gFormatter.format(_selectedDate);

    Widget content;
    switch (_mode) {
      case _DatePickerMode.calendar:
        if (_useHijri) {
          content = SizedBox(
            height: 350,
            child: Padding(
              padding: const EdgeInsets.all(SDGANumbers.spacingXL),
              child: SDGACalendarDatePicker.hijri(
                key: const ValueKey("hijri_calendar"),
                initialDate: HijriDateTime.fromDatetime(_selectedDate),
                firstDate: HijriDateTime.fromDatetime(_firstDate),
                lastDate: HijriDateTime.fromDatetime(_lastDate),
                onDateChanged: onDateChanged,
              ),
            ),
          );
        } else {
          content = SizedBox(
            height: 350,
            child: Padding(
              padding: const EdgeInsets.all(SDGANumbers.spacingXL),
              child: SDGACalendarDatePicker(
                key: const ValueKey("gregorian_calendar"),
                initialDate: _selectedDate,
                firstDate: _firstDate,
                lastDate: _lastDate,
                onDateChanged: onDateChanged,
              ),
            ),
          );
        }

      case _DatePickerMode.yearPicker:
        if (_useHijri) {
          content = SizedBox(
            height: 300,
            child: Padding(
              padding: const EdgeInsets.all(SDGANumbers.spacingXL),
              child: SDGAYearPicker(
                firstDate: HijriDateTime.fromDatetime(_firstDate),
                lastDate: HijriDateTime.fromDatetime(_lastDate),
                selectedDate: HijriDateTime.fromDatetime(_selectedDate),
                calendarDelegate: const HijriCalendarDelegate(),
                onChanged: onDateChanged,
              ),
            ),
          );
        } else {
          content = SizedBox(
            height: 300,
            child: Padding(
              padding: const EdgeInsets.all(SDGANumbers.spacingXL),
              child: SDGAYearPicker(
                firstDate: _firstDate,
                lastDate: _lastDate,
                selectedDate: _selectedDate,
                onChanged: onDateChanged,
              ),
            ),
          );
        }

      case _DatePickerMode.cupertinoDate:
        content = SizedBox(
          height: 216,
          child: Padding(
            padding: const EdgeInsets.all(SDGANumbers.spacingXL),
            child: SDGACupertinoDatePicker(
              key: ValueKey(_cupertinoMode),
              mode: _cupertinoMode,
              minimumDate: _firstDate,
              maximumDate: _lastDate,
              minimumYear: _firstDate.year,
              maximumYear: _lastDate.year,
              dateOrder: DatePickerDateOrder.dmy,
              initialDateTime: _selectedDate,
              onDateTimeChanged: onDateChanged,
            ),
          ),
        );

      case _DatePickerMode.cupertinoTimer:
        content = SizedBox(
          height: 216,
          child: Padding(
            padding: const EdgeInsets.all(SDGANumbers.spacingXL),
            child: SDGACupertinoTimerPicker(
              key: ValueKey(_timerMode),
              initialTimerDuration: _selectedTime,
              mode: _timerMode,
              onTimerDurationChanged: (Duration value) {
                setState(() => _selectedTime = value);
              },
            ),
          ),
        );

      case _DatePickerMode.dialog:
        final formatter = DateFormat('dd MMMM yyyy', 'en');
        final hijriFormatter = HijriDateFormat('dd MMMM yyyy', 'en');
        final gregorianDateStr = formatter.format(_selectedDate);
        final hijriDateStr = hijriFormatter.format(
          HijriDateTime.fromDatetime(_selectedDate),
        );
        return Padding(
          padding: const EdgeInsets.all(SDGANumbers.spacingXL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Gregorian: $gregorianDateStr',
                style: SDGATextStyles.textLargeRegular,
              ),
              const SizedBox(height: SDGANumbers.spacingMD),
              Text(
                'Hijri: $hijriDateStr',
                style: SDGATextStyles.textLargeRegular,
              ),
              const SizedBox(height: SDGANumbers.spacingXL),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SDGAButton(
                    size: SDGAWidgetSize.large,
                    onPressed: () async {
                      final date = await showSDGADatePicker(
                        context: context,
                        firstDate: _firstDate,
                        lastDate: _lastDate,
                        initialDate: _selectedDate,
                        initialEntryMode: _calendarMode,
                      );
                      if (date != null) onDateChanged(date);
                    },
                    child: const Text('Gregorian'),
                  ),
                  const SizedBox(width: SDGANumbers.spacingMD),
                  SDGAButton(
                    size: SDGAWidgetSize.large,
                    style: SDGAButtonStyle.secondaryOutline,
                    onPressed: () async {
                      final date = await showSDGADatePicker(
                        context: context,
                        firstDate: HijriDateTime.fromDatetime(_firstDate),
                        lastDate: HijriDateTime.fromDatetime(_lastDate),
                        initialDate: HijriDateTime.fromDatetime(_selectedDate),
                        initialEntryMode: _calendarMode,
                        calendarDelegate: const HijriCalendarDelegate(),
                      );
                      if (date != null) onDateChanged(date);
                    },
                    child: const Text('Hijri'),
                  ),
                ],
              ),
            ],
          ),
        );

      case _DatePickerMode.rangeDialog:
        final rangeFormatter = DateFormat('dd MMM yyyy', 'en');
        final hijriFormatter = HijriDateFormat('dd MMMM yyyy', 'en');
        final rangeStr = _selectedRangeDate != null
            ? '${rangeFormatter.format(_selectedRangeDate!.start)} - ${rangeFormatter.format(_selectedRangeDate!.end)}'
            : 'No range selected';
        final hijriRangeStr = _selectedRangeDate != null
            ? '${hijriFormatter.format(_selectedRangeDate!.start.toHijri())} - ${hijriFormatter.format(_selectedRangeDate!.end.toHijri())}'
            : 'No range selected';
        return Padding(
          padding: const EdgeInsets.all(SDGANumbers.spacingXL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Selected: $rangeStr',
                style: SDGATextStyles.textLargeRegular,
              ),
              const SizedBox(height: SDGANumbers.spacingXL),
              Text(
                'Hijri: $hijriRangeStr',
                style: SDGATextStyles.textLargeRegular,
              ),
              const SizedBox(height: SDGANumbers.spacingXL),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SDGAButton(
                    size: SDGAWidgetSize.large,
                    onPressed: () async {
                      final range = await showSDGADateRangePicker(
                        context: context,
                        firstDate: _firstDate,
                        lastDate: _lastDate,
                        initialDateRange: _selectedRangeDate,
                        initialEntryMode: _calendarMode,
                      );
                      if (range != null) {
                        setState(() => _selectedRangeDate = range);
                      }
                    },
                    child: const Text('Gregorian'),
                  ),
                  const SizedBox(width: SDGANumbers.spacingMD),
                  SDGAButton(
                    size: SDGAWidgetSize.large,
                    style: SDGAButtonStyle.secondaryOutline,
                    onPressed: () async {
                      final range = await showSDGADateRangePicker(
                        context: context,
                        firstDate: HijriDateTime.fromDatetime(_firstDate),
                        lastDate: HijriDateTime.fromDatetime(_lastDate),
                        initialDateRange: _selectedRangeDate != null
                            ? DateTimeRange<HijriDateTime>(
                                start: HijriDateTime.fromDatetime(
                                  _selectedRangeDate!.start,
                                ),
                                end: HijriDateTime.fromDatetime(
                                  _selectedRangeDate!.end,
                                ),
                              )
                            : null,
                        initialEntryMode: _calendarMode,
                        calendarDelegate: const HijriCalendarDelegate(),
                      );
                      if (range != null) {
                        setState(() {
                          _selectedRangeDate = DateTimeRange(
                            start: (range.start as HijriDateTime).toDateTime(),
                            end: (range.end as HijriDateTime).toDateTime(),
                          );
                        });
                      }
                    },
                    child: const Text('Hijri'),
                  ),
                ],
              ),
            ],
          ),
        );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SDGANumbers.spacingXL),
      child: Column(
        children: [
          const SizedBox(height: SDGANumbers.spacingXL),
          Text('Selected: $dateStr', style: SDGATextStyles.textMediumMedium),
          content,
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      _buildModeProperty(),
      if (_mode == _DatePickerMode.cupertinoDate) ...[
        _buildCupertinoModeProperty(),
      ],
      if (_mode == _DatePickerMode.cupertinoTimer) ...[
        _buildTimerModeProperty(),
      ],
      if (_mode == _DatePickerMode.dialog ||
          _mode == _DatePickerMode.rangeDialog) ...[
        _buildCalendarModeProperty(),
      ],
      if (_mode == _DatePickerMode.calendar ||
          _mode == _DatePickerMode.yearPicker) ...[
        _buildHijriProperty(),
      ],
    ];
  }

  Widget _buildModeProperty() {
    return buildSelectionProperty(
      title: 'Mode',
      value: _mode.text,
      values: _DatePickerMode.values,
      getText: (item) => item.text,
      onSelected: (item) => setState(() => _mode = item),
    );
  }

  Widget _buildCupertinoModeProperty() {
    return buildSelectionProperty(
      title: 'Cupertino Mode',
      value: _cupertinoMode.name,
      values: CupertinoDatePickerMode.values,
      getText: (item) => item.name,
      onSelected: (item) => setState(() => _cupertinoMode = item),
    );
  }

  Widget _buildTimerModeProperty() {
    return buildSelectionProperty(
      title: 'Timer Mode',
      value: _timerMode.name,
      values: CupertinoTimerPickerMode.values,
      getText: (item) => item.name,
      onSelected: (item) => setState(() => _timerMode = item),
    );
  }

  Widget _buildCalendarModeProperty() {
    return buildSelectionProperty(
      title: 'Entry Mode',
      value: _calendarMode.name,
      values: DatePickerEntryMode.values,
      getText: (item) => item.name,
      onSelected: (item) => setState(() => _calendarMode = item),
    );
  }

  Widget _buildHijriProperty() {
    return SDGASwitchListTile(
      value: _useHijri,
      title: const Text('Use Hijri Calendar'),
      onChanged: (value) => setState(() => _useHijri = value),
    );
  }

  void onDateChanged(DateTime date) {
    // Convert a Hijri date to its Gregorian DateTime first: a HijriDateTime's
    // year/month/day getters return Hijri values.
    final DateTime gregorian = date is HijriDateTime ? date.toDateTime() : date;

    // Compare only the date part, ignoring time
    final dateOnly = DateTime(gregorian.year, gregorian.month, gregorian.day);
    final firstDateOnly = DateTime(
      _firstDate.year,
      _firstDate.month,
      _firstDate.day,
    );
    final lastDateOnly = DateTime(
      _lastDate.year,
      _lastDate.month,
      _lastDate.day,
    );

    if (dateOnly.isAfter(firstDateOnly) && dateOnly.isBefore(lastDateOnly) ||
        dateOnly.isAtSameMomentAs(firstDateOnly) ||
        dateOnly.isAtSameMomentAs(lastDateOnly)) {
      setState(() => _selectedDate = gregorian);
    }
  }
}
