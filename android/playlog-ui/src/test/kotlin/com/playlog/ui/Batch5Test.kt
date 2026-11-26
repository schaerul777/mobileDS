package com.playlog.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.width
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.unit.dp
import com.playlog.ui.components.PlButton
import com.playlog.ui.components.PlButtonVariant
import com.playlog.ui.components.PlEmpty
import com.playlog.ui.components.PlProgress
import com.playlog.ui.components.PlSkeleton
import com.playlog.ui.components.PlSkeletonCircle
import com.playlog.ui.components.PlSkeletonGroup
import com.playlog.ui.components.PlStatCard
import com.playlog.ui.components.PlTrend
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlLightColors
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** Batch 5: progress, skeleton, stat card, empty. Skeletons pulse forever, so those tests drive the clock by hand. */
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "w411dp-h914dp")
class Batch5Test {
    @get:Rule val compose = createComposeRule()

    // ---- Progress ----

    @Test fun progressFillsTheTrackUpToTheValueInPlaylogGreen() {
        compose.setContent {
            PlaylogTheme { Box(Modifier.width(300.dp)) { PlProgress(0.42f, label = "Upload", modifier = Modifier.testTag("p")) } }
        }
        compose.waitForIdle()
        val image = compose.onNodeWithTag("p").captureToImage().toPixelMap()
        val y = image.height - 4
        val filled = image[(image.width * 0.2f).toInt(), y]
        val empty = image[(image.width * 0.8f).toInt(), y]
        assertEquals(PlLightColors.accent.green, filled.green, 0.02f)
        assertEquals(PlLightColors.accent.red, filled.red, 0.02f)
        assertEquals(PlLightColors.surfaceSunken.red, empty.red, 0.02f)
        assertEquals(300f, image.width.toFloat(), 1f)
    }

    @Test fun progressHasLabelRightValueAndSemantics() {
        compose.setContent { PlaylogTheme { PlProgress(0.25f, label = "Screens synced", valueLabel = "3 of 12") } }
        compose.onNodeWithText("3 of 12", useUnmergedTree = true).assertIsDisplayed()
        compose.onNodeWithContentDescription("Screens synced")
            .assert(SemanticsMatcher.keyIsDefined(SemanticsProperties.ProgressBarRangeInfo))
            .assert(SemanticsMatcher.expectValue(SemanticsProperties.StateDescription, "25%"))
        val label = compose.onNodeWithText("Screens synced", useUnmergedTree = true).getUnclippedBoundsInRoot()
        val value = compose.onNodeWithText("3 of 12", useUnmergedTree = true).getUnclippedBoundsInRoot()
        assertTrue("the value is on the right", value.left > label.right)
    }

    // ---- Skeleton ----

    /**
     * A captured node is composited on the opaque window background, so the pulse shows as the color moving toward
     * white (the alpha channel stays 1): the red channel of surface-sunken (#F3F2EE) rises as the block fades.
     */
    private fun shade(tag: String) = compose.onNodeWithTag(tag).captureToImage().toPixelMap().let { it[it.width / 2, it.height / 2].red }

    @Test fun skeletonsPulseTogetherBetweenFullAndHalfStrength() {
        compose.mainClock.autoAdvance = false
        compose.setContent {
            PlaylogTheme {
                // No announcement here: a clearing group would hide the test tags.
                PlSkeletonGroup(contentDescription = null) {
                    Column {
                        PlSkeleton(width = 100.dp, modifier = Modifier.testTag("a"))
                        PlSkeleton(width = 80.dp, modifier = Modifier.testTag("b"))
                    }
                }
            }
        }
        compose.mainClock.advanceTimeByFrame()
        val full = shade("a")
        assertEquals(PlLightColors.surfaceSunken.red, full, 0.01f)
        compose.mainClock.advanceTimeBy(1_100)
        assertTrue("half faded: lighter", shade("a") > full + 0.01f)
        assertEquals("in step", shade("a"), shade("b"), 0.002f)
        compose.mainClock.advanceTimeBy(1_000)
        assertEquals("back to full strength", full, shade("a"), 0.01f)
    }

    @Test fun aLoneSkeletonPulsesOnItsOwn() {
        compose.mainClock.autoAdvance = false
        compose.setContent { PlaylogTheme { PlSkeletonCircle(32.dp, Modifier.testTag("c")) } }
        compose.mainClock.advanceTimeByFrame()
        val full = shade("c")
        compose.mainClock.advanceTimeBy(1_100)
        assertTrue(shade("c") > full + 0.01f)
    }

    @Test fun aGroupNamesTheLoadingRegionOnce() {
        compose.mainClock.autoAdvance = false
        compose.setContent {
            PlaylogTheme { PlSkeletonGroup { Column { PlSkeleton(width = 100.dp); PlSkeleton(width = 80.dp) } } }
        }
        compose.mainClock.advanceTimeByFrame()
        compose.onNodeWithContentDescription("Loading").assertIsDisplayed()
    }

    // ---- StatCard ----

