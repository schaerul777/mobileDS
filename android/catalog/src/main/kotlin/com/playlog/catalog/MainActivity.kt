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
import androidx.compose.foundation.layout.Row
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
import androidx.compose.ui.unit.dp
import com.playlog.ui.components.PlAlert
import com.playlog.ui.components.PlAlertVariant
import com.playlog.ui.components.PlBadge
import com.playlog.ui.components.PlBadgeVariant
import com.playlog.ui.components.PlButton
import com.playlog.ui.components.PlTrend
import com.playlog.ui.components.PlStatCard
import com.playlog.ui.components.PlSkeletonGroup
import com.playlog.ui.components.PlSkeletonCircle
import com.playlog.ui.components.PlSkeleton
import com.playlog.ui.components.PlProgress
import com.playlog.ui.components.PlEmpty
import com.playlog.ui.components.PlSpinner
import com.playlog.ui.components.PlSelectOption
import com.playlog.ui.components.PlSelect
import com.playlog.ui.components.PlRadioOption
import com.playlog.ui.components.PlRadioGroup
import com.playlog.ui.components.PlAvatarStatus
import com.playlog.ui.components.PlAvatarSize
import com.playlog.ui.components.PlAvatarGroup
import com.playlog.ui.components.PlAvatarData
import com.playlog.ui.components.PlAvatar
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
import com.playlog.ui.components.PlAccordion
import com.playlog.ui.components.PlAccordionItem
import com.playlog.ui.components.PlCalendar
import com.playlog.ui.components.PlCheckbox
import com.playlog.ui.components.PlDatePicker
import com.playlog.ui.components.PlDateRange
import com.playlog.ui.components.PlDateRangePicker
import com.playlog.ui.components.PlDateRangePreset
import com.playlog.ui.components.PlRangeCalendar
import com.playlog.ui.components.PlRangeSlider
import com.playlog.ui.components.PlSeparator
import com.playlog.ui.components.PlSlider
import com.playlog.ui.components.PlToggleGroup
import com.playlog.ui.components.PlToggleItem
import com.playlog.ui.components.PlToggleVariant
import com.playlog.ui.components.PlIconButton
import com.playlog.ui.components.PlSwitch
import com.playlog.ui.components.PlTextField
import com.playlog.ui.icons.PlIcons
import java.time.LocalDate
import kotlin.math.roundToInt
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
    var saving by remember { mutableStateOf(false) }
    var repeat by remember { mutableStateOf<String?>("weekly") }
    var city by remember { mutableStateOf<String?>(null) }
    var showAlert by remember { mutableStateOf(false) }
    var showSheet by remember { mutableStateOf(false) }
    var budget by remember { mutableStateOf(250f) }
    var price by remember { mutableStateOf(200f..800f) }
    var view by remember { mutableStateOf(setOf("list")) }
    var format by remember { mutableStateOf(setOf("bold")) }
    var range by remember { mutableStateOf(setOf("week")) }
    var screens by remember { mutableStateOf(mapOf("Sudirman Billboard" to true, "Blok M Station" to false, "Senayan Plaza" to true)) }
    var notes by remember { mutableStateOf("") }
    var date by remember { mutableStateOf<LocalDate?>(null) }
    var endDate by remember { mutableStateOf<LocalDate?>(LocalDate.now()) }
    var period by remember { mutableStateOf<PlDateRange?>(null) }
    var calDate by remember { mutableStateOf<LocalDate?>(null) }
    var calRange by remember { mutableStateOf<PlDateRange?>(null) }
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

        Text("SPINNER AND LOADING", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        Row(horizontalArrangement = Arrangement.spacedBy(PlSpacing.space4), verticalAlignment = Alignment.CenterVertically) {
            PlSpinner()
            PlButton(if (saving) "Saving…" else "Save report", onClick = {
                scope.launch {
                    saving = true
                    val job = launch { snackbar.showPlSnackbar("Saving report…", status = PlSnackbarStatus.Loading) }
                    kotlinx.coroutines.delay(2000)
                    snackbar.currentSnackbarData?.dismiss()
                    job.join()
                    saving = false
                    snackbar.showPlSnackbar("Report saved", status = PlSnackbarStatus.Success)
                }
            }, loading = saving, leadingIcon = PlIcons.Save)
        }

        Text("RADIO GROUP", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlRadioGroup(
            options = listOf(PlRadioOption("daily", "Daily"), PlRadioOption("weekly", "Weekly", "Every Monday at 08:00"), PlRadioOption("never", "Never", enabled = false)),
            value = repeat,
            onValueChange = { repeat = it },
            label = "Repeat report",
        )

        Text("SELECT", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlSelect(
            options = listOf(
                PlSelectOption("jkt", "Jakarta", "42 screens", PlIcons.Location),
                PlSelectOption("bdg", "Bandung", "18 screens", PlIcons.Location),
                PlSelectOption("sub", "Surabaya", "27 screens", PlIcons.Location),
            ),
            value = city,
            onValueChange = { city = it },
            label = "City",
            placeholder = "Choose a city",
            hint = "Screens shown on the dashboard.",
        )

        Text("AVATAR", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        Row(horizontalArrangement = Arrangement.spacedBy(PlSpacing.space3), verticalAlignment = Alignment.CenterVertically) {
            PlAvatar(name = "Dewi Lestari", size = PlAvatarSize.Sm)
            PlAvatar(name = "Dewi Lestari")
            PlAvatar(name = "Budi Santoso", size = PlAvatarSize.Lg, status = PlAvatarStatus.Online, statusLabel = "Online")
            PlAvatarGroup(max = 3, avatars = listOf("Dewi Lestari", "Budi Santoso", "Citra Ayu", "Eko Putra", "Fajar Nugroho").map { PlAvatarData(name = it) })
        }

        Text("STAT CARD", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlStatCard("Impressions", "1.24M", icon = PlIcons.Eye, delta = "+8.2%", deltaContentDescription = "up 8.2 percent", trend = PlTrend.Good, footer = "vs last week")
        PlStatCard("Impressions", "", icon = PlIcons.Eye, loading = true)

        Text("PROGRESS", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlProgress(0.42f, label = "Upload report")
        PlProgress(0.25f, label = "Screens synced", valueLabel = "3 of 12")

        Text("SKELETON", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlSkeletonGroup {
            Row(horizontalArrangement = Arrangement.spacedBy(PlSpacing.space3), verticalAlignment = Alignment.CenterVertically) {
                PlSkeletonCircle(40.dp)
                Column(verticalArrangement = Arrangement.spacedBy(PlSpacing.space2)) {
                    PlSkeleton(width = 160.dp, height = 14.dp)
                    PlSkeleton(width = 100.dp, height = 12.dp)
                }
            }
        }

        Text("EMPTY", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlCard {
            PlEmpty(
                icon = PlIcons.Folder,
                title = "No campaigns yet",
                description = "Create your first campaign to start tracking reach.",
                actions = { PlButton("New campaign", onClick = {}) },
            )
        }

        Text("SLIDER", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlSlider(budget, { budget = it }, label = "Daily budget", showValue = true, valueRange = 0f..1000f, step = 10f, valueFormatter = { "Rp ${it.roundToInt()}K" })
        PlRangeSlider(price, { price = it }, label = "Price range", showValue = true, valueRange = 0f..1000f, step = 50f, valueFormatter = { "${it.roundToInt()}K" }, thumbNames = listOf("Minimum price", "Maximum price"))
        PlSlider(0.6f, {}, label = "Disabled", showValue = true, enabled = false)

        Text("TOGGLE GROUP", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlToggleGroup(
            items = listOf(PlToggleItem("list", "List", PlIcons.Clipboard), PlToggleItem("grid", "Grid", PlIcons.Browser), PlToggleItem("map", "Map", PlIcons.Location)),
            selected = view, onSelectedChange = { view = it }, contentDescription = "View",
        )
        PlToggleGroup(
            items = listOf(
                PlToggleItem("bold", icon = PlIcons.Star, contentDescription = "Bold"),
                PlToggleItem("italic", icon = PlIcons.Edit, contentDescription = "Italic"),
                PlToggleItem("link", icon = PlIcons.Globe, contentDescription = "Link"),
            ),
            selected = format, onSelectedChange = { format = it }, multiple = true, contentDescription = "Formatting",
        )
        PlToggleGroup(
            items = listOf(PlToggleItem("day", "Day"), PlToggleItem("week", "Week"), PlToggleItem("month", "Month")),
            selected = range, onSelectedChange = { range = it }, variant = PlToggleVariant.Plain, expand = true, contentDescription = "Range",
        )
        PlToggleGroup(
            items = listOf(PlToggleItem("day", "Day"), PlToggleItem("week", "Week"), PlToggleItem("month", "Month", enabled = false)),
            selected = range, onSelectedChange = { range = it }, spacing = 8.dp, contentDescription = "Range, separate",
        )

        Text("ACCORDION", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlAccordion(
            initiallyOpen = setOf(0),
            items = listOf(
                PlAccordionItem("How is reach counted?") { Text("Reach is the number of unique devices seen within range of a screen while it was playing.") },
                PlAccordionItem("How often is data updated?") { Text("Every 15 minutes. Late data from offline screens is added when they reconnect.") },
                PlAccordionItem("Can I export a report?") { Text("Yes. Open any report and choose Export to get a CSV or a PDF.") },
                PlAccordionItem("Archived question", enabled = false) { Text("Hidden.") },
            ),
        )

        Text("SELECT ALL AND TEXTAREA", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        val all = screens.values.all { it }
        val none = screens.values.none { it }
        PlCheckbox(checked = all, onCheckedChange = { on -> screens = screens.mapValues { on } }, label = "Select all screens", indeterminate = !all && !none)
        screens.forEach { (screen, on) ->
            PlCheckbox(checked = on, onCheckedChange = { screens = screens + (screen to it) }, label = screen, modifier = Modifier.padding(start = PlSpacing.space6))
        }
        PlSeparator()
        PlTextField(notes, { notes = it }, label = "Notes", placeholder = "Anything the team should know?", hint = "Grows as you type.", multiline = true)
        PlTextField("", {}, label = "Notes (error)", multiline = true, errorText = "Add at least one sentence.")

        Text("CALENDAR", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlCalendar(calDate, { calDate = it })
        Text("RANGE CALENDAR (TAP THE START, THEN THE END)", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlRangeCalendar(calRange, { calRange = it })

        Text("DATE PICKER", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlDatePicker(date, { date = it }, label = "Start date", hint = "When the campaign goes live.", clearable = true, minDate = LocalDate.now())
        PlDatePicker(endDate, { endDate = it }, label = "End date", clearable = true)
        PlDatePicker(null, {}, label = "Invoice date", errorText = "Choose a date.")
        PlDatePicker(null, null, label = "Disabled")
        PlDateRangePicker(period, { period = it }, label = "Report period", clearable = true, presets = PlDateRangePreset.defaults())

        Text("CHECKBOX AND SWITCH", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlCheckbox(checked = agreed, onCheckedChange = { agreed = it }, label = "I agree to the terms")
        PlSwitch(checked = notify, onCheckedChange = { notify = it }, label = "Notifications", description = "When a screen goes offline")
    }
    PlSnackbarHost(snackbar, Modifier.align(Alignment.BottomCenter).safeDrawingPadding())
    }
}
