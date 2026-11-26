import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';

void main() {
  group('PlaylogTheme', () {
    test('light theme carries Playlog brand values', () {
      final theme = PlaylogTheme.light();
      final c = theme.extension<PlColors>()!;
      // Spot checks against playlogDS tokens.json (BRAND.md brand summary).
      expect(c.primary, const Color(0xFF004D9F));
      expect(c.bg, const Color(0xFFFAF9F6));
      expect(theme.colorScheme.primary, c.primary);
      expect(theme.colorScheme.onPrimary, const Color(0xFFFFFFFF));
      expect(theme.scaffoldBackgroundColor, c.bg);
      expect(theme.colorScheme.brightness, Brightness.light);
    });

    test('dark theme flips primary to Green with Dark Blue text', () {
      final theme = PlaylogTheme.dark();
      final c = theme.extension<PlColors>()!;
      expect(c.primary, const Color(0xFF36F1CD));
      expect(c.onPrimary, const Color(0xFF004D9F));
      expect(c.bg, const Color(0xFF061A36));
      expect(theme.colorScheme.brightness, Brightness.dark);
    });

    test('text theme uses Reddit Sans from the package at token sizes', () {
      final text = PlaylogTheme.light().textTheme;
      expect(text.bodyLarge!.fontFamily, 'packages/playlog_ui/RedditSans');
      expect(text.bodyLarge!.fontSize, 16);
      expect(text.bodyLarge!.fontSize! * text.bodyLarge!.height!, closeTo(24, 0.01));
      expect(text.labelLarge!.fontWeight, FontWeight.w600);
      expect(text.headlineLarge!.color, PlColors.light.inkHeading);
      expect(text.bodyMedium!.color, PlColors.light.ink);
    });

    test('mobile control sizes meet the 48 dp touch target', () {
      expect(PlSize.controlHeight, 48);
      expect(PlSize.controlHeightSm, 40);
      expect(PlSize.minTouchTarget, 48);
      expect(PlaylogTheme.light().materialTapTargetSize, MaterialTapTargetSize.padded);
    });

    test('lerp between light and dark ends on dark', () {
      final mid = PlColors.light.lerp(PlColors.dark, 1);
      expect(mid.primary, PlColors.dark.primary);
      expect(mid.shadowOverlay.first.color, PlColors.dark.shadowOverlay.first.color);
    });

    testWidgets('PlColors.of reads the theme extension', (tester) async {
      late PlColors seen;
      await tester.pumpWidget(
        MaterialApp(
          theme: PlaylogTheme.dark(),
          home: Builder(
            builder: (context) {
              seen = PlColors.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(seen.primary, PlColors.dark.primary);
    });
  });
}
