package com.playlog.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.SnackbarResult
import androidx.compose.material3.Text
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertHeightIsAtLeast
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.assertIsNotSelected
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.click
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.unit.dp
import com.playlog.ui.components.PlAlertDialog
import com.playlog.ui.components.PlBackButton
import com.playlog.ui.components.PlBottomNavBar
import com.playlog.ui.components.PlBottomSheet
import com.playlog.ui.components.PlButton
import com.playlog.ui.components.PlButtonVariant
import com.playlog.ui.components.PlDialog
import com.playlog.ui.components.PlIconButton
import com.playlog.ui.components.PlListDivider
import com.playlog.ui.components.PlListGroup
import com.playlog.ui.components.PlListItem
import com.playlog.ui.components.PlNavDestination
import com.playlog.ui.components.PlScrimTag
import com.playlog.ui.components.PlSnackbarHost
import com.playlog.ui.components.PlSnackbarStatus
import com.playlog.ui.components.PlTopAppBar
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

/** Batch 3: overlays and navigation. Native graphics for real text sizes; a 411 dp window like a phone. */
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "w411dp-h914dp")
class Batch3Test {
    @get:Rule val compose = createComposeRule()

    // ---- ListItem ----

    @Test fun staticRowIsNotClickableAndHasTheSpecPadding() {
        compose.setContent {
            PlaylogTheme {
                Box(Modifier.width(360.dp)) {
                    PlListItem("Sudirman Billboard", description = "Roadside", icon = PlIcons.Tv, modifier = Modifier.testTag("row"))
                }
            }
        }
        compose.onNodeWithTag("row").assert(SemanticsMatcher.keyNotDefined(SemanticsActions.OnClick))
        val row = compose.onNodeWithTag("row").getUnclippedBoundsInRoot()
        val title = compose.onNodeWithText("Sudirman Billboard").getUnclippedBoundsInRoot()
        // 1 border + 16 padding + 20 icon + 12 gap
        assertEquals(49f, (title.left - row.left).value, 0.5f)
    }

