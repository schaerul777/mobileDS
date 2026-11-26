package com.playlog.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.PlChoiceRow
import com.playlog.ui.foundation.plFastTween
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlStroke

/**
 * The Playlog checkbox (playlogDS COMPONENT-SPECS "Checkbox"): 18 dp box, radius 2, 1.5 dp edge;
 * checked fills with primary and shows the check glyph. The label and the whole row toggle it.
 * [indeterminate] (a "select all" over a partly chosen list) fills like checked with a 10 x 2 dp dash instead of the
 * check; screen readers hear "partially checked", and a tap reports `true`. [checked] is ignored while it is set.
 * Pass a [label], or a [contentDescription] when there is no visible label.
 */
@Composable
fun PlCheckbox(
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier,
    label: String? = null,
    description: String? = null,
    contentDescription: String? = null,
    enabled: Boolean = true,
    invalid: Boolean = false,
    indeterminate: Boolean = false,
) {
    require(label != null || contentDescription != null) { "A checkbox needs a label or a contentDescription." }
    val c = PlaylogTheme.colors
    PlChoiceRow(
        value = checked,
        onValueChange = onCheckedChange,
        enabled = enabled,
        role = Role.Checkbox,
        label = label,
        description = description,
        contentDescription = contentDescription,
        controlRadius = PlRadius.sm,
        // The box sits 1 dp below the label's first line (20 dp line, 18 dp box).
        controlTopInset = 1.dp,
        modifier = modifier,
        indeterminate = indeterminate,
    ) { state ->
        val on = checked || indeterminate
        val fillTarget = if (on) (if (state.active) c.primaryHover else c.primary) else c.surface
        val edgeTarget = when {
            invalid -> c.dangerText
            on -> fillTarget
            state.active -> c.ink
            else -> c.borderStrong
        }
        val fill by animateColorAsState(fillTarget, plFastTween(), label = "fill")
        val edge by animateColorAsState(edgeTarget, plFastTween(), label = "edge")
        val shape = RoundedCornerShape(PlRadius.sm)
        Box(
            Modifier
                .size(18.dp)
                .background(fill, shape)
                .border(PlStroke.checkboxBorderWidth, edge, shape),
            contentAlignment = Alignment.Center,
        ) {
            if (indeterminate) {
                // A 10 x 2 dp rounded dash (no glyph for it in the icon set).
                Box(Modifier.size(width = 10.dp, height = 2.dp).background(c.onPrimary, RoundedCornerShape(1.dp)))
            } else if (checked) {
                PlIcon(PlIcons.Check, contentDescription = null, size = 14.dp, tint = c.onPrimary)
            }
        }
    }
}
