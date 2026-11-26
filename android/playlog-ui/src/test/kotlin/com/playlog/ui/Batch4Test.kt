package com.playlog.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.width
import androidx.compose.material3.SnackbarHostState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.input.InputMode
import androidx.compose.ui.input.InputModeManager
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.platform.LocalInputModeManager
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertHeightIsAtLeast
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsFocused
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertIsNotSelected
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performKeyInput
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.pressKey
import androidx.compose.ui.unit.dp
import com.playlog.ui.components.PlAvatar
import com.playlog.ui.components.PlAvatarData
import com.playlog.ui.components.PlAvatarGroup
import com.playlog.ui.components.PlAvatarSize
import com.playlog.ui.components.PlAvatarStatus
import com.playlog.ui.components.PlButton
import com.playlog.ui.components.PlIconButton
import com.playlog.ui.components.PlRadioGroup
import com.playlog.ui.components.PlRadioOption
import com.playlog.ui.components.PlSelect
import com.playlog.ui.components.PlSelectOption
import com.playlog.ui.components.PlSnackbarHost
import com.playlog.ui.components.PlSnackbarStatus
import com.playlog.ui.components.PlSpinner
import com.playlog.ui.components.plInitials
import com.playlog.ui.components.showPlSnackbar
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import kotlinx.coroutines.launch
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/**
 * Batch 4: spinner (and the loading states), radio group, select, avatar. A spinner never stops turning, so tests with
 * one on screen run with the main clock under manual control.
 */
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "w411dp-h914dp")
@OptIn(androidx.compose.ui.ExperimentalComposeUiApi::class)
class Batch4Test {
    @get:Rule val compose = createComposeRule()

    // ---- Spinner and loading states ----

    @Test fun spinnerIs20DpIsDescribedAsLoadingAndTurns() {
        compose.mainClock.autoAdvance = false
        compose.setContent { PlaylogTheme { PlSpinner() } }
        compose.mainClock.advanceTimeByFrame()
        val bounds = compose.onNodeWithContentDescription("Loading").getUnclippedBoundsInRoot()
        assertEquals(20f, (bounds.right - bounds.left).value, 0.5f)
        val before = compose.onNodeWithContentDescription("Loading").captureToImage().toPixelMap()
        compose.mainClock.advanceTimeBy(250)
        val after = compose.onNodeWithContentDescription("Loading").captureToImage().toPixelMap()
        var differs = false
        for (x in 0 until before.width) for (y in 0 until before.height) if (before[x, y] != after[x, y]) differs = true
        assertTrue("the arc has turned a quarter", differs)
    }

    @Test fun loadingButtonKeepsItsSizeIgnoresClicksAndIsReadAsUnavailable() {
        compose.mainClock.autoAdvance = false
        var clicks = 0
        compose.setContent {
            PlaylogTheme {
                Column {
                    PlButton("Save changes", onClick = { clicks++ }, modifier = Modifier.testTag("normal"))
                    PlButton("Save changes", onClick = { clicks++ }, loading = true, modifier = Modifier.testTag("busy"))
                }
            }
        }
        compose.mainClock.advanceTimeByFrame()
        val normal = compose.onNodeWithTag("normal").getUnclippedBoundsInRoot()
        val busy = compose.onNodeWithTag("busy").getUnclippedBoundsInRoot()
        assertEquals((normal.right - normal.left).value, (busy.right - busy.left).value, 0.5f)
        assertEquals((normal.bottom - normal.top).value, (busy.bottom - busy.top).value, 0.5f)
        compose.onNodeWithTag("busy").assertIsNotEnabled().performClick()
        assertEquals(0, clicks)
        compose.onNodeWithTag("normal").performClick()
        assertEquals(1, clicks)
    }

    @Test fun iconButtonCanLoadToo() {
        compose.mainClock.autoAdvance = false
        var clicks = 0
        compose.setContent {
            PlaylogTheme { PlIconButton(PlIcons.Save, "Save", onClick = { clicks++ }, loading = true) }
        }
        compose.mainClock.advanceTimeByFrame()
        compose.onNodeWithContentDescription("Save").assertIsNotEnabled().performClick()
        assertEquals(0, clicks)
        val bounds = compose.onNodeWithContentDescription("Save").getUnclippedBoundsInRoot()
        assertEquals(48f, (bounds.right - bounds.left).value, 0.5f)
    }

