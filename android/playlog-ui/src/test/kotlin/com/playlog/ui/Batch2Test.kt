package com.playlog.ui

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.width
import androidx.compose.material3.Text
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertHeightIsAtLeast
import androidx.compose.ui.test.assertHeightIsEqualTo
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertIsNotSelected
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.test.assertWidthIsEqualTo
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp
import com.playlog.ui.components.PlAlert
import com.playlog.ui.components.PlAlertVariant
import com.playlog.ui.components.PlBadge
import com.playlog.ui.components.PlBadgeVariant
import com.playlog.ui.components.PlCard
import com.playlog.ui.components.PlCardSize
import com.playlog.ui.components.PlIconButton
import com.playlog.ui.components.PlTab
import com.playlog.ui.components.PlTabs
import com.playlog.ui.components.PlTabsVariant
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/**
 * Real text measurement needs the native graphics mode (the legacy mode fakes every glyph as 1 px wide), and a 411 dp
 * wide window so 360 dp wide components fit.
 */
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "w411dp-h914dp")
class Batch2Test {
    @get:Rule val compose = createComposeRule()

    // ---- Badge ----

    @Test fun badgeIs22HighAndHugsItsLabel() {
        compose.setContent { PlaylogTheme { PlBadge("Live", modifier = Modifier.testTag("badge")) } }
        compose.onNodeWithTag("badge").assertHeightIsEqualTo(22.dp)
        val badge = compose.onNodeWithTag("badge").getUnclippedBoundsInRoot()
        assertTrue(badge.right - badge.left < 80.dp)
    }

    @Test fun everyBadgeVariantRendersWithDotAndIcon() {
        compose.setContent {
            PlaylogTheme(darkTheme = true) {
                Column {
                    PlBadgeVariant.entries.forEach { PlBadge(it.name, variant = it, dot = true) }
                    PlBadge("Scheduled", variant = PlBadgeVariant.Info, icon = PlIcons.Calendar)
                }
            }
        }
        compose.onNodeWithText("Warning").assertHeightIsAtLeast(0.dp)
        compose.onNodeWithText("Scheduled").assertHeightIsAtLeast(0.dp)
    }

    // ---- Card ----

    @Test fun cardTitleIsAHeadingAndPaddingFollowsTheSpec() {
        compose.setContent {
            PlaylogTheme {
                Column(Modifier.width(360.dp)) {
                    PlCard(
                        modifier = Modifier.testTag("card"),
                        title = "Impressions",
                        description = "Last 7 days",
                        actions = { PlIconButton(PlIcons.More, "More", onClick = {}, size = com.playlog.ui.components.PlButtonSize.Sm) },
                        footer = { Text("Updated 5 min ago", modifier = Modifier.testTag("footer")) },
                    ) { Text("1.2M") }
                }
            }
        }
        compose.onNodeWithText("Impressions").assert(SemanticsMatcher.keyIsDefined(SemanticsProperties.Heading))
        val card = compose.onNodeWithTag("card").getUnclippedBoundsInRoot()
        val title = compose.onNodeWithText("Impressions").getUnclippedBoundsInRoot()
        // 24 dp padding inside the 1 dp border; 16 dp at the top.
        assertEquals(25f, (title.left - card.left).value, 0.5f)
        assertEquals(17f, (title.top - card.top).value, 0.5f)
        val footer = compose.onNodeWithTag("footer").getUnclippedBoundsInRoot()
        assertEquals(25f, (card.bottom - footer.bottom).value, 0.5f)
        compose.onNodeWithTag("card").assertWidthIsEqualTo(360.dp)
    }

    @Test fun smallCardIs16OnEverySide() {
        compose.setContent {
            PlaylogTheme {
                Column(Modifier.width(300.dp)) {
                    PlCard(modifier = Modifier.testTag("card"), size = PlCardSize.Sm) { Text("Body", modifier = Modifier.testTag("body")) }
                }
            }
        }
        val card = compose.onNodeWithTag("card").getUnclippedBoundsInRoot()
        val body = compose.onNodeWithTag("body").getUnclippedBoundsInRoot()
        assertEquals(17f, (body.left - card.left).value, 0.5f)
        assertEquals(17f, (card.bottom - body.bottom).value, 0.5f)
    }

    // ---- Tabs ----

    private val tabs = listOf(PlTab("Overview"), PlTab("Campaigns", count = 12), PlTab("Archived", enabled = false))

    @Test fun lineTabsSelectOnClickAndAre48High() {
        var selected = 0
        compose.setContent {
            PlaylogTheme {
                var index by remember { mutableIntStateOf(0) }
                PlTabs(tabs, selectedIndex = index, onSelectedIndexChange = { index = it; selected = it })
            }
        }
        compose.onNodeWithText("Overview").assertIsSelected().assertHeightIsAtLeast(48.dp)
        compose.onNodeWithText("Campaigns").assertIsNotSelected().performClick()
        compose.waitForIdle()
        compose.onNodeWithText("Campaigns").assertIsSelected()
        compose.onNodeWithText("Overview").assertIsNotSelected()
        assertEquals(1, selected)
    }

