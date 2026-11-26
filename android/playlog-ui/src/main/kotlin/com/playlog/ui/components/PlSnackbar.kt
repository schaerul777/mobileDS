package com.playlog.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.SnackbarData
import androidx.compose.material3.SnackbarDuration
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.SnackbarResult
import androidx.compose.material3.SnackbarVisuals
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalAccessibilityManager
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.plOverlayShadow
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlTypeStyles
import kotlinx.coroutines.delay

/**
 * Snackbar status, shown as an icon in the matching *-text color plus the words of the title (playlogDS
 * COMPONENT-SPECS "Toast"). [Error] uses the danger colors. [Loading] shows a spinner and stays until you dismiss it
 * (`hostState.currentSnackbarData?.dismiss()`), then show the result in a new snackbar.
 */
enum class PlSnackbarStatus { None, Success, Info, Warning, Error, Loading }

/** How long a snackbar stays, as the web toast. */
const val PlSnackbarMillis = 6000L

/** Width from which the snackbar stops spanning the screen and keeps the web toast width (tablets). */
private val FixedWidthFrom = 600.dp

/** What [showPlSnackbar] puts in the host. */
data class PlSnackbarVisuals(
    val title: String,
    val description: String? = null,
    val status: PlSnackbarStatus = PlSnackbarStatus.None,
    val showCloseButton: Boolean = false,
    override val actionLabel: String? = null,
    override val withDismissAction: Boolean = showCloseButton,
    override val duration: SnackbarDuration = SnackbarDuration.Long,
) : SnackbarVisuals {
    override val message: String get() = title
}

/**
 * Shows a Playlog snackbar: queued by the host state, announced to screen readers, gone after 6 s (more when a screen
 * reader or other accessibility service asks for longer). Returns when it is dismissed or its action was used.
 */
suspend fun SnackbarHostState.showPlSnackbar(
    title: String,
    description: String? = null,
    status: PlSnackbarStatus = PlSnackbarStatus.None,
    actionLabel: String? = null,
    showCloseButton: Boolean = false,
): SnackbarResult = showSnackbar(
    PlSnackbarVisuals(
        title, description, status, showCloseButton, actionLabel,
        // A loading snackbar stays until it is dismissed.
        duration = if (status == PlSnackbarStatus.Loading) SnackbarDuration.Indefinite else SnackbarDuration.Long,
    ),
)

/**
 * Put this where snackbars appear, usually `Scaffold(snackbarHost = { PlSnackbarHost(state) })`. On phones the
 * snackbar spans the width with 16 dp gutters; from 600 dp wide it keeps the 360 dp toast width.
 */
@Composable
fun PlSnackbarHost(hostState: SnackbarHostState, modifier: Modifier = Modifier) {
    val wide = LocalConfiguration.current.screenWidthDp.dp >= FixedWidthFrom
    SnackbarHost(hostState, modifier) { data ->
        val visuals = data.visuals as? PlSnackbarVisuals
        // Our own timer: 6 s, stretched for accessibility services. The host's own timer is longer.
        val accessibility = LocalAccessibilityManager.current
        LaunchedEffect(data) {
            if (visuals?.status == PlSnackbarStatus.Loading) return@LaunchedEffect
            val millis = accessibility?.calculateRecommendedTimeoutMillis(
                PlSnackbarMillis,
                containsIcons = visuals?.status != PlSnackbarStatus.None,
                containsText = true,
                containsControls = data.visuals.actionLabel != null || data.visuals.withDismissAction,
            ) ?: PlSnackbarMillis
            delay(millis)
            data.dismiss()
        }
        Row(
            Modifier
                .padding(horizontal = if (wide) 0.dp else PlSpacing.space4, vertical = PlSpacing.space4)
                .then(if (wide) Modifier.width(360.dp) else Modifier.fillMaxWidth()),
        ) {
            PlSnackbar(data)
        }
    }
}

/** The Playlog snackbar panel: popover fill, overlay shadow, radius 4, padding 12 16, gap 12; title 14/20 bold,
 * description 14/20 muted; optional `sm` action button and close button. */
@Composable
fun PlSnackbar(data: SnackbarData, modifier: Modifier = Modifier) {
    val c = PlaylogTheme.colors
    val visuals = data.visuals as? PlSnackbarVisuals
    val title = visuals?.title ?: data.visuals.message
    val status = visuals?.status ?: PlSnackbarStatus.None
    val (icon, ink) = when (status) {
        PlSnackbarStatus.None -> null to c.ink
        PlSnackbarStatus.Success -> PlIcons.Check to c.successText
        PlSnackbarStatus.Info -> PlIcons.Info to c.infoText
        PlSnackbarStatus.Warning -> PlIcons.Warning to c.warningText
        PlSnackbarStatus.Error -> PlIcons.AlertCircle to c.dangerText
        PlSnackbarStatus.Loading -> null to c.ink
    }
    val shape = RoundedCornerShape(PlRadius.md)

    Row(
        modifier
            .plOverlayShadow(shape)
            .background(c.surfaceRaised, shape)
            .padding(horizontal = PlSpacing.space4, vertical = PlSpacing.space3),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(PlSpacing.space3),
    ) {
        if (icon != null) PlIcon(icon, contentDescription = null, tint = ink)
        if (status == PlSnackbarStatus.Loading) PlSpinner(tint = c.ink, contentDescription = null)
        Column(Modifier.weight(1f).semantics { liveRegion = LiveRegionMode.Polite }) {
            Text(title, style = PlTypeStyles.bodySmBold, color = c.ink)
            visuals?.description?.let { Text(it, style = PlTypeStyles.bodySm, color = c.inkMuted) }
        }
        data.visuals.actionLabel?.let { label ->
            PlButton(label, onClick = { data.performAction() }, size = PlButtonSize.Sm)
        }
        if (data.visuals.withDismissAction) {
            com.playlog.ui.foundation.PlOverlayCloseButton(onClick = { data.dismiss() })
        }
    }
}
