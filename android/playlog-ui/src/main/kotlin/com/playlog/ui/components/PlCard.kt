package com.playlog.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.ProvideTextStyle
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.plBorderBox
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles

/** Card sizes, as on the web: [Md] (web `default`) has 24 dp sides and bottom; [Sm] is 16 everywhere (dense panels). */
enum class PlCardSize { Sm, Md }

/**
 * The Playlog card (playlogDS COMPONENT-SPECS "Card"): card fill, 1 dp border, radius 8, flat.
 *
 * Optional header (title 16/24 bold ink-heading, description 12/16 muted 2 dp below, [actions] on the right 16 dp
 * away), then [content], then an optional [footer]. 16 dp at the top and between sections; 24 dp at the sides and
 * bottom (16 for [PlCardSize.Sm]), inside the 1 dp border. The title is a heading for screen readers.
 */
@Composable
fun PlCard(
    modifier: Modifier = Modifier,
    title: String? = null,
    description: String? = null,
    actions: (@Composable RowScope.() -> Unit)? = null,
    size: PlCardSize = PlCardSize.Md,
    footer: (@Composable ColumnScope.() -> Unit)? = null,
    content: (@Composable ColumnScope.() -> Unit)? = null,
) {
    val c = PlaylogTheme.colors
    val shape = RoundedCornerShape(PlRadius.lg)
    val side = if (size == PlCardSize.Md) PlSpacing.space5 else PlSpacing.space4
    val hasHeader = title != null || description != null || actions != null

    CompositionLocalProvider(LocalContentColor provides c.ink) {
        ProvideTextStyle(PlTypeStyles.bodySm) {
            Column(
                modifier = modifier
                    .fillMaxWidth()
                    .clip(shape)
                    .background(c.surface, shape)
                    .plBorderBox(PlStroke.borderWidth, c.border, shape)
                    .padding(start = side, top = PlSpacing.space4, end = side, bottom = side),
                verticalArrangement = Arrangement.spacedBy(PlSpacing.space4),
            ) {
                if (hasHeader) {
                    Row(verticalAlignment = Alignment.Top) {
                        Column(Modifier.weight(1f)) {
                            if (title != null) {
                                Text(
                                    title,
                                    style = PlTypeStyles.h3,
                                    color = c.inkHeading,
                                    modifier = Modifier.semantics { heading() },
                                )
                            }
                            if (title != null && description != null) Spacer(Modifier.height(2.dp))
                            if (description != null) Text(description, style = PlTypeStyles.caption, color = c.inkMuted)
                        }
                        if (actions != null) {
                            Spacer(Modifier.width(PlSpacing.space4))
                            Row(horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2), content = actions)
                        }
                    }
                }
                content?.invoke(this)
                footer?.invoke(this)
            }
        }
    }
}
