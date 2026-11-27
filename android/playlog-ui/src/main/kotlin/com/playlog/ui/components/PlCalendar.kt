package com.playlog.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusProperties
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.input.key.KeyEventType
import androidx.compose.ui.input.key.isShiftPressed
import androidx.compose.ui.input.key.key
import androidx.compose.ui.input.key.onKeyEvent
import androidx.compose.ui.input.key.type
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.collectPlInteraction
import com.playlog.ui.foundation.plFocusRing
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlOpacity
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSize
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles
import java.time.DayOfWeek
import java.time.LocalDate
import java.time.YearMonth
import java.time.format.DateTimeFormatter
import java.time.format.FormatStyle
import java.time.format.TextStyle

/** A span of days. [end] is null while only the first end has been picked. */
data class PlDateRange(val start: LocalDate, val end: LocalDate? = null) {
    val isComplete: Boolean get() = end != null
}

private val DayBox = 40.dp
private val RowHeight = PlSize.minTouchTarget

/**
 * The Playlog calendar (playlogDS COMPONENT-SPECS "Calendar"), single day: one month with a header (month and year,
 * previous and next arrows), a weekday row and a grid of days. It has no fill or border of its own; it sits in a
 * bottom sheet ([PlDatePicker]) or a card. Dates are [java.time.LocalDate]; the library desugars `java.time` for
 * Android 7.
 *
 * A day is a 40 dp square inside a 48 dp high touch cell that shares the width equally. Selected days are primary
 * (Green in dark mode), today has a 1 dp primary edge and semibold text, outside days are muted and stay tappable,
 * disabled days ([minDate], [maxDate], [isDateDisabled]) are at 40%.
 *
 * Keyboard: arrows move by day and week, Page Up and Page Down by month (with Shift by year), Home and End to the
 * start and end of the week, Enter and Space select. Only one day is a Tab stop; the arrows move between days and
 * across months. Screen readers hear every day as a button with its full date, selected and today. Weeks start on
 * Monday ([weekStartsOn]); month, weekday and date text follow the device locale. Without [onSelectedChange] the
 * calendar is disabled. Week numbers and month and year dropdowns are not built.
 *
 * ```kotlin
 * PlCalendar(selected = date, onSelectedChange = { date = it })
 * ```
 */
@Composable
fun PlCalendar(
    selected: LocalDate?,
    onSelectedChange: ((LocalDate) -> Unit)?,
    modifier: Modifier = Modifier,
    initialMonth: YearMonth? = null,
    minDate: LocalDate? = null,
    maxDate: LocalDate? = null,
    isDateDisabled: ((LocalDate) -> Boolean)? = null,
    weekStartsOn: DayOfWeek = DayOfWeek.MONDAY,
    fixedWeeks: Boolean = false,
    today: LocalDate = LocalDate.now(),
    todayLabel: String = "Today",
    previousMonthLabel: String = "Previous month",
    nextMonthLabel: String = "Next month",
) {
    CalendarCore(
        range = null,
        single = selected,
        onPick = onSelectedChange,
        modifier = modifier,
        initialMonth = initialMonth ?: selected?.let { YearMonth.from(it) },
        minDate = minDate, maxDate = maxDate, isDateDisabled = isDateDisabled,
        weekStartsOn = weekStartsOn, fixedWeeks = fixedWeeks, today = today,
        todayLabel = todayLabel, previousMonthLabel = previousMonthLabel, nextMonthLabel = nextMonthLabel,
    )
}

/**
 * The range calendar: the same month grid, picking a span. The first tap sets the start, the second the end (an
 * earlier second tap swaps them), a tap on a finished range starts a new one. Start and end are primary, middle days
 * surface-selected with ink-heading, joined into one band with radius 4 only at the ends and at the row edges; a start
 * with no end yet looks like a single selected day.
 */
