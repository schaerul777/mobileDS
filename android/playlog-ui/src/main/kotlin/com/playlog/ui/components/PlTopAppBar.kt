package com.playlog.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles

/** Height of the bar below the status bar. */
val PlTopAppBarHeight = 56.dp

/**
 * The Playlog top app bar (mobile only, no web spec; values in docs/MOBILE-SPECS.md are proposed). 56 dp high below
 * the status bar, page-ground fill with a 1 dp border underneath, title 20/28 bold ink-heading (subheadline)
 * left-aligned, an optional [navigationIcon] (use [PlBackButton]) and ghost icon [actions] on the right. Use it as
 * `Scaffold(topBar = ...)`.
 *
 * Status bar icon colors are the app's job (`enableEdgeToEdge` with a light or dark `SystemBarStyle`), unlike Flutter,
 * where the bar sets them.
 */
@Composable
fun PlTopAppBar(
    title: String,
    modifier: Modifier = Modifier,
    navigationIcon: (@Composable () -> Unit)? = null,
    centerTitle: Boolean = false,
    actions: (@Composable RowScope.() -> Unit)? = null,
) {
    val c = PlaylogTheme.colors
    Column(
        modifier
            .fillMaxWidth()
            .background(c.bg)
            .drawBehind {
                val line = PlStroke.borderWidth.toPx()
                drawRect(c.border, Offset(0f, size.height - line), Size(size.width, line))
            }
            .windowInsetsPadding(WindowInsets.statusBars),
    ) {
        Row(
            Modifier
                .fillMaxWidth()
                .height(PlTopAppBarHeight)
                // 4 dp from the edges: 48 dp icon buttons then sit 16 dp from the screen edge visually.
                .padding(horizontal = PlSpacing.space1, vertical = 0.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            navigationIcon?.invoke()
            Text(
                title,
                modifier = Modifier
                    .weight(1f)
                    .padding(start = if (navigationIcon == null && !centerTitle) PlSpacing.space3 else PlSpacing.space1)
                    .semantics { heading() },
                style = PlTypeStyles.subheadline,
                color = c.inkHeading,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                textAlign = if (centerTitle) TextAlign.Center else TextAlign.Start,
            )
            if (actions != null) Row(verticalAlignment = Alignment.CenterVertically, content = actions)
        }
        Box(Modifier.height(PlStroke.borderWidth))
    }
}

/** The back button for [PlTopAppBar.navigationIcon]: ghost icon button with a left chevron, named "Back". */
@Composable
fun PlBackButton(onClick: () -> Unit, modifier: Modifier = Modifier) {
    PlIconButton(
        icon = PlIcons.ChevronLeft,
        contentDescription = "Back",
        onClick = onClick,
        modifier = modifier,
        variant = PlButtonVariant.Ghost,
    )
}
