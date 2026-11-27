import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';
import 'package:widgetbook/widgetbook.dart' as wb;

/// Batch 7: Calendar, Date picker, Date range picker.
final List<wb.WidgetbookComponent> batch7Components = [
  wb.WidgetbookComponent(
    name: 'Calendar',
    useCases: [
      wb.WidgetbookUseCase(name: 'Single and range', builder: (context) => const CalendarDemo()),
      wb.WidgetbookUseCase(name: 'Limits and Sunday start', builder: (context) => const CalendarLimitsDemo()),
    ],
  ),
  wb.WidgetbookComponent(
    name: 'DatePicker',
    useCases: [wb.WidgetbookUseCase(name: 'Date and range', builder: (context) => const DatePickerDemo())],
  ),
];

Widget _page(List<Widget> children) => ListView(
  padding: const EdgeInsets.all(PlSpacing.space4),
  children: [
    for (final child in children) ...[child, const SizedBox(height: PlSpacing.space4)],
  ],
);

Widget _heading(BuildContext context, String text) =>
    Text(text, style: PlTypeStyles.eyebrow.copyWith(color: PlColors.of(context).inkMuted));

class CalendarDemo extends StatefulWidget {
  const CalendarDemo({super.key});

  @override
  State<CalendarDemo> createState() => _CalendarDemoState();
}

class _CalendarDemoState extends State<CalendarDemo> {
  DateTime? _date;
  PlDateRange? _range;

  @override
  Widget build(BuildContext context) {
    return _page([
      _heading(context, 'SINGLE'),
      PlCalendar.single(selected: _date, onChanged: (d) => setState(() => _date = d)),
      _heading(context, 'RANGE (TAP THE START, THEN THE END)'),
      PlCalendar.range(selectedRange: _range, onChanged: (r) => setState(() => _range = r)),
    ]);
  }
}

class CalendarLimitsDemo extends StatefulWidget {
  const CalendarLimitsDemo({super.key});

  @override
  State<CalendarLimitsDemo> createState() => _CalendarLimitsDemoState();
}

class _CalendarLimitsDemoState extends State<CalendarLimitsDemo> {
  DateTime? _date;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return _page([
      _heading(context, 'THIS MONTH AND NEXT ONLY, NO WEEKENDS, WEEK STARTS ON SUNDAY'),
      PlCalendar.single(
        selected: _date,
        weekStartsOn: DateTime.sunday,
        minDate: DateTime(now.year, now.month, now.day),
        maxDate: DateTime(now.year, now.month + 2, 0),
        isDateDisabled: (d) => d.weekday >= DateTime.saturday,
        onChanged: (d) => setState(() => _date = d),
      ),
      _heading(context, 'DISABLED'),
      const PlCalendar.single(onChanged: null),
    ]);
  }
}

/// Runs its own app so the picker sheets open on a navigator with the Playlog theme (see `OverlaysDemo`).
class DatePickerDemo extends StatelessWidget {
  const DatePickerDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: Theme.of(context),
      home: const Scaffold(body: _Pickers()),
    );
  }
}

class _Pickers extends StatefulWidget {
  const _Pickers();

  @override
  State<_Pickers> createState() => _PickersState();
}

class _PickersState extends State<_Pickers> {
  DateTime? _start;
  DateTime? _end = DateTime(2026, 11, 19);
  PlDateRange? _period;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return _page([
      PlDatePicker(
        label: 'Start date',
        hint: 'When the campaign goes live.',
        value: _start,
        clearable: true,
        minDate: DateTime(now.year, now.month, now.day),
        onChanged: (d) => setState(() => _start = d),
      ),
      PlDatePicker(
        label: 'End date',
        value: _end,
        clearable: true,
        onChanged: (d) => setState(() => _end = d),
      ),
      PlDatePicker(label: 'Small', size: PlDatePickerSize.sm, value: null, onChanged: (_) {}),
      PlDatePicker(label: 'Invoice date', value: null, errorText: 'Choose a date.', onChanged: (_) {}),
      const PlDatePicker(label: 'Disabled', value: null, onChanged: null),
      PlDateRangePicker(
        label: 'Report period',
        value: _period,
        clearable: true,
        presets: PlDateRangePreset.defaults(),
        onChanged: (r) => setState(() => _period = r),
      ),
    ]);
  }
}
