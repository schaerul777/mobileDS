package com.playlog.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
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
import androidx.compose.ui.test.assertHeightIsEqualTo
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsFocused
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onAllNodesWithContentDescription
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performKeyInput
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.pressKey
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.height
import androidx.compose.ui.unit.width
import com.playlog.ui.components.PlCalendar
import com.playlog.ui.components.PlDatePicker
import com.playlog.ui.components.PlDateRange
import com.playlog.ui.components.PlDateRangePicker
import com.playlog.ui.components.PlDateRangePreset
import com.playlog.ui.components.PlRangeCalendar
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlLightColors
import java.time.DayOfWeek
import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.time.format.FormatStyle
import java.util.Locale
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** Batch 7: calendar, range calendar, date picker, date range picker. */
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "w411dp-h914dp")
class Batch7Test {
    @get:Rule val compose = createComposeRule()

    private val today = LocalDate.of(2026, 11, 19) // a Thursday
    private val full = DateTimeFormatter.ofLocalizedDate(FormatStyle.FULL).withLocale(Locale.US)

    private fun label(y: Int, m: Int, d: Int) = LocalDate.of(y, m, d).format(full)
    private fun nov(d: Int) = label(2026, 11, d)
    private fun px(dp: Float) = with(compose.density) { dp.dp.toPx() }
    private fun day(d: Int) = compose.onNodeWithContentDescription(nov(d) + if (d == 19) ", Today" else "")

    private fun single(
        selected: LocalDate? = null,
        picked: MutableList<LocalDate> = mutableListOf(),
        min: LocalDate? = null,
        max: LocalDate? = null,
        disabled: ((LocalDate) -> Boolean)? = null,
        weekStartsOn: DayOfWeek = DayOfWeek.MONDAY,
    ) = compose.setContent {
        PlaylogTheme {
            var value by remember { mutableStateOf(selected) }
            Box(Modifier.width(360.dp).testTag("cal")) {
                PlCalendar(value, { value = it; picked += it }, minDate = min, maxDate = max, isDateDisabled = disabled, weekStartsOn = weekStartsOn, today = today)
            }
        }
    }

    // ---- Calendar ----

    @Test fun headerShowsTheMonthAndWeekdaysStartOnMonday() {
        single()
        compose.onNodeWithText("November 2026").assertIsDisplayed()
        // The weekday row reads M T W T F S S from Monday (it is hidden from screen readers, so use the unmerged tree).
        val letters = compose.onAllNodesWithText("M", useUnmergedTree = true).fetchSemanticsNodes()
        assertTrue(letters.isNotEmpty())
        // 1 Nov 2026 is a Sunday: the first Monday row starts with 26 Oct.
        compose.onNodeWithContentDescription(label(2026, 10, 26)).assertIsDisplayed()
        // The day cell is a 48 dp high touch target sharing the width.
        val cell = day(19).getUnclippedBoundsInRoot()
        assertEquals(48f, cell.height.value, 0.5f)
        assertEquals(360f / 7f, cell.width.value, 1f)
    }

    @Test fun selectedDayIsPrimaryAndTodayHasAOneDpPrimaryEdge() {
        single(selected = LocalDate.of(2026, 11, 10))
        compose.waitForIdle()
        val image = compose.onNodeWithTag("cal").captureToImage().toPixelMap()
        val sel = day(10).getUnclippedBoundsInRoot()
        val cx = px((sel.left + sel.width / 2).value)
        val top = px(sel.top.value)
        // A corner of the 40 dp box, away from the number, is primary.
        assertEquals(PlLightColors.primary.blue, image[(cx - px(16f)).toInt(), (top + px(8f)).toInt()].blue, 0.02f)
        val td = day(19).getUnclippedBoundsInRoot()
        val tx = px((td.left + td.width / 2).value)
        val ty = px(td.top.value)
        // Today: the edge at the top of the 40 dp box (4 dp into the cell) is primary, the inside is not filled.
        assertEquals(PlLightColors.primary.blue, image[tx.toInt(), (ty + px(4.5f)).toInt()].blue, 0.05f)
        assertTrue(image[(tx - px(16f)).toInt(), (ty + px(10f)).toInt()].blue != PlLightColors.primary.blue)
    }

    @Test fun tappingADayReportsItAndOutsideDaysAreTappableAndShowTheirMonth() {
        val picked = mutableListOf<LocalDate>()
        single(picked = picked)
        day(12).performClick()
        assertEquals(listOf(LocalDate.of(2026, 11, 12)), picked)
        // The grid ends with Sunday 6 December.
        compose.onNodeWithContentDescription(label(2026, 12, 3)).performClick()
        compose.waitForIdle()
        assertEquals(LocalDate.of(2026, 12, 3), picked.last())
        compose.onNodeWithText("December 2026").assertIsDisplayed()
    }

