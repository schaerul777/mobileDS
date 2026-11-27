package com.playlog.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.collectPlInteraction
import com.playlog.ui.foundation.plBorderBox
import com.playlog.ui.foundation.plFastTween
import com.playlog.ui.foundation.plFocusRing
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlOpacity
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSize
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles
import java.time.DayOfWeek
import java.time.LocalDate

private val ShortMonths = listOf("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")

/** `19 Nov 2026`: day, short English month, year. Pass `formatDate` for another language or layout. */
fun plFormatDate(date: LocalDate): String = "${date.dayOfMonth} ${ShortMonths[date.monthValue - 1]} ${date.year}"

/** A one-tap range for [PlDateRangePicker], such as "Last 7 days". [range] runs when the preset is tapped. */
class PlDateRangePreset(val label: String, val range: () -> PlDateRange) {
    companion object {
        /** Today, Last 7 days, Last 30 days and This month (the web `getDefaultDateRangePresets`). */
        fun defaults(): List<PlDateRangePreset> = listOf(
            PlDateRangePreset("Today") { LocalDate.now().let { PlDateRange(it, it) } },
            PlDateRangePreset("Last 7 days") { LocalDate.now().let { PlDateRange(it.minusDays(6), it) } },
            PlDateRangePreset("Last 30 days") { LocalDate.now().let { PlDateRange(it.minusDays(29), it) } },
            PlDateRangePreset("This month") {
                LocalDate.now().let { PlDateRange(it.withDayOfMonth(1), it.withDayOfMonth(it.lengthOfMonth())) }
            },
        )
    }
}

/** Side padding of the calendar in the sheet: with the day cells sharing the width, 8 dp keeps them 48 dp wide on a 360 dp phone. */
private val CalendarPadding = PaddingValues(horizontal = PlSpacing.space2)

/**
 * The Playlog date picker (playlogDS COMPONENT-SPECS "Date Picker"): looks like a text field with a `calendar` icon at
 * the end; label above, hint or error below. It is a button, not typeable.
 *
 * On a phone the calendar opens in a bottom sheet (the mobile form of the web popover). Tapping a day chooses it and
 * slides the sheet away; swiping down, the back button or the scrim close it without a change. With [clearable] a ghost
 * close button clears a chosen date. Without [onValueChange] the picker is disabled. The field is one button for
 * screen readers: label, value (or placeholder), then hint or error; the clear button is its own item.
 *
 * ```kotlin
 * PlDatePicker(value = date, onValueChange = { date = it }, label = "Start date")
 * ```
 */
@Composable
fun PlDatePicker(
    value: LocalDate?,
    onValueChange: ((LocalDate?) -> Unit)?,
    modifier: Modifier = Modifier,
    label: String? = null,
    placeholder: String = "Select date",
    hint: String? = null,
    errorText: String? = null,
    sheetTitle: String? = null,
    size: PlTextFieldSize = PlTextFieldSize.Md,
    clearable: Boolean = false,
    clearLabel: String = "Clear date",
    formatDate: ((LocalDate) -> String)? = null,
    minDate: LocalDate? = null,
    maxDate: LocalDate? = null,
    isDateDisabled: ((LocalDate) -> Boolean)? = null,
    weekStartsOn: DayOfWeek = DayOfWeek.MONDAY,
) {
    var open by remember { mutableStateOf(false) }
    val format = formatDate ?: ::plFormatDate
    PickerField(
        text = value?.let(format),
        placeholder = placeholder,
        label = label, hint = hint, errorText = errorText,
        size = size, enabled = onValueChange != null, open = open,
        onOpen = { open = true },
        onClear = if (clearable && value != null) ({ onValueChange?.invoke(null) }) else null,
        clearLabel = clearLabel,
        modifier = modifier,
    )
    if (open) {
        PlBottomSheet(
            onDismissRequest = { open = false },
            title = sheetTitle ?: label ?: placeholder,
            bodyPadding = CalendarPadding,
        ) {
            val close = LocalPlBottomSheetClose.current
            PlCalendar(
                selected = value,
                onSelectedChange = { onValueChange?.invoke(it); close() },
                fixedWeeks = true,
                minDate = minDate, maxDate = maxDate, isDateDisabled = isDateDisabled, weekStartsOn = weekStartsOn,
            )
        }
    }
}

