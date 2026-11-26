package com.playlog.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.LocalTextStyle
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.ReadOnlyComposable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import com.playlog.ui.tokens.PlColors
import com.playlog.ui.tokens.PlDarkColors
import com.playlog.ui.tokens.PlLightColors
import com.playlog.ui.tokens.PlTypeStyles

/** The Playlog colors of the nearest [PlaylogTheme]. */
val LocalPlColors = staticCompositionLocalOf { PlLightColors }

/**
 * Wraps [MaterialTheme] with Playlog colors and type. Components read Playlog tokens through
 * [PlaylogTheme.colors]; the Material [ColorScheme] mapping (same as the Flutter library and the web
 * shadcn mapping) keeps plain Material widgets on-brand.
 */
@Composable
fun PlaylogTheme(darkTheme: Boolean = isSystemInDarkTheme(), content: @Composable () -> Unit) {
    val colors = if (darkTheme) PlDarkColors else PlLightColors
    CompositionLocalProvider(LocalPlColors provides colors) {
        MaterialTheme(
            colorScheme = plColorScheme(colors, darkTheme),
            typography = PlTypography,
        ) {
            // A plain Text() gets Playlog ink and the body-sm style (as the Flutter theme's default text style).
            CompositionLocalProvider(
                LocalContentColor provides colors.ink,
                LocalTextStyle provides PlTypeStyles.bodySm,
                content = content,
            )
        }
    }
}

object PlaylogTheme {
    val colors: PlColors
        @Composable @ReadOnlyComposable
        get() = LocalPlColors.current
}

/** Material roles mapped to Playlog semantic tokens. */
fun plColorScheme(c: PlColors, dark: Boolean): ColorScheme =
    (if (dark) darkColorScheme() else lightColorScheme()).copy(
        primary = c.primary,
        onPrimary = c.onPrimary,
        primaryContainer = c.surfaceSelected,
        onPrimaryContainer = c.inkHeading,
        inversePrimary = c.accent,
        // shadcn `secondary` is surface-hover with ink-heading text.
        secondary = c.surfaceHover,
        onSecondary = c.inkHeading,
        secondaryContainer = c.surfaceSelected,
        onSecondaryContainer = c.inkHeading,
        tertiary = c.accent,
        onTertiary = c.inkOnAccent,
        tertiaryContainer = c.surfaceAccent,
        onTertiaryContainer = c.inkOnAccent,
        background = c.bg,
        onBackground = c.ink,
        surface = c.bg,
        onSurface = c.ink,
        surfaceVariant = c.surfaceSunken,
        onSurfaceVariant = c.inkMuted,
        // Playlog surfaces are flat: no elevation tint.
        surfaceTint = Color.Transparent,
        inverseSurface = c.surfaceBrand,
        inverseOnSurface = c.inkOnBrand,
        error = c.dangerStrong,
        onError = c.onDanger,
        errorContainer = c.dangerSurface,
        onErrorContainer = c.dangerText,
        outline = c.borderStrong,
        outlineVariant = c.border,
        scrim = c.scrim,
        surfaceBright = c.surface,
        surfaceDim = c.surfaceSunken,
        surfaceContainerLowest = c.surface,
        surfaceContainerLow = c.surface,
        surfaceContainer = c.surface,
        surfaceContainerHigh = c.surfaceRaised,
        surfaceContainerHighest = c.surfaceSunken,
    )

/** Material type roles mapped to Playlog styles (same mapping as the Flutter library). */
val PlTypography = Typography(
    displayLarge = PlTypeStyles.display,
    displayMedium = PlTypeStyles.headline,
    displaySmall = PlTypeStyles.kpi,
    headlineLarge = PlTypeStyles.h1,
    headlineMedium = PlTypeStyles.h2,
    headlineSmall = PlTypeStyles.subheadline,
    titleLarge = PlTypeStyles.subheadline,
    titleMedium = PlTypeStyles.h3,
    titleSmall = PlTypeStyles.label,
    bodyLarge = PlTypeStyles.body,
    bodyMedium = PlTypeStyles.bodySm,
    bodySmall = PlTypeStyles.caption,
    labelLarge = PlTypeStyles.label,
    labelMedium = PlTypeStyles.labelSm,
    labelSmall = PlTypeStyles.caption,
)
