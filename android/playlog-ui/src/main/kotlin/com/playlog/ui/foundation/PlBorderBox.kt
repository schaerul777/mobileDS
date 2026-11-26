package com.playlog.ui.foundation

import androidx.compose.foundation.border
import androidx.compose.foundation.layout.padding
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.unit.Dp

/**
 * A border that takes up space, like CSS `border-box`: the content starts [width] inside the edge. Compose's own
 * `border` only paints, so content padding would sit 1 dp closer to the edge than on the web and in the Flutter
 * library (a 16 dp padded card is 17 dp from its outer edge there).
 */
fun Modifier.plBorderBox(width: Dp, color: Color, shape: Shape): Modifier =
    this.border(width, color, shape).padding(width)
