package com.playlog.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.material3.minimumInteractiveComponentSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.unit.Dp
import com.playlog.ui.foundation.PlInteraction
import com.playlog.ui.foundation.collectPlInteraction
import com.playlog.ui.foundation.plFastTween
import com.playlog.ui.foundation.plBorderBox
import com.playlog.ui.foundation.plFocusRing
import com.playlog.ui.icons.PlIcon
import com.playlog.ui.icons.PlIconData
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlColors
import com.playlog.ui.tokens.PlOpacity
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSize
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles

/**
 * Button variants, the same set as the web `Button` and the Flutter `PlButtonVariant`.
 * The web `default` is [Primary] (`default` is reserved in Kotlin too).
 */
enum class PlButtonVariant { Primary, Secondary, Outline, Ghost, Destructive, Link }

/** Mobile sizes: [Md] 48 dp (web `lg`), [Sm] 40 dp with a 48 dp touch target (web `default`). */
enum class PlButtonSize { Sm, Md }

/**
 * The Playlog button (playlogDS COMPONENT-SPECS "Button", docs/MOBILE-SPECS.md).
 *
 * Pressed (and hovered) switches to the web hover fill; no ripple. Disabled is 40% opacity.
 * The focus ring shows for keyboard and D-pad focus.
 */
@Composable
fun PlButton(
    label: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    variant: PlButtonVariant = PlButtonVariant.Primary,
    size: PlButtonSize = PlButtonSize.Md,
    enabled: Boolean = true,
    leadingIcon: PlIconData? = null,
    trailingIcon: PlIconData? = null,
    loading: Boolean = false,
) {
    val md = size == PlButtonSize.Md
    PlButtonFrame(onClick, modifier, variant, size, enabled, iconOnly = false, loading = loading) { state, foreground ->
        Row(
            horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2, Alignment.CenterHorizontally),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            if (leadingIcon != null) PlIcon(leadingIcon, contentDescription = null, tint = foreground)
            Text(
                text = label,
                style = if (md) PlTypeStyles.bodySemibold else PlTypeStyles.label,
                color = foreground,
                textAlign = TextAlign.Center,
                textDecoration = if (variant == PlButtonVariant.Link && state.active) TextDecoration.Underline else null,
            )
            if (trailingIcon != null) PlIcon(trailingIcon, contentDescription = null, tint = foreground)
        }
    }
}

/** A square icon-only button. [contentDescription] is required: it is the only name screen readers get. */
@Composable
fun PlIconButton(
    icon: PlIconData,
    contentDescription: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    variant: PlButtonVariant = PlButtonVariant.Primary,
    size: PlButtonSize = PlButtonSize.Md,
    enabled: Boolean = true,
    loading: Boolean = false,
) {
    PlButtonFrame(
        onClick,
        modifier.semantics { this.contentDescription = contentDescription },
        variant,
        size,
        enabled,
        iconOnly = true,
        loading = loading,
    ) { _, foreground ->
        PlIcon(icon, contentDescription = null, tint = foreground)
    }
}

@Composable
private fun PlButtonFrame(
    onClick: () -> Unit,
    modifier: Modifier,
    variant: PlButtonVariant,
    size: PlButtonSize,
    enabled: Boolean,
    iconOnly: Boolean,
    loading: Boolean,
    content: @Composable (PlInteraction, Color) -> Unit,
) {
    val c = PlaylogTheme.colors
    val interaction = remember { MutableInteractionSource() }
    // Busy, not disabled: presses are ignored but the button keeps full opacity and its colors.
    val pressable = enabled && !loading
    val state = interaction.collectPlInteraction(pressable)
    val colors = plButtonColors(variant, c, state.active)
    val fill by animateColorAsState(colors.fill, plFastTween(), label = "fill")
    val height: Dp = if (size == PlButtonSize.Md) PlSize.controlHeight else PlSize.controlHeightSm
    val padX: Dp = if (size == PlButtonSize.Md) PlSpacing.space5 else PlSpacing.space4
    val shape = RoundedCornerShape(PlRadius.md)

    Box(
        modifier = modifier
            .alpha(if (enabled) 1f else PlOpacity.disabled)
            // The clickable comes first (outermost) so the whole 48 dp target presses the button, is one
            // semantics node, and shows the pressed fill; the visual 40 dp box is laid out inside it.
            .clickable(
                interactionSource = interaction,
                indication = null,
                enabled = pressable,
                role = Role.Button,
                onClick = onClick,
            )
            .then(if (size == PlButtonSize.Sm) Modifier.minimumInteractiveComponentSize() else Modifier)
            .plFocusRing(state.focused, PlRadius.md, c.focusRing)
            .then(if (iconOnly) Modifier.size(height) else Modifier.defaultMinSize(minHeight = height))
            .background(fill, shape)
            // 1 dp edge on every variant (transparent when not visible), as on the web.
            .plBorderBox(PlStroke.borderWidth, colors.border, shape)
            .then(if (iconOnly) Modifier else Modifier.padding(horizontal = padX)),
        contentAlignment = Alignment.Center,
    ) {
        // While loading the content stays laid out (so the button keeps its size and the label is still read) but
        // is invisible, and the spinner sits over it.
        Box(Modifier.graphicsLayer { alpha = if (loading) 0f else 1f }, contentAlignment = Alignment.Center) {
            content(state, colors.foreground)
        }
        if (loading) PlSpinner(tint = colors.foreground, contentDescription = null)
    }
}

private data class PlButtonColors(val fill: Color, val foreground: Color, val border: Color)

/** Fill, text and edge per variant (playlogDS COMPONENT-SPECS "Button", hover = pressed on mobile). */
private fun plButtonColors(variant: PlButtonVariant, c: PlColors, active: Boolean) = when (variant) {
    PlButtonVariant.Primary -> PlButtonColors(if (active) c.primaryHover else c.primary, c.onPrimary, Color.Transparent)
    PlButtonVariant.Secondary -> PlButtonColors(if (active) c.surfaceSelected else c.surfaceHover, c.inkHeading, Color.Transparent)
    PlButtonVariant.Outline -> PlButtonColors(if (active) c.surfaceHover else c.surface, c.inkHeading, c.borderStrong)
    PlButtonVariant.Ghost -> PlButtonColors(if (active) c.surfaceHover else Color.Transparent, c.inkHeading, Color.Transparent)
    PlButtonVariant.Destructive -> PlButtonColors(if (active) c.destructiveHover else c.dangerStrong, c.onDanger, Color.Transparent)
    PlButtonVariant.Link -> PlButtonColors(Color.Transparent, c.link, Color.Transparent)
}
