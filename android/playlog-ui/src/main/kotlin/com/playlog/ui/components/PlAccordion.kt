package com.playlog.ui.components

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.expandVertically
import androidx.compose.animation.shrinkVertically
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.ProvideTextStyle
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.listSaver
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.collapse
import androidx.compose.ui.semantics.expand
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.collectPlInteraction
import com.playlog.ui.foundation.plFastTween
import com.playlog.ui.foundation.plFocusRing
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlOpacity
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles

/** One section of a [PlAccordion]: a [title] and the [content] shown when it is open. */
@Immutable
class PlAccordionItem(
    val title: String,
    val enabled: Boolean = true,
    val content: @Composable () -> Unit,
)

/**
 * The Playlog accordion (playlogDS COMPONENT-SPECS "Accordion"): a stack of sections separated by 1 dp border lines
 * (none above the first or below the last). The trigger fills the width, padding 16 0, 14/20 semibold, ink-heading
 * on hover and press; a 16 dp chevron in muted ink turns 180° when open. The panel is 14/20 muted with 16 dp below
 * it, and opens and closes by animating its height at duration-fast.
 *
 * One section is open at a time unless [multiple] is set. Screen readers hear each trigger as a button with an
 * expand or collapse action; closed content is not in the tree, so it cannot be focused or read.
 */
@Composable
fun PlAccordion(
    items: List<PlAccordionItem>,
    modifier: Modifier = Modifier,
    multiple: Boolean = false,
    initiallyOpen: Set<Int> = emptySet(),
    onOpenChange: ((Set<Int>) -> Unit)? = null,
) {
    val c = PlaylogTheme.colors
    var open by rememberSaveable(stateSaver = listSaver<Set<Int>, Int>(save = { it.toList() }, restore = { it.toSet() })) {
        mutableStateOf(initiallyOpen)
    }
    fun toggle(index: Int) {
        open = if (index in open) open - index else (if (multiple) open else emptySet()) + index
        onOpenChange?.invoke(open)
    }
    Column(modifier.fillMaxWidth()) {
        items.forEachIndexed { i, item ->
            if (i > 0) PlSeparator()
            Section(item, open = i in open, onToggle = { toggle(i) })
        }
    }
}

@Composable
private fun Section(item: PlAccordionItem, open: Boolean, onToggle: () -> Unit) {
    val c = PlaylogTheme.colors
    val interaction = remember { MutableInteractionSource() }
    val state = interaction.collectPlInteraction(item.enabled)
    val turn by animateFloatAsState(if (open) 180f else 0f, plFastTween(), label = "chevron")

    Column(Modifier.alpha(if (item.enabled) 1f else PlOpacity.disabled)) {
        Row(
            Modifier
                .fillMaxWidth()
                // clickable outermost: the whole trigger is the target and the semantics node.
                .clickable(interactionSource = interaction, indication = null, enabled = item.enabled, role = Role.Button, onClick = onToggle)
                .semantics { if (open) collapse { onToggle(); true } else expand { onToggle(); true } }
                .plFocusRing(state.focused, PlRadius.md, c.focusRing)
                .padding(vertical = PlSpacing.space4),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                item.title,
                style = PlTypeStyles.label,
                color = if (state.active) c.inkHeading else c.ink,
                modifier = Modifier.weight(1f),
            )
            Box(Modifier.width(PlSpacing.space3))
            PlIcon(PlIcons.ChevronDown, contentDescription = null, size = 16.dp, tint = c.inkMuted, modifier = Modifier.rotate(turn))
        }
        AnimatedVisibility(
            visible = open,
            enter = expandVertically(plFastTween(), Alignment.Top),
            exit = shrinkVertically(plFastTween(), Alignment.Top),
        ) {
            Box(Modifier.fillMaxWidth().padding(bottom = PlSpacing.space4)) {
                CompositionLocalProvider(LocalContentColor provides c.inkMuted) {
                    ProvideTextStyle(PlTypeStyles.bodySm) { item.content() }
                }
            }
        }
    }
}

/**
 * A 1 dp line in the border color (playlogDS COMPONENT-SPECS "Separator"). Horizontal fills the width; [vertical] fills
 * the height of its parent. Decorative: no semantics. No built-in margin.
 */
@Composable
fun PlSeparator(modifier: Modifier = Modifier, vertical: Boolean = false) {
    val c = PlaylogTheme.colors
    Box(
        modifier
            .then(if (vertical) Modifier.fillMaxHeight().width(PlStroke.borderWidth) else Modifier.fillMaxWidth().height(PlStroke.borderWidth))
            .background(c.border),
    )
}
