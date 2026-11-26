package com.playlog.ui.foundation

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.playlog.ui.components.PlButtonSize
import com.playlog.ui.components.PlButtonVariant
import com.playlog.ui.components.PlIconButton
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlTypeStyles

/** Width below which overlay footers stack their buttons (the web `sm` breakpoint). */
val PlStackActionsBelow: Dp = 640.dp

/**
 * The overlay shadow (`0 8px 24px` in a faint brand color, black in dark mode). Compose draws shadows from an
 * elevation, so this is an approximation: 12 dp elevation tinted with the token color.
 */
@Composable
fun Modifier.plOverlayShadow(shape: androidx.compose.ui.graphics.Shape): Modifier {
    val color = PlaylogTheme.colors.shadowOverlay.color
    return this.shadow(elevation = 12.dp, shape = shape, clip = false, ambientColor = color, spotColor = color)
}

/** Title 16/24 bold ink-heading, description 14/20 muted 4 dp below. Leaves room for the close button on the right. */
@Composable
internal fun PlOverlayHeader(title: String?, description: String?, reserveCloseButton: Boolean, modifier: Modifier = Modifier) {
    val c = PlaylogTheme.colors
    Column(modifier.padding(end = if (reserveCloseButton) PlSpacing.space6 + PlSpacing.space2 else 0.dp)) {
        if (title != null) {
            Text(title, style = PlTypeStyles.h3, color = c.inkHeading, modifier = Modifier.semantics { heading() })
        }
        if (title != null && description != null) androidx.compose.foundation.layout.Spacer(Modifier.padding(top = PlSpacing.space1))
        if (description != null) Text(description, style = PlTypeStyles.bodySm, color = c.inkMuted)
    }
}

/** Ghost icon button (small) with the close glyph. */
@Composable
internal fun PlOverlayCloseButton(onClick: () -> Unit, modifier: Modifier = Modifier) {
    PlIconButton(
        icon = PlIcons.Close,
        contentDescription = "Close",
        onClick = onClick,
        modifier = modifier,
        variant = PlButtonVariant.Ghost,
        size = PlButtonSize.Sm,
    )
}

/**
 * Footer actions, main action last. Below [PlStackActionsBelow] (or when [alwaysStack]) the buttons stack full width
 * with the main action on top, as the web `flex-col-reverse`; otherwise they sit in a row aligned right, 8 dp apart.
 * [equalColumns] shares the row in equal columns (alert dialogs on phones). Each action gets the modifier it must
 * apply to be laid out (`weight` or `fillMaxWidth`).
 */
@Composable
internal fun PlOverlayActions(
    actions: List<@Composable (Modifier) -> Unit>,
    alwaysStack: Boolean = false,
    equalColumns: Boolean = false,
    modifier: Modifier = Modifier,
) {
    if (actions.isEmpty()) return
    val narrow = LocalConfiguration.current.screenWidthDp.dp < PlStackActionsBelow
    when {
        equalColumns -> Row(modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2)) {
            actions.forEach { action -> action(Modifier.weight(1f)) }
        }
        alwaysStack || narrow -> Column(modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(PlSpacing.space2)) {
            actions.asReversed().forEach { action -> action(Modifier.fillMaxWidth()) }
        }
        else -> Row(
            modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2, androidx.compose.ui.Alignment.End),
        ) {
            actions.forEach { action -> action(Modifier) }
        }
    }
}

/** The popover (surface-raised) panel shape used by dialogs and snackbars. */
fun plPanelShape(radius: Dp) = RoundedCornerShape(radius)
