package com.playlog.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.PlChoiceRow
import com.playlog.ui.foundation.plFastTween
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlStroke

/** Switch sizes, as on the web: [Md] 36x20 track (web `default`), [Sm] 28x16. */
enum class PlSwitchSize { Sm, Md }

/**
 * The Playlog switch (playlogDS COMPONENT-SPECS "Switch"): fully rounded track, thumb inset 2 dp.
 * Off: input track, card thumb. On: primary track, primary-foreground thumb.
 */
@Composable
fun PlSwitch(
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier,
    label: String? = null,
    description: String? = null,
    contentDescription: String? = null,
    enabled: Boolean = true,
    invalid: Boolean = false,
    size: PlSwitchSize = PlSwitchSize.Md,
) {
    require(label != null || contentDescription != null) { "A switch needs a label or a contentDescription." }
    val c = PlaylogTheme.colors
    val md = size == PlSwitchSize.Md
    val trackWidth = if (md) 36.dp else 28.dp
    val trackHeight = if (md) 20.dp else 16.dp
    val thumb = if (md) 16.dp else 12.dp
    val travel = trackWidth - thumb - 4.dp

    PlChoiceRow(
        value = checked,
        onValueChange = onCheckedChange,
        enabled = enabled,
        role = Role.Switch,
        label = label,
        description = description,
        contentDescription = contentDescription,
        controlRadius = PlRadius.full,
        controlTopInset = (20.dp - trackHeight) / 2,
        modifier = modifier,
    ) { state ->
        val trackTarget = if (checked) {
            if (state.active) c.primaryHover else c.primary
        } else {
            if (state.active) c.inkMuted else c.borderStrong
        }
        val track by animateColorAsState(trackTarget, plFastTween(), label = "track")
        val thumbColor by animateColorAsState(if (checked) c.onPrimary else c.surface, plFastTween(), label = "thumb")
        val x by animateDpAsState(if (checked) travel else 0.dp, plFastTween(), label = "x")
        Box(
            Modifier
                .size(trackWidth, trackHeight)
                .background(track, CircleShape)
                // 1 dp edge + 1 dp padding = the 2 dp inset of the spec.
                .border(PlStroke.borderWidth, if (invalid) c.dangerText else Color.Transparent, CircleShape)
                .padding(2.dp),
            contentAlignment = Alignment.CenterStart,
        ) {
            Box(
                Modifier
                    // offset follows the layout direction: the thumb moves left in RTL.
                    .offset(x = x)
                    .size(thumb)
                    .background(thumbColor, CircleShape),
            )
        }
    }
}
