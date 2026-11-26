package com.playlog.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.material3.Text
import androidx.compose.ui.Modifier
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.unit.dp
import com.github.takahirom.roborazzi.captureRoboImage
import com.playlog.ui.components.PlAlert
import com.playlog.ui.components.PlAlertVariant
import com.playlog.ui.components.PlBadge
import com.playlog.ui.components.PlBadgeVariant
import com.playlog.ui.components.PlButton
import com.playlog.ui.components.PlCard
import com.playlog.ui.components.PlTab
import com.playlog.ui.components.PlTabs
import com.playlog.ui.components.PlTabsVariant
import com.playlog.ui.components.PlButtonSize
import com.playlog.ui.components.PlButtonVariant
import com.playlog.ui.components.PlCheckbox
import com.playlog.ui.components.PlIconButton
import com.playlog.ui.components.PlSwitch
import com.playlog.ui.components.PlTextField
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlSpacing
import com.playlog.ui.tokens.PlTypeStyles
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

    @Test fun batch2Light() = capture(dark = false, name = "batch2_light") { Batch2() }

    @Test fun batch2Dark() = capture(dark = true, name = "batch2_dark") { Batch2() }

    private fun capture(dark: Boolean, name: String, content: @Composable () -> Unit = { Batch1() }) {
        compose.setContent { PlaylogTheme(darkTheme = dark) { content() } }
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

@Composable
private fun Batch2() {
    val c = PlaylogTheme.colors
    var tab by remember { mutableIntStateOf(0) }
    Column(
        Modifier.background(c.bg).padding(PlSpacing.space4).width(379.dp),
        verticalArrangement = Arrangement.spacedBy(PlSpacing.space3),
    ) {
        FlowRow(horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2), verticalArrangement = Arrangement.spacedBy(PlSpacing.space2)) {
            PlBadgeVariant.entries.forEach { PlBadge(it.name.lowercase(), variant = it) }
        }
        FlowRow(horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2)) {
            PlBadge("Live", variant = PlBadgeVariant.Success, dot = true)
            PlBadge("Paused", variant = PlBadgeVariant.Warning, dot = true)
            PlBadge("Scheduled", variant = PlBadgeVariant.Info, icon = PlIcons.Calendar)
        }
        PlTabs(listOf(PlTab("Overview", count = 4), PlTab("Campaigns", count = 12), PlTab("Screens"), PlTab("Archived", enabled = false)), tab, { tab = it })
        PlTabs(listOf(PlTab("Day"), PlTab("Week"), PlTab("Month")), 1, {}, variant = PlTabsVariant.Segmented)
        PlCard(
            title = "Impressions",
            description = "Last 7 days",
            actions = { PlIconButton(PlIcons.More, "More options", onClick = {}, variant = PlButtonVariant.Ghost, size = PlButtonSize.Sm) },
            footer = { PlBadge("+12%", variant = PlBadgeVariant.Success, icon = PlIcons.TrendUp) },
        ) { Text("1.24M", style = PlTypeStyles.kpi, color = c.inkHeading) }
        PlAlert(title = "Neutral alert", description = "Your weekly report is ready.", icon = PlIcons.Info)
        PlAlert(title = "Success", description = "Campaign published.", icon = PlIcons.Check, variant = PlAlertVariant.Success)
        PlAlert(title = "Warning", description = "A screen went offline.", icon = PlIcons.Warning, variant = PlAlertVariant.Warning)
        PlAlert(
            title = "Error",
            description = "Upload failed.",
            icon = PlIcons.AlertCircle,
            variant = PlAlertVariant.Destructive,
            action = { PlIconButton(PlIcons.Close, "Dismiss", onClick = {}, variant = PlButtonVariant.Ghost, size = PlButtonSize.Sm) },
        )
    }
}