    @Test fun statCardChromeAndOneSpokenItem() {
        compose.setContent {
            PlaylogTheme {
                Box(Modifier.width(360.dp)) {
                    PlStatCard(
                        "Impressions", "1.24M", modifier = Modifier.testTag("card"), icon = PlIcons.Eye,
                        delta = "+8.2%", deltaContentDescription = "up 8.2 percent", trend = PlTrend.Good, footer = "vs last week",
                    )
                }
            }
        }
        compose.onNodeWithContentDescription("Impressions, 1.24M, up 8.2 percent, vs last week").assertIsDisplayed()
        val card = compose.onNodeWithTag("card").getUnclippedBoundsInRoot()
        val label = compose.onNodeWithText("Impressions", useUnmergedTree = true).getUnclippedBoundsInRoot()
        // padding 24 inside the 1 dp border
        assertEquals(25f, (label.left - card.left).value, 0.5f)
        val value = compose.onNodeWithText("1.24M", useUnmergedTree = true).getUnclippedBoundsInRoot()
        assertTrue(value.top > label.bottom)
    }

    @Test fun statCardLoadingKeepsTheLabelAndSwapsTheFigureForSkeletons() {
        compose.mainClock.autoAdvance = false
        compose.setContent {
            PlaylogTheme {
                Column(Modifier.width(360.dp)) {
                    PlStatCard("Impressions", "1.24M", delta = "+8.2%", footer = "vs last week", modifier = Modifier.testTag("loaded"))
                    PlStatCard("Impressions", "", loading = true, modifier = Modifier.testTag("loading"))
                }
            }
        }
        compose.mainClock.advanceTimeByFrame()
        compose.onNodeWithContentDescription("Impressions, loading").assertIsDisplayed()
        val loaded = compose.onNodeWithTag("loaded").getUnclippedBoundsInRoot()
        val loading = compose.onNodeWithTag("loading").getUnclippedBoundsInRoot()
        // The footer skeleton (12) is shorter than the caption line (16): at most a few dp shorter.
        assertTrue(((loaded.bottom - loaded.top) - (loading.bottom - loading.top)).value in 0f..6f)
    }

    @Test fun aLongFigureShrinksInsteadOfOverflowingOnANarrowCard() {
        compose.setContent {
            PlaylogTheme {
                Box(Modifier.width(220.dp)) { PlStatCard("Total reach", "12,345,678,901", modifier = Modifier.testTag("card")) }
            }
        }
        val card = compose.onNodeWithTag("card").getUnclippedBoundsInRoot()
        val value = compose.onNodeWithText("12,345,678,901", useUnmergedTree = true).getUnclippedBoundsInRoot()
        assertTrue("the figure stays inside the card padding", value.right <= card.right - 24.dp + 1.dp)
    }

    // ---- Empty ----

    @Test fun emptyHasThePaddingTileTitleDescriptionAndActions() {
        compose.setContent {
            PlaylogTheme {
                Box(Modifier.width(375.dp)) {
                    PlEmpty(
                        title = "No campaigns yet",
                        description = "Create your first campaign to start tracking reach.",
                        icon = PlIcons.Folder,
                        modifier = Modifier.testTag("empty"),
                        actions = { PlButton("New campaign", onClick = {}) },
                    )
                }
            }
        }
        compose.onNodeWithText("No campaigns yet").assert(SemanticsMatcher.keyIsDefined(SemanticsProperties.Heading))
        val empty = compose.onNodeWithTag("empty").getUnclippedBoundsInRoot()
        val title = compose.onNodeWithText("No campaigns yet").getUnclippedBoundsInRoot()
        val description = compose.onNodeWithText("Create your first", substring = true).getUnclippedBoundsInRoot()
        val action = compose.onNodeWithText("New campaign").getUnclippedBoundsInRoot()
        assertEquals(4f, (description.top - title.bottom).value, 1f)
        assertEquals(16f, (action.top - description.bottom).value, 1f)
        assertEquals(48f, (empty.bottom - action.bottom).value, 1f)
        assertEquals((empty.left + empty.right).value / 2, (title.left + title.right).value / 2, 1f)
    }

    @Test fun emptyCentresItselfInABoundedAreaAndKeepsTheTextBlockAtMost384Wide() {
        compose.setContent {
            PlaylogTheme {
                Box(Modifier.width(800.dp).height(600.dp)) {
                    PlEmpty(
                        title = "Nothing to show",
                        description = "A long description that should wrap well before it gets wider than the maximum text width of the block. ".repeat(3),
                        modifier = Modifier.fillMaxSize().testTag("empty"),
                        actions = {
                            PlButton("Primary action", onClick = {})
                            PlButton("Secondary", onClick = {}, variant = PlButtonVariant.Outline)
                        },
                    )
                }
            }
        }
        val empty = compose.onNodeWithTag("empty").getUnclippedBoundsInRoot()
        val title = compose.onNodeWithText("Nothing to show").getUnclippedBoundsInRoot()
        val action = compose.onNodeWithText("Primary action").getUnclippedBoundsInRoot()
        val description = compose.onNodeWithText("A long description", substring = true).getUnclippedBoundsInRoot()
        assertTrue((description.right - description.left) <= 384.dp)
        val centre = ((title.top + action.bottom) / 2).value
        assertEquals(((empty.top + empty.bottom) / 2).value, centre, 2f)
        val second = compose.onNodeWithText("Secondary").getUnclippedBoundsInRoot()
        assertEquals(8f, (second.left - action.right).value, 1.5f)
        assertTrue(compose.onAllNodesWithText("Secondary").fetchSemanticsNodes().isNotEmpty())
    }
}
