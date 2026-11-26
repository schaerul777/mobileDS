import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';
import 'package:playlog_ui/src/foundation/pl_choice_row.dart' show PlChoiceRow;

Widget _app(Widget child, {ThemeData? theme, double textScale = 1, bool reduceMotion = false}) => MaterialApp(
  theme: theme ?? PlaylogTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(411, 914),
      textScaler: TextScaler.linear(textScale),
      disableAnimations: reduceMotion,
    ),
    child: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(alignment: Alignment.topLeft, child: child),
      ),
    ),
  ),
);

BoxDecoration _deco(WidgetTester tester, Finder f) => tester.widget<AnimatedContainer>(f).decoration! as BoxDecoration;

void main() {
  tearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);

  group('PlSpinner', () {
    testWidgets('announced as a loading status; turns once a second, also under reduced motion', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const PlSpinner(), reduceMotion: true));
      final node = tester.getSemantics(find.byType(PlSpinner)).getSemanticsData();
      expect(node.role, SemanticsRole.status);
      expect(node.label, 'Loading');
      expect(tester.getSize(find.byType(PlSpinner)), const Size(20, 20));
      double turns() => tester
          .widget<RotationTransition>(
            find.descendant(of: find.byType(PlSpinner), matching: find.byType(RotationTransition)),
          )
          .turns
          .value;
      final start = turns();
      await tester.pump(const Duration(milliseconds: 250));
      expect(turns() - start, closeTo(0.25, 0.01));
      handle.dispose();
    });

    testWidgets('decorative when it has no label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const PlSpinner(semanticLabel: null)));
      expect(find.bySemanticsLabel('Loading'), findsNothing);
      handle.dispose();
    });
  });

  group('PlButton loading', () {
    testWidgets('keeps its size, ignores taps, shows a spinner, stays at full opacity', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              PlButton(label: 'Save changes', onPressed: () => taps++),
              PlButton(label: 'Save changes', loading: true, onPressed: () => taps++),
            ],
          ),
        ),
      );
      final normal = tester.getSize(find.byType(AnimatedContainer).first);
      final busy = tester.getSize(find.byType(AnimatedContainer).last);
      expect(busy, normal);
      expect(find.byType(PlSpinner), findsOneWidget);
      await tester.tap(find.byType(PlButton).last);
      expect(taps, 0);
      final opacities = tester.widgetList<Opacity>(find.byType(Opacity)).map((o) => o.opacity);
      expect(opacities.where((o) => o == PlOpacity.disabled), isEmpty);
      await tester.tap(find.byType(PlButton).first);
      expect(taps, 1);
    });

    testWidgets('the label is still read, as unavailable', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(PlButton(label: 'Save', loading: true, onPressed: () {})));
      expect(
        tester.getSemantics(find.text('Save')),
        matchesSemantics(label: 'Save', isButton: true, hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });

    testWidgets('icon-only button shows the spinner in place of the icon', (tester) async {
      await tester.pumpWidget(
        _app(PlButton.icon(icon: PlIcons.save, semanticLabel: 'Save', loading: true, onPressed: () {})),
      );
      expect(find.byType(PlSpinner), findsOneWidget);
      expect(tester.getSize(find.byType(AnimatedContainer)), const Size(48, 48));
    });
  });

  group('PlSnackbar loading', () {
    testWidgets('shows a spinner, stays past 6 seconds, and closes from its controller', (tester) async {
      late ScaffoldFeatureController<SnackBar, SnackBarClosedReason> controller;
      await tester.pumpWidget(
        MaterialApp(
          theme: PlaylogTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => PlButton(
                label: 'Open',
                onPressed: () =>
                    controller = showPlSnackbar(context, title: 'Saving…', status: PlSnackbarStatus.loading),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(PlSpinner), findsOneWidget);
      await tester.pump(const Duration(seconds: 12));
      expect(find.text('Saving…'), findsOneWidget);
      controller.close();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Saving…'), findsNothing);
      expect(find.byType(PlSpinner), findsNothing);
    });
  });

  group('PlRadioGroup', () {
    Widget group({
      String? initial = 'a',
      ValueChanged<String>? sink,
      bool disabled = false,
      String? error,
      List<PlRadioOption<String>>? options,
    }) {
      return StatefulBuilder(
        builder: (context, setState) {
          var value = initial;
          return StatefulBuilder(
            builder: (context, setInner) => PlRadioGroup<String>(
              label: 'Repeat',
              errorText: error,
              value: value,
              onChanged: disabled
                  ? null
                  : (v) {
                      setInner(() => value = v);
                      sink?.call(v);
                    },
              options:
                  options ??
                  const [
                    PlRadioOption(value: 'a', label: 'Daily'),
                    PlRadioOption(value: 'b', label: 'Weekly', enabled: false),
                    PlRadioOption(value: 'c', label: 'Monthly', description: 'On the 1st'),
                  ],
            ),
          );
        },
      );
    }

    testWidgets('tapping a row selects it; the dot shows only on the selected circle', (tester) async {
      final picked = <String>[];
      await tester.pumpWidget(_app(group(sink: picked.add)));
      Finder dot() => find.byWidgetPredicate(
        (w) => w is Container && w.constraints == const BoxConstraints.tightFor(width: 6, height: 6),
      );
      expect(dot(), findsOneWidget);
      expect(tester.getSize(find.byType(AnimatedContainer).first), const Size(18, 18));
      await tester.tap(find.text('Monthly'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(picked, ['c']);
      expect(dot(), findsOneWidget);
      await tester.tap(find.text('Weekly'), warnIfMissed: false); // disabled
      expect(picked, ['c']);
    });

    testWidgets('options are 12 dp apart; checked fills primary with a primary-foreground dot', (tester) async {
      await tester.pumpWidget(_app(group()));
      final rows = tester.widgetList(find.byType(PlChoiceRow)).map((w) => tester.getRect(find.byWidget(w))).toList();
      expect(rows[1].top - rows[0].bottom, 12);
      expect(rows[2].top - rows[1].bottom, 12);
      final checked = _deco(tester, find.byType(AnimatedContainer).first);
      expect(checked.color, PlColors.light.primary);
      expect(checked.shape, BoxShape.circle);
      final dot = tester.widget<Container>(
        find.byWidgetPredicate(
          (w) => w is Container && w.constraints == const BoxConstraints.tightFor(width: 6, height: 6),
        ),
      );
      expect((dot.decoration! as BoxDecoration).color, PlColors.light.onPrimary);
    });

    testWidgets('screen readers get a radio group of mutually exclusive items', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(group()));
      final root = tester.getSemantics(find.text('Repeat').first);
      expect(find.bySemanticsLabel('Daily'), findsOneWidget);
      final daily = tester.getSemantics(find.text('Daily')).getSemanticsData();
      expect(daily.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(daily.flagsCollection.isChecked.name, 'isTrue');
      final weekly = tester.getSemantics(find.text('Weekly')).getSemanticsData();
      expect(weekly.flagsCollection.isChecked.name, 'isFalse');
      expect(weekly.flagsCollection.isEnabled.name, 'isFalse');
      expect(root.getSemanticsData().label, contains('Repeat'));
      handle.dispose();
    });

    testWidgets('keyboard: Tab reaches only the selected option; arrows move selection, skip disabled, wrap', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      final picked = <String>[];
      await tester.pumpWidget(_app(group(sink: picked.add)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'PlRadioOption 0');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown); // skips the disabled Weekly
      await tester.pump();
      expect(picked, ['c']);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'PlRadioOption 2');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown); // wraps to Daily
      await tester.pump();
      expect(picked, ['c', 'a']);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp); // wraps back to Monthly
      await tester.pump();
      expect(picked, ['c', 'a', 'c']);
    });

    testWidgets('error: every circle edge turns danger-text and the message shows', (tester) async {
      await tester.pumpWidget(_app(group(initial: null, error: 'Choose one.')));
      expect(find.text('Choose one.'), findsOneWidget);
      for (final w in tester.widgetList<AnimatedContainer>(find.byType(AnimatedContainer))) {
        expect(((w.decoration! as BoxDecoration).border! as Border).top.color, PlColors.light.dangerText);
      }
    });

    testWidgets('disabled group ignores taps at 40%', (tester) async {
      final picked = <String>[];
      await tester.pumpWidget(_app(group(disabled: true, sink: picked.add)));
      await tester.tap(find.text('Monthly'), warnIfMissed: false);
      expect(picked, isEmpty);
    });

    testWidgets('renders in both themes at 200% text', (tester) async {
      for (final theme in [PlaylogTheme.light(), PlaylogTheme.dark()]) {
        await tester.pumpWidget(_app(SingleChildScrollView(child: group()), theme: theme, textScale: 2));
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('PlSelect', () {
    const options = [
      PlSelectOption(value: 'jkt', label: 'Jakarta', description: '42 screens', icon: PlIcons.location),
      PlSelectOption(value: 'bdg', label: 'Bandung'),
      PlSelectOption(value: 'sub', label: 'Surabaya', enabled: false),
    ];

    Widget select({String? initial, ValueChanged<String>? sink, bool disabled = false, String? error, String? hint}) {
      return StatefulBuilder(
        builder: (context, setState) {
          var value = initial;
          return StatefulBuilder(
            builder: (context, setInner) => PlSelect<String>(
              label: 'City',
              placeholder: 'Choose a city',
              hint: hint,
              errorText: error,
              value: value,
              options: options,
              onChanged: disabled
                  ? null
                  : (v) {
                      setInner(() => value = v);
                      sink?.call(v);
                    },
            ),
          );
        },
      );
    }

    testWidgets('looks like an input: 48 high, chevron 16 dp at 10 dp from the right, muted placeholder', (
      tester,
    ) async {
      await tester.pumpWidget(_app(SizedBox(width: 300, child: select())));
      final trigger = tester.getRect(find.byType(AnimatedContainer));
      expect(trigger.height, 48);
      final chevron = tester.getRect(find.byType(PlIcon));
      expect(chevron.size, const Size(16, 16));
      expect(trigger.right - chevron.right, 10 + 1); // 10 dp + the 1 dp border
      expect(tester.widget<Text>(find.text('Choose a city')).style!.color, PlColors.light.inkMuted);
      expect(_deco(tester, find.byType(AnimatedContainer)).color, PlColors.light.surface);
    });

    testWidgets('tap opens the options in a bottom sheet; choosing closes it and shows the value', (tester) async {
      final picked = <String>[];
      await tester.pumpWidget(_app(select(sink: picked.add)));
      await tester.tap(find.text('Choose a city'));
      await tester.pumpAndSettle();
      expect(find.byType(PlBottomSheet), findsOneWidget);
      expect(find.text('Jakarta'), findsOneWidget);
      expect(find.text('42 screens'), findsOneWidget);
      await tester.tap(find.text('Bandung'));
      await tester.pumpAndSettle();
      expect(find.byType(PlBottomSheet), findsNothing);
      expect(picked, ['bdg']);
      expect(find.text('Bandung'), findsOneWidget);
      expect(find.text('Choose a city'), findsNothing);
    });

    testWidgets('the selected option is highlighted with a check; a disabled option cannot be chosen', (tester) async {
      final picked = <String>[];
      await tester.pumpWidget(_app(select(initial: 'jkt', sink: picked.add)));
      await tester.tap(find.text('Jakarta').first);
      await tester.pumpAndSettle();
      final selectedRow = find.ancestor(of: find.text('Jakarta').last, matching: find.byType(PlListItem));
      expect(tester.widget<PlListItem>(selectedRow).selected, isTrue);
      expect(find.descendant(of: selectedRow, matching: find.byType(PlIcon)), findsNWidgets(2)); // location + check
      await tester.tap(find.text('Surabaya'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(picked, isEmpty);
    });

    testWidgets('dismissing the sheet leaves the value unchanged', (tester) async {
      final picked = <String>[];
      await tester.pumpWidget(_app(select(initial: 'bdg', sink: picked.add)));
      await tester.tap(find.text('Bandung'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 40)); // the scrim above the sheet
      await tester.pumpAndSettle();
      expect(find.byType(PlBottomSheet), findsNothing);
      expect(picked, isEmpty);
    });

    testWidgets('error replaces the hint and turns the edge danger-text; disabled select does not open', (
      tester,
    ) async {
      await tester.pumpWidget(_app(select(hint: 'Hint', error: 'Pick a city.')));
      expect(find.text('Hint'), findsNothing);
      expect(find.text('Pick a city.'), findsOneWidget);
      final border = _deco(tester, find.byType(AnimatedContainer)).border! as Border;
      expect(border.top.color, PlColors.light.dangerText);

      await tester.pumpWidget(_app(select(disabled: true)));
      await tester.tap(find.text('Choose a city'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(PlBottomSheet), findsNothing);
      expect(tester.widget<Opacity>(find.byType(Opacity).first).opacity, PlOpacity.disabled);
    });

    testWidgets('screen readers get one button node with label, value and hint', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(select(initial: 'bdg', hint: 'Where it runs')));
      final node = tester.getSemantics(find.text('City'));
      expect(node.label, contains('City'));
      expect(node.label, contains('Bandung'));
      expect(node.label, contains('Where it runs'));
      expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
      handle.dispose();
    });

    testWidgets('keyboard: Enter on the focused select opens the sheet', (tester) async {
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      await tester.pumpWidget(_app(select()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(PlBottomSheet), findsOneWidget);
    });
  });

  group('PlAvatar', () {
    test('initials: two letters at most, one for single names', () {
      expect(PlAvatar.initialsOf('Dewi Lestari'), 'DL');
      expect(PlAvatar.initialsOf('dewi'), 'D');
      expect(PlAvatar.initialsOf('  Budi   Santoso Putra '), 'BP');
      expect(PlAvatar.initialsOf(''), '');
    });

    testWidgets('sizes 24 / 32 / 40; initials on surface-hover in ink-heading; 12/16 semibold, 14/20 for lg', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          Row(
            children: [for (final s in PlAvatarSize.values) PlAvatar(name: 'Dewi Lestari', size: s)],
          ),
        ),
      );
      final sizes = tester
          .widgetList(find.byType(PlAvatar))
          .map((w) => tester.getSize(find.byWidget(w)).width)
          .toList();
      expect(sizes, [24, 32, 40]);
      final texts = tester.widgetList<Text>(find.text('DL')).toList();
      expect(texts[0].style!.fontSize, 12);
      expect(texts[2].style!.fontSize, 14);
      expect(texts[0].style!.fontWeight, FontWeight.w600);
      expect(texts[0].style!.color, PlColors.light.inkHeading);
      final disc = tester.widget<Container>(
        find.descendant(of: find.byType(PlAvatar).first, matching: find.byType(Container)).first,
      );
      expect((disc.decoration! as BoxDecoration).color, PlColors.light.surfaceHover);
      expect((disc.decoration! as BoxDecoration).shape, BoxShape.circle);
    });

    testWidgets('status dot: size per avatar size, bottom right, ringed in the page background; announced', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(const PlAvatar(name: 'Dewi Lestari', status: PlAvatarStatus.online, statusLabel: 'Online')),
      );
      final avatar = tester.getRect(find.byType(PlAvatar));
      final dot = find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).color == PlColors.light.success,
      );
      expect(dot, findsOneWidget);
      final rect = tester.getRect(dot);
      expect(rect.size, const Size(10 + 4, 10 + 4)); // 10 dp dot + 2 dp ring each side
      expect(rect.right - avatar.right, 2);
      expect(rect.bottom - avatar.bottom, 2);
      final ring = ((tester.widget<Container>(dot).decoration! as BoxDecoration).border! as Border).top;
      expect(ring.color, PlColors.light.bg);
      expect(ring.width, 2);
      expect(find.bySemanticsLabel('Dewi Lestari, Online'), findsOneWidget);
      handle.dispose();
    });

    test('a status dot without screen-reader words is rejected', () {
      expect(() => PlAvatar(name: 'Dewi', status: PlAvatarStatus.busy), throwsAssertionError);
    });

    testWidgets('a photo that fails to load falls back to the initials', (tester) async {
      await tester.pumpWidget(
        _app(const PlAvatar(name: 'Dewi Lestari', image: NetworkImage('https://example.invalid/x.png'))),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('DL'), findsOneWidget);
    });

    testWidgets('as a list row leading widget: not clipped or resized, vertically centred', (tester) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 360,
            child: PlListItem(
              leading: const PlAvatar(name: 'Dewi Lestari', status: PlAvatarStatus.online, statusLabel: 'Online'),
              title: 'Dewi Lestari',
              description: 'Campaign manager',
              onTap: () {},
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(PlAvatar)), const Size(32, 32));
      final row = tester.getRect(find.byType(PlListItem));
      expect(tester.getRect(find.byType(PlAvatar)).center.dy, closeTo(row.center.dy, 0.5));
      expect(find.byType(ClipRRect), findsNothing);
    });

    testWidgets('group: avatars overlap by 8 dp, ringed; the rest collapse into a +N count', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const PlAvatarGroup(
            max: 2,
            avatars: [
              PlAvatar(name: 'Dewi Lestari'),
              PlAvatar(name: 'Budi Santoso'),
              PlAvatar(name: 'Citra Ayu'),
              PlAvatar(name: 'Eko Putra'),
            ],
          ),
        ),
      );
      // 2 avatars + the count, each 32 dp, overlapping by 8: 3 * 32 - 2 * 8.
      expect(tester.getSize(find.byType(PlAvatarGroup)).width, 80);
      expect(find.text('+2'), findsOneWidget);
      expect(find.text('CA'), findsNothing);
      expect(find.bySemanticsLabel('2 more'), findsOneWidget);
      expect(find.bySemanticsLabel('Dewi Lestari'), findsOneWidget);
      handle.dispose();
    });
  });
}
