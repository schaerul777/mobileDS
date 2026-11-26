package com.playlog.ui.components

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.State
import androidx.compose.runtime.compositionLocalOf
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlRadius

/** The shared pulse of a [PlSkeletonGroup]: opacity from 1 down to 0.5 and back over two seconds. */
private val LocalPulse = compositionLocalOf<State<Float>?> { null }

private val PulseEase = CubicBezierEasing(0.4f, 0f, 0.6f, 1f)

/**
 * Tailwind `animate-pulse`: opacity 1 at 0% and 100%, 0.5 at 50%, each half eased with cubic-bezier(.4, 0, .6, 1).
 * Built on Compose's animation APIs, so it stays still at full strength when the user removes animations.
 */
@Composable
private fun rememberPulse(): State<Float> {
    val t = rememberInfiniteTransition(label = "skeleton").animateFloat(
        initialValue = 0f,
        targetValue = 1f,
        animationSpec = infiniteRepeatable(tween(2000, easing = LinearEasing), RepeatMode.Restart),
        label = "pulse",
    )
    return remember(t) {
        derivedStateOf {
            val half = if (t.value < 0.5f) t.value * 2f else (1f - t.value) * 2f
            1f - 0.5f * PulseEase.transform(half)
        }
    }
}

/**
 * Pulses every [PlSkeleton] inside it in step, and names the region for screen readers: "Loading" once, the skeletons
 * themselves are decorative (the mobile form of the web's `aria-busy`). Pass a null [contentDescription] to leave the
 * region silent, for example when a spinner or text already says it is loading.
 */
@Composable
fun PlSkeletonGroup(
    modifier: Modifier = Modifier,
    contentDescription: String? = "Loading",
    content: @Composable () -> Unit,
) {
    val pulse = rememberPulse()
    val semantic = if (contentDescription != null) {
        Modifier.clearAndSetSemantics {
            this.contentDescription = contentDescription
            liveRegion = LiveRegionMode.Polite
        }
    } else {
        Modifier
    }
    CompositionLocalProvider(LocalPulse provides pulse) {
        Box(modifier.then(semantic)) { content() }
    }
}

/**
 * A loading placeholder (playlogDS COMPONENT-SPECS "Skeleton"): a surface-sunken block, radius 4, pulsing between full
 * and half strength. Decorative: put the loading region in a [PlSkeletonGroup] (one announcement, one shared pulse).
 * A skeleton outside any group pulses on its own clock.
 *
 * Tests with a skeleton on screen set `mainClock.autoAdvance = false`: an endless animation never goes idle.
 */
@Composable
fun PlSkeleton(
    modifier: Modifier = Modifier,
    width: Dp? = null,
    height: Dp = 16.dp,
    radius: Dp = PlRadius.md,
) {
    SkeletonBlock(modifier.then(if (width != null) Modifier.width(width) else Modifier.fillMaxWidth()).height(height), radius)
}

/** A round placeholder, for avatars. */
@Composable
fun PlSkeletonCircle(size: Dp, modifier: Modifier = Modifier) {
    SkeletonBlock(modifier.size(size), radius = null)
}

/** [radius] null draws a circle. */
@Composable
private fun SkeletonBlock(modifier: Modifier, radius: Dp?) {
    val c = PlaylogTheme.colors
    val pulse = LocalPulse.current ?: rememberPulse()
    // Decorative: a plain drawn box has no semantics, so it never shows up for screen readers. The pulse is read while
    // drawing, so it does not recompose anything.
    Box(
        modifier.drawBehind {
            if (radius == null) {
                drawCircle(c.surfaceSunken, alpha = pulse.value)
            } else {
                drawRoundRect(c.surfaceSunken, cornerRadius = CornerRadius(radius.toPx()), alpha = pulse.value)
            }
        },
    )
}
