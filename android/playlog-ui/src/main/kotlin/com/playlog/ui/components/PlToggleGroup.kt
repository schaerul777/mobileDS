package com.playlog.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.IntrinsicSize
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.collectPlInteraction
import com.playlog.ui.foundation.plFastTween
import com.playlog.ui.foundation.plFocusRing
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIconData
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlOpacity
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSize
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles

/** Toggle looks, as the web `Toggle`. The web `default` (transparent) is [Plain] here. */
enum class PlToggleVariant { Plain, Outline }

/** One button of a [PlToggleGroup]: a label, an icon, or both. An icon-only item needs [contentDescription]. */
@Immutable
data class PlToggleItem<T>(
    val value: T,
    val label: String? = null,
    val icon: PlIconData? = null,
    val contentDescription: String? = null,
    val enabled: Boolean = true,
) {
    init {
        require(label != null || (icon != null && contentDescription != null)) {
            "An item needs a label, or an icon with a contentDescription."
        }
    }
}

/**
 * A row of toggle buttons (playlogDS COMPONENT-SPECS "Toggle" and "Toggle Group"): choose one view (list or grid) or
 * switch several options on and off (bold, italic). One size: 48 dp high, as the touch target.
 *
 * Joined by default ([spacing] 0): one outer radius 4, 1 dp dividers for [PlToggleVariant.Outline]; with a [spacing]
 * the items are separate. Hover and press are surface-hover; an on item is surface-selected with ink-heading text. In
 * single mode ([multiple] false) tapping an on item turns it off again, as on the web. The arrow keys move focus
 * between items. Screen readers hear each item as a button that is selected or not. In a joined group the keyboard
 * focus ring is drawn inside each item, because the group's rounded edge would cut it off outside.
 *
 * ```kotlin
 * PlToggleGroup(items = listOf(PlToggleItem("list", "List"), PlToggleItem("grid", "Grid")), selected = view, onSelectedChange = { view = it })
 * ```
 */
@Composable
fun <T> PlToggleGroup(
    items: List<PlToggleItem<T>>,
    selected: Set<T>,
    onSelectedChange: (Set<T>) -> Unit,
    modifier: Modifier = Modifier,
    multiple: Boolean = false,
    variant: PlToggleVariant = PlToggleVariant.Outline,
    spacing: Dp = 0.dp,
    expand: Boolean = false,
    contentDescription: String? = null,
    enabled: Boolean = true,
) {
    require(items.isNotEmpty()) { "PlToggleGroup needs at least one item." }
    val c = PlaylogTheme.colors
    val joined = spacing == 0.dp
    val outline = variant == PlToggleVariant.Outline
    val shape = RoundedCornerShape(PlRadius.md)

    fun toggle(item: PlToggleItem<T>) {
        if (!enabled || !item.enabled) return
        val on = item.value in selected
        onSelectedChange(
            if (multiple) (if (on) selected - item.value else selected + item.value)
            else (if (on) emptySet() else setOf(item.value)),
        )
    }

    Row(
        modifier
            .then(if (expand) Modifier.fillMaxWidth() else Modifier)
            .height(IntrinsicSize.Min)
            // Joined items are clipped by the group's rounded outline; the outline is drawn over them.
            .then(if (joined) Modifier.clip(shape) else Modifier)
            .then(if (joined && outline) Modifier.border(PlStroke.borderWidth, c.borderStrong, shape) else Modifier)
            .selectableGroup()
            .then(if (contentDescription != null) Modifier.semantics { this.contentDescription = contentDescription } else Modifier),
        horizontalArrangement = if (joined) Arrangement.Start else Arrangement.spacedBy(spacing),
    ) {
        items.forEachIndexed { i, item ->
            if (i > 0 && joined && outline) {
                Box(Modifier.fillMaxHeight().width(PlStroke.borderWidth).background(c.borderStrong))
            }
            ToggleButton(
                item = item,
                on = item.value in selected,
                enabled = enabled && item.enabled,
                outline = outline,
                separate = !joined,
                // Hugging items still shrink (labels ellipsize) when the row would be wider than the screen.
                modifier = Modifier.weight(1f, fill = expand),
                onClick = { toggle(item) },
            )
        }
    }
}

@Composable
private fun <T> ToggleButton(
    item: PlToggleItem<T>,
    on: Boolean,
    enabled: Boolean,
    outline: Boolean,
    separate: Boolean,
    modifier: Modifier,
    onClick: () -> Unit,
) {
    val c = PlaylogTheme.colors
    val interaction = remember { MutableInteractionSource() }
    val state = interaction.collectPlInteraction(enabled)
    val shape = RoundedCornerShape(if (separate) PlRadius.md else 0.dp)
    val fillTarget = when {
        on -> c.surfaceSelected
        state.active -> c.surfaceHover
        outline -> c.surface
        else -> Color.Transparent
    }
    val fill by animateColorAsState(fillTarget, plFastTween(), label = "fill")
    val ink = if (on || state.active) c.inkHeading else c.ink

    Box(
        modifier
            .fillMaxHeight()
            .alpha(if (enabled) 1f else PlOpacity.disabled)
            // selectable outermost: the whole item, 48 dp high, is the touch target and the semantics node.
            .selectable(
                selected = on,
                interactionSource = interaction,
                indication = null,
                enabled = enabled,
                role = Role.Button,
                onClick = onClick,
            )
            .then(
                if (separate) Modifier.plFocusRing(state.focused, PlRadius.md, c.focusRing)
                else Modifier.insetFocusRing(state.focused, c.focusRing),
            )
            .defaultMinSize(minHeight = PlSize.minTouchTarget)
            .background(fill, shape)
            // Separate outline items carry their own edge; joined ones share the group's.
            .then(if (outline && separate) Modifier.border(PlStroke.borderWidth, c.borderStrong, shape) else Modifier)
            .padding(horizontal = PlSpacing.space4),
        contentAlignment = Alignment.Center,
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            if (item.icon != null) {
                PlIcon(item.icon, contentDescription = if (item.label == null) item.contentDescription else null, tint = ink)
            }
            if (item.icon != null && item.label != null) Box(Modifier.width(PlSpacing.space2))
            if (item.label != null) {
                Text(item.label, style = PlTypeStyles.label, color = ink, maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f, fill = false))
            }
        }
    }
}

/** A 2 dp focus ring just inside the bounds, for items whose outside is clipped by the group. */
private fun Modifier.insetFocusRing(visible: Boolean, color: Color): Modifier =
    if (!visible) this else drawWithContent {
        drawContent()
        val width = PlStroke.focusRingWidth.toPx()
        drawRect(color, Offset(width / 2, width / 2), Size(size.width - width, size.height - width), style = Stroke(width))
    }
