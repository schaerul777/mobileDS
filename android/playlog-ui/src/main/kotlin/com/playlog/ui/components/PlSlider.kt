package com.playlog.ui.components

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.focusable
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.awaitHorizontalTouchSlopOrCancellation
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.gestures.horizontalDrag
import androidx.compose.foundation.hoverable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.input.key.KeyEventType
import androidx.compose.ui.input.key.key
import androidx.compose.ui.input.key.onKeyEvent
import androidx.compose.ui.input.key.type
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.semantics.ProgressBarRangeInfo
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.disabled
import androidx.compose.ui.semantics.progressBarRangeInfo
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.setProgress
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.collectPlInteraction
import com.playlog.ui.foundation.plFastTween
import com.playlog.ui.foundation.plFocusRing
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlOpacity
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlTypeStyles
import java.util.Locale
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * The Playlog slider (playlogDS COMPONENT-SPECS "Slider"): a square 8 dp track in surface-sunken with a primary
 * range (Dark Blue; Green in dark mode), and a 20 dp square-cut thumb (radius 4, card fill, 2 dp primary edge;
 * surface-hover while hovered or dragged). The thumb stays inside the track. The range eases at duration-fast, but
 * follows the thumb exactly while dragging.
 *
 * Mobile: the thumb's touch target is 48 dp (web 40), a tap on the track moves the nearest thumb there, and an
 * optional row above shows the [label] (14/20 semibold) and the value (12/16 medium, tabular). A vertical swipe
 * that starts on the slider still scrolls the page; only a sideways drag moves the thumb.
 * Keyboard: arrows move one [step], Page Up and Page Down a [largeStep], Home and End jump to the ends. Screen
 * readers get a slider per thumb with a value and increase and decrease actions.
 *
 * ```kotlin
 * PlSlider(value = budget, onValueChange = { budget = it }, label = "Budget", valueRange = 0f..1000f, step = 10f)
 * ```
 */
@Composable
fun PlSlider(
    value: Float,
    onValueChange: (Float) -> Unit,
    modifier: Modifier = Modifier,
    valueRange: ClosedFloatingPointRange<Float> = 0f..1f,
    step: Float? = null,
    largeStep: Float? = null,
    label: String? = null,
    showValue: Boolean = false,
    valueFormatter: ((Float) -> String)? = null,
    contentDescription: String? = null,
    enabled: Boolean = true,
) {
    SliderCore(
        values = listOf(value),
        onValuesChange = { onValueChange(it[0]) },
        modifier = modifier,
        low = valueRange.start,
        high = valueRange.endInclusive,
        step = step,
        largeStep = largeStep,
        label = label,
        showValue = showValue,
        formatter = valueFormatter,
        thumbNames = listOf(label ?: contentDescription ?: "Slider"),
        range = false,
        enabled = enabled,
    )
}

/**
 * A slider with two thumbs for a range (for example a price filter). The thumbs cannot cross. Each thumb is named for
 * screen readers by [thumbNames] (default "Minimum" and "Maximum").
 */
@Composable
fun PlRangeSlider(
    values: ClosedFloatingPointRange<Float>,
    onValuesChange: (ClosedFloatingPointRange<Float>) -> Unit,
    modifier: Modifier = Modifier,
    valueRange: ClosedFloatingPointRange<Float> = 0f..1f,
    step: Float? = null,
    largeStep: Float? = null,
    label: String? = null,
    showValue: Boolean = false,
    valueFormatter: ((Float) -> String)? = null,
    thumbNames: List<String> = listOf("Minimum", "Maximum"),
    enabled: Boolean = true,
) {
    SliderCore(
        values = listOf(values.start, values.endInclusive),
        onValuesChange = { onValuesChange(it[0]..it[1]) },
        modifier = modifier,
        low = valueRange.start,
        high = valueRange.endInclusive,
        step = step,
        largeStep = largeStep,
        label = label,
        showValue = showValue,
        formatter = valueFormatter,
        thumbNames = thumbNames,
        range = true,
        enabled = enabled,
    )
}

private val ThumbSize = 20.dp
private val HitSize = 48.dp
private val TrackHeight = 8.dp

