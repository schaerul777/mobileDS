package com.playlog.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.selected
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

/** List item looks, as the web `Item`. The web `default` (transparent) is [Plain]. */
enum class PlListItemVariant { Plain, Outline, Muted }

/** List item sizes: [Md] padding 12 16 (web `default`), [Sm] 8 12. */
enum class PlListItemSize { Sm, Md }

/**
 * A list row (playlogDS COMPONENT-SPECS "Item"): optional leading icon (20 dp muted), [media] (40 dp square, radius 4)
 * or any [leading] widget, title 14/20 semibold, description 12/16 muted (two lines at most), trailing widgets 8 dp
 * apart. Radius 4, gap 12.
 *
 * Static by default. With [onClick] it becomes a button: pressed fill surface-hover, focus ring, at least 48 dp high;
 * [selected] gives surface-selected with ink-heading text and is announced as selected.
 */
@Composable
fun PlListItem(
    title: String,
    modifier: Modifier = Modifier,
    description: String? = null,
    icon: PlIconData? = null,
    media: (@Composable () -> Unit)? = null,
    leading: (@Composable () -> Unit)? = null,
    trailing: (@Composable RowScope.() -> Unit)? = null,
    showChevron: Boolean = false,
    onClick: (() -> Unit)? = null,
    selected: Boolean = false,
    enabled: Boolean = true,
    variant: PlListItemVariant = PlListItemVariant.Plain,
    size: PlListItemSize = PlListItemSize.Md,
) {
    val c = PlaylogTheme.colors
    val interactive = onClick != null
    val click = onClick
    val interaction = remember { MutableInteractionSource() }
    val state = interaction.collectPlInteraction(enabled && interactive)
    val shape = RoundedCornerShape(PlRadius.md)
    val mediaSize = if (size == PlListItemSize.Md) 40.dp else 32.dp
    val fillTarget = when {
        selected -> c.surfaceSelected
        state.active -> c.surfaceHover
        variant == PlListItemVariant.Muted -> c.surfaceSunken
        else -> Color.Transparent
    }
    val fill by animateColorAsState(fillTarget, plFastTween(), label = "fill")
    val padH = if (size == PlListItemSize.Md) PlSpacing.space4 else PlSpacing.space3
    val padV = if (size == PlListItemSize.Md) PlSpacing.space3 else PlSpacing.space2

    Row(
        modifier = modifier
            .fillMaxWidth()
            .alpha(if (enabled) 1f else PlOpacity.disabled)
            // clickable outermost: the whole row is the target, one semantics node, and shows the pressed fill.
            .then(
                if (interactive) {
                    Modifier.clickable(
                        interactionSource = interaction,
                        indication = null,
                        enabled = enabled,
                        role = Role.Button,
                        onClick = click!!,
                    )
                } else {
                    Modifier
                },
            )
            .then(if (interactive) Modifier.semantics { this.selected = selected } else Modifier)
            .plFocusRing(state.focused, PlRadius.md, c.focusRing)
            .defaultMinSize(minHeight = if (interactive) PlSize.minTouchTarget else 0.dp)
            .background(fill, shape)
            .plBorderBox(PlStroke.borderWidth, if (variant == PlListItemVariant.Outline) c.border else Color.Transparent, shape)
            .padding(horizontal = padH, vertical = padV),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(PlSpacing.space3),
    ) {
        when {
            leading != null -> leading()
            media != null -> Box(Modifier.size(mediaSize).clip(shape)) { media() }
            icon != null -> PlIcon(icon, contentDescription = null, tint = if (selected) c.inkHeading else c.inkMuted)
        }
        Column(Modifier.weight(1f)) {
            Text(title, style = PlTypeStyles.label, color = if (selected) c.inkHeading else c.ink)
            if (description != null) {
                Text(description, style = PlTypeStyles.caption, color = c.inkMuted, maxLines = 2, overflow = TextOverflow.Ellipsis)
            }
        }
        if (trailing != null) {
            Row(horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2), verticalAlignment = Alignment.CenterVertically, content = trailing)
        }
        if (showChevron) PlIcon(PlIcons.ChevronRight, contentDescription = null, tint = c.inkMuted)
    }
}

/**
 * A list of [PlListItem]s: 8 dp apart, or (when [separated]) flush with a [PlListDivider] you place between rows
 * (the web ItemGroup and ItemSeparator).
 */
@Composable
fun PlListGroup(
    modifier: Modifier = Modifier,
    separated: Boolean = false,
    content: @Composable ColumnScope.() -> Unit,
) {
    Column(
        modifier.fillMaxWidth(),
        verticalArrangement = if (separated) Arrangement.Top else Arrangement.spacedBy(PlSpacing.space2),
        content = content,
    )
}

/** A 1 dp border line between rows of a separated [PlListGroup]. */
@Composable
fun PlListDivider(modifier: Modifier = Modifier) {
    HorizontalDivider(modifier, thickness = PlStroke.borderWidth, color = PlaylogTheme.colors.border)
}