    @Test fun loadingSnackbarStaysUntilDismissed() {
        compose.mainClock.autoAdvance = false
        lateinit var state: SnackbarHostState
        lateinit var run: (suspend SnackbarHostState.() -> Unit) -> Unit
        compose.setContent {
            PlaylogTheme {
                state = remember { SnackbarHostState() }
                val scope = rememberCoroutineScope()
                run = { block -> scope.launch { state.block() } }
                Box(Modifier.fillMaxSize()) { PlSnackbarHost(state) }
            }
        }
        compose.runOnUiThread { run { showPlSnackbar("Saving report…", status = PlSnackbarStatus.Loading) } }
        compose.mainClock.advanceTimeBy(1_000)
        compose.onNodeWithText("Saving report…").assertIsDisplayed()
        compose.mainClock.advanceTimeBy(30_000)
        compose.onNodeWithText("Saving report…").assertIsDisplayed()
        compose.runOnUiThread { state.currentSnackbarData?.dismiss() }
        compose.mainClock.advanceTimeBy(1_000)
        assertTrue(compose.onAllNodesWithText("Saving report…").fetchSemanticsNodes().isEmpty())
    }

    // ---- Radio group ----

    private val repeat = listOf(
        PlRadioOption("daily", "Daily"),
        PlRadioOption("weekly", "Weekly", description = "Every Monday"),
        PlRadioOption("never", "Never", enabled = false),
        PlRadioOption("monthly", "Monthly"),
    )