    @Test fun tappableRowClicksIsAtLeast48HighAndAnnouncesSelection() {
        var clicks = 0
        compose.setContent {
            PlaylogTheme {
                Column {
                    PlListItem("Dashboard", selected = true, onClick = { clicks++ }, size = com.playlog.ui.components.PlListItemSize.Sm)
                    PlListItem("Reports", onClick = {})
                }
            }
        }
        compose.onNodeWithText("Dashboard").assertIsSelected().assertHeightIsAtLeast(48.dp).performClick()
        assertEquals(1, clicks)
        compose.onNodeWithText("Reports").assertIsNotSelected()
        compose.onNodeWithText("Dashboard").assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Button))
    }

    @Test fun disabledRowIgnoresClicksAndALeadingWidgetKeepsItsSize() {
        var clicks = 0
        compose.setContent {
            PlaylogTheme {
                Column {
                    PlListItem("Off", enabled = false, onClick = { clicks++ })
                    PlListItem("Person", leading = { Box(Modifier.size(32.dp).testTag("leading")) })
                }
            }
        }
        compose.onNodeWithText("Off").assertIsNotEnabled().performClick()
        assertEquals(0, clicks)
        val leading = compose.onNodeWithTag("leading").getUnclippedBoundsInRoot()
        assertEquals(32f, (leading.right - leading.left).value, 0.5f)
    }

    @Test fun groupAndDividerRender() {
        compose.setContent {
            PlaylogTheme {
                PlListGroup(separated = true) {
                    PlListItem("One", showChevron = true, onClick = {})
                    PlListDivider(Modifier.testTag("divider"))
                    PlListItem("Two", showChevron = true, onClick = {})
                }
            }
        }
        compose.onNodeWithTag("divider").assertIsDisplayed()
    }

    // ---- Dialog ----

    @Test fun dialogShowsTitleAsHeadingAndStacksActionsWithTheMainOneOnTop() {
        compose.setContent {
            PlaylogTheme {
                PlDialog(
                    onDismissRequest = {},
                    title = "Rename report",
                    description = "Shown on the dashboard.",
                    actions = listOf(
                        { m -> PlButton("Cancel", onClick = {}, modifier = m, variant = PlButtonVariant.Outline) },
                        { m -> PlButton("Save", onClick = {}, modifier = m) },
                    ),
                ) { Text("Body") }
            }
        }
        compose.onNodeWithText("Rename report").assert(SemanticsMatcher.keyIsDefined(SemanticsProperties.Heading))
        val save = compose.onNodeWithText("Save").getUnclippedBoundsInRoot()
        val cancel = compose.onNodeWithText("Cancel").getUnclippedBoundsInRoot()
        assertTrue("main action on top", save.bottom <= cancel.top)
        assertEquals(save.right - save.left, cancel.right - cancel.left)
    }

    @Test fun dialogClosesFromTheCloseButtonTheScrimButNotFromThePanel() {
        var dismissed = 0
        compose.setContent {
            PlaylogTheme { PlDialog(onDismissRequest = { dismissed++ }, title = "Title") { Text("Body") } }
        }
        compose.onNodeWithText("Body").performClick()
        assertEquals("a tap on the panel does not dismiss", 0, dismissed)
        compose.onNodeWithTag(PlScrimTag).performTouchInput { click(Offset(4f, 4f)) }
        assertEquals(1, dismissed)
        compose.onNodeWithContentDescription("Close").performClick()
        assertEquals(2, dismissed)
    }

    @Test fun alertDialogHasNoCloseButtonIgnoresTheScrimAndSharesTheRow() {
        var dismissed = 0
        var confirmed = 0
        compose.setContent {
            PlaylogTheme {
                PlAlertDialog(
                    onDismissRequest = { dismissed++ },
                    title = "Delete campaign?",
                    description = "This removes 42 screens.",
                    actionLabel = "Delete",
                    onAction = { confirmed++ },
                    destructive = true,
                    icon = PlIcons.Trash,
                )
            }
        }
        compose.onNodeWithContentDescription("Close").assertDoesNotExist()
        compose.onNodeWithTag(PlScrimTag).performTouchInput { click(Offset(4f, 4f)) }
        assertEquals(0, dismissed)
        val cancel = compose.onNodeWithText("Cancel").getUnclippedBoundsInRoot()
        val delete = compose.onNodeWithText("Delete").getUnclippedBoundsInRoot()
        // Equal columns (weights): they differ by at most one pixel of rounding.
        assertEquals("equal columns on phones", (cancel.right - cancel.left).value, (delete.right - delete.left).value, 1f)
        assertEquals(cancel.top, delete.top)
        compose.onNodeWithText("Delete").performClick()
        assertEquals(1, confirmed)
        compose.onNodeWithText("Cancel").performClick()
        assertEquals(1, dismissed)
    }

    // ---- Bottom sheet ----

    @Test fun bottomSheetShowsItsContentAndTheCloseButtonDismisses() {
        var dismissed = false
        compose.setContent {
            PlaylogTheme {
                PlBottomSheet(
                    onDismissRequest = { dismissed = true },
                    title = "Filter screens",
                    description = "Pick what to show.",
                    actions = listOf(
                        { m -> PlButton("Reset", onClick = {}, modifier = m, variant = PlButtonVariant.Outline) },
                        { m -> PlButton("Apply", onClick = {}, modifier = m) },
                    ),
                ) { Text("Option A") }
            }
        }
        compose.waitForIdle()
        compose.onNodeWithText("Filter screens").assert(SemanticsMatcher.keyIsDefined(SemanticsProperties.Heading))
        compose.onNodeWithText("Option A").assertIsDisplayed()
        val apply = compose.onNodeWithText("Apply").getUnclippedBoundsInRoot()
        val reset = compose.onNodeWithText("Reset").getUnclippedBoundsInRoot()
        assertTrue("main action on top", apply.bottom <= reset.top)
        compose.onNodeWithContentDescription("Close").performClick()
        compose.waitUntil(5_000) { dismissed }
        assertTrue(dismissed)
    }

    // ---- Snackbar ----

    @Test fun snackbarShowsAnnouncesRunsItsActionAndGoesAfterSixSeconds() {
        lateinit var state: SnackbarHostState
        var result: SnackbarResult? = null
        lateinit var launch: (suspend SnackbarHostState.() -> Unit) -> Unit
        compose.setContent {
            PlaylogTheme {
                state = remember { SnackbarHostState() }
                val scope = rememberCoroutineScope()
                launch = { block -> scope.launch { state.block() } }
                Box(Modifier.fillMaxSize()) { PlSnackbarHost(state) }
            }
        }
        compose.runOnIdle {
            launch { result = showPlSnackbar("Campaign archived", "Jakarta", PlSnackbarStatus.Success, actionLabel = "Undo") }
        }
        compose.waitForIdle()
        compose.onNodeWithText("Campaign archived").assertIsDisplayed()
        compose.onNodeWithText("Undo").performClick()
        compose.waitForIdle()
        assertEquals(SnackbarResult.ActionPerformed, result)
        compose.onNodeWithText("Campaign archived").assertDoesNotExist()

        compose.mainClock.autoAdvance = false
        compose.runOnIdle { launch { result = showPlSnackbar("Link copied") } }
        compose.mainClock.advanceTimeBy(1_000)
        compose.onNodeWithText("Link copied").assertIsDisplayed()
        compose.mainClock.advanceTimeBy(7_000)
        compose.mainClock.autoAdvance = true
        compose.waitForIdle()
        compose.onNodeWithText("Link copied").assertDoesNotExist()
        assertEquals(SnackbarResult.Dismissed, result)
    }

    // ---- Top app bar ----

    @Test fun topAppBarHasA56DpBarAHeadingTitleAndWorkingButtons() {
        var back = 0
        var search = 0
        compose.setContent {
            PlaylogTheme {
                PlTopAppBar(
                    "Campaigns",
                    modifier = Modifier.testTag("bar"),
                    navigationIcon = { PlBackButton(onClick = { back++ }) },
                    actions = { PlIconButton(PlIcons.Search, "Search", onClick = { search++ }, variant = PlButtonVariant.Ghost) },
                )
            }
        }
        val bar = compose.onNodeWithTag("bar").getUnclippedBoundsInRoot()
        assertEquals(57f, (bar.bottom - bar.top).value, 0.5f) // 56 + the 1 dp border
        compose.onNodeWithText("Campaigns").assert(SemanticsMatcher.keyIsDefined(SemanticsProperties.Heading))
        compose.onNodeWithContentDescription("Back").performClick()
        compose.onNodeWithContentDescription("Search").performClick()
        assertEquals(1, back)
        assertEquals(1, search)
    }

    // ---- Bottom nav bar ----

    @Test fun bottomNavSelectsOnClickHasTabsAndShowsTheCount() {
        val destinations = listOf(
            PlNavDestination(PlIcons.Home, "Home"),
            PlNavDestination(PlIcons.BarChart, "Reports"),
            PlNavDestination(PlIcons.ChatCheck, "Inbox", count = 3),
            PlNavDestination(PlIcons.Settings, "Settings"),
        )
        compose.setContent {
            PlaylogTheme {
                var index by remember { mutableIntStateOf(0) }
                PlBottomNavBar(destinations, index, { index = it })
            }
        }
        compose.onNodeWithText("Home").assertIsSelected().assertHeightIsAtLeast(64.dp)
        compose.onNodeWithText("Home").assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Tab))
        compose.onNodeWithText("Reports").performClick()
        compose.waitForIdle()
        compose.onNodeWithText("Reports").assertIsSelected()
        compose.onNodeWithText("Home").assertIsNotSelected()
        compose.onNodeWithText("3", useUnmergedTree = true).assertIsDisplayed()
    }

    @Test fun bottomNavWithFiveDestinationsFitsAPhone() {
        compose.setContent {
            PlaylogTheme {
                PlBottomNavBar(
                    List(5) { PlNavDestination(PlIcons.Home, "Tab $it") },
                    selectedIndex = 0,
                    onSelectedIndexChange = {},
                )
            }
        }
        compose.onNodeWithText("Tab 4").assertIsDisplayed()
    }
}
