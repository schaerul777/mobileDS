import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';

Widget _app(Widget child, {ThemeData? theme, double textScale = 1, bool reduceMotion = false, double width = 375}) =>
    MaterialApp(
      theme: theme ?? PlaylogTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 914),
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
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

BoxDecoration _decoOf(WidgetTester tester, Finder f) => tester.widget<Container>(f).decoration! as BoxDecoration;

void main() {
  group('PlProgress', () {
    testWidgets('label left, value right, 8 dp above an 8 dp square track; fill is Playlog Green', (tester) async {
      await tester.pumpWidget(_app(const PlProgress(value: 0.42, label: 'Upload')));
      await tester.pumpAndSettle();
      final label = tester.getRect(find.text('Upload'));
      final value = tester.getRect(find.text('42%'));
      expect(value.left, greaterThan(label.right));
      final track = find.byWidgetPredicate((w) => w is ColoredBox && w.color == PlColors.light.surfaceSunken);
      final trackRect = tester.getRect(track);
      expect(trackRect.height, 8);
      expect(trackRect.top - value.bottom, closeTo(8, 1.5));
      final fill = find.byWidgetPredicate((w) => w is ColoredBox && w.color == PlColors.light.accent);
      expect(tester.getRect(fill).width, closeTo(trackRect.width * 0.42, 0.5));
      expect(tester.getRect(fill).height, 8);
      expect(tester.widget<Text>(find.text('42%')).style!.color, PlColors.light.inkMuted);
    });

    testWidgets('the fill eases to a new value over 150 ms (instantly with reduced motion)', (tester) async {
      Widget bar(double v, {bool reduce = false}) => _app(
        PlProgress(value: v, label: 'Upload'),
        reduceMotion: reduce,
      );
      final fill = find.byWidgetPredicate((w) => w is ColoredBox && w.color == PlColors.light.accent);
      await tester.pumpWidget(bar(0.2));
      await tester.pumpAndSettle();
      final full = tester
          .getRect(find.byWidgetPredicate((w) => w is ColoredBox && w.color == PlColors.light.surfaceSunken))
          .width;
      await tester.pumpWidget(bar(0.8));
      await tester.pump(const Duration(milliseconds: 75));
      final mid = tester.getRect(fill).width;
      expect(mid, greaterThan(full * 0.2));
      expect(mid, lessThan(full * 0.8));
      await tester.pumpAndSettle();
      expect(tester.getRect(fill).width, closeTo(full * 0.8, 0.5));

      await tester.pumpWidget(bar(0.3, reduce: true));
      await tester.pump();
      expect(tester.getRect(fill).width, closeTo(full * 0.3, 0.5));
    });

    testWidgets('custom value text; screen readers get the name and the percentage', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const PlProgress(value: 0.25, label: 'Screens synced', valueLabel: '3 of 12')));
      expect(find.text('3 of 12'), findsOneWidget);
      final node = tester.getSemantics(find.byType(PlProgress));
      expect(node.label, 'Screens synced');
      expect(node.value, '25%');
      handle.dispose();
    });

    test('values outside 0 to 1 are rejected', () {
      expect(() => PlProgress(value: 1.2), throwsAssertionError);
    });

    testWidgets('renders in both themes at 200% text', (tester) async {
      for (final theme in [PlaylogTheme.light(), PlaylogTheme.dark()]) {
        await tester.pumpWidget(
          _app(const PlProgress(value: 1, label: 'Uploading the quarterly report'), theme: theme, textScale: 2),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('PlSkeleton', () {
    testWidgets('surface-sunken block, radius 4; circle variant is round', (tester) async {
      await tester.pumpWidget(
        _app(const Column(children: [PlSkeleton(width: 120, height: 16), PlSkeleton.circle(size: 32)])),
      );
      final blocks = find.descendant(of: find.byType(PlSkeleton), matching: find.byType(Container));
      final rect = _decoOf(tester, blocks.first);
      expect(rect.color, PlColors.light.surfaceSunken);
      expect(rect.borderRadius, BorderRadius.circular(4));
      expect(tester.getSize(blocks.first), const Size(120, 16));
      expect(_decoOf(tester, blocks.last).shape, BoxShape.circle);
      expect(tester.getSize(blocks.last), const Size(32, 32));
    });

    testWidgets('pulses between full and half opacity over two seconds; skeletons in a group stay in step', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(const PlSkeletonGroup(child: Column(children: [PlSkeleton(width: 100), PlSkeleton(width: 80)]))),
      );
      List<double> opacities() => tester
          .widgetList<Opacity>(find.descendant(of: find.byType(PlSkeleton), matching: find.byType(Opacity)))
          .map((o) => o.opacity)
          .toList();
      expect(opacities(), [1.0, 1.0]);
      await tester.pump(const Duration(seconds: 1));
      expect(opacities()[0], closeTo(0.5, 0.01));
      expect(opacities()[1], opacities()[0]);
      await tester.pump(const Duration(seconds: 1));
      expect(opacities()[0], closeTo(1.0, 0.01));
    });

    testWidgets('a lone skeleton pulses on its own', (tester) async {
      await tester.pumpWidget(_app(const PlSkeleton(width: 100)));
      Opacity o() =>
          tester.widget<Opacity>(find.descendant(of: find.byType(PlSkeleton), matching: find.byType(Opacity)));
      await tester.pump(const Duration(seconds: 1));
      expect(o().opacity, closeTo(0.5, 0.01));
    });

    testWidgets('stays still at full strength when animations are removed', (tester) async {
      await tester.pumpWidget(_app(const PlSkeleton(width: 100), reduceMotion: true));
      await tester.pump(const Duration(seconds: 1));
      expect(
        tester.widget<Opacity>(find.descendant(of: find.byType(PlSkeleton), matching: find.byType(Opacity))).opacity,
        1.0,
      );
    });

    testWidgets('a group names the loading region once; skeletons are decorative', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(const PlSkeletonGroup(child: Column(children: [PlSkeleton(width: 100), PlSkeleton(width: 80)]))),
      );
      final node = tester.getSemantics(find.byType(PlSkeletonGroup)).getSemanticsData();
      expect(node.role, SemanticsRole.status);
      expect(node.label, 'Loading');
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      handle.dispose();
    });
  });

  group('PlStatCard', () {
    Widget card({bool loading = false, String value = '1.24M', PlTrend trend = PlTrend.good, double width = 375}) =>
        _app(
          PlStatCard(
            label: 'Impressions',
            value: value,
            icon: PlIcons.barChart,
            delta: '+8.2%',
            deltaSemanticLabel: 'up 8.2 percent',
            trend: trend,
            footer: 'vs last week',
            loading: loading,
          ),
          width: width,
        );

    testWidgets('card chrome: surface, 1 dp border, radius 8, padding 16 24, rows 8 apart', (tester) async {
      await tester.pumpWidget(card());
      final deco = _decoOf(
        tester,
        find.descendant(of: find.byType(PlStatCard), matching: find.byType(Container)).first,
      );
      expect(deco.color, PlColors.light.surface);
      expect(deco.borderRadius, BorderRadius.circular(8));
      final cardRect = tester.getRect(find.byType(PlStatCard));
      expect(tester.getRect(find.text('Impressions')).left - cardRect.left, 24 + 1);
      expect(tester.getRect(find.text('Impressions')).top - cardRect.top, greaterThanOrEqualTo(16 + 1));
      final label = tester.getRect(find.text('Impressions'));
      final value = tester.getRect(find.text('1.24M'));
      expect(value.top, greaterThan(label.bottom));
    });

    testWidgets('label muted semibold; value is kpi in ink-heading; icon tile 32 dp on surface-hover', (tester) async {
      await tester.pumpWidget(card());
      final label = tester.widget<Text>(find.text('Impressions'));
      expect(label.style!.color, PlColors.light.inkMuted);
      expect(label.style!.fontWeight, FontWeight.w600);
      final value = tester.widget<Text>(find.text('1.24M'));
      expect(value.style!.fontSize, 36);
      expect(value.style!.fontWeight, FontWeight.w800);
      expect(value.style!.color, PlColors.light.inkHeading);
      expect(value.style!.fontFeatures, contains(const FontFeature.tabularFigures()));
      final tile = find.byWidgetPredicate(
        (w) => w is Container && w.constraints == const BoxConstraints.tightFor(width: 32, height: 32),
      );
      expect(_decoOf(tester, tile).color, PlColors.light.surfaceHover);
      expect(_decoOf(tester, tile).borderRadius, BorderRadius.circular(4));
    });

    testWidgets('delta color follows the trend: good green, bad red, neutral muted; footer stays muted', (
      tester,
    ) async {
      for (final (trend, color) in [
        (PlTrend.good, PlColors.light.successText),
        (PlTrend.bad, PlColors.light.dangerText),
        (PlTrend.neutral, PlColors.light.inkMuted),
      ]) {
        await tester.pumpWidget(card(trend: trend));
        final delta = tester.widget<Text>(find.text('+8.2%'));
        expect(delta.style!.color, color);
        expect(delta.style!.fontWeight, FontWeight.w700);
        expect(tester.widget<Text>(find.text('vs last week')).style!.color, PlColors.light.inkMuted);
      }
    });

    testWidgets('screen readers hear one item: label, value, delta in words, note', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(card());
      expect(find.bySemanticsLabel('Impressions, 1.24M, up 8.2 percent, vs last week'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('loading keeps the label, swaps value and footer for skeletons without changing height', (
      tester,
    ) async {
      await tester.pumpWidget(card());
      final loaded = tester.getSize(find.byType(PlStatCard)).height;
      await tester.pumpWidget(card(loading: true));
      expect(find.text('Impressions'), findsOneWidget);
      expect(find.text('1.24M'), findsNothing);
      expect(find.byType(PlSkeleton), findsNWidgets(2));
      // The footer skeleton (12) is shorter than the caption line (16): the card is at most 4 dp shorter.
      final loading = tester.getSize(find.byType(PlStatCard)).height;
      expect(loaded - loading, inInclusiveRange(0, 4));
    });

    testWidgets('large figures shrink instead of overflowing, at 200% text on a narrow card', (tester) async {
      for (final theme in [PlaylogTheme.light(), PlaylogTheme.dark()]) {
        await tester.pumpWidget(
          _app(
            const PlStatCard(
              label: 'Total reach this quarter',
              value: '12,345,678',
              delta: '+12.4%',
              footer: 'Q1 to Q3 2026 · 25 cities',
            ),
            theme: theme,
            textScale: 2,
            width: 260,
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('PlEmpty', () {
    testWidgets('padding 48 24, media tile 40 with a 24 dp icon, 16 to the title, 4 to the description', (
      tester,
    ) async {
      // In a scroll view the height is unbounded, so the empty state hugs its content.
      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            child: PlEmpty(
              icon: PlIcons.folder,
              title: 'No campaigns yet',
              description: 'Create your first campaign to start tracking reach.',
              actions: [PlButton(label: 'New campaign', onPressed: () {})],
            ),
          ),
        ),
      );
      final empty = tester.getRect(find.byType(PlEmpty));
      final tile = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is Container && w.constraints == const BoxConstraints.tightFor(width: 40, height: 40),
        ),
      );
      expect(tile.top - empty.top, 48);
      expect(tester.getSize(find.byType(PlIcon)), const Size(24, 24));
      final title = tester.getRect(find.text('No campaigns yet'));
      expect(title.top - tile.bottom, 16);
      final description = tester.getRect(find.textContaining('Create your first'));
      expect(description.top - title.bottom, 4);
      final action = tester.getRect(find.byType(PlButton));
      expect(action.top - description.bottom, 16);
      expect(empty.bottom - action.bottom, 48);
      expect(tester.widget<Text>(find.text('No campaigns yet')).style!.color, PlColors.light.inkHeading);
      expect(tester.widget<Text>(find.textContaining('Create your first')).style!.color, PlColors.light.inkMuted);
      expect(title.center.dx, closeTo(empty.center.dx, 0.5));
    });

    testWidgets('in a bounded area it centres itself vertically (flex-1 on the web)', (tester) async {
      await tester.pumpWidget(
        _app(
          const SizedBox(
            height: 600,
            child: PlEmpty(title: 'Nothing here', description: 'Come back later.'),
          ),
        ),
      );
      final area = tester.getRect(find.byType(PlEmpty));
      final title = tester.getRect(find.text('Nothing here'));
      final description = tester.getRect(find.text('Come back later.'));
      final contentCentre = (title.top + description.bottom) / 2;
      expect(contentCentre, closeTo(area.center.dy, 1));
    });

    testWidgets('text block is at most 384 wide; actions wrap and stay centred 8 apart', (tester) async {
      await tester.pumpWidget(
        _app(
          PlEmpty(
            title: 'Nothing to show',
            description:
                'A long description that should wrap well before it gets wider than the maximum text width of the block. ' *
                3,
            actions: [
              PlButton(label: 'Primary action', onPressed: () {}),
              PlButton(label: 'Secondary', variant: PlButtonVariant.outline, onPressed: () {}),
            ],
          ),
          width: 800,
        ),
      );
      expect(tester.getSize(find.textContaining('A long description')).width, lessThanOrEqualTo(384));
      final first = tester.getRect(find.byType(PlButton).first);
      final second = tester.getRect(find.byType(PlButton).last);
      expect(second.left - first.right, 8);
    });

    testWidgets('title is a heading; title-only works; renders at 200% text in both themes', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const PlEmpty(title: 'Nothing here')));
      expect(tester.getSemantics(find.text('Nothing here')).getSemanticsData().flagsCollection.isHeader, isTrue);
      handle.dispose();
      for (final theme in [PlaylogTheme.light(), PlaylogTheme.dark()]) {
        await tester.pumpWidget(
          _app(
            SingleChildScrollView(
              child: PlEmpty(
                icon: PlIcons.search,
                title: 'No results for your search',
                description: 'Try different keywords or remove a filter.',
                actions: [
                  PlButton(label: 'Clear filters', onPressed: () {}),
                  PlButton(label: 'Search again', variant: PlButtonVariant.outline, onPressed: () {}),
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
