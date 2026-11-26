package com.playlog.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.unit.dp
import com.github.takahirom.roborazzi.captureRoboImage
import com.playlog.ui.components.PlButton
import com.playlog.ui.components.PlButtonSize
import com.playlog.ui.components.PlButtonVariant
import com.playlog.ui.components.PlCheckbox
import com.playlog.ui.components.PlIconButton
import com.playlog.ui.components.PlSwitch
import com.playlog.ui.components.PlTextField
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlSpacing
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** Screenshots of batch 1 in light and dark, written to build/outputs/roborazzi for review. */
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "w411dp-h914dp-xxhdpi")
class ScreenshotTest {
    @get:Rule val compose = createComposeRule()

    @Test fun batch1Light() = capture(dark = false, name = "batch1_light")

    @Test fun batch1Dark() = capture(dark = true, name = "batch1_dark")

    private fun capture(dark: Boolean, name: String) {
        compose.setContent { PlaylogTheme(darkTheme = dark) { Batch1() } }
        compose.onRoot().captureRoboImage("build/outputs/roborazzi/$name.png")
    }
}

@Composable
private fun Batch1() {
    val c = PlaylogTheme.colors
    Column(
        Modifier.background(c.bg).padding(PlSpacing.space4).width(379.dp),
        verticalArrangement = Arrangement.spacedBy(PlSpacing.space3),
    ) {
        FlowRow(horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2)) {
            PlButtonVariant.entries.forEach { PlButton(it.name.lowercase(), onClick = {}, variant = it, size = PlButtonSize.Sm) }
            PlIconButton(PlIcons.Plus, "Add", onClick = {}, size = PlButtonSize.Sm)
        }
        PlButton("Download report", onClick = {}, leadingIcon = PlIcons.Download)
        PlButton("Disabled", onClick = {}, enabled = false, variant = PlButtonVariant.Outline)
        PlTextField(value = "", onValueChange = {}, label = "Campaign name", placeholder = "Summer launch", hint = "Shown on reports.")
        PlTextField(value = "name@", onValueChange = {}, label = "Email", errorText = "Enter a valid email.")
        PlCheckbox(checked = true, onCheckedChange = {}, label = "Share with my team", description = "Everyone in Playlog Analytics can see it.")
        PlCheckbox(checked = false, onCheckedChange = {}, label = "Accept the terms", invalid = true)
        PlSwitch(checked = true, onCheckedChange = {}, label = "Notifications")
        PlSwitch(checked = false, onCheckedChange = {}, label = "Weekly summary")
    }
}
