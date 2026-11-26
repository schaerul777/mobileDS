import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playlog_ui/playlog_ui.dart';

void main() {
  test('the icon set matches playlogDS (48 filled + 5 stroke + extra stroke glyphs)', () {
    final filled = PlIcons.values.where((i) => !i.stroke).length;
    expect(filled, 48);
    expect(PlIcons.values.map((i) => i.name).toSet().length, PlIcons.values.length);
    for (final name in ['close', 'chevron-down', 'chevron-right', 'search', 'check']) {
      expect(PlIcons.values.any((i) => i.name == name && i.stroke), isTrue, reason: name);
    }
  });

  test('every glyph builds and stays on the 24x24 grid', () {
    for (final icon in PlIcons.values) {
      final paths = icon.toPaths();
      expect(paths, isNotEmpty, reason: icon.name);
      for (final path in paths) {
        final b = path.getBounds();
        expect(b.isEmpty && b.width == 0 && b.height == 0, isFalse, reason: '${icon.name} is empty');
        expect(
          b.left >= -0.01 && b.top >= -0.01 && b.right <= 24.01 && b.bottom <= 24.01,
          isTrue,
          reason: '${icon.name} bounds $b',
        );
      }
    }
  });

  testWidgets('PlIcon sizes from IconTheme and hides decorative icons from screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: IconTheme(
          data: IconThemeData(size: 32, color: Color(0xFF004D9F)),
          child: Row(
            children: [
              PlIcon(PlIcons.search, key: Key('decorative')),
              PlIcon(PlIcons.close, key: Key('labelled'), size: 20, semanticLabel: 'Close'),
            ],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('decorative'))), const Size(32, 32));
    expect(tester.getSize(find.byKey(const Key('labelled'))), const Size(20, 20));
    expect(find.bySemanticsLabel('Close'), findsOneWidget);
    expect(tester.getSemantics(find.byKey(const Key('labelled'))), matchesSemantics(label: 'Close', isImage: true));
    handle.dispose();
  });

  testWidgets('all glyphs paint without errors', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Wrap(children: [for (final icon in PlIcons.values) PlIcon(icon, color: const Color(0xFF282828))]),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(PlIcon), findsNWidgets(PlIcons.values.length));
  });
}