@Composable
private fun SliderCore(
    values: List<Float>,
    onValuesChange: (List<Float>) -> Unit,
    modifier: Modifier,
    low: Float,
    high: Float,
    step: Float?,
    largeStep: Float?,
    label: String?,
    showValue: Boolean,
    formatter: ((Float) -> String)?,
    thumbNames: List<String>,
    range: Boolean,
    enabled: Boolean,
) {
    require(high > low) { "The value range must not be empty." }
    val c = PlaylogTheme.colors
    val rtl = LocalLayoutDirection.current == LayoutDirection.Rtl
    val stepSize = step ?: ((high - low) / 100f)
    val bigStep = largeStep ?: (stepSize * 10f)
    val count = values.size
    val steps = (((high - low) / stepSize).roundToInt() - 1).coerceAtLeast(0)

    fun format(v: Float): String =
        formatter?.invoke(v) ?: String.format(Locale.ROOT, "%.2f", v).trimEnd('0').trimEnd('.').ifEmpty { "0" }

    fun snapValue(v: Float): Float = (low + ((v - low) / stepSize).roundToInt() * stepSize).coerceIn(low, high)
    fun fraction(v: Float): Float = ((v - low) / (high - low)).coerceIn(0f, 1f)

    // The latest values, so a drag in progress never works from a stale copy.
    val current by rememberUpdatedState(values)
    val report by rememberUpdatedState(onValuesChange)

    /** Sets thumb [i] to [v], keeping the thumbs in order (they cannot cross). */
    fun setThumb(i: Int, v: Float) {
        val now = current
        var next = v.coerceIn(low, high)
        if (range) next = if (i == 0) min(next, now[1]) else max(next, now[0])
        if (next == now[i]) return
        report(now.toMutableList().also { it[i] = next })
    }

    var dragging by remember { mutableIntStateOf(-1) }
    val text = if (range) "${format(values[0])} – ${format(values[1])}" else format(values[0])

    Column(modifier.alpha(if (enabled) 1f else PlOpacity.disabled)) {
        if (label != null || showValue) {
            Row(
                Modifier.fillMaxWidth().padding(bottom = PlSpacing.space1).clearAndSetSemantics {},
                verticalAlignment = Alignment.Bottom,
            ) {
                if (label != null) Text(label, style = PlTypeStyles.label, color = c.ink, modifier = Modifier.weight(1f))
                else Spacer(Modifier.weight(1f))
                if (showValue) {
                    Text(
                        text,
                        modifier = Modifier.padding(start = PlSpacing.space3),
                        style = PlTypeStyles.caption.merge(TextStyle(fontFeatureSettings = "tnum")),
                        color = c.inkMuted,
                    )
                }
            }
        }
        BoxWithConstraints(Modifier.fillMaxWidth().height(HitSize)) {
            val density = LocalDensity.current
            val widthPx = with(density) { maxWidth.toPx() }
            val thumbPx = with(density) { ThumbSize.toPx() }
            val hitPx = with(density) { HitSize.toPx() }
            val usable = max(widthPx - thumbPx, 1f)

            /** Thumb centre from the start edge for a fraction of the range; thumbs stay inside the track. */
            fun centre(f: Float): Float = thumbPx / 2f + f * usable
            // Pointer x is measured from the left; the layout (and so the thumbs) from the start edge.
            fun visual(x: Float): Float = if (rtl) widthPx - x else x
            fun valueAt(startX: Float): Float {
                val f = ((startX - thumbPx / 2f) / usable).coerceIn(0f, 1f)
                return snapValue(low + f * (high - low))
            }
            fun nearest(startX: Float): Int {
                if (!range) return 0
                val a = startX - centre(fraction(current[0]))
                val b = startX - centre(fraction(current[1]))
                return if (abs(a) == abs(b)) (if (a < 0) 0 else 1) else if (abs(a) < abs(b)) 0 else 1
            }

            // Eased unless a thumb is being dragged (it must follow the finger exactly).
            val spec = if (dragging >= 0) snap<Float>() else plFastTween()
            val fractions = List(count) { i -> animateFloatAsState(fraction(values[i]), spec, label = "thumb$i").value }

            val gestures = if (!enabled) Modifier else Modifier
                .pointerInput(low, high, stepSize, range, rtl, widthPx) {
                    detectTapGestures { offset ->
                        // A tap that lands on the track (not on a thumb) moves the nearest thumb there.
                        val x = visual(offset.x)
                        val i = nearest(x)
                        if (abs(x - centre(fraction(current[i]))) > thumbPx / 2f) setThumb(i, valueAt(x))
                    }
                }
                .pointerInput(low, high, stepSize, range, rtl, widthPx) {
                    awaitEachGesture {
                        val down = awaitFirstDown(requireUnconsumed = false)
                        val grab = nearest(visual(down.position.x))
                        // Grabbing a thumb off-centre must not make it jump.
                        val offset = (visual(down.position.x) - centre(fraction(current[grab]))).let {
                            if (abs(it) <= hitPx / 2f) it else 0f
                        }
                        val slop = awaitHorizontalTouchSlopOrCancellation(down.id) { change, _ -> change.consume() }
                        if (slop != null) {
                            dragging = grab
                            try {
                                setThumb(grab, valueAt(visual(slop.position.x) - offset))
                                horizontalDrag(slop.id) { change ->
                                    setThumb(grab, valueAt(visual(change.position.x) - offset))
                                    change.consume()
                                }
                            } finally {
                                dragging = -1
                            }
                        }
                    }
                }

            Box(Modifier.fillMaxWidth().height(HitSize).then(gestures)) {
                val startPx = if (range) centre(fractions[0]) else 0f
                val endPx = centre(fractions[count - 1])
                // The track and the range (Compose mirrors both in right-to-left layouts).
                Box(
                    Modifier
                        .align(Alignment.CenterStart)
                        .fillMaxWidth()
                        .height(TrackHeight)
                        .background(c.surfaceSunken),
                )
                Box(
                    Modifier
                        .align(Alignment.CenterStart)
                        .offset { IntOffset(startPx.roundToInt(), 0) }
                        .width(with(density) { (endPx - startPx).coerceAtLeast(0f).toDp() })
                        .height(TrackHeight)
                        .background(c.primary),
                )
                for (i in 0 until count) {
                    Thumb(
                        name = thumbNames.getOrNull(i),
                        value = values[i],
                        enabled = enabled,
                        active = dragging == i,
                        formatted = format(values[i]),
                        range = low..high,
                        modifier = Modifier.offset { IntOffset((centre(fractions[i]) - hitPx / 2f).roundToInt(), 0) },
                        steps = steps,
                        onSet = { setThumb(i, snapValue(it)) },
                        onKey = { key ->
                            val dir = if (rtl) -1f else 1f
                            when (key) {
                                Key.DirectionRight -> setThumb(i, snapValue(values[i] + dir * stepSize))
                                Key.DirectionUp -> setThumb(i, snapValue(values[i] + stepSize))
                                Key.DirectionLeft -> setThumb(i, snapValue(values[i] - dir * stepSize))
                                Key.DirectionDown -> setThumb(i, snapValue(values[i] - stepSize))
                                Key.PageUp -> setThumb(i, snapValue(values[i] + bigStep))
                                Key.PageDown -> setThumb(i, snapValue(values[i] - bigStep))
                                Key.MoveHome -> setThumb(i, low)
                                Key.MoveEnd -> setThumb(i, high)
                                else -> return@Thumb false
                            }
                            true
                        },
                    )
                }
            }
        }
    }
}

