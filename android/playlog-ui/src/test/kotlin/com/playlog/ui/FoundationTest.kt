package com.playlog.ui

import android.graphics.RectF
import androidx.compose.material3.MaterialTheme
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asAndroidPath
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.unit.sp
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.LocalPlColors
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlDarkColors
import com.playlog.ui.tokens.PlLightColors
import com.playlog.ui.tokens.PlSize
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class FoundationTest {
    @get:Rule val compose = createComposeRule()

    @Test fun lightThemeCarriesBrandValues() {
        var primary = Color.Unspecified
        var bg = Color.Unspecified
        var schemePrimary = Color.Unspecified
        compose.setContent {
            PlaylogTheme(darkTheme = false) {
                primary = PlaylogTheme.colors.primary
                bg = LocalPlColors.current.bg
                schemePrimary = MaterialTheme.colorScheme.primary
            }
        }
        assertEquals(Color(0xFF004D9F), primary)
        assertEquals(Color(0xFFFAF9F6), bg)
        assertEquals(primary, schemePrimary)
    }

    @Test fun darkThemeFlipsPrimaryToGreen() {
        var onPrimary = Color.Unspecified
        compose.setContent { PlaylogTheme(darkTheme = true) { onPrimary = MaterialTheme.colorScheme.onPrimary } }
        assertEquals(PlDarkColors.onPrimary, onPrimary)
        assertEquals(Color(0xFF36F1CD), PlDarkColors.primary)
        assertEquals(Color(0xFF004D9F), PlDarkColors.onPrimary)
    }

    @Test fun typographyUsesTokenSizes() {
        var bodyLarge = 0f
        compose.setContent { PlaylogTheme { bodyLarge = MaterialTheme.typography.bodyLarge.fontSize.value } }
        assertEquals(16.sp.value, bodyLarge)
        assertEquals(48f, PlSize.controlHeight.value)
        assertEquals(PlLightColors.primary, Color(0xFF004D9F))
    }

    @Test fun iconSetMatchesPlaylogDS() {
        assertEquals(48, PlIcons.values.count { !it.stroke })
        assertEquals(PlIcons.values.size, PlIcons.values.map { it.name }.toSet().size)
    }

    @Test fun everyGlyphStaysOnThe24Grid() {
        for (icon in PlIcons.values) {
            val paths = icon.toPaths()
            assertTrue(icon.name, paths.isNotEmpty())
            for (path in paths) {
                val b = RectF()
                @Suppress("DEPRECATION") path.asAndroidPath().computeBounds(b, true)
                assertTrue("${icon.name} $b", b.left >= -0.01f && b.top >= -0.01f && b.right <= 24.01f && b.bottom <= 24.01f)
                assertTrue("${icon.name} is empty", b.width() > 0f || b.height() > 0f)
            }
        }
    }
}