/**
 * The Playlog date range picker: the same field and sheet as [PlDatePicker], with a range calendar. The value reads
 * `19 Nov 2026 – 26 Nov 2026`, one date while only the first end is known. The sheet closes once both ends are chosen;
 * closing it earlier keeps the old value. Optional [presets] (Today, Last 7 days) show as a row of buttons above the
 * calendar and apply at once.
 */
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun PlDateRangePicker(
    value: PlDateRange?,
    onValueChange: ((PlDateRange?) -> Unit)?,
    modifier: Modifier = Modifier,
    label: String? = null,
    placeholder: String = "Select dates",
    hint: String? = null,
    errorText: String? = null,
    sheetTitle: String? = null,
    size: PlTextFieldSize = PlTextFieldSize.Md,
    clearable: Boolean = false,
    clearLabel: String = "Clear dates",
    formatDate: ((LocalDate) -> String)? = null,
    minDate: LocalDate? = null,
    maxDate: LocalDate? = null,
    isDateDisabled: ((LocalDate) -> Boolean)? = null,
    weekStartsOn: DayOfWeek = DayOfWeek.MONDAY,
    presets: List<PlDateRangePreset> = emptyList(),
) {
    var open by remember { mutableStateOf(false) }
    val format = formatDate ?: ::plFormatDate
    val text = value?.let { r -> r.end?.let { "${format(r.start)} – ${format(it)}" } ?: format(r.start) }
    PickerField(
        text = text,
        placeholder = placeholder,
        label = label, hint = hint, errorText = errorText,
        size = size, enabled = onValueChange != null, open = open,
        onOpen = { open = true },
        onClear = if (clearable && value != null) ({ onValueChange?.invoke(null) }) else null,
        clearLabel = clearLabel,
        modifier = modifier,
    )
    if (open) {
        PlBottomSheet(
            onDismissRequest = { open = false },
            title = sheetTitle ?: label ?: placeholder,
            bodyPadding = CalendarPadding,
        ) {
            val close = LocalPlBottomSheetClose.current
            // The draft lives in the sheet: the field only changes once both ends are chosen.
            var draft by remember { mutableStateOf(value) }
            if (presets.isNotEmpty()) {
                FlowRow(
                    Modifier.fillMaxWidth().padding(start = PlSpacing.space3, end = PlSpacing.space3, bottom = PlSpacing.space2),
                    horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2),
                    verticalArrangement = Arrangement.spacedBy(PlSpacing.space2),
                ) {
                    presets.forEach { preset ->
                        PlButton(
                            preset.label,
                            onClick = { onValueChange?.invoke(preset.range()); close() },
                            variant = PlButtonVariant.Outline,
                            size = PlButtonSize.Sm,
                        )
                    }
                }
            }
            PlRangeCalendar(
                selectedRange = draft,
                onRangeChange = { r ->
                    if (r.isComplete) {
                        onValueChange?.invoke(r)
                        close()
                    } else {
                        draft = r
                    }
                },
                fixedWeeks = true,
                minDate = minDate, maxDate = maxDate, isDateDisabled = isDateDisabled, weekStartsOn = weekStartsOn,
            )
        }
    }
}

/** The input-look button shared by both pickers. */
@Composable
private fun PickerField(
    text: String?,
    placeholder: String,
    label: String?,
    hint: String?,
    errorText: String?,
    size: PlTextFieldSize,
    enabled: Boolean,
    open: Boolean,
    onOpen: () -> Unit,
    onClear: (() -> Unit)?,
    clearLabel: String,
    modifier: Modifier,
) {
    val c = PlaylogTheme.colors
    val interaction = remember { MutableInteractionSource() }
    val state = interaction.collectPlInteraction(enabled)
    val hasError = errorText != null
    val below = errorText ?: hint
    val height = if (size == PlTextFieldSize.Md) PlSize.controlHeight else PlSize.controlHeightSm
    val shape = RoundedCornerShape(PlRadius.md)
    val edgeTarget = if (hasError) c.dangerText else if (state.hovered || open) c.ink else c.borderStrong
    val edge by animateColorAsState(edgeTarget, plFastTween(), label = "edge")
    val spoken = listOfNotNull(label, text ?: placeholder, below).joinToString(", ")

    Column(
        modifier.alpha(if (enabled) 1f else PlOpacity.disabled),
        verticalArrangement = Arrangement.spacedBy(PlSpacing.fieldGap),
    ) {
        if (label != null) Text(label, style = PlTypeStyles.label, color = c.ink, modifier = Modifier.clearAndSetSemantics {})
        Box(contentAlignment = Alignment.CenterEnd) {
            Row(
                Modifier
                    .fillMaxWidth()
                    .clickable(interactionSource = interaction, indication = null, enabled = enabled, role = Role.Button, onClick = onOpen)
                    .semantics { contentDescription = spoken }
                    .plFocusRing(state.focused, PlRadius.md, c.focusRing)
                    .defaultMinSize(minHeight = height)
                    .background(c.surface, shape)
                    .plBorderBox(PlStroke.borderWidth, edge, shape)
                    .padding(start = PlSpacing.space3, end = PlSpacing.space3, top = PlSpacing.space2, bottom = PlSpacing.space2),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(
                    text ?: placeholder,
                    modifier = Modifier.weight(1f),
                    style = PlTypeStyles.bodySm,
                    color = if (text == null) c.inkMuted else c.ink,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis,
                )
                // Room for the clear button, which sits on top of the field.
                if (onClear != null) Box(Modifier.width(PlSize.minTouchTarget))
                Box(Modifier.width(PlSpacing.space2))
                PlIcon(PlIcons.Calendar, contentDescription = null, size = 16.dp, tint = c.inkMuted)
            }
            if (onClear != null) {
                PlIconButton(
                    PlIcons.Close, clearLabel, onClick = onClear,
                    variant = PlButtonVariant.Ghost, size = PlButtonSize.Sm, enabled = enabled,
                    modifier = Modifier.padding(end = PlSpacing.space3 + 16.dp + PlSpacing.space2),
                )
            }
        }
        if (below != null) {
            Text(below, style = PlTypeStyles.caption, color = if (hasError) c.dangerText else c.inkMuted, modifier = Modifier.clearAndSetSemantics {})
        }
    }
}
