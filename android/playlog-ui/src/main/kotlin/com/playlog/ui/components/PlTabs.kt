package com.playlog.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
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
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.Role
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

/** Tab list styles, as the web `TabsList`. The web `default` (segmented list on surface-sunken) is [Segmented]. */
enum class PlTabsVariant { Segmented, Line }

/** One tab: a short Title Case label (one or two words), with an optional count pill (line tabs) or icon. */
@Immutable
data class PlTab(val label: String, val count: Int? = null, val icon: PlIconData? = null, val enabled: Boolean = true)

/**
 * The Playlog tab list. Controlled: pass [selectedIndex] and update it in [onSelectedIndexChange]; show the matching
 * content yourself (or drive a pager for swipeable tabs).
 *
 * - [PlTabsVariant.Line]: 1 dp border under the row, 24 dp between tabs, 2 dp ink-heading underline on the active
 *   tab (not Playlog Green) overlapping the border. Scrolls sideways when the tabs do not fit.
 * - [PlTabsVariant.Segmented]: tabs share the width inside a surface-sunken track.
 *
 * Every tab is at least 48 dp high (touch target). Screen readers get a group of tabs with the selected state.
 */
@Composable
fun PlTabs(
    tabs: List<PlTab>,
    selectedIndex: Int,
    onSelectedIndexChange: (Int) -> Unit,
    modifier: Modifier = Modifier,
    variant: PlTabsVariant = PlTabsVariant.Line,
) {
    require(tabs.isNotEmpty()) { "PlTabs needs at least one tab." }
    when (variant) {
        PlTabsVariant.Line -> LineTabs(tabs, selectedIndex, onSelectedIndexChange, modifier)
        PlTabsVariant.Segmented -> SegmentedTabs(tabs, selectedIndex, onSelectedIndexChange, modifier)
    }
}

@Composable
private fun LineTabs(tabs: List<PlTab>, selectedIndex: Int, onChange: (Int) -> Unit, modifier: Modifier) {
    val c = PlaylogTheme.colors
    Box(
        modifier
            .fillMaxWidth()
            // The row border: 1 dp along the bottom of the whole width, under the (scrolling) tabs.
            .drawBehind {
                val line = PlStroke.borderWidth.toPx()
                drawRect(c.border, Offset(0f, size.height - line), Size(size.width, line))
            },
    ) {
        Row(
            Modifier.horizontalScroll(rememberScrollState()).selectableGroup(),
            horizontalArrangement = Arrangement.spacedBy(PlSpacing.space5),
        ) {
            tabs.forEachIndexed { i, tab -> LineTab(tab, selected = i == selectedIndex) { onChange(i) } }
        }
    }
}

@Composable
private fun LineTab(tab: PlTab, selected: Boolean, onClick: () -> Unit) {
    val c = PlaylogTheme.colors
    val interaction = remember { MutableInteractionSource() }
    val state = interaction.collectPlInteraction(tab.enabled)
    val ink = if (selected || state.active) c.inkHeading else c.inkMuted
    val underline by animateColorAsState(if (selected) c.inkHeading else Color.Transparent, plFastTween(), label = "underline")

    Box(
        Modifier
            .alpha(if (tab.enabled) 1f else PlOpacity.disabled)
            // selectable first (outermost): the whole tab, 48 dp plus the 1 dp border row, is the target.
            .selectable(
                selected = selected,
                interactionSource = interaction,
                indication = null,
                enabled = tab.enabled,
                role = Role.Tab,
                onClick = onClick,
            )
            .plFocusRing(state.focused, 0.dp, c.focusRing)
            .defaultMinSize(minHeight = PlSize.minTouchTarget + PlStroke.borderWidth),
    ) {
        Row(
            Modifier
                .align(Alignment.TopCenter)
                // Spec padding 10 0 12 gives 42 dp; mobile tabs are 48 for the touch target.
                .defaultMinSize(minHeight = PlSize.minTouchTarget)
                .padding(top = 10.dp, bottom = 12.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(PlSpacing.fieldGap),
        ) {
            if (tab.icon != null) PlIcon(tab.icon, contentDescription = null, size = 16.dp, tint = ink)
            Text(tab.label, style = PlTypeStyles.label, color = ink, maxLines = 1, softWrap = false)
            if (tab.count != null) {
                Box(
                    Modifier
                        .background(
                            if (selected) c.surfaceSelected else c.surfaceSunken,
                            RoundedCornerShape(PlRadius.sm),
                        )
                        .padding(horizontal = PlSpacing.fieldGap),
                ) {
                    Text(
                        "${tab.count}",
                        style = PlTypeStyles.caption,
                        color = if (selected) c.inkHeading else c.inkMuted,
                    )
                }
            }
        }
        // 2 dp underline on the active tab, sitting on the row border (covers it and the dp above). A tab is laid
        // out inside a horizontally scrolling row (unbounded width), so the underline is sized from the tab's own
        // box with matchParentSize rather than fillMaxWidth.
        Box(Modifier.matchParentSize(), contentAlignment = Alignment.BottomCenter) {
            Box(Modifier.fillMaxWidth().height(2.dp).background(underline))
        }
    }
}

@Composable
private fun SegmentedTabs(tabs: List<PlTab>, selectedIndex: Int, onChange: (Int) -> Unit, modifier: Modifier) {
    val c = PlaylogTheme.colors
    Row(
        modifier
            .fillMaxWidth()
            .defaultMinSize(minHeight = PlSize.controlHeight)
            .background(c.surfaceSunken, RoundedCornerShape(PlRadius.md))
            .padding(PlSpacing.space1)
            .selectableGroup(),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        tabs.forEachIndexed { i, tab ->
            SegmentTab(tab, selected = i == selectedIndex, modifier = Modifier.weight(1f)) { onChange(i) }
        }
    }
}

@Composable
private fun SegmentTab(tab: PlTab, selected: Boolean, modifier: Modifier, onClick: () -> Unit) {
    val c = PlaylogTheme.colors
    val interaction = remember { MutableInteractionSource() }
    val state = interaction.collectPlInteraction(tab.enabled)
    val ink = if (selected || state.active) c.inkHeading else c.inkMuted
    val fill by animateColorAsState(if (selected) c.surfaceSelected else Color.Transparent, plFastTween(), label = "fill")
    val shape = RoundedCornerShape(PlRadius.sm)

    Box(
        modifier
            .alpha(if (tab.enabled) 1f else PlOpacity.disabled)
            .selectable(
                selected = selected,
                interactionSource = interaction,
                indication = null,
                enabled = tab.enabled,
                role = Role.Tab,
                onClick = onClick,
            )
            .plFocusRing(state.focused, PlRadius.sm, c.focusRing)
            .defaultMinSize(minHeight = PlSize.controlHeightSm)
            .background(fill, shape)
            .padding(horizontal = PlSpacing.space3),
        contentAlignment = Alignment.Center,
    ) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(PlSpacing.fieldGap)) {
            if (tab.icon != null) PlIcon(tab.icon, contentDescription = null, size = 16.dp, tint = ink)
            Text(tab.label, style = PlTypeStyles.label, color = ink, maxLines = 1, softWrap = false)
        }
    }
}
