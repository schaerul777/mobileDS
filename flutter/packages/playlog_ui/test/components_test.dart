import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';

Widget _app(Widget child, {ThemeData? theme, double textScale = 1}) => MaterialApp(
  theme: theme ?? PlaylogTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(size: const Size(411, 914), textScaler: TextScaler.linear(textScale)),
    child: Scaffold(
      body: Center(
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  ),
);

Finder _visibleRing() => find.byWidgetPredicate((w) => w is PlFocusRing && w.visible);

void main() {
  tearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);

  group('PlButton', () {
    testWidgets('tap calls onPressed; md is 48 high', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_app(PlButton(label: 'Save', onPressed: () => taps++)));
      await tester.tap(find.text('Save'));
      expect(taps, 1);
      expect(tester.getSize(find.byType(PlButton)).height, 48);
    });

    testWidgets('sm is 40 visually but taps 4 dp outside it still count (48 dp target)', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_app(PlButton(label: 'Go', size: PlButtonSize.sm, onPressed: () => taps++)));
      final visual = tester.getRect(find.byType(AnimatedContainer));
      expect(visual.height, 40);
      expect(tester.getSize(find.byType(PlButton)).height, 48);
      await tester.tapAt(Offset(visual.center.dx, visual.top - 3));
      expect(taps, 1);
    });

    testWidgets('sm and md both fill a tight width (Expanded)', (tester) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 300,
            child: Row(
              children: [
                Expanded(
                  child: PlButton(label: 'A', size: PlButtonSize.sm, onPressed: () {}),
                ),
                Expanded(
                  child: PlButton(label: 'B', onPressed: () {}),
                ),
              ],
            ),
          ),
        ),
      );
      final boxes = tester
          .widgetList(find.byType(AnimatedContainer))
          .map((w) => tester.getSize(find.byWidget(w)).width);
      expect(boxes, [150, 150]);
    });

    testWidgets('disabled: 40% opacity, no taps, announced as disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const PlButton(label: 'Save', onPressed: null)));
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, PlOpacity.disabled);
      expect(
        tester.getSemantics(find.text('Save')),
        matchesSemantics(label: 'Save', isButton: true, hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });

    testWidgets('screen readers get a named button with a tap action', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(_app(PlButton(label: 'Save', onPressed: () => taps++)));
      expect(
        tester.getSemantics(find.text('Save')),
        matchesSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      tester.semantics.tap(find.semantics.byLabel('Save'));
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('icon button is square and uses its semantic label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(PlButton.icon(icon: PlIcons.close, semanticLabel: 'Close', onPressed: () {})));
      expect(tester.getSize(find.byType(AnimatedContainer)), const Size(48, 48));
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('keyboard: focus shows the ring, Enter and Space activate', (tester) async {
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      final node = FocusNode();
      addTearDown(node.dispose);
      var taps = 0;
      await tester.pumpWidget(_app(PlButton(label: 'Save', focusNode: node, onPressed: () => taps++)));
      expect(_visibleRing(), findsNothing);
      node.requestFocus();
      await tester.pump();
      expect(_visibleRing(), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(taps, 2);
    });

    testWidgets('touch focus does not show the ring', (tester) async {
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(_app(PlButton(label: 'Save', focusNode: node, onPressed: () {})));
      node.requestFocus();
      await tester.pump();
      expect(_visibleRing(), findsNothing);
    });

    testWidgets('pressed state switches to the hover fill', (tester) async {
      await tester.pumpWidget(_app(PlButton(label: 'Save', onPressed: () {})));
      BoxDecoration deco() =>
          tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration! as BoxDecoration;
      expect(deco().color, PlColors.light.primary);
      final gesture = await tester.startGesture(tester.getCenter(find.byType(PlButton)));
      await tester.pump();
      expect(deco().color, PlColors.light.primaryHover);
      await gesture.up();
      await tester.pump();
      expect(deco().color, PlColors.light.primary);
    });

    testWidgets('every variant renders in light and dark at 200% text without overflow', (tester) async {
      for (final theme in [PlaylogTheme.light(), PlaylogTheme.dark()]) {
        await tester.pumpWidget(
          _app(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final v in PlButtonVariant.values)
                  PlButton(label: 'Download report', variant: v, leadingIcon: PlIcons.download, onPressed: () {}),
              ],
            ),
            theme: theme,
            textScale: 2,
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('PlTextField', () {
    testWidgets('typing updates the controller; label, hint and value form one semantics node', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(PlTextField(label: 'Email', hint: 'We never share it', controller: controller)));
      await tester.enterText(find.byType(TextField), 'a@b.co');
      expect(controller.text, 'a@b.co');
      final node = tester.getSemantics(find.byType(TextField));
      expect(node.label, contains('Email'));
      expect(node.label, contains('We never share it'));
      handle.dispose();
    });

    testWidgets('error replaces the hint and turns the edge danger-text', (tester) async {
      await tester.pumpWidget(_app(const PlTextField(label: 'Email', hint: 'Hint', errorText: 'Enter a valid email')));
      expect(find.text('Hint'), findsNothing);
      expect(find.text('Enter a valid email'), findsOneWidget);
      final deco = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration! as BoxDecoration;
      expect((deco.border! as Border).top.color, PlColors.light.dangerText);
      expect(deco.color, PlColors.light.surface);
    });

    testWidgets('focus shows the ring (also on touch); field is at least 48 high', (tester) async {
      await tester.pumpWidget(_app(const PlTextField(label: 'Name')));
      expect(tester.getSize(find.byType(AnimatedContainer)).height, greaterThanOrEqualTo(48));
      expect(_visibleRing(), findsNothing);
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(_visibleRing(), findsOneWidget);
    });

    testWidgets('disabled field cannot be focused', (tester) async {
      await tester.pumpWidget(_app(const PlTextField(label: 'Name', enabled: false)));
      await tester.tap(find.byType(TextField), warnIfMissed: false);
      await tester.pump();
      expect(_visibleRing(), findsNothing);
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, PlOpacity.disabled);
    });
  });

  group('PlCheckbox', () {
    testWidgets('tapping the label toggles; semantics report checked', (tester) async {
      final handle = tester.ensureSemantics();
      var value = false;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) =>
                PlCheckbox(value: value, label: 'I agree', onChanged: (v) => setState(() => value = v)),
          ),
        ),
      );
      await tester.tap(find.text('I agree'));
      await tester.pump();
      expect(value, isTrue);
      expect(find.byType(PlIcon), findsOneWidget);
      expect(
        tester.getSemantics(find.text('I agree')),
        matchesSemantics(
          label: 'I agree',
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('without a label: 18 dp box inside a 48 dp target', (tester) async {
      var value = false;
      await tester.pumpWidget(_app(PlCheckbox(value: value, semanticLabel: 'Select row', onChanged: (v) => value = v)));
      expect(tester.getSize(find.byType(AnimatedContainer)), const Size(18, 18));
      expect(tester.getSize(find.byType(PlCheckbox)), const Size(48, 48));
      final box = tester.getRect(find.byType(AnimatedContainer));
      await tester.tapAt(box.topLeft - const Offset(10, 10));
      expect(value, isTrue);
    });

    testWidgets('invalid keeps the danger edge when checked', (tester) async {
      await tester.pumpWidget(_app(PlCheckbox(value: true, invalid: true, label: 'Terms', onChanged: (_) {})));
      final deco = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration! as BoxDecoration;
      expect((deco.border! as Border).top.color, PlColors.light.dangerText);
      expect(deco.color, PlColors.light.primary);
    });
  });

  group('PlSwitch', () {
    testWidgets('tap toggles; semantics report toggled; track is 36x20', (tester) async {
      final handle = tester.ensureSemantics();
      var value = false;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) =>
                PlSwitch(value: value, label: 'Notifications', onChanged: (v) => setState(() => value = v)),
          ),
        ),
      );
      expect(tester.getSize(find.byType(AnimatedContainer).first), const Size(36, 20));
      await tester.tap(find.byType(PlSwitch));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      expect(
        tester.getSemantics(find.text('Notifications')),
        matchesSemantics(
          label: 'Notifications',
          hasToggledState: true,
          isToggled: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('disabled switch ignores taps', (tester) async {
      await tester.pumpWidget(_app(const PlSwitch(value: false, label: 'Off', onChanged: null)));
      await tester.tap(find.byType(PlSwitch));
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, PlOpacity.disabled);
    });
  });
}
