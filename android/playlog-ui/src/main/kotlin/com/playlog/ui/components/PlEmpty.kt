package com.playlog.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.FlowRowScope
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIconData
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlTypeStyles

/**
 * The Playlog empty state (playlogDS COMPONENT-SPECS "Empty"): a centred column with padding 48 24 and no border of its
 * own (place it in a [PlCard] or on the page). An optional 40 dp media tile (radius 4, surface-hover fill, 24 dp
 * ink-heading icon), a [title] (16/24 bold ink-heading), a [description] (14/20 muted, 4 dp below, at most 384 wide)
 * and centred [actions] 8 dp apart: the main one a primary `PlButton`, the other an outline one.
 *
 * Like the web `flex-1`, in a bounded area (give it `Modifier.fillMaxSize()`) it centres itself vertically; otherwise it
 * hugs its content.
 */
@Composable
fun PlEmpty(
    title: String,
    modifier: Modifier = Modifier,
    description: String? = null,
    icon: PlIconData? = null,
    actions: (@Composable FlowRowScope.() -> Unit)? = null,
) {
    val c = PlaylogTheme.colors
    Column(
        modifier.fillMaxWidth().padding(horizontal = PlSpacing.space5, vertical = PlSpacing.space7),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center,
    ) {
        if (icon != null) {
            Box(Modifier.size(40.dp).background(c.surfaceHover, RoundedCornerShape(PlRadius.md)), contentAlignment = Alignment.Center) {
                PlIcon(icon, contentDescription = null, size = 24.dp, tint = c.inkHeading)
            }
            Spacer(Modifier.height(PlSpacing.space4))
        }
        Column(Modifier.widthIn(max = 384.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            Text(title, style = PlTypeStyles.h3, color = c.inkHeading, textAlign = TextAlign.Center, modifier = Modifier.semantics { heading() })
            if (description != null) {
                Spacer(Modifier.height(PlSpacing.space1))
                Text(description, style = PlTypeStyles.bodySm, color = c.inkMuted, textAlign = TextAlign.Center)
            }
        }
        if (actions != null) {
            Spacer(Modifier.height(PlSpacing.space4))
            FlowRow(
                horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2, Alignment.CenterHorizontally),
                verticalArrangement = Arrangement.spacedBy(PlSpacing.space2),
                content = actions,
            )
        }
    }
}
