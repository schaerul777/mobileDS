import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';

/// A phone-sized app with one button that runs [open].
Future<void> _pumpApp(WidgetTester tester, void Function(BuildContext) open, {Size size = const Size(411, 914)}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: PlaylogTheme.light(),
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: PlButton(label: 'Open', onPressed: () => open(context)),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

BoxDecoration _panelDeco(WidgetTester tester, Type panel) =>
    tester
            .widget<Container>(find.descendant(of: find.byType(panel), matching: find.byType(Container)).first)
            .decoration!
        as BoxDecoration;

void main() {
  group('PlDialog', () {
    void openDialog(BuildContext context) => showPlDialog<void>(
      context: context,
      builder: (_) => PlDialog(
        title: 'Rename report',
        description: 'Shown on the dashboard.',
        actions: [
          PlButton(label: 'Cancel', variant: PlButtonVariant.outline, onPressed: () => Navigator.pop(context)),
          PlButton(label: 'Save', onPressed: () => Navigator.pop(context)),
        ],
        child: const PlTextField(label: 'Name'),
      ),
    );

    testWidgets('phone: full width minus 16 gutters, radius 8, popover fill with overlay shadow', (tester) async {
      await _pumpApp(tester, openDialog);
      expect(tester.getSize(find.byType(PlDialog)).width, 411 - 32);
      final deco = _panelDeco(tester, PlDialog);
      expect(deco.borderRadius, BorderRadius.circular(8));
      expect(deco.color, PlColors.light.surfaceRaised);
      expect(deco.boxShadow, PlColors.light.shadowOverlay);
      expect(deco.border, isNull);
    });

    testWidgets('tablet: max width 512, actions in a row aligned right', (tester) async {
      await _pumpApp(tester, openDialog, size: const Size(1024, 768));
      expect(tester.getSize(find.byType(PlDialog)).width, 512);
      final cancel = tester.getRect(find.text('Cancel'));
      final save = tester.getRect(find.text('Save'));
      expect(save.left, greaterThan(cancel.right));
      expect(cancel.center.dy, closeTo(save.center.dy, 0.5));
    });

    testWidgets('phone: actions stack full width with the main action on top', (tester) async {
      await _pumpApp(tester, openDialog);
      final save = tester.getRect(find.ancestor(of: find.text('Save'), matching: find.byType(PlButton)));
      final cancel = tester.getRect(find.ancestor(of: find.text('Cancel'), matching: find.byType(PlButton)));
      expect(save.bottom, lessThanOrEqualTo(cancel.top));
      expect(save.width, cancel.width);
      expect(save.width, 411 - 32 - 48); // panel minus 24 padding each side
    });

    testWidgets('closes with the scrim, the close button, Escape and the back button', (tester) async {
      Future<void> expectClosedBy(Future<void> Function() close) async {
        await _pumpApp(tester, openDialog);
        expect(find.byType(PlDialog), findsOneWidget);
        await close();
        await tester.pumpAndSettle();
        expect(find.byType(PlDialog), findsNothing);
      }

      await expectClosedBy(() => tester.tapAt(const Offset(8, 8)));
      await expectClosedBy(() => tester.tap(find.bySemanticsLabel('Close')));
      await expectClosedBy(() => tester.sendKeyEvent(LogicalKeyboardKey.escape));
      await expectClosedBy(() async => tester.binding.handlePopRoute());
    });

    testWidgets('screen readers get a named dialog', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, openDialog);
      final node = tester.getSemantics(
        find.descendant(of: find.byType(PlDialog), matching: find.byType(Semantics)).first,
      );
      expect(node.getSemanticsData().role, SemanticsRole.dialog);
      expect(node.label, 'Rename report');
      handle.dispose();
    });
  });

  group('showPlAlertDialog', () {
    Future<bool?> Function()? result;

    void openAlert(BuildContext context, {bool destructive = true}) {
      final future = showPlAlertDialog(
        context: context,
        title: 'Delete campaign?',
        description: 'This removes 42 screens from the schedule.',
        actionLabel: 'Delete',
        destructive: destructive,
        icon: PlIcons.trash,
      );
      result = () => future;
    }

    testWidgets('action returns true; destructive action is a destructive button', (tester) async {
      await _pumpApp(tester, openAlert);
      final action = tester.widget<PlButton>(find.ancestor(of: find.text('Delete'), matching: find.byType(PlButton)));
      expect(action.variant, PlButtonVariant.destructive);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(await result!(), isTrue);
    });

    testWidgets('scrim tap does not close; Escape cancels; no close button; equal columns on phones', (tester) async {
      await _pumpApp(tester, openAlert);
      expect(find.bySemanticsLabel('Close'), findsNothing);
      final cancel = tester.getRect(find.ancestor(of: find.text('Cancel'), matching: find.byType(PlButton)));
      final delete = tester.getRect(find.ancestor(of: find.text('Delete'), matching: find.byType(PlButton)));
      expect(cancel.width, delete.width);
      expect(cancel.center.dy, delete.center.dy);
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(find.byType(PlDialog), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(PlDialog), findsNothing);
      expect(await result!(), isNull);
    });

    testWidgets('max width 448 on tablets', (tester) async {
      await _pumpApp(tester, openAlert, size: const Size(1024, 768));
      expect(tester.getSize(find.byType(PlDialog)).width, 448);
    });
  });

  group('PlBottomSheet', () {
    void openSheet(BuildContext context, {int lines = 3}) => showPlBottomSheet<void>(
      context: context,
      builder: (_) => PlBottomSheet(
        title: 'Filter screens',
        description: 'Pick what to show.',
        actions: [
          PlButton(label: 'Reset', variant: PlButtonVariant.outline, onPressed: () {}),
          PlButton(label: 'Apply', onPressed: () {}),
        ],
        child: Column(children: [for (var i = 0; i < lines; i++) Text('Option $i')]),
      ),
    );

    testWidgets('full width, radius 8 on top corners only, handle 40x4 hidden from screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, openSheet);
      expect(tester.getSize(find.byType(PlBottomSheet)).width, 411);
      final sheet = tester.widget<Material>(
        find.ancestor(of: find.byType(PlBottomSheet), matching: find.byType(Material)).first,
      );
      expect(sheet.shape, const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(8))));
      final handleBox = find.byWidgetPredicate(
        (w) => w is Container && w.constraints == const BoxConstraints.tightFor(width: 40, height: 4),
      );
      expect(handleBox, findsOneWidget);
      expect(find.descendant(of: find.byType(ExcludeSemantics), matching: handleBox), findsOneWidget);
      handle.dispose();
    });

    testWidgets('buttons stack full width with the main action on top', (tester) async {
      await _pumpApp(tester, openSheet);
      final apply = tester.getRect(find.ancestor(of: find.text('Apply'), matching: find.byType(PlButton)));
      final reset = tester.getRect(find.ancestor(of: find.text('Reset'), matching: find.byType(PlButton)));
      expect(apply.bottom, lessThanOrEqualTo(reset.top));
      expect(apply.width, 411 - 48);
    });

    testWidgets('long content: sheet is at most the screen minus 48 and the body scrolls', (tester) async {
      await _pumpApp(tester, (context) => openSheet(context, lines: 200));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(PlBottomSheet)).height, lessThanOrEqualTo(914 - 48));
      expect(find.text('Apply'), findsOneWidget);
      expect(find.byType(Scrollable), findsWidgets);
    });

    testWidgets('swipe down and the close button close it', (tester) async {
      await _pumpApp(tester, openSheet);
      await tester.fling(find.text('Filter screens'), const Offset(0, 400), 2000);
      await tester.pumpAndSettle();
      expect(find.byType(PlBottomSheet), findsNothing);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(PlBottomSheet), findsNothing);
    });
  });

  group('PlSnackbar', () {
    testWidgets('phone: spans the width with 16 gutters; status icon in the status color', (tester) async {
      await _pumpApp(
        tester,
        (context) => showPlSnackbar(context, title: 'Report saved', status: PlSnackbarStatus.success),
      );
      expect(tester.getSize(find.byType(PlSnackbar)).width, 411 - 32);
      expect(tester.widget<PlIcon>(find.byType(PlIcon)).color, PlColors.light.successText);
      final deco = _panelDeco(tester, PlSnackbar);
      expect(deco.borderRadius, BorderRadius.circular(4));
      expect(deco.color, PlColors.light.surfaceRaised);
    });

    testWidgets('hides itself after 6 seconds', (tester) async {
      await _pumpApp(tester, (context) => showPlSnackbar(context, title: 'Copied'));
      expect(find.text('Copied'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('Copied'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Copied'), findsNothing);
    });

    testWidgets('action runs and closes the snackbar', (tester) async {
      var undone = 0;
      await _pumpApp(
        tester,
        (context) => showPlSnackbar(context, title: 'Campaign archived', actionLabel: 'Undo', onAction: () => undone++),
      );
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(find.text('Campaign archived'), findsNothing);
    });

    testWidgets('tablet: keeps the 360 toast width', (tester) async {
      await _pumpApp(tester, (context) => showPlSnackbar(context, title: 'Saved'), size: const Size(1024, 768));
      expect(tester.getSize(find.byType(PlSnackbar)).width, 360);
    });
  });
}
