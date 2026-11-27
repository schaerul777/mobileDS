import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';

Widget _app(Widget child, {ThemeData? theme, double textScale = 1, double width = 375}) => MaterialApp(
  theme: theme ?? PlaylogTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(size: Size(width, 914), textScaler: TextScaler.linear(textScale)),
    child: Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width - 16, child: child),
          ),
        ),
      ),
    ),
  ),
);

final _today = DateTime(2026, 11, 19); // a Thursday

Widget _single({
  DateTime? selected,
  ValueChanged<DateTime>? onChanged,
  DateTime? min,
  DateTime? max,
  bool Function(DateTime)? disabled,
  int weekStartsOn = DateTime.monday,
}) => PlCalendar.single(
  selected: selected,
  onChanged: onChanged ?? (_) {},
  today: _today,
  minDate: min,
  maxDate: max,
  isDateDisabled: disabled,
  weekStartsOn: weekStartsOn,
);

/// The coloured 40 x 40 box behind a day number inside the calendar.
Finder _box(int n) => find.ancestor(
  of: find.descendant(of: find.byType(PlCalendar), matching: find.text('$n')),
  matching: find.byType(Container),
);

void main() {
  tearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);

  group('PlCalendar', () {
    testWidgets('header shows the month and year; weeks start on Monday with a 40 dp day box in a 48 dp row', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_single(selected: _today)));
      expect(find.text('November 2026'), findsOneWidget);
      // Weekday letters from Monday: M T W T F S S.
      final letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      final row = tester.widgetList<Text>(find.byWidgetPredicate((w) => w is Text && w.data!.length == 1 && letters.contains(w.data) && w.style?.fontWeight == FontWeight.w500));
      expect(row.map((t) => t.data).toList(), letters);
      // 1 Nov 2026 is a Sunday: six rows, the first Monday row starts with 26 Oct.
      final box = tester.getSize(_box(19).first);
      expect(box, const Size(40, 40));
      expect(tester.getSize(find.byType(PlCalendar)).width, 359);
    });

    testWidgets('selected day is primary with primary-foreground text; today has a 1 dp primary edge and 600 weight', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_single(selected: DateTime(2026, 11, 10))));
      final selected = tester.widget<Container>(_box(10).first).decoration! as BoxDecoration;
      expect(selected.color, PlColors.light.primary);
      expect(tester.widget<Text>(find.text('10')).style!.color, PlColors.light.onPrimary);
      final today = tester.widget<Container>(_box(19).first).decoration! as BoxDecoration;
      expect(today.color, const Color(0x00000000));
      expect((today.border! as Border).top.color, PlColors.light.primary);
      expect((today.border! as Border).top.width, 1);
      expect(tester.widget<Text>(find.text('19')).style!.fontWeight, FontWeight.w600);
      // Today that is also selected is simply filled.
      await tester.pumpWidget(_app(_single(selected: _today)));
      final both = tester.widget<Container>(_box(19).first).decoration! as BoxDecoration;
      expect(both.color, PlColors.light.primary);
      expect(both.border, isNull);
    });

    testWidgets('tapping a day reports it; outside days are muted and tappable, and show their month', (tester) async {
      final picked = <DateTime>[];
      await tester.pumpWidget(_app(_single(onChanged: picked.add)));
      await tester.tap(find.text('12'));
      expect(picked, [DateTime(2026, 11, 12)]);
      // 30 Nov is the last day; the grid also shows 1 to 6 Dec as outside days.
      expect(tester.widget<Text>(find.text('3').last).style!.color, PlColors.light.inkMuted);
      await tester.tap(find.text('3').last);
      await tester.pump();
      expect(picked.last, DateTime(2026, 12, 3));
      expect(find.text('December 2026'), findsOneWidget);
    });

    testWidgets('previous and next arrows change the month; min and max stop them', (tester) async {
      await tester.pumpWidget(_app(_single(min: DateTime(2026, 10, 5), max: DateTime(2026, 12, 20))));
      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pump();
      expect(find.text('December 2026'), findsOneWidget);
      // At the last allowed month the next arrow is disabled.
      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pump();
      expect(find.text('December 2026'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Previous month'));
      await tester.tap(find.bySemanticsLabel('Previous month'));
      await tester.pump();
      expect(find.text('October 2026'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Previous month'));
      await tester.pump();
      expect(find.text('October 2026'), findsOneWidget);
    });

    testWidgets('days outside min and max, and disabled days, are 40% and ignore taps', (tester) async {
      final picked = <DateTime>[];
      await tester.pumpWidget(
        _app(_single(onChanged: picked.add, min: DateTime(2026, 11, 5), disabled: (d) => d.weekday == DateTime.sunday)),
      );
      await tester.tap(find.text('3').first); // before min
      await tester.tap(find.text('8')); // a Sunday
      expect(picked, isEmpty);
      final opacity = tester.widget<Opacity>(find.ancestor(of: find.text('8'), matching: find.byType(Opacity)).first);
      expect(opacity.opacity, PlOpacity.disabled);
      await tester.tap(find.text('9'));
      expect(picked, [DateTime(2026, 11, 9)]);
    });

    testWidgets('screen readers hear each day as a button with its full date, selected and today', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_single(selected: DateTime(2026, 11, 10))));
      final selected = tester.getSemantics(find.bySemanticsLabel('Tuesday, November 10, 2026'));
      expect(selected.flagsCollection.isSelected.name, 'isTrue');
      expect(selected.flagsCollection.isButton, isTrue);
      expect(find.bySemanticsLabel('Thursday, November 19, 2026, Today'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('keyboard: only one Tab stop; arrows move by day and week across months; Page keys by month', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      final picked = <DateTime>[];
      await tester.pumpWidget(_app(_single(selected: DateTime(2026, 11, 30), onChanged: picked.add)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab); // header arrows come first
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      // The selected day (30 Nov) is the Tab stop.
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pump();
        await tester.pump();
      }

      await press(LogicalKeyboardKey.arrowRight); // 1 Dec: next month
      expect(find.text('December 2026'), findsOneWidget);
      await press(LogicalKeyboardKey.arrowDown); // 8 Dec
      await press(LogicalKeyboardKey.pageUp); // 8 Nov
      expect(find.text('November 2026'), findsOneWidget);
      await press(LogicalKeyboardKey.enter);
      expect(picked.last, DateTime(2026, 11, 8));
      await press(LogicalKeyboardKey.home); // Monday 2 Nov
      await press(LogicalKeyboardKey.enter);
      expect(picked.last, DateTime(2026, 11, 2));
      await press(LogicalKeyboardKey.end); // Sunday 8 Nov
      await press(LogicalKeyboardKey.enter);
      expect(picked.last, DateTime(2026, 11, 8));
    });

    testWidgets('Sunday as the first day: the weekday row and the grid start on Sunday', (tester) async {
      await tester.pumpWidget(_app(_single(weekStartsOn: DateTime.sunday)));
      final letters = tester
          .widgetList<Text>(find.byWidgetPredicate((w) => w is Text && w.style?.fontWeight == FontWeight.w500 && w.data!.length == 1))
          .map((t) => t.data)
          .toList();
      expect(letters.first, 'S');
      expect(letters[1], 'M');
      // 1 Nov 2026 is a Sunday, so November's first row starts with 1 and has no outside days before it.
      expect(find.text('25'), findsOneWidget);
    });
  });

  group('PlCalendar.range', () {
    Widget range(PlDateRange? value, ValueChanged<PlDateRange> onChanged) =>
        PlCalendar.range(selectedRange: value, onChanged: onChanged, today: _today);

    testWidgets('first tap starts, second ends, an earlier second tap swaps, a tap on a finished range restarts', (
      tester,
    ) async {
      final picked = <PlDateRange>[];
      PlDateRange? value;
      await tester.pumpWidget(
        _app(StatefulBuilder(builder: (context, setState) => range(value, (r) => setState(() => picked.add(value = r))))),
      );
      await tester.tap(find.text('10'));
      await tester.pump();
      await tester.tap(find.text('14'));
      await tester.pump();
      expect(picked, [PlDateRange(DateTime(2026, 11, 10)), PlDateRange(DateTime(2026, 11, 10), DateTime(2026, 11, 14))]);
      await tester.tap(find.text('20'));
      await tester.pump();
      expect(picked.last, PlDateRange(DateTime(2026, 11, 20)));
      await tester.tap(find.text('16')); // earlier than the start: swapped
      expect(picked.last, PlDateRange(DateTime(2026, 11, 16), DateTime(2026, 11, 20)));
    });

    testWidgets('start and end are primary, middle days surface-selected with ink-heading and no gaps', (tester) async {
      await tester.pumpWidget(_app(range(PlDateRange(DateTime(2026, 11, 10), DateTime(2026, 11, 13)), (_) {})));
      BoxDecoration deco(int n) => tester.widget<Container>(_box(n).first).decoration! as BoxDecoration;
      expect(deco(10).color, PlColors.light.primary);
      expect(deco(13).color, PlColors.light.primary);
      expect(deco(11).color, PlColors.light.surfaceSelected);
      expect(deco(12).color, PlColors.light.surfaceSelected);
      expect(tester.widget<Text>(find.text('11')).style!.color, PlColors.light.inkHeading);
      // Outer ends rounded 4, inner sides square.
      expect(deco(10).borderRadius, const BorderRadiusDirectional.horizontal(start: Radius.circular(4)));
      expect(deco(13).borderRadius, const BorderRadiusDirectional.horizontal(end: Radius.circular(4)));
      expect(deco(11).borderRadius, BorderRadiusDirectional.zero);
      // The band is continuous: each range day fills its whole cell, so neighbours touch.
      final r10 = tester.getRect(_box(10).first);
      final r11 = tester.getRect(_box(11).first);
      expect(r10.right, closeTo(r11.left, 0.01));
      // Not-in-range days stay 40 wide.
      expect(tester.getSize(_box(16).first).width, 40);
    });
  });

  testWidgets('a start without an end yet is a single rounded 40 dp day', (tester) async {
    await tester.pumpWidget(_app(PlCalendar.range(selectedRange: PlDateRange(DateTime(2026, 11, 10)), onChanged: (_) {}, today: _today)));
    final box = tester.widget<Container>(_box(10).first);
    expect((box.decoration! as BoxDecoration).borderRadius, const BorderRadiusDirectional.all(Radius.circular(4)));
    expect(tester.getSize(_box(10).first), const Size(40, 40));
  });

  group('PlDatePicker', () {
    Widget picker({DateTime? value, ValueChanged<DateTime?>? onChanged, bool clearable = false, String? hint, String? error}) =>
        PlDatePicker(
          label: 'Start date',
          value: value,
          onChanged: onChanged,
          clearable: clearable,
          hint: hint,
          errorText: error,
        );

    testWidgets('looks like a text field: 48 dp, card fill, 1 dp border, placeholder and calendar icon', (tester) async {
      await tester.pumpWidget(_app(picker(onChanged: (_) {}, hint: 'When the campaign starts.')));
      expect(find.text('Start date'), findsOneWidget);
      expect(find.text('Select date'), findsOneWidget);
      expect(find.text('When the campaign starts.'), findsOneWidget);
      expect(tester.widget<Text>(find.text('Select date')).style!.color, PlColors.light.inkMuted);
      final field = find.byType(AnimatedContainer);
      expect(tester.getSize(field).height, 48);
      final deco = tester.widget<AnimatedContainer>(field).decoration! as BoxDecoration;
      expect(deco.color, PlColors.light.surface);
      expect((deco.border! as Border).top.color, PlColors.light.borderStrong);
      expect(find.byWidgetPredicate((w) => w is PlIcon && w.icon == PlIcons.calendar), findsOneWidget);
    });

    testWidgets('shows the value as 19 Nov 2026; formatDate overrides it', (tester) async {
      await tester.pumpWidget(_app(picker(value: DateTime(2026, 11, 19), onChanged: (_) {})));
      expect(find.text('19 Nov 2026'), findsOneWidget);
      await tester.pumpWidget(
        _app(
          PlDatePicker(value: DateTime(2026, 11, 19), onChanged: (_) {}, formatDate: (d) => '${d.day}/${d.month}'),
        ),
      );
      expect(find.text('19/11'), findsOneWidget);
    });

    testWidgets('opens a bottom sheet with the calendar; tapping a day picks it and closes', (tester) async {
      final picked = <DateTime?>[];
      await tester.pumpWidget(_app(picker(onChanged: picked.add)));
      await tester.tap(find.text('Select date'));
      await tester.pumpAndSettle();
      expect(find.byType(PlCalendar), findsOneWidget);
      expect(find.byType(PlBottomSheet), findsOneWidget);
      final now = DateTime.now();
      await tester.tap(find.descendant(of: find.byType(PlCalendar), matching: find.text('15')));
      await tester.pumpAndSettle();
      expect(find.byType(PlCalendar), findsNothing);
      expect(picked, [DateTime(now.year, now.month, 15)]);
    });

    testWidgets('closing the sheet without a pick changes nothing', (tester) async {
      final picked = <DateTime?>[];
      await tester.pumpWidget(_app(picker(onChanged: picked.add)));
      await tester.tap(find.text('Select date'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(187, 20)); // on the scrim
      await tester.pumpAndSettle();
      expect(find.byType(PlCalendar), findsNothing);
      expect(picked, isEmpty);
    });

    testWidgets('the sheet fits a 360 dp phone with 48 dp wide day cells', (tester) async {
      await tester.pumpWidget(_app(picker(onChanged: (_) {}), width: 360));
      await tester.tap(find.text('Select date'));
      await tester.pumpAndSettle();
      final width = tester.getSize(find.byType(PlCalendar)).width;
      expect(width / 7, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });

    testWidgets('clearable: a clear button shows only while a date is set and reports null', (tester) async {
      final picked = <DateTime?>[];
      await tester.pumpWidget(_app(picker(clearable: true, onChanged: picked.add)));
      expect(find.bySemanticsLabel('Clear date'), findsNothing);
      await tester.pumpWidget(_app(picker(value: DateTime(2026, 11, 19), clearable: true, onChanged: picked.add)));
      await tester.tap(find.bySemanticsLabel('Clear date'));
      expect(picked, [null]);
      expect(find.byType(PlCalendar), findsNothing); // the clear tap did not open the sheet
    });

    testWidgets('error turns the edge danger-text and replaces the hint; disabled is 40% and does not open', (
      tester,
    ) async {
      await tester.pumpWidget(_app(picker(onChanged: (_) {}, hint: 'hint', error: 'Pick a date.')));
      expect(find.text('hint'), findsNothing);
      final deco = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration! as BoxDecoration;
      expect((deco.border! as Border).top.color, PlColors.light.dangerText);
      await tester.pumpWidget(_app(picker(onChanged: null)));
      await tester.tap(find.text('Select date'));
      await tester.pumpAndSettle();
      expect(find.byType(PlCalendar), findsNothing);
      expect(tester.widget<Opacity>(find.byType(Opacity).first).opacity, PlOpacity.disabled);
    });

    testWidgets('screen readers hear one button: label, value, then hint', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(picker(value: DateTime(2026, 11, 19), onChanged: (_) {}, hint: 'Starts at 00:00')));
      expect(find.bySemanticsLabel('Start date, 19 Nov 2026, Starts at 00:00'), findsOneWidget);
      handle.dispose();
    });
  });

  group('PlDateRangePicker', () {
    testWidgets('two taps pick the range and close; the value reads start – end', (tester) async {
      final picked = <PlDateRange?>[];
      await tester.pumpWidget(_app(PlDateRangePicker(label: 'Report period', value: null, onChanged: picked.add)));
      expect(find.text('Select dates'), findsOneWidget);
      await tester.tap(find.text('Select dates'));
      await tester.pumpAndSettle();
      final calendar = find.byType(PlCalendar);
      await tester.tap(find.descendant(of: calendar, matching: find.text('10')));
      await tester.pumpAndSettle();
      expect(find.byType(PlCalendar), findsOneWidget); // still open after the first end
      await tester.tap(find.descendant(of: calendar, matching: find.text('14')));
      await tester.pumpAndSettle();
      expect(find.byType(PlCalendar), findsNothing);
      final now = DateTime.now();
      expect(picked.single, PlDateRange(DateTime(now.year, now.month, 10), DateTime(now.year, now.month, 14)));
    });

    testWidgets('value text, single date while only the start is known, and the en dash', (tester) async {
      await tester.pumpWidget(
        _app(PlDateRangePicker(value: PlDateRange(DateTime(2026, 11, 19), DateTime(2026, 11, 26)), onChanged: (_) {})),
      );
      expect(find.text('19 Nov 2026 – 26 Nov 2026'), findsOneWidget);
      await tester.pumpWidget(_app(PlDateRangePicker(value: PlDateRange(DateTime(2026, 11, 19)), onChanged: (_) {})));
      expect(find.text('19 Nov 2026'), findsOneWidget);
    });

    testWidgets('presets apply at once and close the sheet', (tester) async {
      final picked = <PlDateRange?>[];
      await tester.pumpWidget(
        _app(PlDateRangePicker(value: null, onChanged: picked.add, presets: PlDateRangePreset.defaults())),
      );
      await tester.tap(find.text('Select dates'));
      await tester.pumpAndSettle();
      expect(find.text('Today'), findsOneWidget);
      await tester.tap(find.text('Last 7 days'));
      await tester.pumpAndSettle();
      expect(find.byType(PlCalendar), findsNothing);
      final r = picked.single!;
      expect(r.end!.difference(r.start).inDays, 6);
    });

    testWidgets('clearable range picker reports null', (tester) async {
      final picked = <PlDateRange?>[];
      await tester.pumpWidget(
        _app(
          PlDateRangePicker(
            value: PlDateRange(DateTime(2026, 11, 19), DateTime(2026, 11, 26)),
            clearable: true,
            onChanged: picked.add,
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Clear dates'));
      expect(picked, [null]);
    });
  });

  group('themes and text scale', () {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('calendar, range and pickers render without overflow (dark: $dark, text scale $scale)', (
          tester,
        ) async {
          await tester.pumpWidget(
            _app(
              Column(
                children: [
                  PlCalendar.single(selected: _today, onChanged: (_) {}, today: _today),
                  PlCalendar.range(
                    selectedRange: PlDateRange(DateTime(2026, 11, 10), DateTime(2026, 11, 25)),
                    onChanged: (_) {},
                    today: _today,
                  ),
                  PlDatePicker(label: 'Start date', value: _today, onChanged: (_) {}, clearable: true),
                  PlDateRangePicker(
                    label: 'Report period',
                    value: PlDateRange(DateTime(2026, 11, 19), DateTime(2026, 11, 26)),
                    onChanged: (_) {},
                    clearable: true,
                  ),
                ],
              ),
              theme: dark ? PlaylogTheme.dark() : PlaylogTheme.light(),
              textScale: scale,
            ),
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
