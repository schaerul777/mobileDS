package com.playlog.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIconData
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles
import com.playlog.ui.foundation.plBorderBox

/**
 * Whether a change is good news, bad news or just information. Colors the delta; the sign and words of the delta still
 * carry the meaning (status is never color alone).
 */
enum class PlTrend { Good, Bad, Neutral }

/**
 * The Playlog stat card (playlogDS COMPONENT-SPECS "StatCard"): a KPI tile. Card fill, 1 dp border, radius 8, padding
 * 16 24, 8 between rows. Label 14/20 semibold muted with an optional 32 dp icon tile; the value in `kpi` (36/40
 * extra-bold ink-heading, tabular figures); a footer with a bold delta (green text for good, red for bad) and a muted
 * note.
 *
 * The value shrinks rather than overflow on narrow cards and large text sizes. Screen readers hear the whole card as one
 * item: label, value, delta, note. [loading] swaps the value and footer for skeletons of the same row height.
 */
@Composable
fun PlStatCard(
    label: String,
    value: String,
    modifier: Modifier = Modifier,
    icon: PlIconData? = null,
    delta: String? = null,
    deltaContentDescription: String? = null,
    trend: PlTrend = PlTrend.Neutral,
    footer: String? = null,
    loading: Boolean = false,
) {
    val c = PlaylogTheme.colors
    val shape = RoundedCornerShape(PlRadius.lg)
    val deltaInk = when (trend) {
        PlTrend.Good -> c.successText
        PlTrend.Bad -> c.dangerText
        PlTrend.Neutral -> c.inkMuted
    }
    val spoken = if (loading) "$label, loading" else listOfNotNull(label, value, deltaContentDescription ?: delta, footer).joinToString(", ")

    val card: @Composable () -> Unit = {
        Column(
            modifier
                .fillMaxWidth()
                .background(c.surface, shape)
                .plBorderBox(PlStroke.borderWidth, c.border, shape)
                .padding(horizontal = PlSpacing.space5, vertical = PlSpacing.space4)
                .clearAndSetSemantics { contentDescription = spoken },
            verticalArrangement = Arrangement.spacedBy(PlSpacing.space2),
        ) {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2)) {
                Text(label, Modifier.weight(1f), style = PlTypeStyles.label, color = c.inkMuted)
                if (icon != null) {
                    Box(Modifier.size(32.dp).background(c.surfaceHover, RoundedCornerShape(PlRadius.md)), contentAlignment = Alignment.Center) {
                        PlIcon(icon, contentDescription = null, tint = c.inkHeading)
                    }
                }
            }
            if (loading) {
                // The same 40 dp row as the figure, so the card does not jump when the data arrives.
                Box(Modifier.fillMaxWidth().height(40.dp), contentAlignment = Alignment.CenterStart) { PlSkeleton(width = 120.dp, height = 28.dp) }
                PlSkeleton(width = 160.dp, height = 12.dp)
            } else {
                ShrinkToFitValue(value)
                if (delta != null || footer != null) {
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2), verticalArrangement = Arrangement.Center) {
                        if (delta != null) Text(delta, style = PlTypeStyles.captionBold, color = deltaInk)
                        if (footer != null) Text(footer, style = PlTypeStyles.caption, color = c.inkMuted)
                    }
                }
            }
        }
    }
    if (loading) PlSkeletonGroup(contentDescription = null, content = card) else card()
}

/** The kpi figure, scaled down when it is wider than the space it has (Compose has no FittedBox for text). */
@Composable
private fun ShrinkToFitValue(value: String) {
    val c = PlaylogTheme.colors
    val measurer = rememberTextMeasurer()
    val style = PlTypeStyles.kpi.copy(fontFeatureSettings = "tnum", color = c.inkHeading)
    BoxWithConstraints(Modifier.fillMaxWidth().height(40.dp), contentAlignment = Alignment.CenterStart) {
        val natural = measurer.measure(value, style, maxLines = 1, softWrap = false).size.width
        val available = constraints.maxWidth
        val scale = if (natural > available && natural > 0) available.toFloat() / natural else 1f
        Text(
            value,
            style = if (scale < 1f) style.copy(fontSize = style.fontSize * scale, lineHeight = style.lineHeight * scale) else style,
            maxLines = 1,
            softWrap = false,
            overflow = TextOverflow.Clip,
        )
    }
}
