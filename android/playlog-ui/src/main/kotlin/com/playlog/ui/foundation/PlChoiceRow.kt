package com.playlog.ui.foundation

import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.selection.toggleable
import androidx.compose.material3.Text
import androidx.compose.material3.minimumInteractiveComponentSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlOpacity
import com.playlog.ui.tokens.PlSize
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlTypeStyles

/**
 * Shared layout and behaviour for Checkbox and Switch: the control, then the label (and an optional
 * description) 10 dp to the right. The whole row toggles, is at least 48 dp high and is one node for
 * screen readers (role and checked/on state from [role]). Without a label the control alone gets a
 * 48 dp touch target and [contentDescription] names it.
 */
@Composable
internal fun PlChoiceRow(
    value: Boolean,
    onValueChange: (Boolean) -> Unit,
    enabled: Boolean,
    role: Role,
    label: String?,
    description: String?,
    contentDescription: String?,
    controlRadius: Dp,
    controlTopInset: Dp,
    modifier: Modifier = Modifier,
    control: @Composable (PlInteraction) -> Unit,
) {
    val c = PlaylogTheme.colors
    val interaction = remember { MutableInteractionSource() }
    val state = interaction.collectPlInteraction(enabled)
    val toggle = Modifier.toggleable(
        value = value,
        interactionSource = interaction,
        indication = null,
        enabled = enabled,
        role = role,
        onValueChange = onValueChange,
    )
    val ring = Modifier.plFocusRing(state.focused, controlRadius, c.focusRing)

    if (label == null) {
        Row(
            modifier = modifier
                .alpha(if (enabled) 1f else PlOpacity.disabled)
                .minimumInteractiveComponentSize()
                .then(if (contentDescription != null) Modifier.semantics { this.contentDescription = contentDescription } else Modifier)
                .then(toggle),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Row(ring) { control(state) }
        }
        return
    }

    Row(
        modifier = modifier
            .alpha(if (enabled) 1f else PlOpacity.disabled)
            .defaultMinSize(minHeight = PlSize.minTouchTarget)
            .then(toggle),
        // One line: centre the control. Two lines: align it with the label's first line.
        verticalAlignment = if (description == null) Alignment.CenterVertically else Alignment.Top,
        horizontalArrangement = Arrangement.spacedBy(PlSpacing.choiceGap),
    ) {
        Row(
            ring.then(
                if (description == null) Modifier else Modifier.padding(top = PlSpacing.space2 + controlTopInset),
            ),
        ) { control(state) }
        Column(Modifier.padding(vertical = PlSpacing.space2)) {
            Text(label, style = PlTypeStyles.bodySm, color = c.ink)
            if (description != null) Text(description, style = PlTypeStyles.caption, color = c.inkMuted)
        }
    }
}
