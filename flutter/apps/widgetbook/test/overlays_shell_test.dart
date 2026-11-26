// The playground runs use cases inside Widgetbook's legacy MaterialApp. Overlays must still open
// under the Playlog theme there (regression: dialogs used to open on Widgetbook's root navigator).
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';
import 'package:playlog_ui/playlog_ui.dart';
import 'package:playlog_widgetbook/batch3.dart';
import 'package:playlog_widgetbook/main.dart';

void main() {
  Future<void> openFromShell(WidgetTester tester, String button) async {
    await tester.pumpWidget(
      legacy.MaterialApp(
        home: PlaylogUseCaseFrame(theme: PlaylogTheme.dark(), child: const OverlaysDemo()),
      ),
    );
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('dialog', (tester) async {
    await openFromShell(tester, 'Rename report');
    expect(find.byType(PlDialog), findsOneWidget);
  });

  testWidgets('alert dialog', (tester) async {
    await openFromShell(tester, 'Delete campaign');
    expect(find.text('Delete campaign?'), findsOneWidget);
  });

  testWidgets('bottom sheet', (tester) async {
    await openFromShell(tester, 'Filter screens');
    expect(find.byType(PlBottomSheet), findsOneWidget);
  });

  testWidgets('snackbar', (tester) async {
    await openFromShell(tester, 'success');
    expect(find.byType(PlSnackbar), findsOneWidget);
  });
}
