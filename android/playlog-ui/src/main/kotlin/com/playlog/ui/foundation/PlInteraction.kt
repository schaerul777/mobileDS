package com.playlog.ui.foundation

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsFocusedAsState
import androidx.compose.foundation.interaction.collectIsHoveredAsState
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.getValue
import com.playlog.ui.tokens.PlMotion

/** What a Playlog control is doing right now. Components pick their colors from this. */
@Immutable
data class PlInteraction(
    val pressed: Boolean = false,
    val hovered: Boolean = false,
    val focused: Boolean = false,
    val enabled: Boolean = true,
) {
    /** Pressed and hovered share the web hover fill on mobile. */
    val active: Boolean get() = enabled && (pressed || hovered)
}

@Composable
fun MutableInteractionSource.collectPlInteraction(enabled: Boolean): PlInteraction {
    val pressed by collectIsPressedAsState()
    val hovered by collectIsHoveredAsState()
    val focused by collectIsFocusedAsState()
    return PlInteraction(pressed = pressed, hovered = hovered, focused = focused && enabled, enabled = enabled)
}

/** CSS `ease-out`, the easing of every Playlog transition. */
val PlEaseOut = CubicBezierEasing(0f, 0f, 0.58f, 1f)

/**
 * duration-fast (150 ms) ease-out. Compose scales animations by the system animator duration
 * scale, so "remove animations" in system settings already turns this off.
 */
fun <T> plFastTween() = tween<T>(durationMillis = PlMotion.fastMillis, easing = PlEaseOut)
