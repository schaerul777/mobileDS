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
        child: Align(alignment: Alignment.topCenter, child: child),
      ),
    ),
  ),
);

BoxDecoration _rowDeco(WidgetTester tester, Finder item) =>
    tester
            .widget<AnimatedContainer>(find.descendant(of: item, matching: find.byType(AnimatedContainer)).first)
            .decoration!
        as BoxDecoration;

void main() {
  tearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);

  group('PlListItem', () {
    testWidgets('padding 12 16, gap 12, title semibold, description muted and two lines at most', (tester) async {
      await tester.pumpWidget(
        _app(
          const PlListItem(
            icon: PlIcons.tv,
            title: 'Sudirman Billboard',
            description:
                'Roadside · Jakarta · Online since 06:00 with a very long description that keeps going '
                'and going so that it must be cut after two lines on a phone screen of this width',
          ),
        ),
      );
      final item = tester.getRect(find.byType(PlListItem));
      final icon = tester.getRect(find.byType(PlIcon));
      expect(icon.left - item.left, 16 + 1);
      final title = tester.getRect(find.text('Sudirman Billboard'));
      expect(title.left - icon.right, 12);
      expect(tester.widget<Text>(find.text('Sudirman Billboard')).style!.fontWeight, FontWeight.w600);
      final description = find.textContaining('Roadside');
      expect(tester.widget<Text>(description).maxLines, 2);
      expect(tester.widget<Text>(description).style!.color, PlColors.light.inkMuted);
    });

    testWidgets('tappable: 48 dp minimum, tap and Enter call onTap, pressed fill surface-hover', (tester) async {
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      var taps = 0;
      await tester.pumpWidget(
        _app(PlListItem(title: 'Settings', size: PlListItemSize.sm, showChevron: true, onTap: () => taps++)),
      );
      expect(tester.getSize(find.byType(PlListItem)).height, greaterThanOrEqualTo(48));
      await tester.tap(find.text('Settings'));
      expect(taps, 1);
      final gesture = await tester.startGesture(tester.getCenter(find.byType(PlListItem)));
      await tester.pump();
      expect(_rowDeco(tester, find.byType(PlListItem)).color, PlColors.light.surfaceHover);
      await gesture.up();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(taps, 3);
    });

    testWidgets('selected: surface-selected fill, ink-heading title, announced as selected button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(PlListItem(title: 'Dashboard', selected: true, onTap: () {})));
      expect(_rowDeco(tester, find.byType(PlListItem)).color, PlColors.light.surfaceSelected);
      expect(tester.widget<Text>(find.text('Dashboard')).style!.color, PlColors.light.inkHeading);
      expect(
        tester.getSemantics(find.text('Dashboard')),
        matchesSemantics(
          label: 'Dashboard',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('static rows are not buttons; disabled rows ignore taps at 40%', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        _app(
          PlListGroup(
            separated: true,
            children: [
              const PlListItem(title: 'Static'),
              PlListItem(title: 'Off', enabled: false, onTap: () => taps++),
            ],
          ),
        ),
      );
      expect(tester.getSemantics(find.text('Static')).getSemanticsData().flagsCollection.isButton, isFalse);
      await tester.tap(find.text('Off'), warnIfMissed: false);
      expect(taps, 0);
      expect(find.byType(Divider), findsOneWidget);
      handle.dispose();
    });

    testWidgets('variants and sizes render in both themes at 200% text', (tester) async {
      for (final theme in [PlaylogTheme.light(), PlaylogTheme.dark()]) {
        await tester.pumpWidget(
          _app(
            SingleChildScrollView(
              child: PlListGroup(
                children: [
                  for (final v in PlListItemVariant.values)
                    for (final s in PlListItemSize.values)
                      PlListItem(
                        title: 'Screen ${v.name} ${s.name}',
                        description: 'Online',
                        icon: PlIcons.monitorPlay,
                        variant: v,
                        size: s,
                        trailing: const [PlBadge(label: 'Live', variant: PlBadgeVariant.success, dot: true)],
                        showChevron: true,
                        onTap: () {},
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

  group('PlTopAppBar', () {
    testWidgets('56 dp bar + 1 dp border below the status bar; title is a heading', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          theme: PlaylogTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(size: Size(411, 914), padding: EdgeInsets.only(top: 24)),
            child: Scaffold(
              appBar: PlTopAppBar(
                title: 'Campaigns',
                actions: [
                  PlButton.icon(
                    icon: PlIcons.search,
                    semanticLabel: 'Search',
                    variant: PlButtonVariant.ghost,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(PlTopAppBar)).height, 24 + 56 + 1);
      expect(tester.widget<Text>(find.text('Campaigns')).style!.color, PlColors.light.inkHeading);
      expect(tester.getSemantics(find.text('Campaigns')).getSemanticsData().flagsCollection.isHeader, isTrue);
      expect(find.bySemanticsLabel('Back'), findsNothing); // first route: no back button
      handle.dispose();
    });

    testWidgets('shows a back button on pushed routes and it pops', (tester) async {
      final handle = tester.ensureSemantics();
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          theme: PlaylogTheme.light(),
          home: const Scaffold(appBar: PlTopAppBar(title: 'Home')),
        ),
      );
      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(appBar: PlTopAppBar(title: 'Details')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Back'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Details'), findsNothing);
      expect(find.text('Home'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('long titles truncate instead of overflowing, at 200% text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PlaylogTheme.dark(),
          home: MediaQuery(
            data: const MediaQueryData(size: Size(360, 800), textScaler: TextScaler.linear(2)),
            child: Scaffold(
              appBar: PlTopAppBar(
                title: 'Roadside campaign performance this quarter',
                actions: [
                  PlButton.icon(
                    icon: PlIcons.search,
                    semanticLabel: 'Search',
                    variant: PlButtonVariant.ghost,
                    onPressed: () {},
                  ),
                  PlButton.icon(
                    icon: PlIcons.more,
                    semanticLabel: 'More',
                    variant: PlButtonVariant.ghost,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('PlBottomNavBar', () {
    const destinations = [
      PlNavDestination(icon: PlIcons.home, label: 'Home'),
      PlNavDestination(icon: PlIcons.barChart, label: 'Reports'),
      PlNavDestination(icon: PlIcons.chatCheck, label: 'Inbox', count: 3),
      PlNavDestination(icon: PlIcons.settings, label: 'Settings'),
    ];

    Widget bar({int selected = 0, ValueChanged<int>? onChanged, double bottomInset = 0, double textScale = 1}) =>
        MaterialApp(
          theme: PlaylogTheme.light(),
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(411, 914),
              padding: EdgeInsets.only(bottom: bottomInset),
              textScaler: TextScaler.linear(textScale),
            ),
            child: Scaffold(
              bottomNavigationBar: PlBottomNavBar(
                destinations: destinations,
                selectedIndex: selected,
                onChanged: onChanged ?? (_) {},
              ),
            ),
          ),
        );

    testWidgets('64 dp + border, above the home indicator; items share the width', (tester) async {
      tester.view.physicalSize = const Size(411, 914);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(bar(bottomInset: 34));
      expect(tester.getSize(find.byType(PlBottomNavBar)).height, 64 + 1 + 34);
      final home = tester.getCenter(find.text('Home'));
      final settings = tester.getCenter(find.text('Settings'));
      expect(home.dx, closeTo(411 / 8, 1));
      expect(settings.dx, closeTo(411 * 7 / 8, 1));
    });

    testWidgets('tap changes destination; active item gets the selected tile and ink-heading', (tester) async {
      final picked = <int>[];
      await tester.pumpWidget(bar(selected: 1, onChanged: picked.add));
      await tester.tap(find.text('Settings'));
      expect(picked, [3]);
      final tiles = tester
          .widgetList<AnimatedContainer>(
            find.descendant(of: find.byType(PlBottomNavBar), matching: find.byType(AnimatedContainer)),
          )
          .map((w) => (w.decoration! as BoxDecoration).color)
          .toList();
      expect(tiles[1], PlColors.light.surfaceSelected);
      expect(tiles.where((t) => t == PlColors.light.surfaceSelected), hasLength(1));
      expect(tester.widget<Text>(find.text('Reports')).style!.color, PlColors.light.inkHeading);
      expect(tester.widget<Text>(find.text('Home')).style!.color, PlColors.light.inkMuted);
    });

    testWidgets('screen readers: tab bar of tabs, selected state, count read as a value', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(bar(selected: 2));
      final inbox = tester.getSemantics(find.text('Inbox')).getSemanticsData();
      expect(inbox.role, SemanticsRole.tab);
      expect(inbox.flagsCollection.isSelected.toBoolOrNull(), isTrue);
      expect(inbox.value, '3');
      expect(find.text('3'), findsOneWidget); // visible badge
      handle.dispose();
    });

    testWidgets('renders at 200% text without overflow', (tester) async {
      await tester.pumpWidget(bar(textScale: 2));
      expect(tester.takeException(), isNull);
    });
  });
}