@Composable
fun PlRangeCalendar(
    selectedRange: PlDateRange?,
    onRangeChange: ((PlDateRange) -> Unit)?,
    modifier: Modifier = Modifier,
    initialMonth: YearMonth? = null,
    minDate: LocalDate? = null,
    maxDate: LocalDate? = null,
    isDateDisabled: ((LocalDate) -> Boolean)? = null,
    weekStartsOn: DayOfWeek = DayOfWeek.MONDAY,
    fixedWeeks: Boolean = false,
    today: LocalDate = LocalDate.now(),
    todayLabel: String = "Today",
    previousMonthLabel: String = "Previous month",
    nextMonthLabel: String = "Next month",
) {
    CalendarCore(
        range = selectedRange,
        single = null,
        onPick = onRangeChange?.let { change ->
            { date ->
                val r = selectedRange
                change(
                    when {
                        r == null || r.end != null -> PlDateRange(date)
                        date.isBefore(r.start) -> PlDateRange(date, r.start)
                        else -> PlDateRange(r.start, date)
                    },
                )
            }
        },
        modifier = modifier,
        initialMonth = initialMonth ?: selectedRange?.let { YearMonth.from(it.start) },
        minDate = minDate, maxDate = maxDate, isDateDisabled = isDateDisabled,
        weekStartsOn = weekStartsOn, fixedWeeks = fixedWeeks, today = today,
        todayLabel = todayLabel, previousMonthLabel = previousMonthLabel, nextMonthLabel = nextMonthLabel,
    )
}

private fun YearMonth.index(): Int = year * 12 + (monthValue - 1)
private fun monthOf(index: Int): YearMonth = YearMonth.of(index / 12, index % 12 + 1)

