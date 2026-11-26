package com.playlog.ui.components

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.ProgressBarRangeInfo
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.progressBarRangeInfo
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.plFastTween
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlTypeStyles
import kotlin.math.roundToInt

/**
 * The Playlog progress bar (playlogDS COMPONENT-SPECS "Progress"): a square-cut 8 dp track in surface-sunken with a
 * Playlog Green fill that eases at duration-fast; label (14/20 semibold) on the left and the value (12/16 medium,
 * tabular figures, muted) on the right, 8 dp above the track. The value is always shown.
 *
 * [value] is a fraction from 0 to 1. [valueLabel] replaces the percentage ("3 of 12"). Screen readers get the name and
 * the percentage. Use it only when progress is known; for unknown progress use [PlSpinner].
 */
@Composable
fun PlProgress(
    value: Float,
    modifier: Modifier = Modifier,
    label: String? = null,
    valueLabel: String? = null,
    contentDescription: String? = null,
) {
    require(value in 0f..1f) { "value is a fraction from 0 to 1." }
    val c = PlaylogTheme.colors
    val percent = "${(value * 100).roundToInt()}%"
    val fraction by animateFloatAsState(value, plFastTween(), label = "progress")

    Column(
        modifier.clearAndSetSemantics {
            this.contentDescription = label ?: contentDescription.orEmpty()
            progressBarRangeInfo = ProgressBarRangeInfo(value, 0f..1f)
            stateDescription = percent
        },
        verticalArrangement = Arrangement.spacedBy(PlSpacing.space2),
    ) {
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.Bottom, horizontalArrangement = Arrangement.spacedBy(PlSpacing.space3)) {
            if (label != null) Text(label, Modifier.weight(1f), style = PlTypeStyles.label, color = c.ink)
            else Box(Modifier.weight(1f))
            Text(
                valueLabel ?: percent,
                style = PlTypeStyles.caption.copy(fontFeatureSettings = "tnum"),
                color = c.inkMuted,
            )
        }
        // Square-cut track: radius 0 (agreed on the web).
        Box(Modifier.fillMaxWidth().height(8.dp).background(c.surfaceSunken)) {
            Box(Modifier.fillMaxHeight().fillMaxWidth(fraction).background(c.accent))
        }
    }
}
