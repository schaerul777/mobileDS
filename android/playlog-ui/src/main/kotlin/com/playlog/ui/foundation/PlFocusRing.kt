package com.playlog.ui.foundation

import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.Dp
import com.playlog.ui.tokens.PlStroke

/**
 * The Playlog focus ring: 2 dp solid [color], 2 dp outside the control, following its corner
 * [radius] (the web `outline` with `outline-offset`). Draws outside the bounds; does not change layout.
 *
 * In Compose a touch never moves focus to a button, so a ring tied to focus shows for keyboard and
 * D-pad focus only (docs/MOBILE-SPECS.md). Text fields pass `visible = focused` on any focus.
 */
fun Modifier.plFocusRing(visible: Boolean, radius: Dp, color: Color): Modifier =
    if (!visible) this else drawWithContent {
        drawContent()
        val width = PlStroke.focusRingWidth.toPx()
        // The stroke is centred on its path: offset + half the width outside the control.
        val inset = PlStroke.focusRingOffset.toPx() + width / 2
        drawRoundRect(
            color = color,
            topLeft = Offset(-inset, -inset),
            size = Size(size.width + inset * 2, size.height + inset * 2),
            cornerRadius = CornerRadius(radius.toPx() + inset),
            style = Stroke(width),
        )
    }
