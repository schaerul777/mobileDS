package com.playlog.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsFocusedAsState
import androidx.compose.foundation.interaction.collectIsHoveredAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.error
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.unit.dp
import com.playlog.ui.foundation.plFastTween
import com.playlog.ui.foundation.plBorderBox
import com.playlog.ui.foundation.plFocusRing
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlOpacity
import com.playlog.ui.tokens.PlRadius
import com.playlog.ui.tokens.PlSize
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles

/** Text field sizes: [Md] 48 dp (mobile default), [Sm] 40 dp (the web default). */
enum class PlTextFieldSize { Sm, Md }

/**
 * The Playlog text field (web `Input` inside a `Field`): optional label above, the field, and a
 * hint or error below. The error replaces the hint and turns the edge danger-text; the fill stays
 * card. The focus ring shows on any focus, as browsers do for inputs (docs/MOBILE-SPECS.md). [multiline] makes it a
 * textarea: at least 80 dp high, text at the top, growing with its content (overrides [singleLine] and [maxLines]).
 * Label, value and hint or error are one node for screen readers.
 */
// BasicTextField(value, onValueChange) and VisualTransformation are deprecated in favour of the state-based
// BasicTextField(TextFieldState). The value-based API is what apps already use with PlTextField, so we keep it
// for now; migrating means changing PlTextField's public API (docs/MOBILE-SPECS.md, "Open questions").
@Suppress("DEPRECATION")
@Composable
fun PlTextField(
    value: String,
    onValueChange: (String) -> Unit,
    modifier: Modifier = Modifier,
    label: String? = null,
    placeholder: String? = null,
    hint: String? = null,
    errorText: String? = null,
    enabled: Boolean = true,
    readOnly: Boolean = false,
    singleLine: Boolean = true,
    maxLines: Int = if (singleLine) 1 else Int.MAX_VALUE,
    minLines: Int = 1,
    multiline: Boolean = false,
    size: PlTextFieldSize = PlTextFieldSize.Md,
    keyboardOptions: KeyboardOptions = KeyboardOptions.Default,
    keyboardActions: KeyboardActions = KeyboardActions.Default,
    visualTransformation: VisualTransformation = VisualTransformation.None,
) {
    val c = PlaylogTheme.colors
    val interaction = remember { MutableInteractionSource() }
    val focused by interaction.collectIsFocusedAsState()
    val hovered by interaction.collectIsHoveredAsState()
    val hasError = errorText != null
    val edgeTarget = when {
        hasError -> c.dangerText
        hovered && enabled -> c.ink
        else -> c.borderStrong
    }
    val edge by animateColorAsState(edgeTarget, plFastTween(), label = "edge")
    val shape = RoundedCornerShape(PlRadius.md)
    // A textarea: at least 80 dp high, text at the top, grows with its content, the keyboard offers a new-line key.
    val height = when {
        multiline -> 80.dp
        size == PlTextFieldSize.Md -> PlSize.controlHeight
        else -> PlSize.controlHeightSm
    }
    val below = errorText ?: hint

    Column(
        modifier = modifier.alpha(if (enabled) 1f else PlOpacity.disabled),
        verticalArrangement = Arrangement.spacedBy(PlSpacing.fieldGap),
    ) {
        // The label is read as the field's name (below), not as a separate item.
        if (label != null) Text(label, style = PlTypeStyles.label, color = c.ink, modifier = Modifier.clearAndSetSemantics {})
        BasicTextField(
            value = value,
            onValueChange = onValueChange,
            enabled = enabled,
            readOnly = readOnly,
            singleLine = singleLine && !multiline,
            maxLines = if (multiline) Int.MAX_VALUE else maxLines,
            minLines = minLines,
            textStyle = PlTypeStyles.bodySm.copy(color = c.ink),
            cursorBrush = SolidColor(c.primary),
            keyboardOptions = keyboardOptions,
            keyboardActions = keyboardActions,
            visualTransformation = visualTransformation,
            interactionSource = interaction,
            // Label, error and hint belong to the field's own semantics node, which keeps its edit role,
            // its text and its focus action (merging the whole column would lose them).
            modifier = Modifier
                .fillMaxWidth()
                .semantics {
                    if (label != null) contentDescription = label
                    if (errorText != null) error(errorText) else if (hint != null) stateDescription = hint
                },
            decorationBox = { inner ->
                Box(
                    modifier = Modifier
                        .plFocusRing(focused && enabled, PlRadius.md, c.focusRing)
                        .fillMaxWidth()
                        .defaultMinSize(minHeight = height)
                        // The fill stays card (surface) in the error state too.
                        .background(c.surface, shape)
                        .plBorderBox(PlStroke.borderWidth, edge, shape)
                        .padding(horizontal = PlSpacing.space3, vertical = PlSpacing.space2),
                    contentAlignment = if (multiline) Alignment.TopStart else Alignment.CenterStart,
                ) {
                    if (value.isEmpty() && placeholder != null) {
                        Text(placeholder, style = PlTypeStyles.bodySm, color = c.inkMuted)
                    }
                    inner()
                }
            },
        )
        if (below != null) {
            Text(
                below,
                style = PlTypeStyles.caption,
                color = if (hasError) c.dangerText else c.inkMuted,
                modifier = Modifier.clearAndSetSemantics {},
            )
        }
    }
}
