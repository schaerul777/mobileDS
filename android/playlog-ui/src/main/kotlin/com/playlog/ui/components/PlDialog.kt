package com.playlog.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.ProvideTextStyle
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.SideEffect
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.paneTitle
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.compose.ui.window.DialogWindowProvider
import com.playlog.ui.foundation.PlOverlayActions
import com.playlog.ui.foundation.PlOverlayCloseButton
import com.playlog.ui.foundation.PlOverlayHeader
import com.playlog.ui.foundation.PlStackActionsBelow
import com.playlog.ui.foundation.plOverlayShadow
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIconData
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSpacing

/** Test tag of the dialog's scrim, so tests can tap outside the panel. */
const val PlScrimTag = "pl-scrim"

/**
 * The Playlog dialog (playlogDS COMPONENT-SPECS "Dialog"): centred, full width minus 16 dp gutters up to [maxWidth],
 * radius 8, padding 24, 16 between header, body and footer, popover fill with the overlay shadow, over a scrim
 * without blur. It fades in; there is no zoom.
 *
 * [actions] are the footer buttons, main action last; each gets the modifier it must apply. On phones they stack
 * full width with the main action on top. The back button and (when [dismissOnScrimClick]) a tap on the scrim call
 * [onDismissRequest], and so does the close button. The window's own dim is switched off: the scrim is ours.
 */
@Composable
fun PlDialog(
    onDismissRequest: () -> Unit,
    modifier: Modifier = Modifier,
    title: String? = null,
    description: String? = null,
    actions: List<@Composable (Modifier) -> Unit> = emptyList(),
    showCloseButton: Boolean = true,
    maxWidth: Dp = 512.dp,
    equalColumnActions: Boolean = false,
    dismissOnScrimClick: Boolean = true,
    media: (@Composable () -> Unit)? = null,
    content: (@Composable ColumnScope.() -> Unit)? = null,
) {
    val c = PlaylogTheme.colors
    val shape = RoundedCornerShape(PlRadius.lg)

    Dialog(
        onDismissRequest = onDismissRequest,
        properties = DialogProperties(
            usePlatformDefaultWidth = false,
            decorFitsSystemWindows = false,
            // Taps outside the panel are handled by our scrim, which also has a test tag.
            dismissOnClickOutside = false,
        ),
    ) {
        // The window dims by default; we draw the Playlog scrim instead.
        val window = (LocalView.current.parent as? DialogWindowProvider)?.window
        SideEffect { window?.setDimAmount(0f) }

        Box(
            Modifier
                .fillMaxSize()
                .testTag(PlScrimTag)
                .background(c.scrim)
                .pointerInput(dismissOnScrimClick) {
                    if (dismissOnScrimClick) detectTapGestures { onDismissRequest() }
                }
                .windowInsetsPadding(WindowInsets.safeDrawing)
                .imePadding()
                .padding(PlSpacing.space4),
            contentAlignment = Alignment.Center,
        ) {
            CompositionLocalProvider(LocalContentColor provides c.ink) {
                ProvideTextStyle(com.playlog.ui.tokens.PlTypeStyles.bodySm) {
                    Box(
                        modifier
                            .widthIn(max = maxWidth)
                            .fillMaxWidth()
                            .plOverlayShadow(shape)
                            .clip(shape)
                            .background(c.surfaceRaised, shape)
                            // Taps on the panel do not reach the scrim.
                            .pointerInput(Unit) { detectTapGestures { } }
                            .semantics { if (title != null) paneTitle = title },
                    ) {
                        Column(
                            Modifier.padding(PlSpacing.space5),
                            verticalArrangement = androidx.compose.foundation.layout.Arrangement.spacedBy(PlSpacing.space4),
                        ) {
                            media?.invoke()
                            if (title != null || description != null) {
                                PlOverlayHeader(title, description, reserveCloseButton = showCloseButton)
                            }
                            if (content != null) {
                                Column(Modifier.weight(1f, fill = false).verticalScroll(rememberScrollState()), content = content)
                            }
                            if (actions.isNotEmpty()) {
                                PlOverlayActions(actions, equalColumns = equalColumnActions)
                            }
                        }
                        if (showCloseButton) {
                            // 16 dp from the top and right edges of the 40 dp button (it keeps a 48 dp touch target).
                            PlOverlayCloseButton(
                                onClick = onDismissRequest,
                                modifier = Modifier.align(Alignment.TopEnd).padding(top = 12.dp, end = 12.dp),
                            )
                        }
                    }
                }
            }
        }
    }
}

/**
 * An alert dialog (playlogDS COMPONENT-SPECS "Alert Dialog"): asks to confirm an action. Max width 448, no close
 * button, a tap on the scrim does not dismiss it; the back button calls [onDismissRequest] (cancel). Cancel is an
 * outline button; the action is primary, or destructive when [destructive]. On phones the two buttons share the row
 * in equal columns.
 */
@Composable
fun PlAlertDialog(
    onDismissRequest: () -> Unit,
    title: String,
    actionLabel: String,
    onAction: () -> Unit,
    modifier: Modifier = Modifier,
    description: String? = null,
    cancelLabel: String = "Cancel",
    destructive: Boolean = false,
    icon: PlIconData? = null,
) {
    val c = PlaylogTheme.colors
    val narrow = LocalConfiguration.current.screenWidthDp.dp < PlStackActionsBelow
    PlDialog(
        onDismissRequest = onDismissRequest,
        modifier = modifier,
        title = title,
        description = description,
        maxWidth = 448.dp,
        showCloseButton = false,
        equalColumnActions = narrow,
        dismissOnScrimClick = false,
        media = icon?.let {
            {
                // 32 dp tile, radius 4, surface-hover fill, 20 dp ink-heading icon.
                Box(
                    Modifier.size(32.dp).background(c.surfaceHover, RoundedCornerShape(PlRadius.md)),
                    contentAlignment = Alignment.Center,
                ) { PlIcon(it, contentDescription = null, tint = c.inkHeading) }
            }
        },
        actions = listOf(
            { m -> PlButton(cancelLabel, onClick = onDismissRequest, modifier = m, variant = PlButtonVariant.Outline) },
            { m ->
                PlButton(
                    actionLabel,
                    onClick = onAction,
                    modifier = m,
                    variant = if (destructive) PlButtonVariant.Destructive else PlButtonVariant.Primary,
                )
            },
        ),
    )
}
