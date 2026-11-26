package com.playlog.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.collectPlInteraction
import com.playlog.ui.foundation.plBorderBox
import com.playlog.ui.foundation.plFastTween
import com.playlog.ui.foundation.plFocusRing
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIconData
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlOpacity
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSize
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles

/** One option of a [PlSelect]. */
@Immutable
data class PlSelectOption<T>(
    val value: T,
    val label: String,
    val description: String? = null,
    val icon: PlIconData? = null,
    val enabled: Boolean = true,
)

/**
 * The Playlog select (playlogDS COMPONENT-SPECS "Input and Select"): looks like a text field with a `chevron-down`
 * 10 dp from the right edge and 36 dp of right padding; label above, hint or error below. The error replaces the hint
 * and turns the edge danger-text; the fill stays card.
 *
 * On a phone the options open in a bottom sheet (the mobile form of the web popup): a list of [PlListItem]s, the
 * selected one highlighted with a check. Tapping an option chooses it and slides the sheet away; dismissing leaves the
 * value alone. Without [onValueChange] the select is disabled. Label, current value and hint are one item for screen
 * readers, announced as a dropdown.
 */
@Composable
fun <T> PlSelect(
    options: List<PlSelectOption<T>>,
    value: T?,
    onValueChange: ((T) -> Unit)?,
    modifier: Modifier = Modifier,
    label: String? = null,
    placeholder: String? = null,
    hint: String? = null,
    errorText: String? = null,
    sheetTitle: String? = null,
    size: PlTextFieldSize = PlTextFieldSize.Md,
) {
    val c = PlaylogTheme.colors
    var open by remember { mutableStateOf(false) }
    val enabled = onValueChange != null && options.isNotEmpty()
    val selected = options.firstOrNull { it.value == value }
    val hasError = errorText != null
    val below = errorText ?: hint
    val interaction = remember { MutableInteractionSource() }
    val state = interaction.collectPlInteraction(enabled)
    val height = if (size == PlTextFieldSize.Md) PlSize.controlHeight else PlSize.controlHeightSm
    val shape = RoundedCornerShape(PlRadius.md)
    val edgeTarget = if (hasError) c.dangerText else if (state.hovered || open) c.ink else c.borderStrong
    val edge by animateColorAsState(edgeTarget, plFastTween(), label = "edge")

    Column(
        modifier
            .alpha(if (enabled) 1f else PlOpacity.disabled)
            // One item for screen readers: label, value, hint; a dropdown that opens on activation.
            .semantics(mergeDescendants = true) { role = Role.DropdownList },
        verticalArrangement = Arrangement.spacedBy(PlSpacing.fieldGap),
    ) {
        if (label != null) Text(label, style = PlTypeStyles.label, color = c.ink)
        Row(
            Modifier
                .fillMaxWidth()
                .clickable(interactionSource = interaction, indication = null, enabled = enabled, role = Role.DropdownList) { open = true }
                .plFocusRing(state.focused, PlRadius.md, c.focusRing)
                .defaultMinSize(minHeight = height)
                // The fill stays card (surface) in the error state too.
                .background(c.surface, shape)
                .plBorderBox(PlStroke.borderWidth, edge, shape)
                .padding(start = PlSpacing.space3, end = 10.dp, top = PlSpacing.space2, bottom = PlSpacing.space2),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                selected?.label ?: placeholder.orEmpty(),
                modifier = Modifier.weight(1f).padding(end = 10.dp),
                style = PlTypeStyles.bodySm,
                color = if (selected == null) c.inkMuted else c.ink,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            // 36 dp of right padding: 10 + the 16 dp chevron + 10.
            PlIcon(PlIcons.ChevronDown, contentDescription = null, size = 16.dp, tint = c.inkMuted)
        }
        if (below != null) Text(below, style = PlTypeStyles.caption, color = if (hasError) c.dangerText else c.inkMuted)
    }

    if (open) {
        PlBottomSheet(
            onDismissRequest = { open = false },
            title = sheetTitle ?: label ?: placeholder,
        ) {
            val close = LocalPlBottomSheetClose.current
            PlListGroup {
                options.forEach { option ->
                    val isSelected = option.value == value
                    PlListItem(
                        title = option.label,
                        description = option.description,
                        icon = option.icon,
                        enabled = option.enabled,
                        selected = isSelected,
                        trailing = if (isSelected) {
                            { PlIcon(PlIcons.Check, contentDescription = null, tint = c.inkHeading) }
                        } else {
                            null
                        },
                        onClick = {
                            onValueChange?.invoke(option.value)
                            close()
                        },
                    )
                }
            }
        }
    }
}
