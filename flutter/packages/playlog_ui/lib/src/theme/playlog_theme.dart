import 'package:material_ui/material_ui.dart';

import '../tokens/pl_tokens.g.dart';

/// Builds the Material 3 [ThemeData] for Playlog, with [PlColors] attached as a theme extension.
///
/// Material roles are mapped to Playlog semantic tokens the same way playlogDS maps shadcn
/// variables (see playlogDS `tokens.json` → `shadcnMapping`). Components read Playlog tokens
/// directly through `PlColors.of(context)`; the [ColorScheme] mapping is there so plain Material
/// widgets used inside an app still look on-brand.
abstract final class PlaylogTheme {
  static ThemeData light() => _build(Brightness.light, PlColors.light);

  static ThemeData dark() => _build(Brightness.dark, PlColors.dark);

  /// Material [ColorScheme] built from Playlog tokens.
  static ColorScheme colorScheme(Brightness brightness, PlColors c) => ColorScheme(
    brightness: brightness,
    primary: c.primary,
    onPrimary: c.onPrimary,
    primaryContainer: c.surfaceSelected,
    onPrimaryContainer: c.inkHeading,
    // shadcn `secondary` is surface-hover with ink-heading text.
    secondary: c.surfaceHover,
    onSecondary: c.inkHeading,
    secondaryContainer: c.surfaceSelected,
    onSecondaryContainer: c.inkHeading,
    tertiary: c.accent,
    onTertiary: c.inkOnAccent,
    error: c.dangerStrong,
    onError: c.onDanger,
    errorContainer: c.dangerSurface,
    onErrorContainer: c.dangerText,
    surface: c.bg,
    onSurface: c.ink,
    onSurfaceVariant: c.inkMuted,
    surfaceDim: c.surfaceSunken,
    surfaceBright: c.surface,
    surfaceContainerLowest: c.surface,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.surfaceRaised,
    surfaceContainerHighest: c.surfaceSunken,
    outline: c.borderStrong,
    outlineVariant: c.border,
    shadow: c.shadowOverlay.first.color,
    scrim: c.scrim,
    inverseSurface: c.surfaceBrand,
    onInverseSurface: c.inkOnBrand,
    inversePrimary: c.accent,
    // Playlog surfaces are flat: no Material elevation tint.
    surfaceTint: Colors.transparent,
  );

  /// Material [TextTheme] built from [PlTypeStyles]. Headings use ink-heading, the rest ink.
  static TextTheme textTheme(PlColors c) => const TextTheme(
    displayLarge: PlTypeStyles.display,
    displayMedium: PlTypeStyles.headline,
    displaySmall: PlTypeStyles.kpi,
    headlineLarge: PlTypeStyles.h1,
    headlineMedium: PlTypeStyles.h2,
    headlineSmall: PlTypeStyles.subheadline,
    titleLarge: PlTypeStyles.subheadline,
    titleMedium: PlTypeStyles.h3,
    titleSmall: PlTypeStyles.label,
    bodyLarge: PlTypeStyles.body,
    bodyMedium: PlTypeStyles.bodySm,
    bodySmall: PlTypeStyles.caption,
    labelLarge: PlTypeStyles.label,
    labelMedium: PlTypeStyles.labelSm,
    labelSmall: PlTypeStyles.caption,
  ).apply(displayColor: c.inkHeading, bodyColor: c.ink);

  static ThemeData _build(Brightness brightness, PlColors c) {
    final scheme = colorScheme(brightness, c);
    final text = textTheme(c);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: text,
      primaryTextTheme: text.apply(bodyColor: c.onPrimary, displayColor: c.onPrimary),
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      cardColor: c.surface,
      dividerColor: c.border,
      disabledColor: c.ink.withValues(alpha: PlOpacity.disabled),
      hoverColor: c.surfaceHover,
      highlightColor: Colors.transparent,
      splashColor: c.surfaceHover,
      focusColor: c.focusRing.withValues(alpha: 0.12),
      // 48 dp touch targets everywhere (docs/MOBILE-SPECS.md).
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      iconTheme: IconThemeData(color: c.ink, size: PlSize.iconSize),
      dividerTheme: DividerThemeData(color: c.border, thickness: PlStroke.borderWidth, space: PlStroke.borderWidth),
      extensions: <ThemeExtension<dynamic>>[c],
    );
  }
}
