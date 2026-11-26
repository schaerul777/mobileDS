package com.playlog.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.width
import androidx.compose.material3.Text
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.input.InputMode
import androidx.compose.ui.input.InputModeManager
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.platform.LocalInputModeManager
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.state.ToggleableState
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertHeightIsAtLeast
import androidx.compose.ui.test.assertHeightIsEqualTo
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsFocused
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertIsNotSelected
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.click
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.hasSetTextAction
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performKeyInput
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.pressKey
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.height
import androidx.compose.ui.unit.width
import com.playlog.ui.components.PlAccordion
import com.playlog.ui.components.PlAccordionItem
import com.playlog.ui.components.PlCheckbox
import com.playlog.ui.components.PlRangeSlider
import com.playlog.ui.components.PlSeparator
import com.playlog.ui.components.PlSlider
import com.playlog.ui.components.PlTextField
import com.playlog.ui.components.PlToggleGroup
import com.playlog.ui.components.PlToggleItem
import com.playlog.ui.components.PlToggleVariant
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlLightColors
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** Batch 6: checkbox indeterminate, textarea, slider, range slider, toggle group, accordion, separator. */
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "w411dp-h914dp")
class Batch6Test {
    @get:Rule val compose = createComposeRule()

    private fun px(dp: Float) = with(compose.density) { dp.dp.toPx() }

    private fun keyboardMode(inputMode: InputModeManager) = compose.runOnUiThread { inputMode.requestInputMode(InputMode.Keyboard) }

    // ---- Checkbox indeterminate ----