    @Test fun arrowsChangeTheMonthAndMinAndMaxStopThem() {
        single(min = LocalDate.of(2026, 10, 5), max = LocalDate.of(2026, 12, 20))
        compose.onNodeWithContentDescription("Next month").performClick()
        compose.onNodeWithText("December 2026").assertIsDisplayed()
        compose.onNodeWithContentDescription("Next month").assertIsNotEnabled()
        compose.onNodeWithContentDescription("Previous month").performClick()
        compose.onNodeWithContentDescription("Previous month").performClick()
        compose.onNodeWithText("October 2026").assertIsDisplayed()
        compose.onNodeWithContentDescription("Previous month").assertIsNotEnabled()
    }

    @Test fun daysOutsideTheLimitsAndDisabledDaysIgnoreTaps() {
        val picked = mutableListOf<LocalDate>()
        single(picked = picked, min = LocalDate.of(2026, 11, 5), disabled = { it.dayOfWeek == DayOfWeek.SUNDAY })
        compose.onNodeWithContentDescription(nov(3)).assertIsNotEnabled().performClick() // before min
        compose.onNodeWithContentDescription(nov(8)).assertIsNotEnabled().performClick() // a Sunday
        assertTrue(picked.isEmpty())
        day(9).performClick()
        assertEquals(listOf(LocalDate.of(2026, 11, 9)), picked)
    }