@Composable
private fun Thumb(
    name: String?,
    value: Float,
    enabled: Boolean,
    active: Boolean,
    formatted: String,
    range: ClosedFloatingPointRange<Float>,
    modifier: Modifier,
    onSet: (Float) -> Unit,
    steps: Int,
    onKey: (Key) -> Boolean,
) {
    val c = PlaylogTheme.colors
    val interaction = remember { MutableInteractionSource() }
    val state = interaction.collectPlInteraction(enabled)
    val shape = RoundedCornerShape(PlRadius.md)
    Box(
        modifier
            .size(HitSize)
            .onKeyEvent { event -> enabled && event.type == KeyEventType.KeyDown && onKey(event.key) }
            .semantics {
                if (name != null) contentDescription = name
                stateDescription = formatted
                progressBarRangeInfo = ProgressBarRangeInfo(value.coerceIn(range), range, steps)
                if (enabled) {
                    setProgress { target -> onSet(target); true }
                } else {
                    disabled()
                }
            }
            .hoverable(interaction, enabled)
            .focusable(enabled, interaction),
        contentAlignment = Alignment.Center,
    ) {
        Box(
            Modifier
                .plFocusRing(state.focused, PlRadius.md, c.focusRing)
                .size(ThumbSize)
                .background(if ((state.hovered || active) && enabled) c.surfaceHover else c.surface, shape)
                .border(2.dp, c.primary, shape),
        )
    }
}