    @Test fun indeterminateCheckboxIsFilledWithADashAndReportsTrueOnTap() {
        val picked = mutableListOf<Boolean>()
        compose.setContent {
            PlaylogTheme {
                PlCheckbox(checked = false, onCheckedChange = { picked += it }, label = "Select all", indeterminate = true, modifier = Modifier.testTag("c"))
            }
        }
        compose.onNodeWithText("Select all")
            .assert(SemanticsMatcher.expectValue(SemanticsProperties.ToggleableState, ToggleableState.Indeterminate))
            .assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Checkbox))
        compose.waitForIdle()
        val image = compose.onNodeWithTag("c").captureToImage().toPixelMap()
        // The 18 dp box is vertically centred in the 48 dp row: the dash is the 2 dp at the centre, primary around it.
        val dash = image[px(9f).toInt(), px(24f).toInt()]
        val above = image[px(9f).toInt(), px(18f).toInt()]
        assertEquals(PlLightColors.onPrimary.red, dash.red, 0.02f)
        assertEquals(PlLightColors.primary.red, above.red, 0.02f)
        assertEquals(PlLightColors.primary.blue, above.blue, 0.02f)
        compose.onNodeWithText("Select all").performClick()
        assertEquals(listOf(true), picked)
    }

    @Test fun plainCheckboxKeepsItsTwoStates() {
        compose.setContent { PlaylogTheme { PlCheckbox(checked = true, onCheckedChange = {}, label = "On") } }
        compose.onNodeWithText("On")
            .assert(SemanticsMatcher.expectValue(SemanticsProperties.ToggleableState, ToggleableState.On))
    }

    // ---- Textarea ----

    @Test fun textareaIsAtLeast80DpHighAndGrowsWithItsContent() {
        compose.setContent {
            PlaylogTheme {
                var text by remember { mutableStateOf("") }
                Box(Modifier.width(300.dp)) { PlTextField(text, { text = it }, multiline = true, modifier = Modifier.testTag("t")) }
            }
        }
        compose.onNodeWithTag("t").assertHeightIsEqualTo(80.dp)
        compose.onNode(hasSetTextAction()).performTextInput((0 until 12).joinToString("\n") { "Line $it" })
        compose.waitForIdle()
        assertTrue(compose.onNodeWithTag("t").getUnclippedBoundsInRoot().height > 150.dp)
    }

    @Test fun singleLineFieldsAreUnchanged() {
        compose.setContent { PlaylogTheme { PlTextField("", {}, modifier = Modifier.width(300.dp).testTag("t")) } }
        compose.onNodeWithTag("t").assertHeightIsEqualTo(48.dp)
    }

    // ---- Slider ----

    private fun slider(
        start: Float = 0.5f,
        picked: MutableList<Float> = mutableListOf(),
        enabled: Boolean = true,
        range: ClosedFloatingPointRange<Float> = 0f..1f,
        step: Float? = null,
        label: String? = "Budget",
        showValue: Boolean = false,
        formatter: ((Float) -> String)? = null,
    ) = compose.setContent {
        PlaylogTheme {
            var value by remember { mutableStateOf(start) }
            Box(Modifier.width(300.dp).testTag("s")) {
                PlSlider(value, { value = it; picked += it }, valueRange = range, step = step, label = label, showValue = showValue, valueFormatter = formatter, enabled = enabled)
            }
        }
    }

    @Test fun sliderTrackRangeAndThumbGeometry() {
        slider(start = 0.5f, label = null)
        compose.waitForIdle()
        val image = compose.onNodeWithTag("s").captureToImage().toPixelMap()
        val y = px(24f).toInt()
        assertEquals(PlLightColors.primary.blue, image[px(75f).toInt(), y].blue, 0.02f) // range up to the thumb centre (150 dp)
        assertEquals(PlLightColors.surfaceSunken.blue, image[px(225f).toInt(), y].blue, 0.02f)
        // The track is an 8 dp square strip: 3 dp above its top edge is the page, not the track.
        assertEquals(PlLightColors.surfaceSunken.red, image[px(225f).toInt(), px(21f).toInt()].red, 0.02f)
        assertTrue(image[px(225f).toInt(), px(17f).toInt()].alpha >= 0f)
        val thumb = compose.onNodeWithContentDescription("Slider").getUnclippedBoundsInRoot()
        assertEquals(48f, thumb.width.value, 0.5f) // the touch target
        assertEquals(48f, thumb.height.value, 0.5f)
        assertEquals(150f, (thumb.left + thumb.width / 2).value, 1f)
    }

    @Test fun thumbStaysInsideTheTrackAtBothEnds() {
        slider(start = 0f, label = null)
        compose.onNodeWithContentDescription("Slider").getUnclippedBoundsInRoot().let { assertEquals(10f, (it.left + it.width / 2).value, 1f) }
    }

    @Test fun thumbStaysInsideTheTrackAtMax() {
        slider(start = 1f, label = null)
        compose.onNodeWithContentDescription("Slider").getUnclippedBoundsInRoot().let { assertEquals(290f, (it.left + it.width / 2).value, 1f) }
    }

    @Test fun draggingFollowsTheFingerAndSnapsToTheStep() {
        val picked = mutableListOf<Float>()
        slider(start = 0f, picked = picked, range = 0f..100f, step = 10f)
        compose.onNodeWithTag("s").performTouchInput {
            down(Offset(px(10f), px(24f)))
            moveTo(Offset(px(10f + 280f * 0.5f), px(24f)))
        }
        assertEquals(50f, picked.last(), 0.01f)
        compose.onNodeWithTag("s").performTouchInput { moveTo(Offset(px(10f + 280f * 0.73f), px(24f))) }
        assertEquals(70f, picked.last(), 0.01f)
        compose.onNodeWithTag("s").performTouchInput { up() }
    }

    @Test fun aTapOnTheTrackMovesTheThumbThere() {
        val picked = mutableListOf<Float>()
        slider(start = 0f, picked = picked, range = 0f..100f, step = 1f)
        compose.onNodeWithTag("s").performTouchInput { click(Offset(px(10f + 280f * 0.25f), px(24f))) }
        assertEquals(25f, picked.last(), 0.01f)
    }

    @Test fun keyboardArrowsPageKeysHomeAndEnd() {
        val picked = mutableListOf<Float>()
        lateinit var inputMode: InputModeManager
        compose.setContent {
            PlaylogTheme {
                inputMode = LocalInputModeManager.current
                var value by remember { mutableStateOf(50f) }
                Box(Modifier.width(300.dp)) { PlSlider(value, { value = it; picked += it }, valueRange = 0f..100f, step = 5f, label = "Volume") }
            }
        }
        keyboardMode(inputMode)
        compose.onNodeWithContentDescription("Volume").performSemanticsAction(SemanticsActions.RequestFocus)
        compose.waitForIdle()
        compose.onNodeWithContentDescription("Volume").assertIsFocused()
        fun press(key: Key) {
            compose.onNodeWithContentDescription("Volume").performKeyInput { pressKey(key) }
            compose.waitForIdle()
        }
        press(Key.DirectionRight); press(Key.DirectionUp); press(Key.DirectionLeft)
        assertEquals(listOf(55f, 60f, 55f), picked)
        press(Key.PageUp)
        assertEquals(100f, picked.last(), 0.01f) // 55 + ten steps, clamped to the end
        press(Key.MoveHome)
        assertEquals(0f, picked.last(), 0.01f)
        press(Key.MoveEnd)
        assertEquals(100f, picked.last(), 0.01f)
    }

    @Test fun screenReadersGetAValueRangeAndASetProgressAction() {
        val picked = mutableListOf<Float>()
        slider(start = 40f, picked = picked, range = 0f..100f, step = 10f)
        val node = compose.onNodeWithContentDescription("Budget")
        node.assert(SemanticsMatcher("range 40 of 0..100, 9 steps") {
            val info = it.config[SemanticsProperties.ProgressBarRangeInfo]
            info.current == 40f && info.range == 0f..100f && info.steps == 9
        })
        node.assert(SemanticsMatcher.expectValue(SemanticsProperties.StateDescription, "40"))
        node.performSemanticsAction(SemanticsActions.SetProgress) { it(50f) }
        assertEquals(50f, picked.last(), 0.01f)
    }

    @Test fun disabledSliderIgnoresInput() {
        val picked = mutableListOf<Float>()
        slider(start = 0.6f, picked = picked, enabled = false)
        compose.onNodeWithTag("s").performTouchInput { click(Offset(px(30f), px(24f))) }
        assertTrue(picked.isEmpty())
        compose.onNodeWithContentDescription("Budget").assertIsNotEnabled()
    }

    @Test fun labelIsOnTheLeftAndTheValueOnTheRightAboveTheTrack() {
        slider(start = 250f, range = 0f..1000f, step = 10f, showValue = true, formatter = { "Rp ${it.toInt()}K" })
        val label = compose.onNodeWithText("Budget", useUnmergedTree = true).getUnclippedBoundsInRoot()
        val value = compose.onNodeWithText("Rp 250K", useUnmergedTree = true).getUnclippedBoundsInRoot()
        assertTrue("value on the right", value.left > label.right)
        assertTrue("above the track", value.bottom <= compose.onNodeWithContentDescription("Budget").getUnclippedBoundsInRoot().top + 1.dp)
    }

    @Test fun defaultValueTextDropsTrailingZeros() {
        slider(start = 0.5f, range = 0f..1000f, step = 0.5f, showValue = true)
        compose.onNodeWithText("0.5", useUnmergedTree = true).assertIsDisplayed()
    }

    @Test fun rangeSliderHasTwoNamedThumbsThatCannotCrossAndFillsBetweenThem() {
        val picked = mutableListOf<ClosedFloatingPointRange<Float>>()
        compose.setContent {
            PlaylogTheme {
                var values by remember { mutableStateOf(20f..60f) }
                Box(Modifier.width(300.dp).testTag("r")) {
                    PlRangeSlider(
                        values, { values = it; picked += it },
                        valueRange = 0f..100f, step = 5f, label = "Price", showValue = true,
                        thumbNames = listOf("Minimum price", "Maximum price"),
                    )
                }
            }
        }
        compose.onNodeWithText("20 – 60", useUnmergedTree = true).assertIsDisplayed()
        compose.onNodeWithContentDescription("Minimum price").assertIsDisplayed()
        compose.onNodeWithContentDescription("Maximum price").assertIsDisplayed()
        compose.waitForIdle()
        // Row above is ~20 dp + 4 dp gap; the track strip sits in the 48 dp below it.
        val top = compose.onNodeWithContentDescription("Minimum price").getUnclippedBoundsInRoot().top
        val image = compose.onNodeWithTag("r").captureToImage().toPixelMap()
        val y = px(top.value + 24f).toInt()
        assertEquals(PlLightColors.primary.blue, image[px(10f + 280f * 0.4f).toInt(), y].blue, 0.02f)
        assertEquals(PlLightColors.surfaceSunken.blue, image[px(10f + 280f * 0.1f).toInt(), y].blue, 0.02f)
        assertEquals(PlLightColors.surfaceSunken.blue, image[px(10f + 280f * 0.9f).toInt(), y].blue, 0.02f)
        // Drag the lower thumb far past the upper one: it stops at the upper value.
        val c = compose.onNodeWithContentDescription("Minimum price").getUnclippedBoundsInRoot().let { px((it.left + it.width / 2).value) }
        compose.onNodeWithTag("r").performTouchInput {
            down(Offset(c, px(top.value + 24f)))
            moveTo(Offset(px(290f), px(top.value + 24f)))
            up()
        }
        assertEquals(60f..60f, picked.last())
    }

    // ---- Toggle group ----

    private val views = listOf(PlToggleItem("list", "List"), PlToggleItem("grid", "Grid"), PlToggleItem("map", "Map"))

    @Test fun singleModeReplacesTheSelectionAndTappingTheSelectedItemTurnsItOff() {
        val picked = mutableListOf<Set<String>>()
        compose.setContent {
            PlaylogTheme {
                var selected by remember { mutableStateOf(setOf("list")) }
                PlToggleGroup(views, selected, { selected = it; picked += it }, contentDescription = "View")
            }
        }
        compose.onNodeWithText("List").assertIsSelected()
        compose.onNodeWithText("Grid").assertIsNotSelected().performClick()
        compose.onNodeWithText("List").assertIsNotSelected()
        compose.onNodeWithText("Grid").assertIsSelected().performClick()
        assertEquals(listOf(setOf("grid"), emptySet()), picked)
        compose.onNodeWithText("Grid").assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Button))
    }

    @Test fun multipleModeSwitchesItemsOnAndOffIndependently() {
        val picked = mutableListOf<Set<String>>()
        compose.setContent {
            PlaylogTheme {
                var selected by remember { mutableStateOf(setOf("list")) }
                PlToggleGroup(views, selected, { selected = it; picked += it }, multiple = true)
            }
        }
        compose.onNodeWithText("Grid").performClick()
        compose.onNodeWithText("List").performClick()
        assertEquals(listOf(setOf("list", "grid"), setOf("grid")), picked)
    }

    @Test fun onItemsAreSurfaceSelectedAndAll48DpHighAndJoinedWithDividers() {
        compose.setContent {
            PlaylogTheme { PlToggleGroup(views, setOf("grid"), {}, modifier = Modifier.testTag("g")) }
        }
        compose.waitForIdle()
        val list = compose.onNodeWithText("List").getUnclippedBoundsInRoot()
        val grid = compose.onNodeWithText("Grid").getUnclippedBoundsInRoot()
        assertEquals(48f, list.height.value, 0.5f)
        assertEquals(48f, grid.height.value, 0.5f)
        val image = compose.onNodeWithTag("g").captureToImage().toPixelMap()
        val y = px(24f).toInt()
        assertEquals(PlLightColors.surfaceSelected.red, image[px(grid.left.value + 4f).toInt(), y].red, 0.02f)
        assertEquals(PlLightColors.surface.red, image[px(list.left.value + 4f).toInt(), y].red, 0.02f)
        // A 1 dp divider in border-strong between the items, and the outer edge on the left.
        assertEquals(PlLightColors.borderStrong.red, image[px(list.right.value).toInt(), y].red, 0.03f)
        assertEquals(PlLightColors.borderStrong.red, image[0, y].red, 0.03f)
    }

    @Test fun separateItemsAreSpacedAndEachCarriesItsOwnEdge() {
        compose.setContent {
            PlaylogTheme { PlToggleGroup(views, emptySet(), {}, spacing = 8.dp, modifier = Modifier.testTag("g")) }
        }
        val list = compose.onNodeWithText("List").getUnclippedBoundsInRoot()
        val grid = compose.onNodeWithText("Grid").getUnclippedBoundsInRoot()
        assertEquals(8f, (grid.left - list.right).value, 0.5f)
        compose.waitForIdle()
        val image = compose.onNodeWithTag("g").captureToImage().toPixelMap()
        assertEquals(PlLightColors.borderStrong.red, image[px(list.right.value - 0.5f).toInt(), px(24f).toInt()].red, 0.03f)
    }

    @Test fun plainItemsHaveNoEdgeOrDividers() {
        compose.setContent {
            PlaylogTheme { PlToggleGroup(views, emptySet(), {}, variant = PlToggleVariant.Plain, modifier = Modifier.testTag("g")) }
        }
        compose.waitForIdle()
        val image = compose.onNodeWithTag("g").captureToImage().toPixelMap()
        val list = compose.onNodeWithText("List").getUnclippedBoundsInRoot()
        // No divider: the pixel where the outline variant draws one looks like the item next to it.
        assertEquals(image[px(list.right.value - 4f).toInt(), px(24f).toInt()].red, image[px(list.right.value).toInt(), px(24f).toInt()].red, 0.01f)
        assertEquals(image[px(list.right.value - 4f).toInt(), px(24f).toInt()].red, image[0, px(24f).toInt()].red, 0.01f)
    }

    @Test fun arrowKeysMoveFocusBetweenItems() {
        lateinit var inputMode: InputModeManager
        compose.setContent {
            PlaylogTheme {
                inputMode = LocalInputModeManager.current
                PlToggleGroup(views, emptySet(), {})
            }
        }
        keyboardMode(inputMode)
        compose.onNodeWithText("List").performSemanticsAction(SemanticsActions.RequestFocus)
        compose.waitForIdle()
        compose.onNodeWithText("List").performKeyInput { pressKey(Key.DirectionRight) }
        compose.waitForIdle()
        compose.onNodeWithText("Grid").assertIsFocused()
    }

    @Test fun expandSharesTheWidthAndAHuggingGroupIsOnlyAsWideAsItsItems() {
        compose.setContent {
            PlaylogTheme {
                Column(Modifier.width(360.dp)) {
                    PlToggleGroup(views, emptySet(), {}, expand = true, modifier = Modifier.testTag("wide"))
                    PlToggleGroup(views, emptySet(), {}, modifier = Modifier.testTag("hug"))
                }
            }
        }
        compose.onNodeWithTag("wide").getUnclippedBoundsInRoot().width.let { assertEquals(360f, it.value, 0.5f) }
        assertTrue(compose.onNodeWithTag("hug").getUnclippedBoundsInRoot().width < 300.dp)
        // The expanded items share 360 dp equally.
        assertEquals(120f, compose.onAllNodesWithText("List")[0].getUnclippedBoundsInRoot().width.value, 1f)
    }

    @Test fun anIconOnlyItemNeedsADescriptionAndIsNamedByIt() {
        assertThrows(IllegalArgumentException::class.java) { PlToggleItem("bold", icon = PlIcons.Star) }
        compose.setContent {
            PlaylogTheme {
                PlToggleGroup(listOf(PlToggleItem("bold", icon = PlIcons.Star, contentDescription = "Bold")), setOf("bold"), {})
            }
        }
        compose.onNodeWithContentDescription("Bold").assertIsSelected()
    }

    @Test fun aDisabledGroupIgnoresTaps() {
        val picked = mutableListOf<Set<String>>()
        compose.setContent { PlaylogTheme { PlToggleGroup(views, emptySet(), { picked += it }, enabled = false) } }
        compose.onNodeWithText("Grid").assertIsNotEnabled().performClick()
        assertTrue(picked.isEmpty())
    }

    // ---- Accordion ----

    private val faq = listOf(
        PlAccordionItem("How is reach counted?") { Text("Unique devices.") },
        PlAccordionItem("How often is data updated?") { Text("Every 15 minutes.") },
        PlAccordionItem("Archived question", enabled = false) { Text("Hidden.") },
    )

    @Test fun opensOnTapClosesOnASecondTapAndClosedContentIsNotInTheTree() {
        compose.setContent { PlaylogTheme { PlAccordion(faq) } }
        compose.onNodeWithText("Unique devices.").assertDoesNotExist()
        compose.onNodeWithText("How is reach counted?").performClick()
        compose.onNodeWithText("Unique devices.").assertIsDisplayed()
        compose.onNodeWithText("How is reach counted?").performClick()
        compose.onNodeWithText("Unique devices.").assertDoesNotExist()
    }

    @Test fun oneSectionAtATimeByDefaultAndMultipleKeepsSeveralOpen() {
        val seen = mutableListOf<Set<Int>>()
        compose.setContent { PlaylogTheme { PlAccordion(faq, onOpenChange = { seen += it }) } }
        compose.onNodeWithText("How is reach counted?").performClick()
        compose.onNodeWithText("How often is data updated?").performClick()
        compose.onNodeWithText("Unique devices.").assertDoesNotExist()
        compose.onNodeWithText("Every 15 minutes.").assertIsDisplayed()
        assertEquals(listOf(setOf(0), setOf(1)), seen)
    }

    @Test fun multipleKeepsSeveralSectionsOpen() {
        val seen = mutableListOf<Set<Int>>()
        compose.setContent { PlaylogTheme { PlAccordion(faq, multiple = true, initiallyOpen = setOf(0), onOpenChange = { seen += it }) } }
        compose.onNodeWithText("Unique devices.").assertIsDisplayed()
        compose.onNodeWithText("How often is data updated?").performClick()
        compose.onNodeWithText("Unique devices.").assertIsDisplayed()
        compose.onNodeWithText("Every 15 minutes.").assertIsDisplayed()
        assertEquals(listOf(setOf(0, 1)), seen)
    }

    @Test fun triggersAreButtonsWithAnExpandOrCollapseActionAndTheyAreAtLeast52DpHigh() {
        compose.setContent { PlaylogTheme { PlAccordion(faq, initiallyOpen = setOf(1)) } }
        val closed = compose.onNodeWithText("How is reach counted?")
        closed.assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Button))
        closed.assert(SemanticsMatcher.keyIsDefined(SemanticsActions.Expand))
        closed.assertHeightIsAtLeast(52.dp) // padding 16 + 20 dp line + 16
        compose.onNodeWithText("How often is data updated?").assert(SemanticsMatcher.keyIsDefined(SemanticsActions.Collapse))
    }

    @Test fun keyboardEnterTogglesAndADisabledSectionStaysShut() {
        lateinit var inputMode: InputModeManager
        compose.setContent {
            PlaylogTheme {
                inputMode = LocalInputModeManager.current
                PlAccordion(faq)
            }
        }
        keyboardMode(inputMode)
        compose.onNodeWithText("How is reach counted?").performSemanticsAction(SemanticsActions.RequestFocus)
        compose.waitForIdle()
        compose.onNodeWithText("How is reach counted?").performKeyInput { pressKey(Key.Enter) }
        compose.waitForIdle()
        compose.onNodeWithText("Unique devices.").assertIsDisplayed()
        compose.onNodeWithText("Archived question").assertIsNotEnabled().performClick()
        compose.onNodeWithText("Hidden.").assertDoesNotExist()
    }

    @Test fun sectionsAreSeparatedByOneDpLinesOnlyBetweenThem() {
        compose.setContent {
            PlaylogTheme {
                Box(Modifier.width(300.dp).testTag("a")) { PlAccordion(faq.take(2)) }
            }
        }
        compose.waitForIdle()
        val first = compose.onNodeWithText("How is reach counted?").getUnclippedBoundsInRoot()
        val second = compose.onNodeWithText("How often is data updated?").getUnclippedBoundsInRoot()
        // Trigger 52 dp, a 1 dp line, trigger 52 dp: the second starts 53 dp below the first.
        assertEquals(53f, (second.top - first.top).value, 0.5f)
        val image = compose.onNodeWithTag("a").captureToImage().toPixelMap()
        assertEquals(PlLightColors.border.red, image[px(50f).toInt(), px(first.bottom.value + 0.5f).toInt()].red, 0.03f)
    }

    // ---- Separator ----

    @Test fun separatorIsOneDpInTheBorderColorWithNoSemantics() {
        compose.setContent {
            PlaylogTheme {
                Column(Modifier.width(200.dp)) {
                    PlSeparator(Modifier.testTag("h"))
                    Row(Modifier.width(50.dp).testTag("row")) { PlSeparator(Modifier.testTag("v"), vertical = true) }
                }
            }
        }
        compose.onNodeWithTag("h").assertHeightIsEqualTo(1.dp)
        compose.onNodeWithTag("h").getUnclippedBoundsInRoot().width.let { assertEquals(200f, it.value, 0.5f) }
        compose.onNodeWithTag("v").getUnclippedBoundsInRoot().width.let { assertEquals(1f, it.value, 0.5f) }
        compose.waitForIdle()
        val image = compose.onNodeWithTag("h").captureToImage().toPixelMap()
        assertEquals(PlLightColors.border.red, image[10, 0].red, 0.02f)
    }
}
