import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';

Widget _app(Widget child, {ThemeData? theme, double textScale = 1}) => MaterialApp(
  theme: theme ?? PlaylogTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(size: const Size(411, 914), textScaler: TextScaler.linear(textScale)),
    child: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(alignment: Alignment.topLeft, child: child),
      ),
    ),
  ),
);

BoxDecoration _decoOf(WidgetTester tester, Finder container) =>
    tester.widget<Container>(container).decoration! as BoxDecoration;

void main() {
  tearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);

  group('PlBadge', () {
    testWidgets('22 high, radius 2, hugs its label, text centred vertically', (tester) async {
      await tester.pumpWidget(_app(const PlBadge(label: 'Live')));
      final box = tester.getRect(find.byType(PlBadge));
      expect(box.height, 22);
      expect(box.width, lessThan(80));
      final text = tester.getRect(find.text('Live'));
      expect(text.center.dy, closeTo(box.center.dy, 0.5));
      final deco = _decoOf(tester, find.descendant(of: find.byType(PlBadge), matching: find.byType(Container)).first);
      expect(deco.borderRadius, BorderRadius.circular(2));
    });

    testWidgets('status variants use *-surface fill and *-text words', (tester) async {
      await tester.pumpWidget(_app(const PlBadge(label: 'Paused', variant: PlBadgeVariant.warning, dot: true)));
      const c = PlColors.light;
      final deco = _decoOf(tester, find.descendant(of: find.byType(PlBadge), matching: find.byType(Container)).first);
      expect(deco.color, c.warningSurface);
      expect(tester.widget<Text>(find.text('Paused')).style!.color, c.warningText);
    });

    testWidgets('all variants render in both themes at 200% text', (tester) async {
      for (final theme in [PlaylogTheme.light(), PlaylogTheme.dark()]) {
        await tester.pumpWidget(
          _app(
            Wrap(
              children: [for (final v in PlBadgeVariant.values) PlBadge(label: v.name, variant: v, dot: true)],
            ),
            theme: theme,
            textScale: 2,
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('PlCard', () {
    testWidgets('header, content and footer with 16 top, 24 sides and bottom', (tester) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 360,
            child: PlCard(
              title: 'Impressions',
              description: 'Last 7 days',
              actions: [
                PlButton.icon(
                  icon: PlIcons.more,
                  semanticLabel: 'More',
                  variant: PlButtonVariant.ghost,
                  size: PlButtonSize.sm,
                  onPressed: () {},
                ),
              ],
              footer: const Text('Updated 5 min ago'),
              child: const Text('1.2M'),
            ),
          ),
        ),
      );
      final card = tester.getRect(find.byType(PlCard));
      final title = tester.getRect(find.text('Impressions'));
      expect(title.left - card.left, 24 + 1); // side padding + 1 dp border
      expect(title.top - card.top, 16 + 1);
      final footer = tester.getRect(find.text('Updated 5 min ago'));
      expect(card.bottom - footer.bottom, 24 + 1);
      final deco = _decoOf(tester, find.descendant(of: find.byType(PlCard), matching: find.byType(Container)).first);
      expect(deco.borderRadius, BorderRadius.circular(8));
      expect(deco.boxShadow, isNull);
    });

    testWidgets('title is a heading for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const PlCard(title: 'Reach', child: Text('42'))));
      expect(tester.getSemantics(find.text('Reach')), matchesSemantics(label: 'Reach', isHeader: true));
      handle.dispose();
    });

    testWidgets('sm is 16 on every side', (tester) async {
      await tester.pumpWidget(_app(const PlCard(size: PlCardSize.sm, child: Text('Body'))));
      final card = tester.getRect(find.byType(PlCard));
      final body = tester.getRect(find.text('Body'));
      expect(body.left - card.left, 16 + 1);
      expect(card.bottom - body.bottom, 16 + 1);
    });
  });

  group('PlTabs', () {
    Widget tabs({PlTabsVariant variant = PlTabsVariant.line, required ValueChanged<int> onChanged, int selected = 0}) =>
        PlTabs(
          variant: variant,
          selectedIndex: selected,
          onChanged: onChanged,
          tabs: const [
            PlTab(label: 'Overview'),
            PlTab(label: 'Campaigns', count: 12),
            PlTab(label: 'Archived', enabled: false),
          ],
        );

    testWidgets('tap selects; disabled tab ignores taps; tabs are 48 high', (tester) async {
      final picked = <int>[];
      await tester.pumpWidget(_app(tabs(onChanged: picked.add)));
      await tester.tap(find.text('Campaigns'));
      await tester.tap(find.text('Archived'), warnIfMissed: false);
      expect(picked, [1]);
      final row = tester.getRect(find.byType(PlTabs));
      expect(row.height, 48 + 1); // tab height + row border
    });

    testWidgets('screen readers get a tab bar of tabs with selected state', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(tabs(onChanged: (_) {}, selected: 1)));
      final selected = tester.getSemantics(find.text('Campaigns'));
      expect(selected.getSemanticsData().role, SemanticsRole.tab);
      expect(selected.getSemanticsData().flagsCollection.isSelected.toBoolOrNull(), isTrue);
      final other = tester.getSemantics(find.text('Overview'));
      expect(other.getSemanticsData().flagsCollection.isSelected.toBoolOrNull(), isFalse);
      handle.dispose();
    });

    testWidgets('active line tab: ink-heading label and underline; count pill uses surface-selected', (tester) async {
      await tester.pumpWidget(_app(tabs(onChanged: (_) {}, selected: 1)));
      const c = PlColors.light;
      expect(tester.widget<Text>(find.text('Campaigns')).style!.color, c.inkHeading);
      expect(tester.widget<Text>(find.text('Overview')).style!.color, c.inkMuted);
      final pill = find.ancestor(of: find.text('12'), matching: find.byType(Container)).first;
      expect(_decoOf(tester, pill).color, c.surfaceSelected);
      final underlines = tester.widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity)).map((w) => w.opacity);
      expect(underlines, [0, 1, 0]);
    });

    testWidgets('keyboard: Enter on a focused tab selects it', (tester) async {
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      final picked = <int>[];
      await tester.pumpWidget(_app(tabs(onChanged: picked.add)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(picked, [1]);
    });

    testWidgets('segmented fills the width; selected tab gets surface-selected', (tester) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 360,
            child: tabs(variant: PlTabsVariant.segmented, onChanged: (_) {}),
          ),
        ),
      );
      expect(tester.getSize(find.byType(PlTabs)).width, 360);
      expect(tester.getSize(find.byType(PlTabs)).height, 48);
      final segment = find.ancestor(of: find.text('Overview'), matching: find.byType(AnimatedContainer)).first;
      final deco = tester.widget<AnimatedContainer>(segment).decoration! as BoxDecoration;
      expect(deco.color, PlColors.light.surfaceSelected);
    });

    testWidgets('many line tabs scroll instead of overflowing, at 200% text', (tester) async {
      await tester.pumpWidget(
        _app(
          PlTabs(
            selectedIndex: 0,
            onChanged: (_) {},
            tabs: [for (var i = 0; i < 8; i++) PlTab(label: 'Section $i', count: i)],
          ),
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('PlAlert', () {
    testWidgets('status alert: surface fill, text color, bold title, padding 12 16', (tester) async {
      await tester.pumpWidget(
        _app(
          const PlAlert(
            variant: PlAlertVariant.success,
            icon: PlIcons.check,
            title: 'Campaign published',
            description: 'It starts on Monday.',
          ),
        ),
      );
      const c = PlColors.light;
      final alert = tester.getRect(find.byType(PlAlert));
      final icon = tester.getRect(find.byType(PlIcon));
      expect(icon.left - alert.left, 16 + 1);
      expect(icon.top - alert.top, 12 + 1);
      final title = tester.widget<Text>(find.text('Campaign published'));
      expect(title.style!.fontWeight, FontWeight.w700);
      expect(title.style!.color, c.successText);
      expect(tester.getRect(find.text('Campaign published')).left - icon.right, 12);
    });

    testWidgets('is a live region for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const PlAlert(title: 'Saved')));
      expect(tester.getSemantics(find.text('Saved')), matchesSemantics(label: 'Saved', isLiveRegion: true));
      handle.dispose();
    });

    testWidgets('all variants with an action render in both themes at 200% text', (tester) async {
      for (final theme in [PlaylogTheme.light(), PlaylogTheme.dark()]) {
        await tester.pumpWidget(
          _app(
            SingleChildScrollView(
              child: Column(
                children: [
                  for (final v in PlAlertVariant.values)
                    PlAlert(
                      variant: v,
                      icon: PlIcons.info,
                      title: 'Heads up',
                      description: 'Your report is ready to download.',
                      action: PlButton.icon(
                        icon: PlIcons.close,
                        semanticLabel: 'Dismiss',
                        variant: PlButtonVariant.ghost,
                        size: PlButtonSize.sm,
                        onPressed: () {},
                      ),
                    ),
                ],
              ),
            ),
            theme: theme,
            textScale: 2,
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });
}
