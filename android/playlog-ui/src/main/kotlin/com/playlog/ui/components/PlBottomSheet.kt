package com.playlog.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.SheetState
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.PlOverlayActions
import com.playlog.ui.foundation.PlOverlayCloseButton
import com.playlog.ui.foundation.PlOverlayHeader
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSpacing
import kotlinx.coroutines.launch

/**
 * Closes the enclosing [PlBottomSheet] the way its close button does: the sheet slides away, then `onDismissRequest`
 * is called. Read it inside the sheet's content (for a list of choices that should close on pick).
 */
val LocalPlBottomSheetClose = staticCompositionLocalOf<() -> Unit> { {} }

/**
 * The Playlog bottom sheet (playlogDS COMPONENT-SPECS "Drawer"): full width, radius 8 on the top corners, popover
 * fill, scrim without blur. A 40x4 handle (decorative), optional close button, header (padding 24 24 0), a scrolling
 * body (padding 0 24, or [bodyPadding]; a calendar uses 8 dp sides) under a fixed header and footer, and footer buttons stacked full width with the main action on
 * top; 16 dp between the three. At most the screen height minus 48 dp. Swipe down, the back button or a tap on the
 * scrim call [onDismissRequest]; the sheet slides away first.
 *
 * Built on Material's modal bottom sheet, so it keeps its focus handling, drag physics and accessibility actions.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PlBottomSheet(
    onDismissRequest: () -> Unit,
    modifier: Modifier = Modifier,
    title: String? = null,
    description: String? = null,
    actions: List<@Composable (Modifier) -> Unit> = emptyList(),
    showHandle: Boolean = true,
    showCloseButton: Boolean = true,
    bodyPadding: PaddingValues = PaddingValues(horizontal = PlSpacing.space5),
    content: (@Composable ColumnScope.() -> Unit)? = null,
) {
    val c = PlaylogTheme.colors
    val sheetState: SheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val scope = rememberCoroutineScope()
    val screenHeight = LocalConfiguration.current.screenHeightDp.dp
    val side = PlSpacing.space5

    // Slide away, then report: closing from a button should look like the swipe.
    val close: () -> Unit = {
        scope.launch { sheetState.hide() }.invokeOnCompletion { if (!sheetState.isVisible) onDismissRequest() }
    }

    ModalBottomSheet(
        onDismissRequest = onDismissRequest,
        modifier = modifier,
        sheetState = sheetState,
        shape = RoundedCornerShape(topStart = PlRadius.lg, topEnd = PlRadius.lg),
        containerColor = c.surfaceRaised,
        contentColor = c.ink,
        tonalElevation = 0.dp,
        scrimColor = c.scrim,
        contentWindowInsets = { WindowInsets(0) },
        dragHandle = if (showHandle) {
            {
                // 40x4, radius 2, input color, 8 from the top. Decorative: no semantics.
                Box(
                    Modifier
                        .padding(top = PlSpacing.space2)
                        .size(40.dp, 4.dp)
                        .background(c.borderStrong, RoundedCornerShape(PlRadius.sm)),
                )
            }
        } else {
            null
        },
    ) {
        CompositionLocalProvider(LocalPlBottomSheetClose provides close) {
        Box(Modifier.heightIn(max = screenHeight - PlSpacing.space7)) {
            Column(
                Modifier
                    .windowInsetsPadding(WindowInsets.navigationBars)
                    .padding(top = if (showHandle) PlSpacing.space3 else PlSpacing.space5, bottom = side),
                verticalArrangement = Arrangement.spacedBy(PlSpacing.space4),
            ) {
                if (title != null || description != null) {
                    PlOverlayHeader(title, description, reserveCloseButton = showCloseButton, modifier = Modifier.padding(horizontal = side))
                }
                if (content != null) {
                    Column(
                        Modifier.weight(1f, fill = false).verticalScroll(rememberScrollState()).padding(bodyPadding),
                        content = content,
                    )
                }
                if (actions.isNotEmpty()) {
                    PlOverlayActions(actions, alwaysStack = true, modifier = Modifier.padding(horizontal = side))
                }
            }
            if (showCloseButton) {
                PlOverlayCloseButton(
                    onClick = close,
                    // 16 dp from the sheet's top edge: with the handle area (12 dp) above this box that is 4 dp.
                    modifier = Modifier.align(Alignment.TopEnd).padding(top = if (showHandle) 0.dp else 12.dp, end = 12.dp),
                )
            }
        }
        }
    }
}
