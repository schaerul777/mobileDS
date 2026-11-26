package com.playlog.catalog

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import kotlinx.coroutines.launch
import androidx.compose.ui.Alignment
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.material3.SnackbarHostState
import androidx.compose.foundation.layout.Box
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import com.playlog.ui.components.PlAlert
import com.playlog.ui.components.PlAlertVariant
import com.playlog.ui.components.PlBadge
import com.playlog.ui.components.PlBadgeVariant
import com.playlog.ui.components.PlButton
import com.playlog.ui.components.showPlSnackbar
import com.playlog.ui.components.PlSnackbarStatus
import com.playlog.ui.components.PlSnackbarHost
import com.playlog.ui.components.PlListItem
import com.playlog.ui.components.PlListGroup
import com.playlog.ui.components.PlListDivider
import com.playlog.ui.components.PlDialog
import com.playlog.ui.components.PlBottomSheet
import com.playlog.ui.components.PlAlertDialog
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

/** The Compose catalog: every Playlog component, with a light/dark switch. */
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            var dark by remember { mutableStateOf(false) }
            PlaylogTheme(darkTheme = dark) { Catalog(dark = dark, onDarkChange = { dark = it }) }
        }
    }
}

@Composable
private fun Catalog(dark: Boolean, onDarkChange: (Boolean) -> Unit) {
    val c = PlaylogTheme.colors
    var name by remember { mutableStateOf("") }
    var agreed by remember { mutableStateOf(false) }
    var notify by remember { mutableStateOf(true) }
    var tab by remember { mutableIntStateOf(0) }
    var showDialog by remember { mutableStateOf(false) }
    var showAlert by remember { mutableStateOf(false) }
    var showSheet by remember { mutableStateOf(false) }
    val snackbar = remember { SnackbarHostState() }
    val scope = rememberCoroutineScope()

    Box(Modifier.fillMaxSize().background(c.bg)) {
    Column(
        Modifier
            .fillMaxSize()
            .background(c.bg)
            .safeDrawingPadding()
            .verticalScroll(rememberScrollState())
            .padding(PlSpacing.space4),
        verticalArrangement = Arrangement.spacedBy(PlSpacing.space4),
    ) {
        Text("Playlog components", style = PlTypeStyles.h2, color = c.inkHeading)
        PlSwitch(checked = dark, onCheckedChange = onDarkChange, label = "Dark theme")

        Text("BUTTON", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        FlowRow(
            horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2),
            verticalArrangement = Arrangement.spacedBy(PlSpacing.space2),
        ) {
            PlButtonVariant.entries.forEach { PlButton(it.name.lowercase(), onClick = {}, variant = it) }
            PlIconButton(PlIcons.Plus, "Add", onClick = {})
            PlIconButton(PlIcons.More, "More", onClick = {}, variant = PlButtonVariant.Outline, size = PlButtonSize.Sm)
        }

        Text("TEXT FIELD", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlTextField(
            value = name,
            onValueChange = { name = it },
            label = "Campaign name",
            placeholder = "Summer launch",
            hint = "Shown on reports.",
            errorText = if (name.length in 1..2) "Use at least 3 characters." else null,
        )

        Text("BADGE", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        FlowRow(
            horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2),
            verticalArrangement = Arrangement.spacedBy(PlSpacing.space2),
        ) {
            PlBadgeVariant.entries.forEach { PlBadge(it.name.lowercase(), variant = it) }
            PlBadge("Live", variant = PlBadgeVariant.Success, dot = true)
            PlBadge("Scheduled", variant = PlBadgeVariant.Info, icon = PlIcons.Calendar)
        }

        Text("TABS", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlTabs(
            listOf(PlTab("Overview", count = 4), PlTab("Campaigns", count = 12), PlTab("Screens"), PlTab("Archived", enabled = false)),
            selectedIndex = tab,
            onSelectedIndexChange = { tab = it },
        )
        PlTabs(listOf(PlTab("Day"), PlTab("Week"), PlTab("Month")), selectedIndex = 1, onSelectedIndexChange = {}, variant = PlTabsVariant.Segmented)

        Text("CARD", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlCard(
            title = "Impressions",
            description = "Last 7 days",
            actions = { PlIconButton(PlIcons.More, "More options", onClick = {}, variant = PlButtonVariant.Ghost, size = PlButtonSize.Sm) },
            footer = { PlBadge("+12%", variant = PlBadgeVariant.Success, icon = PlIcons.TrendUp) },
        ) { Text("1.24M", style = PlTypeStyles.kpi, color = c.inkHeading) }

        Text("ALERT", style = PlTypeStyles.eyebrow, color = c.inkMuted)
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

        Text("LIST ITEMS", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlListGroup(separated = true) {
            PlListItem("Sudirman Billboard", description = "Roadside · Jakarta", icon = PlIcons.MonitorPlay, showChevron = true, onClick = {}, selected = true,
                trailing = { PlBadge("Live", variant = PlBadgeVariant.Success, dot = true) })
            PlListDivider()
            PlListItem("Blok M Station", description = "Transit · Jakarta", icon = PlIcons.MonitorPlay, showChevron = true, onClick = {},
                trailing = { PlBadge("Offline", variant = PlBadgeVariant.Destructive, dot = true) })
        }

        Text("OVERLAYS", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        FlowRow(
            horizontalArrangement = Arrangement.spacedBy(PlSpacing.space2),
            verticalArrangement = Arrangement.spacedBy(PlSpacing.space2),
        ) {
            PlButton("Dialog", onClick = { showDialog = true }, variant = PlButtonVariant.Outline)
            PlButton("Alert dialog", onClick = { showAlert = true }, variant = PlButtonVariant.Destructive)
            PlButton("Bottom sheet", onClick = { showSheet = true }, variant = PlButtonVariant.Outline)
            PlButton("Snackbar", onClick = { scope.launch { snackbar.showPlSnackbar("Report saved", "Jakarta Roadside", PlSnackbarStatus.Success, actionLabel = "Undo") } }, variant = PlButtonVariant.Secondary)
        }
        if (showDialog) {
            PlDialog(
                onDismissRequest = { showDialog = false },
                title = "Rename report",
                description = "The new name shows on the dashboard and in exports.",
                actions = listOf(
                    { m -> PlButton("Cancel", onClick = { showDialog = false }, modifier = m, variant = PlButtonVariant.Outline) },
                    { m -> PlButton("Save", onClick = { showDialog = false }, modifier = m) },
                ),
            ) { PlTextField(value = name, onValueChange = { name = it }, label = "Report name", placeholder = "Weekly reach") }
        }
        if (showAlert) {
            PlAlertDialog(
                onDismissRequest = { showAlert = false },
                title = "Delete campaign?",
                description = "This removes the campaign from 42 screens. You cannot undo this.",
                actionLabel = "Delete",
                onAction = { showAlert = false },
                destructive = true,
                icon = PlIcons.Trash,
            )
        }
        if (showSheet) {
            PlBottomSheet(
                onDismissRequest = { showSheet = false },
                title = "Filter screens",
                description = "Choose which screens the dashboard shows.",
                actions = listOf(
                    { m -> PlButton("Reset", onClick = { showSheet = false }, modifier = m, variant = PlButtonVariant.Outline) },
                    { m -> PlButton("Apply", onClick = { showSheet = false }, modifier = m) },
                ),
            ) {
                PlCheckbox(checked = agreed, onCheckedChange = { agreed = it }, label = "Roadside")
                PlSwitch(checked = notify, onCheckedChange = { notify = it }, label = "Online screens only")
            }
        }

        Text("CHECKBOX AND SWITCH", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlCheckbox(checked = agreed, onCheckedChange = { agreed = it }, label = "I agree to the terms")
        PlSwitch(checked = notify, onCheckedChange = { notify = it }, label = "Notifications", description = "When a screen goes offline")
    }
    PlSnackbarHost(snackbar, Modifier.align(Alignment.BottomCenter).safeDrawingPadding())
    }
}