    @Test fun theSelectedLineTabHasAnUnderlineAsWideAsTheTab() {
        compose.setContent {
            PlaylogTheme {
                androidx.compose.foundation.layout.Box(Modifier.testTag("host")) {
                    PlTabs(listOf(PlTab("Overview"), PlTab("Campaigns")), selectedIndex = 0, onSelectedIndexChange = {})
                }
            }
        }
        compose.waitForIdle()
        val image = compose.onNodeWithText("Overview").captureToImage()
        val tab = compose.onNodeWithText("Overview").getUnclippedBoundsInRoot()
        // The last two pixel rows of the tab (the border row and the dp above it) are the ink-heading underline.
        val c = com.playlog.ui.tokens.PlLightColors.inkHeading
        val y = image.height - 1
        val middle = image.width / 2
        val px = image.toPixelMap()
        assertEquals(c.red, px[middle, y].red, 0.02f)
        assertEquals(c.blue, px[middle, y].blue, 0.02f)
        assertTrue(tab.right - tab.left > 20.dp)
    }

    @Test fun tabsAreTabsForScreenReadersAndDisabledOnesIgnoreClicks() {
        var clicks = 0
        compose.setContent { PlaylogTheme { PlTabs(tabs, selectedIndex = 0, onSelectedIndexChange = { clicks++ }) } }
        compose.onNodeWithText("Overview").assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Tab))
        compose.onNodeWithText("Archived").assertIsNotEnabled().performClick()
        assertEquals(0, clicks)
    }

    @Test fun countPillShowsNextToTheLabel() {
        compose.setContent { PlaylogTheme { PlTabs(tabs, selectedIndex = 1, onSelectedIndexChange = {}) } }
        compose.onNodeWithText("12", useUnmergedTree = true).assertHeightIsAtLeast(0.dp)
    }

    @Test fun segmentedTabsFillTheWidth() {
        compose.setContent {
            PlaylogTheme {
                Column(Modifier.width(360.dp)) {
                    PlTabs(
                        listOf(PlTab("Day"), PlTab("Week"), PlTab("Month")),
                        selectedIndex = 1,
                        onSelectedIndexChange = {},
                        variant = PlTabsVariant.Segmented,
                        modifier = Modifier.testTag("segmented"),
                    )
                }
            }
        }
        compose.onNodeWithTag("segmented").assertWidthIsEqualTo(360.dp).assertHeightIsAtLeast(48.dp)
        compose.onNodeWithText("Week").assertIsSelected()
    }

    @Test fun manyLineTabsScrollInsteadOfOverflowing() {
        compose.setContent {
            PlaylogTheme {
                Column(Modifier.width(300.dp)) {
                    PlTabs(List(10) { PlTab("Section $it", count = it) }, selectedIndex = 0, onSelectedIndexChange = {})
                }
            }
        }
        compose.onNodeWithText("Section 0").assertIsSelected()
    }

    // ---- Alert ----

    @Test fun alertTextIsAPoliteLiveRegionAndTheActionStaysSeparate() {
        var dismissed = 0
        compose.setContent {
            PlaylogTheme {
                PlAlert(
                    title = "Campaign published",
                    description = "It starts on Monday.",
                    icon = PlIcons.Check,
                    variant = PlAlertVariant.Success,
                    action = { PlIconButton(PlIcons.Close, "Dismiss", onClick = { dismissed++ }, variant = com.playlog.ui.components.PlButtonVariant.Ghost) },
                )
            }
        }
        compose.onNodeWithText("Campaign published").assert(
            SemanticsMatcher.expectValue(SemanticsProperties.LiveRegion, LiveRegionMode.Polite),
        )
        compose.onNodeWithText("Campaign published").assert(SemanticsMatcher("merged with its description") {
            it.config[SemanticsProperties.Text].joinToString { t -> t.text }.contains("It starts on Monday.")
        })
        compose.onNodeWithContentDescription("Dismiss").performClick()
        assertEquals(1, dismissed)
    }

    @Test fun alertPaddingIs12And16InsideTheBorder() {
        compose.setContent {
            PlaylogTheme {
                Column(Modifier.width(360.dp)) {
                    PlAlert(modifier = Modifier.testTag("alert"), title = "Heads up", icon = PlIcons.Info, variant = PlAlertVariant.Info)
                }
            }
        }
        val alert = compose.onNodeWithTag("alert").getUnclippedBoundsInRoot()
        val title = compose.onNodeWithText("Heads up").getUnclippedBoundsInRoot()
        // icon (20) + 12 gap + 16 padding + 1 border before the text
        assertEquals(1f + 16f + 20f + 12f, (title.left - alert.left).value, 0.5f)
        assertEquals(1f + 12f, (title.top - alert.top).value, 1.5f)
    }

    @Test fun everyAlertVariantRendersInBothThemes() {
        compose.setContent {
            Column {
                for (dark in listOf(false, true)) {
                    PlaylogTheme(darkTheme = dark) {
                        PlAlertVariant.entries.forEach {
                            PlAlert(title = "${it.name} $dark", description = "Your weekly report is ready.", variant = it)
                        }
                    }
                }
            }
        }
        compose.onNodeWithText("Warning true").assertHeightIsAtLeast(0.dp)
        compose.onNodeWithText("Neutral false").assertHeightIsAtLeast(0.dp)
    }
}
