package com.playlog.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.plBorderBox
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIconData
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles

/** Alert variants, as the web `Alert`. The web `default` is [Neutral]. */
enum class PlAlertVariant { Neutral, Destructive, Info, Success, Warning }

/**
 * An inline message (playlogDS COMPONENT-SPECS "Alert"): padding 12 16, radius 4, 14/20 text with a bold title,
 * optional 20 dp icon aligned to the top, 12 dp from the text. Status variants use the *-surface fill with *-text
 * words; neutral is card fill with a 1 dp border.
 *
 * The text is a polite live region: screen readers announce it when it appears. The [action] (for example a
 * dismiss button) stays its own focusable item. For a transient message, use a snackbar instead.
 */
@Composable
fun PlAlert(
    modifier: Modifier = Modifier,
    title: String? = null,
    description: String? = null,
    icon: PlIconData? = null,
    action: (@Composable () -> Unit)? = null,
    variant: PlAlertVariant = PlAlertVariant.Neutral,
) {
    require(title != null || description != null) { "PlAlert needs a title or a description." }
    val c = PlaylogTheme.colors
    val clear = Color.Transparent
    val (fill, ink, edge) = when (variant) {
        PlAlertVariant.Neutral -> Triple(c.surface, c.ink, c.border)
        PlAlertVariant.Destructive -> Triple(c.dangerSurface, c.dangerText, clear)
        PlAlertVariant.Info -> Triple(c.infoSurface, c.infoText, clear)
        PlAlertVariant.Success -> Triple(c.successSurface, c.successText, clear)
        PlAlertVariant.Warning -> Triple(c.warningSurface, c.warningText, clear)
    }
    val shape = RoundedCornerShape(PlRadius.md)

    Row(
        modifier = modifier
            .fillMaxWidth()
            .background(fill, shape)
            .plBorderBox(PlStroke.borderWidth, edge, shape)
            .padding(horizontal = PlSpacing.space4, vertical = PlSpacing.space3),
        verticalAlignment = Alignment.Top,
        horizontalArrangement = Arrangement.spacedBy(PlSpacing.space3),
    ) {
        if (icon != null) PlIcon(icon, contentDescription = null, tint = ink)
        Column(Modifier.weight(1f).semantics(mergeDescendants = true) { liveRegion = LiveRegionMode.Polite }) {
            if (title != null) Text(title, style = PlTypeStyles.bodySmBold, color = ink)
            if (title != null && description != null) Spacer(Modifier.height(2.dp))
            if (description != null) Text(description, style = PlTypeStyles.bodySm, color = ink)
        }
        if (action != null) {
            action()
        }
    }
}
