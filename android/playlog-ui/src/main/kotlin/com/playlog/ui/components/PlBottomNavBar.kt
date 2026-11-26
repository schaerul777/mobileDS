package com.playlog.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.windowInsetsPadding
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
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.collectPlInteraction
import com.playlog.ui.foundation.plFastTween
import com.playlog.ui.foundation.plFocusRing
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIconData
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles

/** One destination in a [PlBottomNavBar]: a Playlog icon and a short label (one word), with an optional count. */
@Immutable
data class PlNavDestination(val icon: PlIconData, val label: String, val count: Int? = null)

/**
 * The Playlog bottom navigation bar (mobile only, no web spec; values in docs/MOBILE-SPECS.md are proposed). The phone
 * counterpart of the web Sidebar: 64 dp high above the navigation bar inset, card fill, 1 dp border on top; 2 to 5
 * destinations sharing the width, each a 20 dp icon over a 12/16 label. Inactive: muted ink. Active: ink-heading icon
 * and bold label, and a surface-selected tile (56x32, radius 4) behind the icon. Count badge as the Sidebar's.
 *
 * Screen readers get a group of tabs with the selected state; the count is read with the label.
 */
@Composable
fun PlBottomNavBar(
    destinations: List<PlNavDestination>,
    selectedIndex: Int,
    onSelectedIndexChange: (Int) -> Unit,
    modifier: Modifier = Modifier,
) {
    require(destinations.size in 2..5) { "Use 2 to 5 destinations." }
    val c = PlaylogTheme.colors
    Row(
        modifier
            .fillMaxWidth()
            .background(c.surface)
            .drawBehind {
                val line = PlStroke.borderWidth.toPx()
                drawRect(c.border, Offset(0f, 0f), Size(size.width, line))
            }
            .windowInsetsPadding(WindowInsets.navigationBars)
            .padding(top = PlStroke.borderWidth)
            .selectableGroup(),
    ) {
        destinations.forEachIndexed { i, destination ->
            NavItem(destination, selected = i == selectedIndex, modifier = Modifier.weight(1f)) { onSelectedIndexChange(i) }
        }
    }
}

@Composable
private fun NavItem(destination: PlNavDestination, selected: Boolean, modifier: Modifier, onClick: () -> Unit) {
    val c = PlaylogTheme.colors
    val interaction = remember { MutableInteractionSource() }
    val state = interaction.collectPlInteraction(true)
    val ink = if (selected || state.active) c.inkHeading else c.inkMuted
    val tileTarget = when {
        selected -> c.surfaceSelected
        state.active -> c.surfaceHover
        else -> Color.Transparent
    }
    val tile by animateColorAsState(tileTarget, plFastTween(), label = "tile")
    val count = destination.count ?: 0

    Column(
        modifier
            .selectable(
                selected = selected,
                interactionSource = interaction,
                indication = null,
                role = Role.Tab,
                onClick = onClick,
            )
            .defaultMinSize(minHeight = 64.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = androidx.compose.foundation.layout.Arrangement.Center,
    ) {
        Box(contentAlignment = Alignment.Center) {
            Box(
                Modifier
                    .plFocusRing(state.focused, PlRadius.md, c.focusRing)
                    .size(56.dp, 32.dp)
                    .background(tile, RoundedCornerShape(PlRadius.md)),
                contentAlignment = Alignment.Center,
            ) {
                PlIcon(destination.icon, contentDescription = null, tint = ink)
            }
            if (count > 0) {
                Box(
                    Modifier
                        .align(Alignment.TopCenter)
                        .offset(x = 18.dp, y = (-4).dp)
                        .background(c.primary, RoundedCornerShape(PlRadius.sm))
                        .padding(horizontal = PlSpacing.fieldGap),
                ) {
                    Text(if (count > 99) "99+" else "$count", style = PlTypeStyles.captionBold, color = c.onPrimary)
                }
            }
        }
        Spacer(Modifier.height(PlSpacing.space1))
        Text(
            destination.label,
            style = if (selected) PlTypeStyles.captionBold else PlTypeStyles.caption,
            color = ink,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
    }
}
