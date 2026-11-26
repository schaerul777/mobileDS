package com.playlog.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.plBorderBox
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIconData
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles

/**
 * Badge variants, as the web `Badge` and the Flutter `PlBadgeVariant`. The web `default` (Playlog "Brand") is
 * [Brand]. Web `ghost` and `link` are interactive styles and are not part of the mobile badge.
 */
enum class PlBadgeVariant { Brand, Secondary, Destructive, Info, Success, Warning, Accent, Outline }

/**
 * A small status label (playlogDS COMPONENT-SPECS "Badge"): 22 dp high, padding 0 8, radius 2, 12/16 semibold,
 * never wraps. Optional 6 dp status dot or 12 dp icon in the text color.
 *
 * Status is always color plus a word: keep [label] meaningful ("Live", "Paused"), not just a color.
 */
@Composable
fun PlBadge(
    label: String,
    modifier: Modifier = Modifier,
    variant: PlBadgeVariant = PlBadgeVariant.Brand,
    dot: Boolean = false,
    icon: PlIconData? = null,
) {
    val c = PlaylogTheme.colors
    val clear = Color.Transparent
    val (fill, ink, edge) = when (variant) {
        PlBadgeVariant.Brand -> Triple(c.surfaceBrand, c.inkOnBrand, clear)
        PlBadgeVariant.Secondary -> Triple(c.surfaceSunken, c.ink, c.border)
        PlBadgeVariant.Destructive -> Triple(c.dangerSurface, c.dangerText, clear)
        PlBadgeVariant.Info -> Triple(c.infoSurface, c.infoText, clear)
        PlBadgeVariant.Success -> Triple(c.successSurface, c.successText, clear)
        PlBadgeVariant.Warning -> Triple(c.warningSurface, c.warningText, clear)
        PlBadgeVariant.Accent -> Triple(c.surfaceAccent, c.inkOnAccent, clear)
        PlBadgeVariant.Outline -> Triple(clear, c.ink, c.border)
    }
    val shape = RoundedCornerShape(PlRadius.sm)

    Row(
        modifier = modifier
            .defaultMinSize(minHeight = 22.dp)
            .background(fill, shape)
            .plBorderBox(PlStroke.borderWidth, edge, shape)
            .padding(horizontal = PlSpacing.space2),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(PlSpacing.fieldGap),
    ) {
        if (dot) {
            Box(Modifier.size(6.dp).background(ink, CircleShape))
        } else if (icon != null) {
            PlIcon(icon, contentDescription = null, size = 12.dp, tint = ink)
        }
        Text(label, style = PlTypeStyles.captionSemibold, color = ink, maxLines = 1, softWrap = false)
    }
}
