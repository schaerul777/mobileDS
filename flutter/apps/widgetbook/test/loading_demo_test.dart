// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:playlog_ui/playlog_ui.dart';
import 'package:playlog_widgetbook/batch4.dart';
import 'package:playlog_widgetbook/main.dart';

void main() {
  testWidgets('Save shows a loading snackbar while busy, then a success snackbar', (tester) async {
    tester.view.physicalSize = const Size(750, 1624);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      legacy.MaterialApp(
        home: PlaylogUseCaseFrame(theme: PlaylogTheme.light(), child: const LoadingDemo()),
      ),
    );
    await tester.tap(find.text('Save report'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Saving report…'), findsOneWidget, reason: 'loading snackbar while saving');
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Saving report…'), findsNothing);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Report saved'), findsOneWidget);
  });
}
