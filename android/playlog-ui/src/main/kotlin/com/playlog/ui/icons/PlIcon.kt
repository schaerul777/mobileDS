package com.playlog.ui.icons

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.size
import androidx.compose.material3.LocalContentColor
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Fill
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import com.playlog.ui.tokens.PlSize

/**
 * Draws a Playlog glyph. The only icon source for Playlog components (no Material Icons).
 *
 * Without a [contentDescription] the icon is decorative and hidden from screen readers.
 * [tint] defaults to the ambient content color.
 */
@Composable
fun PlIcon(
    icon: PlIconData,
    contentDescription: String?,
    modifier: Modifier = Modifier,
    size: Dp = PlSize.iconSize,
    tint: Color = LocalContentColor.current,
) {
    val paths = remember(icon) { icon.toPaths() }
    val a11y = if (contentDescription != null) {
        Modifier.semantics {
            this.contentDescription = contentDescription
            role = Role.Image
        }
    } else {
        Modifier
    }
    Canvas(modifier.then(a11y).size(size)) {
        val factor = this.size.minDimension / PlIconData.GRID_SIZE
        scale(factor, pivot = Offset.Zero) {
            val style = if (icon.stroke) Stroke(width = 2f, cap = StrokeCap.Round, join = StrokeJoin.Round) else Fill
            paths.forEach { drawPath(it, tint, style = style) }
        }
    }
}
