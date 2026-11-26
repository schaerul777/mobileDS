import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';

Widget _app(Widget child, {ThemeData? theme, double textScale = 1, double width = 375}) => MaterialApp(
  theme: theme ?? PlaylogTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(size: Size(width, 914), textScaler: TextScaler.linear(textScale)),
    child: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: width - 32, child: child),
        ),
      ),
    ),
  ),
);

void main() {
  tearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);

  group('PlCheckbox indeterminate', () {
    testWidgets('filled like checked with a 10x2 dash instead of the check; tapping reports true', (tester) async {
      final picked = <bool>[];
      await tester.pumpWidget(
        _app(PlCheckbox(value: false, indeterminate: true, label: 'Select all', onChanged: picked.add)),
      );
      expect(find.byType(PlIcon), findsNothing);
      final dash = find.byWidgetPredicate(
        (w) => w is Container && w.constraints == const BoxConstraints.tightFor(width: 10, height: 2),
      );
      expect(dash, findsOneWidget);
      final box = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration! as BoxDecoration;
      expect(box.color, PlColors.light.primary);
      await tester.tap(find.text('Select all'));
      expect(picked, [true]);
    });

    testWidgets('screen readers hear it as partially checked', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(PlCheckbox(value: false, indeterminate: true, label: 'Select all', onChanged: (_) {})),
      );
      final flags = tester.getSemantics(find.text('Select all')).getSemanticsData().flagsCollection;
      expect(flags.isChecked.name, 'mixed');
      handle.dispose();
    });
  });

  group('PlTextField multiline (textarea)', () {
    testWidgets('at least 80 dp high, text at the top, grows with its content', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(PlTextField(label: 'Notes', multiline: true, controller: controller)));
      final box = find.byType(AnimatedContainer);
      expect(tester.getSize(box).height, 80);
      await tester.enterText(find.byType(TextField), List.generate(12, (i) => 'Line $i').join('\n'));
      await tester.pump();
      expect(tester.getSize(box).height, greaterThan(150));
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.maxLines, isNull);
      expect(field.keyboardType, TextInputType.multiline);
      expect(field.textInputAction, TextInputAction.newline);
    });

    testWidgets('single-line fields are unchanged: still centred in 48 dp', (tester) async {
      await tester.pumpWidget(_app(const PlTextField(label: 'Name', placeholder: 'x')));
      expect(tester.getSize(find.byType(AnimatedContainer)).height, 48);
    });
  });

  group('PlSlider', () {
    Widget slider({
      double value = 0.5,
      ValueChanged<double>? onChanged,
      bool disabled = false,
      double min = 0,
      double max = 1,
      double? step,
    }) {
      return StatefulBuilder(
        builder: (context, setState) {
          var v = value;
          return StatefulBuilder(
            builder: (context, setInner) => PlSlider(
              label: 'Budget',
              showValue: true,
              value: v,
              min: min,
              max: max,
              step: step,
              onChanged: disabled
                  ? null
                  : (nv) {
                      setInner(() => v = nv);
                      onChanged?.call(nv);
                    },
            ),
          );
        },
      );
    }

    Finder track() => find.byWidgetPredicate((w) => w is ColoredBox && w.color == PlColors.light.surfaceSunken);
    Finder range() => find.byWidgetPredicate((w) => w is ColoredBox && w.color == PlColors.light.primary);
    Finder thumb() => find.byWidgetPredicate(
      (w) => w is Container && w.constraints == const BoxConstraints.tightFor(width: 20, height: 20),
    );

    testWidgets('geometry: 8 dp square track, 20 dp thumb with a 2 dp primary edge, thumb inside the track', (
      tester,
    ) async {
      await tester.pumpWidget(_app(slider(value: 0)));
      await tester.pumpAndSettle();
      final t = tester.getRect(track());
      expect(t.height, 8);
      expect(t.width, 375 - 32);
      final th = tester.getRect(thumb());
      expect(th.size, const Size(20, 20));
      expect(th.left, closeTo(t.left, 0.5)); // at min the thumb's left edge is the track's left edge
      final deco = tester.widget<Container>(thumb()).decoration! as BoxDecoration;
      expect(deco.borderRadius, BorderRadius.circular(4));
      expect((deco.border! as Border).top.color, PlColors.light.primary);
      expect((deco.border! as Border).top.width, 2);
      expect(deco.color, PlColors.light.surface);
    });

    testWidgets('at max the thumb stays inside the track; the range fills up to the thumb centre', (tester) async {
      await tester.pumpWidget(_app(slider(value: 1)));
      await tester.pumpAndSettle();
      final t = tester.getRect(track());
      final th = tester.getRect(thumb());
      expect(th.right, closeTo(t.right, 0.5));
      expect(tester.getRect(range()).right, closeTo(th.center.dx, 0.5));
    });

    testWidgets('dragging follows the finger exactly (no easing) and snaps to the step', (tester) async {
      final values = <double>[];
      await tester.pumpWidget(_app(slider(value: 0, min: 0, max: 100, step: 10, onChanged: values.add)));
      final t = tester.getRect(track());
      final start = Offset(t.left + 10, tester.getCenter(thumb()).dy);
      final gesture = await tester.startGesture(start);
      await gesture.moveTo(Offset(t.left + 10 + (t.width - 20) * 0.5, start.dy));
      await tester.pump();
      expect(values.last, 50);
      // The range already reaches the thumb: no animation while dragging.
      expect(tester.getRect(range()).right, closeTo(tester.getCenter(thumb()).dx, 0.5));
      await gesture.moveTo(Offset(t.left + 10 + (t.width - 20) * 0.73, start.dy));
      await tester.pump();
      expect(values.last, 70);
      await gesture.up();
      expect(find.text('70'), findsOneWidget);
    });

    testWidgets('a tap on the track moves the thumb there', (tester) async {
      final values = <double>[];
      await tester.pumpWidget(_app(slider(value: 0, min: 0, max: 100, step: 1, onChanged: values.add)));
      final t = tester.getRect(track());
      await tester.tapAt(Offset(t.left + 10 + (t.width - 20) * 0.25, t.center.dy));
      await tester.pumpAndSettle();
      expect(values.last, 25);
    });

    testWidgets('keyboard: arrows step, Page Up/Down take a large step, Home and End jump', (tester) async {
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      final values = <double>[];
      await tester.pumpWidget(_app(slider(value: 50, min: 0, max: 100, step: 5, onChanged: values.add)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pump(); // rebuild with the new value before the next key
      }

      await press(LogicalKeyboardKey.arrowRight);
      await press(LogicalKeyboardKey.arrowUp);
      await press(LogicalKeyboardKey.arrowLeft);
      expect(values, [55, 60, 55]);
      await press(LogicalKeyboardKey.pageUp);
      expect(values.last, 100); // 55 + 10 steps, clamped to max
      await press(LogicalKeyboardKey.home);
      expect(values.last, 0);
      await press(LogicalKeyboardKey.end);
      expect(values.last, 100);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'PlSlider thumb 0');
      expect(find.byType(PlFocusRing).evaluate().any((e) => (e.widget as PlFocusRing).visible), isTrue);
    });

    testWidgets('screen readers get a slider with value and increase/decrease actions', (tester) async {
      final handle = tester.ensureSemantics();
      final values = <double>[];
      await tester.pumpWidget(_app(slider(value: 40, min: 0, max: 100, step: 10, onChanged: values.add)));
      final node = tester.getSemantics(find.byWidgetPredicate((w) => w is Semantics && w.properties.slider == true));
      expect(node.label, 'Budget');
      expect(node.value, '40');
      expect(node.increasedValue, '50');
      expect(node.decreasedValue, '30');
      tester.semantics.increase(find.semantics.byLabel('Budget'));
      await tester.pump();
      expect(values.last, 50);
      handle.dispose();
    });

    testWidgets('disabled ignores input at 40%', (tester) async {
      final values = <double>[];
      await tester.pumpWidget(_app(slider(disabled: true, onChanged: values.add)));
      final t = tester.getRect(track());
      await tester.tapAt(Offset(t.left + 30, t.center.dy));
      expect(values, isEmpty);
      expect(tester.widget<Opacity>(find.byType(Opacity).first).opacity, PlOpacity.disabled);
    });

    testWidgets('label left and value right above the track', (tester) async {
      await tester.pumpWidget(_app(slider(value: 0.5, min: 0, max: 1000, step: 10)));
      expect(find.text('Budget'), findsOneWidget);
      expect(find.text('0.5'), findsOneWidget);
      final label = tester.getRect(find.text('Budget'));
      final value = tester.getRect(find.text('0.5'));
      expect(value.left, greaterThan(label.right));
      expect(value.bottom, lessThanOrEqualTo(tester.getRect(track()).top));
    });
  });

  group('PlRangeSlider', () {
    testWidgets('two named thumbs that cannot cross; fill runs between them', (tester) async {
      final picked = <RangeValues>[];
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) {
              var v = const RangeValues(20, 60);
              return StatefulBuilder(
                builder: (context, setInner) => PlRangeSlider(
                  label: 'Price',
                  showValue: true,
                  min: 0,
                  max: 100,
                  step: 5,
                  values: v,
                  thumbLabels: const ['Minimum price', 'Maximum price'],
                  onChanged: (nv) {
                    setInner(() => v = nv);
                    picked.add(nv);
                  },
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('20 – 60'), findsOneWidget);
      final thumbs = find.byWidgetPredicate(
        (w) => w is Container && w.constraints == const BoxConstraints.tightFor(width: 20, height: 20),
      );
      expect(thumbs, findsNWidgets(2));
      final track = tester.getRect(
        find.byWidgetPredicate((w) => w is ColoredBox && w.color == PlColors.light.surfaceSunken),
      );
      final fill = tester.getRect(find.byWidgetPredicate((w) => w is ColoredBox && w.color == PlColors.light.primary));
      expect(fill.left, closeTo(tester.getCenter(thumbs.first).dx, 0.5));
      expect(fill.right, closeTo(tester.getCenter(thumbs.last).dx, 0.5));

      // Drag the lower thumb far past the upper one: it stops at the upper value.
      final from = tester.getCenter(thumbs.first);
      final gesture = await tester.startGesture(from);
      await gesture.moveTo(Offset(track.right - 12, from.dy));
      await tester.pump();
      expect(picked.last.start, lessThanOrEqualTo(picked.last.end));
      expect(picked.last, const RangeValues(60, 60));
      await gesture.up();
    });

    testWidgets('each thumb is a separate named slider for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          PlRangeSlider(
            values: const RangeValues(0.2, 0.8),
            onChanged: (_) {},
            thumbLabels: const ['Minimum price', 'Maximum price'],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Minimum price'), findsOneWidget);
      expect(find.bySemanticsLabel('Maximum price'), findsOneWidget);
      handle.dispose();
    });
  });

  group('PlToggleGroup', () {
    Widget group({
      Set<String> initial = const {},
      bool multiple = false,
      PlToggleVariant variant = PlToggleVariant.outline,
      double spacing = 0,
      ValueChanged<Set<String>>? sink,
      bool disabled = false,
    }) => StatefulBuilder(
      builder: (context, setState) {
        var selected = initial;
        return StatefulBuilder(
          builder: (context, setInner) => PlToggleGroup<String>(
            semanticLabel: 'View',
            multiple: multiple,
            variant: variant,
            spacing: spacing,
            selected: selected,
            onChanged: disabled
                ? null
                : (s) {
                    setInner(() => selected = s);
                    sink?.call(s);
                  },
            items: const [
              PlToggleItem(value: 'list', label: 'List', icon: PlIcons.clipboard),
              PlToggleItem(value: 'grid', label: 'Grid'),
              PlToggleItem(value: 'map', label: 'Map', enabled: false),
            ],
          ),
        );
      },
    );

    testWidgets('single mode: choosing replaces the selection; tapping the selected item turns it off', (tester) async {
      final picked = <Set<String>>[];
      await tester.pumpWidget(_app(group(sink: picked.add)));
      Future<void> tap(String text) async {
        await tester.tap(find.text(text), warnIfMissed: false);
        await tester.pump(); // rebuild with the new selection before the next tap
      }

      await tap('List');
      await tap('Grid');
      await tap('Grid');
      await tap('Map'); // disabled
      expect(picked, [
        {'list'},
        {'grid'},
        <String>{},
      ]);
    });

    testWidgets('multiple mode: items switch on and off independently', (tester) async {
      final picked = <Set<String>>[];
      await tester.pumpWidget(_app(group(multiple: true, sink: picked.add)));
      for (final t in ['List', 'Grid', 'List']) {
        await tester.tap(find.text(t));
        await tester.pump(); // rebuild with the new selection before the next tap
      }
      expect(picked, [
        {'list'},
        {'list', 'grid'},
        {'grid'},
      ]);
    });

    testWidgets('on items are surface-selected with ink-heading text; items are 48 dp high', (tester) async {
      await tester.pumpWidget(_app(group(initial: const {'grid'})));
      final grid = find.ancestor(of: find.text('Grid'), matching: find.byType(AnimatedContainer));
      expect(
        (tester.widget<AnimatedContainer>(grid).decoration! as BoxDecoration).color,
        PlColors.light.surfaceSelected,
      );
      expect(tester.widget<Text>(find.text('Grid')).style!.color, PlColors.light.inkHeading);
      expect(tester.widget<Text>(find.text('List')).style!.color, PlColors.light.ink);
      expect(tester.getSize(grid).height, 48);
    });

    testWidgets('joined: one outer 4 dp outline with 1 dp dividers; separate items each carry their own edge', (
      tester,
    ) async {
      await tester.pumpWidget(_app(group()));
      final dividers = find.byWidgetPredicate(
        (w) => w is Container && w.color == PlColors.light.borderStrong && w.constraints?.maxWidth == 1,
      );
      expect(dividers, findsNWidgets(2));
      final outline = tester.widget<DecoratedBox>(find.byType(DecoratedBox).first).decoration as BoxDecoration;
      expect(outline.borderRadius, BorderRadius.circular(4));

      await tester.pumpWidget(_app(group(spacing: 8)));
      expect(dividers, findsNothing);
      final first = tester.getRect(find.ancestor(of: find.text('List'), matching: find.byType(AnimatedContainer)));
      final second = tester.getRect(find.ancestor(of: find.text('Grid'), matching: find.byType(AnimatedContainer)));
      expect(second.left - first.right, 8);
    });

    testWidgets('screen readers hear each item as a button that is selected or not', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(group(initial: const {'list'})));
      final list = tester.getSemantics(find.text('List')).getSemanticsData();
      expect(list.flagsCollection.isButton, isTrue);
      expect(list.flagsCollection.isSelected.name, 'isTrue');
      expect(tester.getSemantics(find.text('Grid')).getSemanticsData().flagsCollection.isSelected.name, 'isFalse');
      expect(tester.getSemantics(find.text('Map')).getSemanticsData().flagsCollection.isEnabled.name, 'isFalse');
      handle.dispose();
    });

    testWidgets('right and left arrows move focus between items', (tester) async {
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      await tester.pumpWidget(_app(group(multiple: true)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final first = FocusManager.instance.primaryFocus;
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isNot(first));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, first);
    });

    testWidgets('expand shares the width; both variants render in both themes at 200% text', (tester) async {
      for (final theme in [PlaylogTheme.light(), PlaylogTheme.dark()]) {
        for (final v in PlToggleVariant.values) {
          await tester.pumpWidget(
            _app(
              PlToggleGroup<String>(
                expand: true,
                variant: v,
                selected: const {'a'},
                onChanged: (_) {},
                items: const [
                  PlToggleItem(value: 'a', label: 'Daily'),
                  PlToggleItem(value: 'b', label: 'Weekly'),
                  PlToggleItem(value: 'c', label: 'Monthly'),
                ],
              ),
              theme: theme,
              textScale: 2,
              width: 360,
            ),
          );
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets('a hugging group is only as wide as its items, even in a full-width parent', (tester) async {
      await tester.pumpWidget(
        _app(
          PlToggleGroup<String>(
            selected: const {},
            onChanged: (_) {},
            items: const [
              PlToggleItem(value: 'a', label: 'Day'),
              PlToggleItem(value: 'b', label: 'Week'),
            ],
          ),
        ),
      );
      // A full-width parent forces the widget's own box to full width; what is drawn (and hit) is the group.
      final group = tester.getRect(find.byType(ClipRRect));
      expect(group.width, lessThan(200));
      expect(group.left, closeTo(16, 1));
    });

    testWidgets('a hugging group with icons shrinks instead of overflowing at 200% text on a phone', (tester) async {
      await tester.pumpWidget(
        _app(
          PlToggleGroup<String>(
            selected: const {'list'},
            onChanged: (_) {},
            items: const [
              PlToggleItem(value: 'list', label: 'List', icon: PlIcons.clipboard),
              PlToggleItem(value: 'grid', label: 'Grid', icon: PlIcons.browser),
              PlToggleItem(value: 'map', label: 'Map', icon: PlIcons.location),
            ],
          ),
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(PlToggleGroup<String>)).width, lessThanOrEqualTo(375 - 32));
    });

    testWidgets('disabled group ignores taps', (tester) async {
      final picked = <Set<String>>[];
      await tester.pumpWidget(_app(group(disabled: true, sink: picked.add)));
      await tester.tap(find.text('List'), warnIfMissed: false);
      expect(picked, isEmpty);
    });
  });

  group('PlAccordion', () {
    Widget accordion({bool multiple = false, Set<int> open = const {}, ValueChanged<Set<int>>? sink}) => PlAccordion(
      multiple: multiple,
      initiallyOpen: open,
      onChanged: sink,
      items: const [
        PlAccordionItem(title: 'How is reach counted?', child: Text('Unique devices seen near a screen.')),
        PlAccordionItem(title: 'How often is data updated?', child: Text('Every 15 minutes.')),
        PlAccordionItem(title: 'Archived question', child: Text('Hidden.'), enabled: false),
      ],
    );

    testWidgets('opens on tap, closes on a second tap; closed content is not in the tree', (tester) async {
      await tester.pumpWidget(_app(accordion()));
      expect(find.text('Unique devices seen near a screen.'), findsNothing);
      await tester.tap(find.text('How is reach counted?'));
      await tester.pumpAndSettle();
      expect(find.text('Unique devices seen near a screen.'), findsOneWidget);
      await tester.tap(find.text('How is reach counted?'));
      await tester.pumpAndSettle();
      expect(find.text('Unique devices seen near a screen.'), findsNothing);
    });

    testWidgets('one section at a time by default; multiple keeps several open; onChanged reports indexes', (
      tester,
    ) async {
      final reported = <Set<int>>[];
      await tester.pumpWidget(_app(accordion(sink: reported.add)));
      await tester.tap(find.text('How is reach counted?'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('How often is data updated?'));
      await tester.pumpAndSettle();
      expect(find.text('Unique devices seen near a screen.'), findsNothing);
      expect(find.text('Every 15 minutes.'), findsOneWidget);
      expect(reported, [
        {0},
        {1},
      ]);

      await tester.pumpWidget(const SizedBox()); // drop the first accordion's state
      await tester.pumpWidget(_app(accordion(multiple: true, open: const {0, 1})));
      await tester.pumpAndSettle();
      expect(find.text('Unique devices seen near a screen.'), findsOneWidget);
      expect(find.text('Every 15 minutes.'), findsOneWidget);
    });

    testWidgets('trigger: padding 16 0, 14/20 semibold; panel muted with 16 below; 1 dp dividers only between items', (
      tester,
    ) async {
      await tester.pumpWidget(_app(accordion(open: const {0})));
      await tester.pumpAndSettle();
      final title = tester.widget<Text>(find.text('How is reach counted?'));
      expect(title.style!.fontWeight, FontWeight.w600);
      expect(title.style!.color, PlColors.light.ink);
      final triggerHeight = tester.getRect(find.text('How is reach counted?')).height;
      expect(triggerHeight, 20);
      final panelStyle = DefaultTextStyle.of(tester.element(find.text('Unique devices seen near a screen.'))).style;
      expect(panelStyle.color, PlColors.light.inkMuted);
      expect(panelStyle.fontSize, 14);
      final dividers = find.byType(Divider);
      expect(dividers, findsNWidgets(2)); // between three items, none above the first or below the last
      // 16 dp of padding below the panel, then the divider.
      final panelBottom = tester.getRect(find.text('Unique devices seen near a screen.')).bottom;
      expect(tester.getRect(dividers.first).top - panelBottom, closeTo(16, 0.5));
    });

    testWidgets('the chevron turns 180 degrees when open', (tester) async {
      await tester.pumpWidget(_app(accordion()));
      double turns() => tester.widget<AnimatedRotation>(find.byType(AnimatedRotation).first).turns;
      expect(turns(), 0);
      await tester.tap(find.text('How is reach counted?'));
      await tester.pump();
      expect(turns(), 0.5);
    });

    testWidgets('the panel animates its height at 150 ms', (tester) async {
      await tester.pumpWidget(_app(accordion()));
      final before = tester.getSize(find.byType(PlAccordion)).height;
      await tester.tap(find.text('How is reach counted?'));
      await tester.pump(); // the animation starts on this frame
      await tester.pump(const Duration(milliseconds: 75));
      final mid = tester.getSize(find.byType(PlAccordion)).height;
      await tester.pumpAndSettle();
      final after = tester.getSize(find.byType(PlAccordion)).height;
      expect(mid, greaterThan(before));
      expect(mid, lessThan(after));
    });

    testWidgets('screen readers: expanded state on each trigger; keyboard Enter toggles; disabled stays shut', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(accordion(open: const {0})));
      await tester.pumpAndSettle();
      final open = tester.getSemantics(find.text('How is reach counted?')).getSemanticsData();
      expect(open.flagsCollection.isExpanded.name, 'isTrue');
      expect(open.flagsCollection.isButton, isTrue);
      final closed = tester.getSemantics(find.text('How often is data updated?')).getSemanticsData();
      expect(closed.flagsCollection.isExpanded.name, 'isFalse');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Every 15 minutes.'), findsOneWidget);
      await tester.tap(find.text('Archived question'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Hidden.'), findsNothing);
      handle.dispose();
    });

    testWidgets('long titles wrap at 200% text in both themes without overflow', (tester) async {
      for (final theme in [PlaylogTheme.light(), PlaylogTheme.dark()]) {
        await tester.pumpWidget(
          _app(
            SingleChildScrollView(child: accordion(open: const {0, 1})),
            theme: theme,
            textScale: 2,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('PlSeparator', () {
    testWidgets(
      '1 dp in the border color, horizontal fills the width, vertical the height; hidden from screen readers',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            const SizedBox(
              height: 40,
              child: Row(
                children: [
                  Expanded(child: PlSeparator()),
                  PlSeparator(axis: Axis.vertical),
                ],
              ),
            ),
          ),
        );
        final horizontal = tester.getSize(find.byType(PlSeparator).first);
        expect(horizontal.height, 1);
        final vertical = tester.getSize(find.byType(PlSeparator).last);
        expect(vertical, const Size(1, 40));
        final color = tester.widget<ColoredBox>(
          find.descendant(of: find.byType(PlSeparator).first, matching: find.byType(ColoredBox)),
        );
        expect(color.color, PlColors.light.border);
        expect(find.byType(ExcludeSemantics), findsWidgets);
        handle.dispose();
      },
    );
  });
}
