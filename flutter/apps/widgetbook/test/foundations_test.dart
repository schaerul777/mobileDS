import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';
import 'package:playlog_widgetbook/batch2.dart';
import 'package:playlog_widgetbook/batch3.dart';
import 'package:playlog_widgetbook/batch3b.dart';
import 'package:playlog_widgetbook/batch4.dart';
import 'package:playlog_widgetbook/batch5.dart';
import 'package:playlog_widgetbook/batch6.dart';
import 'package:playlog_widgetbook/components.dart';
import 'package:playlog_widgetbook/foundations.dart';
import 'package:playlog_widgetbook/main.dart';

void main() {
  final pages = <String, Widget>{
    'colors': const ColorsPage(),
    'typography': const TypographyPage(),
    'icons': const IconsPage(size: 24),
    'spacing': const SpacingPage(),
    'buttons': const ButtonMatrix(),
    'text fields': const TextFieldStates(),
    'badges': const BadgeMatrix(),
    'cards': const CardExamples(),
    'tabs': const TabsDemo(variant: PlTabsVariant.line, withCounts: true),
    'segmented tabs': const TabsDemo(variant: PlTabsVariant.segmented, withCounts: false),
    'alerts': const AlertMatrix(),
    'overlays': const OverlaysDemo(),
    'list items': const ListItemMatrix(),
    'app shell': const AppShellDemo(),
    'loading': const LoadingDemo(),
    'radio groups': const RadioStates(),
    'selects': const SelectDemo(),
    'avatars': const AvatarMatrix(),
    'stat cards': const StatCardDashboard(),
    'progress': const ProgressDemo(),
    'skeletons': const SkeletonDemo(),
    'empty states': const EmptyExamples(),
    'sliders': const SliderDemo(),
    'toggle groups': const ToggleGroupDemo(),
    'accordion': const AccordionDemo(),
    'forms': const FormsDemo(),
  };
  final themes = {'light': PlaylogTheme.light(), 'dark': PlaylogTheme.dark()};

  for (final MapEntry(key: themeName, value: theme) in themes.entries) {
    for (final MapEntry(key: pageName, value: page) in pages.entries) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('$pageName renders in $themeName at text scale $scale', (tester) async {
          tester.view.physicalSize = const Size(1080, 2400); // phone, 2.625 dpr
          tester.view.devicePixelRatio = 2.625;
          addTearDown(tester.view.reset);

          // Widgetbook's MaterialApp provides the outer Localizations; PlaylogUseCaseFrame overrides it.
          await tester.pumpWidget(
            Localizations(
              locale: const Locale('en'),
              delegates: const [DefaultWidgetsLocalizations.delegate],
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: MediaQuery(
                  data: MediaQueryData(size: const Size(411, 914), textScaler: TextScaler.linear(scale)),
                  child: PlaylogUseCaseFrame(theme: theme, child: page),
                ),
              ),
            ),
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