    @Test fun screenReadersHearEachDayAsAButtonWithItsFullDateSelectedAndToday() {
        single(selected = LocalDate.of(2026, 11, 10))
        day(10).assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Button))
            .assert(SemanticsMatcher.expectValue(SemanticsProperties.Selected, true))
        day(19).assertIsDisplayed()
        compose.onNodeWithText("November 2026").assert(SemanticsMatcher.keyIsDefined(SemanticsProperties.Heading))
    }

    @Test fun keyboardArrowsMoveByDayAndWeekAcrossMonthsAndPageKeysByMonth() {
        val picked = mutableListOf<LocalDate>()
        lateinit var inputMode: InputModeManager
        compose.setContent {
            PlaylogTheme {
                inputMode = LocalInputModeManager.current
                var value by remember { mutableStateOf<LocalDate?>(LocalDate.of(2026, 11, 30)) }
                Box(Modifier.width(360.dp)) { PlCalendar(value, { value = it; picked += it }, today = today) }
            }
        }
        compose.runOnUiThread { inputMode.requestInputMode(InputMode.Keyboard) }
        // The selected day is the one Tab stop.
        day(30).performSemanticsAction(SemanticsActions.RequestFocus)
        compose.waitForIdle()
        day(30).assertIsFocused()
        fun press(key: Key) {
            compose.onRoot().performKeyInput { pressKey(key) }
            compose.waitForIdle()
        }
        press(Key.DirectionRight) // 1 Dec: next month
        compose.onNodeWithText("December 2026").assertIsDisplayed()
        compose.onNodeWithContentDescription(label(2026, 12, 1)).assertIsFocused()
        press(Key.DirectionDown) // 8 Dec
        compose.onNodeWithContentDescription(label(2026, 12, 8)).assertIsFocused()
        press(Key.PageUp) // 8 Nov
        compose.onNodeWithText("November 2026").assertIsDisplayed()
        day(8).assertIsFocused()
        press(Key.Enter)
        assertEquals(LocalDate.of(2026, 11, 8), picked.last())
        press(Key.MoveHome) // Monday 2 Nov
        day(2).assertIsFocused()
        press(Key.MoveEnd) // Sunday 8 Nov
        day(8).assertIsFocused()
    }

    @Test fun sundayAsTheFirstDayStartsTheGridOnSunday() {
        single(weekStartsOn = DayOfWeek.SUNDAY)
        // 1 Nov 2026 is a Sunday: no outside days before it.
        assertEquals(0, compose.onAllNodesWithContentDescription(label(2026, 10, 31)).fetchSemanticsNodes().size)
        day(1).assertIsDisplayed()
    }

    // ---- Range calendar ----

    private fun range(picked: MutableList<PlDateRange> = mutableListOf(), start: PlDateRange? = null) = compose.setContent {
        PlaylogTheme {
            var value by remember { mutableStateOf(start) }
            Box(Modifier.width(360.dp).testTag("cal")) {
                PlRangeCalendar(value, { value = it; picked += it }, today = today)
            }
        }
    }

    @Test fun firstTapStartsSecondEndsAnEarlierSecondTapSwapsAndAFinishedRangeRestarts() {
        val picked = mutableListOf<PlDateRange>()
        range(picked)
        day(10).performClick()
        day(14).performClick()
        assertEquals(listOf(PlDateRange(LocalDate.of(2026, 11, 10)), PlDateRange(LocalDate.of(2026, 11, 10), LocalDate.of(2026, 11, 14))), picked)
        day(20).performClick()
        assertEquals(PlDateRange(LocalDate.of(2026, 11, 20)), picked.last())
        day(16).performClick() // earlier than the start: swapped
        assertEquals(PlDateRange(LocalDate.of(2026, 11, 16), LocalDate.of(2026, 11, 20)), picked.last())
    }

    @Test fun startAndEndArePrimaryAndTheMiddleIsOneSurfaceSelectedBand() {
        range(start = PlDateRange(LocalDate.of(2026, 11, 10), LocalDate.of(2026, 11, 13)))
        compose.waitForIdle()
        val image = compose.onNodeWithTag("cal").captureToImage().toPixelMap()
        fun sample(d: Int, dx: Float): androidx.compose.ui.graphics.Color {
            val b = day(d).getUnclippedBoundsInRoot()
            return image[px((b.left + b.width / 2).value + dx).toInt(), px(b.top.value + 8f).toInt()]
        }
        assertEquals(PlLightColors.primary.blue, sample(10, 0f).blue, 0.02f)
        assertEquals(PlLightColors.primary.blue, sample(13, 0f).blue, 0.02f)
        assertEquals(PlLightColors.surfaceSelected.blue, sample(11, 0f).blue, 0.02f)
        // The band is continuous: the middle fills its whole cell, so even the cell edge is filled; a day outside the range is not.
        val cellHalf = day(11).getUnclippedBoundsInRoot().width.value / 2f
        assertEquals(PlLightColors.surfaceSelected.blue, sample(11, cellHalf - 2f).blue, 0.02f)
        assertTrue(sample(16, cellHalf - 2f).blue != PlLightColors.surfaceSelected.blue)
        day(11).assert(SemanticsMatcher.expectValue(SemanticsProperties.Selected, true))
    }

    // ---- Date picker ----

    private fun pickDay15(): LocalDate = LocalDate.now().withDayOfMonth(15)
    private fun node15() = compose.onNodeWithContentDescription(pickDay15().format(full))

    @Test fun datePickerLooksLikeAFieldAndShowsPlaceholderHintAndValue() {
        compose.setContent {
            PlaylogTheme {
                Column(Modifier.width(300.dp)) {
                    PlDatePicker(null, {}, label = "Start date", hint = "When the campaign goes live.", modifier = Modifier.testTag("empty"))
                    PlDatePicker(LocalDate.of(2026, 11, 19), {}, label = "End date", modifier = Modifier.testTag("full"))
                }
            }
        }
        compose.onNodeWithText("Select date").assertIsDisplayed()
        // The hint is read as part of the field, not as a separate item.
        compose.onNodeWithContentDescription("When the campaign goes live.", substring = true).assertExists()
        compose.onNodeWithText("19 Nov 2026").assertIsDisplayed()
        compose.onNodeWithTag("full").assertHeightIsEqualTo(48.dp + 20.dp + 6.dp) // field + label line + 6 dp gap
    }

    @Test fun datePickerFieldIsOneButtonWithLabelValueAndHint() {
        compose.setContent { PlaylogTheme { PlDatePicker(LocalDate.of(2026, 11, 19), {}, label = "Start date", hint = "Starts at 00:00") } }
        compose.onNodeWithContentDescription("Start date, 19 Nov 2026, Starts at 00:00")
            .assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Button))
    }

    @Test fun formatDateOverridesTheText() {
        compose.setContent { PlaylogTheme { PlDatePicker(LocalDate.of(2026, 11, 19), {}, formatDate = { "${it.dayOfMonth}/${it.monthValue}" }) } }
        compose.onNodeWithText("19/11").assertIsDisplayed()
    }

    @Test fun datePickerOpensASheetAndTappingADayPicksItAndClosesIt() {
        val picked = mutableListOf<LocalDate?>()
        compose.setContent {
            PlaylogTheme {
                var value by remember { mutableStateOf<LocalDate?>(null) }
                PlDatePicker(value, { value = it; picked += it }, label = "Start date")
            }
        }
        compose.onNodeWithText("Select date").performClick()
        compose.waitForIdle()
        compose.onNodeWithContentDescription("Next month").assertIsDisplayed()
        node15().performClick()
        compose.waitUntil(5_000) { picked.isNotEmpty() }
        assertEquals(listOf<LocalDate?>(pickDay15()), picked)
        compose.waitUntil(5_000) { compose.onAllNodesWithContentDescription("Next month").fetchSemanticsNodes().isEmpty() }
    }

    @Test fun clearableShowsAClearButtonOnlyWhileADateIsSetAndReportsNull() {
        val picked = mutableListOf<LocalDate?>()
        compose.setContent {
            PlaylogTheme {
                Column {
                    PlDatePicker(null, { picked += it }, clearable = true)
                    PlDatePicker(LocalDate.of(2026, 11, 19), { picked += it }, clearable = true)
                }
            }
        }
        assertEquals(1, compose.onAllNodesWithContentDescription("Clear date").fetchSemanticsNodes().size)
        compose.onNodeWithContentDescription("Clear date").performClick()
        assertEquals(listOf<LocalDate?>(null), picked)
        // The clear tap did not open the sheet.
        assertEquals(0, compose.onAllNodesWithContentDescription("Next month").fetchSemanticsNodes().size)
    }

    @Test fun errorReplacesTheHintAndADisabledPickerDoesNotOpen() {
        compose.setContent {
            PlaylogTheme {
                Column {
                    PlDatePicker(null, {}, hint = "hint", errorText = "Pick a date.")
                    PlDatePicker(null, null, label = "Disabled")
                }
            }
        }
        compose.onNodeWithContentDescription("Pick a date.", substring = true).assertExists()
        assertEquals(0, compose.onAllNodesWithContentDescription("hint", substring = true).fetchSemanticsNodes().size)
        compose.onNodeWithContentDescription("Disabled, Select date").assertIsNotEnabled().performClick()
        assertEquals(0, compose.onAllNodesWithContentDescription("Next month").fetchSemanticsNodes().size)
    }

    // ---- Date range picker ----

    @Test fun twoTapsPickTheRangeAndCloseTheSheet() {
        val picked = mutableListOf<PlDateRange?>()
        compose.setContent {
            PlaylogTheme {
                var value by remember { mutableStateOf<PlDateRange?>(null) }
                PlDateRangePicker(value, { value = it; picked += it }, label = "Report period")
            }
        }
        compose.onNodeWithText("Select dates").performClick()
        compose.waitForIdle()
        val now = LocalDate.now()
        fun d(n: Int) = compose.onNodeWithContentDescription(now.withDayOfMonth(n).format(full))
        d(10).performClick()
        compose.waitForIdle()
        compose.onNodeWithContentDescription("Next month").assertIsDisplayed() // still open after the first end
        d(14).performClick()
        compose.waitUntil(5_000) { picked.isNotEmpty() }
        assertEquals(PlDateRange(now.withDayOfMonth(10), now.withDayOfMonth(14)), picked.single())
    }

    @Test fun rangeValueReadsStartDashEndOrJustTheStart() {
        compose.setContent {
            PlaylogTheme {
                Column {
                    PlDateRangePicker(PlDateRange(LocalDate.of(2026, 11, 19), LocalDate.of(2026, 11, 26)), {})
                    PlDateRangePicker(PlDateRange(LocalDate.of(2026, 11, 19)), {})
                }
            }
        }
        compose.onNodeWithText("19 Nov 2026 – 26 Nov 2026").assertIsDisplayed()
        compose.onNodeWithText("19 Nov 2026", substring = false).assertIsDisplayed()
    }

    @Test fun presetsApplyAtOnceAndCloseTheSheet() {
        val picked = mutableListOf<PlDateRange?>()
        compose.setContent {
            PlaylogTheme { PlDateRangePicker(null, { picked += it }, presets = PlDateRangePreset.defaults()) }
        }
        compose.onNodeWithText("Select dates").performClick()
        compose.waitForIdle()
        compose.onNodeWithText("Today").assertIsDisplayed()
        compose.onNodeWithText("Last 7 days").performClick()
        compose.waitUntil(5_000) { picked.isNotEmpty() }
        val r = picked.single()!!
        assertEquals(6L, java.time.temporal.ChronoUnit.DAYS.between(r.start, r.end))
    }

    @Test fun clearableRangePickerReportsNull() {
        val picked = mutableListOf<PlDateRange?>()
        compose.setContent {
            PlaylogTheme { PlDateRangePicker(PlDateRange(LocalDate.of(2026, 11, 19), LocalDate.of(2026, 11, 26)), { picked += it }, clearable = true) }
        }
        compose.onNodeWithContentDescription("Clear dates").performClick()
        assertEquals(listOf<PlDateRange?>(null), picked)
    }
}