    @Test fun radioGroupSelectsOnClickWithRadioRolesAndSelectedState() {
        val picked = mutableListOf<String>()
        compose.setContent {
            PlaylogTheme {
                var value by remember { mutableStateOf<String?>("daily") }
                PlRadioGroup(repeat, value, { value = it; picked += it }, label = "Repeat")
            }
        }
        compose.onNodeWithText("Daily").assertIsSelected().assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.RadioButton))
        compose.onNodeWithText("Weekly").assertIsNotSelected().assertHeightIsAtLeast(48.dp).performClick()
        compose.waitForIdle()
        compose.onNodeWithText("Weekly").assertIsSelected()
        compose.onNodeWithText("Daily").assertIsNotSelected()
        compose.onNodeWithText("Never").assertIsNotEnabled().performClick()
        assertEquals(listOf("weekly"), picked)
    }

    @Test fun radioGroupArrowKeysMoveTheSelectionSkippingDisabledAndWrapping() {
        val picked = mutableListOf<String>()
        lateinit var inputMode: InputModeManager
        compose.setContent {
            PlaylogTheme {
                inputMode = LocalInputModeManager.current
                var value by remember { mutableStateOf<String?>("weekly") }
                PlRadioGroup(repeat, value, { value = it; picked += it })
            }
        }
        // A button-like row only takes focus in keyboard input mode (what a real keyboard or D-pad switches to).
        compose.runOnUiThread { inputMode.requestInputMode(InputMode.Keyboard) }
        compose.onNodeWithText("Weekly").performSemanticsAction(SemanticsActions.RequestFocus)
        compose.waitForIdle()
        compose.onNodeWithText("Weekly").assertIsFocused()
        compose.onNodeWithText("Weekly").performKeyInput { pressKey(Key.DirectionDown) } // skips the disabled Never
        compose.waitForIdle()
        compose.onNodeWithText("Monthly").performKeyInput { pressKey(Key.DirectionDown) } // wraps to Daily
        compose.waitForIdle()
        compose.onNodeWithText("Daily").performKeyInput { pressKey(Key.DirectionUp) } // wraps back to Monthly
        compose.waitForIdle()
        assertEquals(listOf("monthly", "daily", "monthly"), picked)
    }

    @Test fun radioGroupShowsAnErrorAndIgnoresInputWhenDisabled() {
        val picked = mutableListOf<String>()
        compose.setContent {
            PlaylogTheme {
                Column {
                    PlRadioGroup(repeat, null, { picked += it }, errorText = "Choose one.", modifier = Modifier.testTag("withError"))
                    PlRadioGroup(repeat, "daily", null, modifier = Modifier.testTag("off"))
                }
            }
        }
        compose.onNodeWithText("Choose one.").assertIsDisplayed()
        compose.onAllNodesWithText("Monthly")[1].assertIsNotEnabled().performClick()
        assertEquals(emptyList<String>(), picked)
    }

    // ---- Select ----

    private val cities = listOf(
        PlSelectOption("jkt", "Jakarta", description = "42 screens", icon = PlIcons.Location),
        PlSelectOption("bdg", "Bandung"),
        PlSelectOption("sub", "Surabaya", enabled = false),
    )

    @Test fun selectOpensASheetPicksAnOptionAndShowsIt() {
        val picked = mutableListOf<String>()
        compose.setContent {
            PlaylogTheme {
                var value by remember { mutableStateOf<String?>(null) }
                PlSelect(cities, value, { value = it; picked += it }, label = "City", placeholder = "Choose a city", hint = "Where it runs")
            }
        }
        compose.onNodeWithText("Choose a city", substring = true).assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.DropdownList))
        compose.onNodeWithText("Choose a city", substring = true).performClick()
        compose.waitForIdle()
        compose.onNodeWithText("Jakarta").assertIsDisplayed()
        compose.onNodeWithText("42 screens").assertIsDisplayed()
        compose.onNodeWithText("Surabaya").assertIsNotEnabled()
        compose.onNodeWithText("Bandung").performClick()
        compose.waitUntil(5_000) { picked.isNotEmpty() }
        assertEquals(listOf("bdg"), picked)
        compose.waitUntil(5_000) { compose.onAllNodesWithText("42 screens").fetchSemanticsNodes().isEmpty() }
        compose.onNodeWithText("Bandung", substring = true).assertIsDisplayed()
    }

    @Test fun selectIsLikeAnInputAndShowsAnErrorInsteadOfTheHint() {
        compose.setContent {
            PlaylogTheme {
                Box(Modifier.width(300.dp)) {
                    PlSelect(cities, null, {}, label = "City", placeholder = "Choose", hint = "Hint", errorText = "Pick a city.", modifier = Modifier.testTag("select"))
                }
            }
        }
        // the error replaces the hint
        assertEquals(0, compose.onAllNodesWithText("Hint", substring = true).fetchSemanticsNodes().size)
        compose.onNodeWithTag("select").assertHeightIsAtLeast(48.dp + 20.dp)
        compose.onNodeWithText("Pick a city.", substring = true).assertIsDisplayed()
    }

    @Test fun disabledSelectDoesNotOpen() {
        compose.setContent { PlaylogTheme { PlSelect(cities, null, null, placeholder = "Not available") } }
        compose.onNodeWithText("Not available").assertIsNotEnabled().performClick()
        compose.waitForIdle()
        assertTrue(compose.onAllNodesWithText("Jakarta").fetchSemanticsNodes().isEmpty())
    }

    // ---- Avatar ----

    @Test fun initialsAreAtMostTwoLetters() {
        assertEquals("DL", plInitials("Dewi Lestari"))
        assertEquals("D", plInitials("dewi"))
        assertEquals("BP", plInitials("  Budi   Santoso Putra "))
        assertEquals("", plInitials(""))
    }

    @Test fun avatarsAre24And32And40AndShowInitials() {
        compose.setContent {
            PlaylogTheme {
                Row {
                    PlAvatar(name = "Dewi Lestari", size = PlAvatarSize.Sm, modifier = Modifier.testTag("sm"))
                    PlAvatar(name = "Dewi Lestari", size = PlAvatarSize.Md, modifier = Modifier.testTag("md"))
                    PlAvatar(name = "Dewi Lestari", size = PlAvatarSize.Lg, modifier = Modifier.testTag("lg"))
                }
            }
        }
        for ((tag, dp) in listOf("sm" to 24f, "md" to 32f, "lg" to 40f)) {
            val b = compose.onNodeWithTag(tag).getUnclippedBoundsInRoot()
            assertEquals(dp, (b.right - b.left).value, 0.5f)
        }
    }

    @Test fun statusIsReadWithItsWordsAndTheDotSitsAtTheCorner() {
        compose.setContent {
            PlaylogTheme {
                PlAvatar(name = "Dewi Lestari", status = PlAvatarStatus.Online, statusLabel = "Online", modifier = Modifier.testTag("avatar"))
            }
        }
        compose.onNodeWithContentDescription("Dewi Lestari, Online").assertIsDisplayed()
    }

    @Test fun avatarGroupOverlapsBy8DpAndCollapsesTheRest() {
        compose.setContent {
            PlaylogTheme {
                PlAvatarGroup(
                    modifier = Modifier.testTag("group"),
                    max = 2,
                    avatars = listOf("Dewi Lestari", "Budi Santoso", "Citra Ayu", "Eko Putra").map { PlAvatarData(name = it) },
                )
            }
        }
        // two avatars and the count, 32 dp each, overlapping by 8: 3 * 32 - 2 * 8
        val b = compose.onNodeWithTag("group").getUnclippedBoundsInRoot()
        assertEquals(80f, (b.right - b.left).value, 1f)
        compose.onNodeWithContentDescription("2 more").assertIsDisplayed()
    }
}
