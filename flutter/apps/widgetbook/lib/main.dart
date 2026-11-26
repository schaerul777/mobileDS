import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';
import 'package:widgetbook/widgetbook.dart' as wb;

import 'components.dart';
import 'foundations.dart';

void main() => runApp(const PlaylogWidgetbook());

/// The Playlog playground. Runs on Android and iOS (and macOS/web if those platforms are added).
///
/// Widgetbook's own shell still uses the legacy `package:flutter/material.dart`, which is a separate
/// copy of Material during the material_ui migration. Use cases are therefore themed by our own
/// [wb.ThemeAddon] with the modern (material_ui) [ThemeData], not by `MaterialThemeAddon`.
class PlaylogWidgetbook extends StatelessWidget {
  const PlaylogWidgetbook({super.key});

  @override
  Widget build(BuildContext context) {
    return wb.Widgetbook.material(
      directories: [...foundations, ...components],
      addons: [
        wb.ThemeAddon<ThemeData>(
          themes: [
            wb.WidgetbookTheme(name: 'Light', data: PlaylogTheme.light()),
            wb.WidgetbookTheme(name: 'Dark', data: PlaylogTheme.dark()),
          ],
          themeBuilder: (context, theme, child) => PlaylogUseCaseFrame(theme: theme, child: child),
        ),
        // docs/MOBILE-SPECS.md: every component is checked at text scale 1.0 and 2.0.
        wb.TextScaleAddon(min: 1, max: 2, divisions: 4),
      ],
    );
  }
}

/// Puts a use case under the modern Material theme, Material localizations and the Playlog page ground.
class PlaylogUseCaseFrame extends StatelessWidget {
  const PlaylogUseCaseFrame({super.key, required this.theme, required this.child});

  final ThemeData theme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Localizations.override(
      context: context,
      delegates: const [DefaultMaterialLocalizations.delegate],
      child: Theme(
        data: theme,
        child: ColoredBox(
          color: theme.scaffoldBackgroundColor,
          child: DefaultTextStyle(
            style: theme.textTheme.bodyMedium!,
            child: IconTheme(data: theme.iconTheme, child: child),
          ),
        ),
      ),
    );
  }
}