@Composable
private fun CalendarCore(
    range: PlDateRange?,
    single: LocalDate?,
    onPick: ((LocalDate) -> Unit)?,
    modifier: Modifier,
    initialMonth: YearMonth?,
    minDate: LocalDate?,
    maxDate: LocalDate?,
    isDateDisabled: ((LocalDate) -> Boolean)?,
    weekStartsOn: DayOfWeek,
    fixedWeeks: Boolean,
    today: LocalDate,
    todayLabel: String,
    previousMonthLabel: String,
    nextMonthLabel: String,
) {
    val c = PlaylogTheme.colors
    val locale = LocalConfiguration.current.locales[0]
    val rtl = LocalLayoutDirection.current == LayoutDirection.Rtl

    fun clamp(m: YearMonth): YearMonth {
        val lo = minDate?.let { YearMonth.from(it) }
        val hi = maxDate?.let { YearMonth.from(it) }
        return when {
            lo != null && m < lo -> lo
            hi != null && m > hi -> hi
            else -> m
        }
    }

    var monthIndex by rememberSaveable { mutableIntStateOf(clamp(initialMonth ?: YearMonth.from(today)).index()) }
    var focusEpoch by remember { mutableIntStateOf(0) }
    var focusDate by remember { mutableStateOf<LocalDate?>(null) }
    val month = monthOf(monthIndex)
    val requesters = remember { List(42) { FocusRequester() } }

    fun enabled(d: LocalDate): Boolean =
        onPick != null &&
            (minDate == null || !d.isBefore(minDate)) &&
            (maxDate == null || !d.isAfter(maxDate)) &&
            isDateDisabled?.invoke(d) != true

    fun gridStart(m: YearMonth): LocalDate {
        val first = m.atDay(1)
        return first.minusDays(((first.dayOfWeek.value - weekStartsOn.value + 7) % 7).toLong())
    }

    val start = gridStart(month)
    val offset = (month.atDay(1).dayOfWeek.value - weekStartsOn.value + 7) % 7
    val rows = if (fixedWeeks) 6 else Math.ceil((offset + month.lengthOfMonth()) / 7.0).toInt()
    val count = rows * 7

    // The one day that is a Tab stop: the focused day, else the selected one, else today, else the first enabled day.
    val tabStop: LocalDate? = run {
        val candidates = listOf(focusDate, single ?: range?.start, today)
        candidates.firstOrNull { it != null && YearMonth.from(it) == month && enabled(it) }
            ?: (0 until count).map { start.plusDays(it.toLong()) }.firstOrNull { YearMonth.from(it) == month && enabled(it) }
    }

    fun pick(date: LocalDate) {
        if (!enabled(date)) return
        monthIndex = YearMonth.from(date).index()
        focusDate = date
        onPick?.invoke(date)
    }

    /** Moves keyboard focus to [target] (showing its month), skipping disabled days when stepping by [step] days. */
    fun moveFocus(target: LocalDate, step: Long) {
        var t = target
        var i = 0
        while (!enabled(t) && i++ < 400) {
            if (step == 0L) return
            t = t.plusDays(step)
            if (minDate != null && t.isBefore(minDate)) return
            if (maxDate != null && t.isAfter(maxDate)) return
        }
        if (!enabled(t)) return
        focusDate = t
        monthIndex = YearMonth.from(t).index()
        focusEpoch++
    }

    LaunchedEffect(focusEpoch) {
        val d = focusDate ?: return@LaunchedEffect
        if (focusEpoch == 0) return@LaunchedEffect
        val index = java.time.temporal.ChronoUnit.DAYS.between(gridStart(monthOf(monthIndex)), d).toInt()
        if (index in 0..41) runCatching { requesters[index].requestFocus() }
    }

    val dayFormat = remember(locale) { DateTimeFormatter.ofLocalizedDate(FormatStyle.FULL).withLocale(locale) }
    val titleFormat = remember(locale) { DateTimeFormatter.ofPattern("LLLL yyyy", locale) }
    val canPrev = minDate == null || month > YearMonth.from(minDate)
    val canNext = maxDate == null || month < YearMonth.from(maxDate)

    Column(modifier.fillMaxWidth()) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            PlIconButton(
                if (rtl) PlIcons.ChevronRight else PlIcons.ChevronLeft, previousMonthLabel,
                onClick = { monthIndex = clamp(month.minusMonths(1)).index() },
                variant = PlButtonVariant.Ghost, size = PlButtonSize.Sm, enabled = canPrev,
            )
            Box(Modifier.weight(1f), contentAlignment = Alignment.Center) {
                Text(
                    month.atDay(1).format(titleFormat),
                    style = PlTypeStyles.label,
                    color = c.ink,
                    modifier = Modifier.semantics { heading(); liveRegion = LiveRegionMode.Polite },
                )
            }
            PlIconButton(
                if (rtl) PlIcons.ChevronLeft else PlIcons.ChevronRight, nextMonthLabel,
                onClick = { monthIndex = clamp(month.plusMonths(1)).index() },
                variant = PlButtonVariant.Ghost, size = PlButtonSize.Sm, enabled = canNext,
            )
        }
        Row(Modifier.height(PlSize.controlHeightSm - 8.dp).clearAndSetSemantics {}) {
            for (col in 0 until 7) {
                Box(Modifier.weight(1f).height(PlSize.controlHeightSm - 8.dp), contentAlignment = Alignment.Center) {
                    Text(
                        DayOfWeek.of((weekStartsOn.value - 1 + col) % 7 + 1).getDisplayName(TextStyle.NARROW, locale),
                        style = PlTypeStyles.caption.copy(fontWeight = FontWeight.Medium),
                        color = c.inkMuted,
                    )
                }
            }
        }
        Column(
            Modifier.onKeyEvent { event ->
                if (event.type != KeyEventType.KeyDown) return@onKeyEvent false
                val d = focusDate ?: return@onKeyEvent false
                val col = (d.dayOfWeek.value - weekStartsOn.value + 7) % 7
                var step = 0L
                val target: LocalDate = when (event.key) {
                    Key.DirectionLeft -> { step = if (rtl) 1 else -1; d.plusDays(step) }
                    Key.DirectionRight -> { step = if (rtl) -1 else 1; d.plusDays(step) }
                    Key.DirectionUp -> { step = -7; d.plusDays(step) }
                    Key.DirectionDown -> { step = 7; d.plusDays(step) }
                    Key.MoveHome -> d.minusDays(col.toLong())
                    Key.MoveEnd -> d.plusDays((6 - col).toLong())
                    Key.PageUp -> d.minusMonths(if (event.isShiftPressed) 12 else 1)
                    Key.PageDown -> d.plusMonths(if (event.isShiftPressed) 12 else 1)
                    else -> return@onKeyEvent false
                }
                moveFocus(target, step)
                true
            },
        ) {
            for (row in 0 until rows) {
                Row(Modifier.height(RowHeight)) {
                    for (col in 0 until 7) {
                        val index = row * 7 + col
                        val date = start.plusDays(index.toLong())
                        val isToday = date == today
                        DayCell(
                            date = date, col = col,
                            enabled = enabled(date),
                            interactive = onPick != null,
                            isToday = isToday,
                            outside = YearMonth.from(date) != month,
                            single = date == single,
                            isStart = range?.start == date,
                            isEnd = range?.end == date,
                            isMiddle = range?.end != null && date.isAfter(range.start) && date.isBefore(range.end),
                            rangeComplete = range?.end != null,
                            label = date.format(dayFormat) + if (isToday) ", $todayLabel" else "",
                            tabStop = date == tabStop,
                            requester = requesters[index],
                            onFocused = { focusDate = date },
                            onPick = { pick(date) },
                            modifier = Modifier.weight(1f),
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun DayCell(
    date: LocalDate,
    col: Int,
    enabled: Boolean,
    interactive: Boolean,
    isToday: Boolean,
    outside: Boolean,
    single: Boolean,
    isStart: Boolean,
    isEnd: Boolean,
    isMiddle: Boolean,
    rangeComplete: Boolean,
    label: String,
    tabStop: Boolean,
    requester: FocusRequester,
    onFocused: () -> Unit,
    onPick: () -> Unit,
    modifier: Modifier,
) {
    val c = PlaylogTheme.colors
    val interaction = remember { MutableInteractionSource() }
    val state = interaction.collectPlInteraction(enabled)
    val filled = single || isStart || isEnd
    // A start with no end yet looks like a single selected day.
    val inRange = (isStart && rangeComplete) || isEnd || isMiddle
    val selected = filled || isMiddle

    val fill = when {
        filled -> c.primary
        isMiddle -> c.surfaceSelected
        state.active -> c.surfaceHover
        else -> Color.Transparent
    }
    val ink = when {
        filled -> c.onPrimary
        isMiddle -> c.inkHeading
        outside -> c.inkMuted
        else -> c.ink
    }
    val round = PlRadius.md
    val shape = if (inRange) {
        // The band is continuous: square where it joins, rounded at its ends and at the row edges.
        val startR = if (isStart || col == 0) round else 0.dp
        val endR = if (isEnd || col == 6) round else 0.dp
        RoundedCornerShape(topStart = startR, bottomStart = startR, topEnd = endR, bottomEnd = endR)
    } else {
        RoundedCornerShape(round)
    }

    Box(
        modifier
            .height(RowHeight)
            // Focus modifiers sit outside the focus target that selectable adds.
            .onFocusChanged { if (it.isFocused) onFocused() }
            .focusProperties { canFocus = tabStop }
            .focusRequester(requester)
            // selectable outermost among the visuals: the whole 48 dp cell is the touch target and the semantics node.
            .selectable(
                selected = selected,
                interactionSource = interaction,
                indication = null,
                enabled = enabled && interactive,
                role = Role.Button,
                onClick = onPick,
            )
            .semantics { contentDescription = label },
        contentAlignment = Alignment.Center,
    ) {
        Box(
            Modifier
                .alpha(if (enabled) 1f else PlOpacity.disabled)
                .plFocusRing(state.focused, PlRadius.md, c.focusRing)
                .then(if (inRange) Modifier.fillMaxWidth() else Modifier.size(DayBox, DayBox))
                .height(DayBox)
                .background(fill, shape)
                .then(if (isToday && !filled) Modifier.border(PlStroke.borderWidth, c.primary, shape) else Modifier),
            contentAlignment = Alignment.Center,
        ) {
            Text(
                "${date.dayOfMonth}",
                style = PlTypeStyles.bodySm.copy(
                    fontWeight = if (isToday) FontWeight.SemiBold else FontWeight.Normal,
                    fontFeatureSettings = "tnum",
                ),
                color = ink,
            )
        }
    }
}
