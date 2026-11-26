package com.playlog.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.input.key.KeyEventType
import androidx.compose.ui.input.key.key
import androidx.compose.ui.input.key.onPreviewKeyEvent
import androidx.compose.ui.input.key.type
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.PlChoiceRow
import com.playlog.ui.foundation.plFastTween
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles

/** One option of a [PlRadioGroup]. */
@Immutable
data class PlRadioOption<T>(val value: T, val label: String, val description: String? = null, val enabled: Boolean = true)

/**
 * The Playlog radio group (playlogDS COMPONENT-SPECS "Radio Group"): a column of options 12 dp apart; each is an
 * 18 dp circle (1.5 dp edge, card fill; selected: primary with a 6 dp primary-foreground dot) with its label 10 dp
 * to the right. The whole row selects and is at least 48 dp high.
 *
 * The arrow keys (and D-pad) move the selection to the next or previous enabled option, wrapping around. Unlike a
 * native group, every option is also reachable with Tab (Compose has no per-item skip-traversal flag). Screen readers
 * get radio buttons in a selectable group. [errorText] turns every circle's edge danger-text and shows below.
 */
@Composable
fun <T> PlRadioGroup(
    options: List<PlRadioOption<T>>,
    value: T?,
    onValueChange: ((T) -> Unit)?,
    modifier: Modifier = Modifier,
    label: String? = null,
    errorText: String? = null,
    invalid: Boolean = false,
) {
    require(options.isNotEmpty()) { "PlRadioGroup needs at least one option." }
    val c = PlaylogTheme.colors
    val requesters = remember(options.size) { List(options.size) { FocusRequester() } }
    val selectedIndex = options.indexOfFirst { it.value == value }
    val hasError = errorText != null || invalid

    // Arrow keys: select and focus the next or previous enabled option, wrapping around.
    fun move(step: Int, from: Int): Boolean {
        val change = onValueChange ?: return false
        val count = options.size
        val start = if (from >= 0) from else if (step > 0) -1 else 0
        for (i in 1..count) {
            val next = Math.floorMod(start + step * i, count)
            if (options[next].enabled) {
                requesters[next].requestFocus()
                change(options[next].value)
                return true
            }
        }
        return false
    }

    Column(
        modifier
            .onPreviewKeyEvent { event ->
                if (event.type != KeyEventType.KeyDown) return@onPreviewKeyEvent false
                val from = selectedIndex
                when (event.key) {
                    Key.DirectionDown, Key.DirectionRight -> move(1, from)
                    Key.DirectionUp, Key.DirectionLeft -> move(-1, from)
                    else -> false
                }
            }
            .selectableGroup(),
        verticalArrangement = Arrangement.spacedBy(PlSpacing.space3),
    ) {
        if (label != null) Text(label, style = PlTypeStyles.label, color = c.ink)
        options.forEachIndexed { i, option ->
            val selected = i == selectedIndex
            PlChoiceRow(
                value = selected,
                onValueChange = { onValueChange?.invoke(option.value) },
                enabled = onValueChange != null && option.enabled,
                role = Role.RadioButton,
                label = option.label,
                description = option.description,
                contentDescription = null,
                controlRadius = PlRadius.full,
                // The circle sits 1 dp below the label's first line (20 dp line, 18 dp circle).
                controlTopInset = 1.dp,
                modifier = Modifier.focusRequester(requesters[i]),
            ) { state ->
                val fillTarget = if (selected) (if (state.active) c.primaryHover else c.primary) else c.surface
                val edgeTarget = when {
                    hasError -> c.dangerText
                    selected -> fillTarget
                    state.active -> c.ink
                    else -> c.borderStrong
                }
                val fill by animateColorAsState(fillTarget, plFastTween(), label = "fill")
                val edge by animateColorAsState(edgeTarget, plFastTween(), label = "edge")
                Box(
                    Modifier
                        .size(18.dp)
                        .background(fill, CircleShape)
                        .border(PlStroke.checkboxBorderWidth, edge, CircleShape),
                    contentAlignment = Alignment.Center,
                ) {
                    if (selected) Box(Modifier.size(6.dp).background(c.onPrimary, CircleShape))
                }
            }
        }
        if (errorText != null) Text(errorText, style = PlTypeStyles.caption, color = c.dangerText)
    }
}
