package com.playlog.ui.components

import androidx.compose.foundation.layout.size
import androidx.compose.material3.LocalContentColor
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.tokens.PlSize

/**
 * The Playlog spinner (playlogDS COMPONENT-SPECS "Spinner"): the `loader` three-quarter arc, 20 dp, in the ambient
 * content color (or [tint]), turning once a second.
 *
 * It keeps turning under "remove animations": it is the only loading signal. That is why it is driven by frame time
 * and not by Compose's animation APIs, which the system animator duration scale would stop. Announced to screen
 * readers as a polite live region with [contentDescription] ("Loading"); pass null when the spinner is decorative (for
 * example inside a button that already says it is busy).
 *
 * Tests with a spinner on screen must set `mainClock.autoAdvance = false`: an endless animation never goes idle.
 */
@Composable
fun PlSpinner(
    modifier: Modifier = Modifier,
    size: Dp = PlSize.iconSize,
    tint: Color = LocalContentColor.current,
    contentDescription: String? = "Loading",
) {
    var turn by remember { mutableFloatStateOf(0f) }
    LaunchedEffect(Unit) {
        val start = androidx.compose.runtime.withFrameNanos { it }
        while (true) {
            androidx.compose.runtime.withFrameNanos { now -> turn = ((now - start) / 1_000_000_000f) % 1f }
        }
    }
    val a11y = if (contentDescription != null) {
        Modifier.semantics {
            this.contentDescription = contentDescription
            liveRegion = LiveRegionMode.Polite
        }
    } else {
        Modifier
    }
    PlIcon(
        icon = PlIcons.Loader,
        contentDescription = null,
        modifier = modifier.then(a11y).size(size).graphicsLayer { rotationZ = turn * 360f },
        size = size,
        tint = tint,
    )
}
