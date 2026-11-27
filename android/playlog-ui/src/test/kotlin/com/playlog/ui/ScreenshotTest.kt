package com.playlog.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.Composable
import androidx.compose.foundation.layout.Row
import androidx.compose.ui.Alignment
import androidx.compose.foundation.layout.Box
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Scaffold
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.material3.Text
import androidx.compose.ui.Modifier
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.unit.dp
import com.github.takahirom.roborazzi.captureRoboImage
import com.github.takahirom.roborazzi.captureScreenRoboImage
import com.playlog.ui.components.PlAlert
import com.playlog.ui.components.PlAlertVariant
import com.playlog.ui.components.PlBadge
import com.playlog.ui.components.PlBadgeVariant
import com.playlog.ui.components.PlButton
import com.playlog.ui.components.PlRangeCalendar
import com.playlog.ui.components.PlDateRangePicker
import com.playlog.ui.components.PlDateRange
import com.playlog.ui.components.PlDatePicker
import com.playlog.ui.components.PlToggleVariant
import com.playlog.ui.components.PlToggleItem
import com.playlog.ui.components.PlToggleGroup
import com.playlog.ui.components.PlSlider
import com.playlog.ui.components.PlRangeSlider
import com.playlog.ui.components.PlAccordionItem
import com.playlog.ui.components.PlAccordion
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
import com.playlog.ui.components.PlTopAppBar
import com.playlog.ui.components.PlSnackbarStatus
import com.playlog.ui.components.PlSnackbarHost
import com.playlog.ui.components.PlNavDestination
import com.playlog.ui.components.PlListItem
import com.playlog.ui.components.PlListGroup
import com.playlog.ui.components.PlListDivider
import com.playlog.ui.components.PlDialog
import com.playlog.ui.components.PlBottomSheet
import com.playlog.ui.components.PlBottomNavBar
import com.playlog.ui.components.PlBackButton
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

    @Test fun batch4Light() = captureFrozen(dark = false, name = "batch4_light") { Batch4() }

    @Test fun batch4Dark() = captureFrozen(dark = true, name = "batch4_dark") { Batch4() }

    /** The spinner turns forever, so the clock is stopped a quarter turn in. */
    private fun captureFrozen(dark: Boolean, name: String, content: @Composable () -> Unit) {
        compose.mainClock.autoAdvance = false
        compose.setContent { PlaylogTheme(darkTheme = dark) { content() } }
        compose.mainClock.advanceTimeByFrame()
        compose.mainClock.advanceTimeBy(250)
        compose.onRoot().captureRoboImage("build/outputs/roborazzi/$name.png")
    }

    @Test fun batch5Light() = captureFrozen(dark = false, name = "batch5_light") { Batch5() }

    @Test fun batch5Dark() = captureFrozen(dark = true, name = "batch5_dark") { Batch5() }

    @Test fun batch6Light() = captureScreen(dark = false, name = "batch6_light") { Batch6() }

    @Test fun batch6Dark() = captureScreen(dark = true, name = "batch6_dark") { Batch6() }

    @Test fun batch7Light() = captureScreen(dark = false, name = "batch7_light") { Batch7() }

    @Test fun batch7Dark() = captureScreen(dark = true, name = "batch7_dark") { Batch7() }

    @Test fun shellLight() = captureScreen(dark = false, name = "batch3_shell_light") { Shell() }

    @Test fun shellDark() = captureScreen(dark = true, name = "batch3_shell_dark") { Shell() }

    @Test fun dialogLight() = captureScreen(dark = false, name = "batch3_dialog_light") { DialogDemo() }

    @Test fun alertDialogDark() = captureScreen(dark = true, name = "batch3_alert_dialog_dark") { AlertDialogDemo() }

    @Test fun sheetLight() = captureScreen(dark = false, name = "batch3_sheet_light") { SheetDemo() }

    /** Whole-screen capture: includes dialogs and sheets, which live in their own windows. */
    private fun captureScreen(dark: Boolean, name: String, content: @Composable () -> Unit) {
        compose.setContent { PlaylogTheme(darkTheme = dark) { content() } }
        compose.waitForIdle()
        captureScreenRoboImage("build/outputs/roborazzi/$name.png")
    }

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

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun Shell() {
    val c = PlaylogTheme.colors
    var tab by remember { mutableIntStateOf(0) }
    val snackbar = remember { SnackbarHostState() }
    LaunchedEffect(Unit) { snackbar.showPlSnackbar("Report saved", "Jakarta Roadside", PlSnackbarStatus.Success, actionLabel = "Undo") }
    Scaffold(
        containerColor = c.bg,
        topBar = {
            PlTopAppBar(
                "Screens",
                navigationIcon = { PlBackButton(onClick = {}) },
                actions = {
                    PlIconButton(PlIcons.Search, "Search", onClick = {}, variant = PlButtonVariant.Ghost)
                    PlIconButton(PlIcons.More, "More", onClick = {}, variant = PlButtonVariant.Ghost)
                },
            )
        },
        bottomBar = {
            PlBottomNavBar(
                listOf(
                    PlNavDestination(PlIcons.Home, "Home"),
                    PlNavDestination(PlIcons.Tv, "Screens"),
                    PlNavDestination(PlIcons.ChatCheck, "Inbox", count = 3),
                    PlNavDestination(PlIcons.Settings, "Settings"),
                ),
                selectedIndex = tab,
                onSelectedIndexChange = { tab = it },
            )
        },
        snackbarHost = { PlSnackbarHost(snackbar) },
    ) { padding ->
        Column(Modifier.padding(padding).padding(PlSpacing.space4)) {
            PlListGroup(separated = true) {
                PlListItem("Sudirman Billboard", description = "Roadside · Jakarta", icon = PlIcons.MonitorPlay, showChevron = true, onClick = {}, selected = true,
                    trailing = { PlBadge("Live", variant = PlBadgeVariant.Success, dot = true) })
                PlListDivider()
                PlListItem("Blok M Station", description = "Transit · Jakarta", icon = PlIcons.MonitorPlay, showChevron = true, onClick = {},
                    trailing = { PlBadge("Offline", variant = PlBadgeVariant.Destructive, dot = true) })
                PlListDivider()
                PlListItem("Senayan Plaza", description = "Place-based", icon = PlIcons.MonitorPlay, showChevron = true, onClick = {})
            }
        }
    }
}

@Composable
private fun DialogDemo() {
    Box(Modifier.background(PlaylogTheme.colors.bg).fillMaxSize()) { Text("Page behind the dialog") }
    PlDialog(
        onDismissRequest = {},
        title = "Rename report",
        description = "The new name shows on the dashboard and in exports.",
        actions = listOf(
            { m -> PlButton("Cancel", onClick = {}, modifier = m, variant = PlButtonVariant.Outline) },
            { m -> PlButton("Save", onClick = {}, modifier = m) },
        ),
    ) { PlTextField(value = "", onValueChange = {}, label = "Report name", placeholder = "Weekly reach") }
}

@Composable
private fun AlertDialogDemo() {
    Box(Modifier.background(PlaylogTheme.colors.bg).fillMaxSize())
    PlAlertDialog(
        onDismissRequest = {},
        title = "Delete campaign?",
        description = "This removes the campaign from 42 screens. You cannot undo this.",
        actionLabel = "Delete",
        onAction = {},
        destructive = true,
        icon = PlIcons.Trash,
    )
}

@Composable
private fun SheetDemo() {
    Box(Modifier.background(PlaylogTheme.colors.bg).fillMaxSize())
    PlBottomSheet(
        onDismissRequest = {},
        title = "Filter screens",
        description = "Choose which screens the dashboard shows.",
        actions = listOf(
            { m -> PlButton("Reset", onClick = {}, modifier = m, variant = PlButtonVariant.Outline) },
            { m -> PlButton("Apply", onClick = {}, modifier = m) },
        ),
    ) {
        PlCheckbox(checked = true, onCheckedChange = {}, label = "Roadside")
        PlCheckbox(checked = true, onCheckedChange = {}, label = "Transit")
        PlCheckbox(checked = false, onCheckedChange = {}, label = "Place-based")
        PlSwitch(checked = true, onCheckedChange = {}, label = "Online screens only")
    }
}

@Composable
private fun Batch4() {
    val c = PlaylogTheme.colors
    var repeat by remember { mutableStateOf<String?>("weekly") }
    Column(
        Modifier.background(c.bg).padding(PlSpacing.space4).width(379.dp),
        verticalArrangement = Arrangement.spacedBy(PlSpacing.space3),
    ) {
        Row(horizontalArrangement = Arrangement.spacedBy(PlSpacing.space4), verticalAlignment = Alignment.CenterVertically) {
            PlSpinner()
            PlSpinner(size = 32.dp, tint = c.primary)
            PlButton("Saving…", onClick = {}, loading = true)
            PlButton("Delete", onClick = {}, loading = true, variant = PlButtonVariant.Destructive, size = PlButtonSize.Sm)
            PlIconButton(PlIcons.Save, "Save", onClick = {}, loading = true, variant = PlButtonVariant.Outline)
        }
        PlRadioGroup(
            options = listOf(
                PlRadioOption("daily", "Daily"),
                PlRadioOption("weekly", "Weekly", description = "Every Monday at 08:00"),
                PlRadioOption("never", "Never", enabled = false),
            ),
            value = repeat,
            onValueChange = { repeat = it },
            label = "Repeat report",
        )
        PlRadioGroup(
            options = listOf(PlRadioOption("a", "Starter"), PlRadioOption("b", "Team")),
            value = null,
            onValueChange = {},
            label = "Plan",
            errorText = "Choose a plan.",
        )
        val cities = listOf(PlSelectOption("jkt", "Jakarta", "42 screens", PlIcons.Location), PlSelectOption("bdg", "Bandung"))
        PlSelect(cities, "jkt", {}, label = "City", placeholder = "Choose a city", hint = "Screens shown on the dashboard.")
        PlSelect(cities, null, {}, label = "Product line", placeholder = "Choose a line", errorText = "Pick a product line.")
        PlSelect(cities, null, null, label = "Disabled", placeholder = "Not available")
        Row(horizontalArrangement = Arrangement.spacedBy(PlSpacing.space3), verticalAlignment = Alignment.CenterVertically) {
            PlAvatar(name = "Dewi Lestari", size = PlAvatarSize.Sm)
            PlAvatar(name = "Dewi Lestari")
            PlAvatar(name = "Dewi Lestari", size = PlAvatarSize.Lg)
            PlAvatar(name = "Budi Santoso", size = PlAvatarSize.Lg, status = PlAvatarStatus.Online, statusLabel = "Online")
            PlAvatar(name = "Citra Ayu", size = PlAvatarSize.Lg, status = PlAvatarStatus.Busy, statusLabel = "Busy")
            PlAvatar(name = "Eko Putra", size = PlAvatarSize.Lg, status = PlAvatarStatus.Away, statusLabel = "Away")
        }
        PlAvatarGroup(max = 4, avatars = listOf("Dewi Lestari", "Budi Santoso", "Citra Ayu", "Eko Putra", "Fajar Nugroho", "Gita Permata").map { PlAvatarData(name = it) })
        PlListItem("Dewi Lestari", description = "Campaign manager", leading = { PlAvatar(name = "Dewi Lestari", status = PlAvatarStatus.Online, statusLabel = "Online") }, showChevron = true, onClick = {})
    }
}

@Composable
private fun Batch5() {
    val c = PlaylogTheme.colors
    Column(
        Modifier.background(c.bg).padding(PlSpacing.space4).width(379.dp),
        verticalArrangement = Arrangement.spacedBy(PlSpacing.space3),
    ) {
        PlStatCard("Impressions", "1.24M", icon = PlIcons.Eye, delta = "+8.2%", deltaContentDescription = "up 8.2 percent", trend = PlTrend.Good, footer = "vs last week")
        Row(horizontalArrangement = Arrangement.spacedBy(PlSpacing.space3)) {
            PlStatCard("Offline", "7", modifier = Modifier.weight(1f), delta = "+3", trend = PlTrend.Bad, footer = "of 142")
            PlStatCard("Reach", "12,345,678", modifier = Modifier.weight(1f), footer = "Q1 to Q3")
        }
        PlStatCard("Impressions", "", icon = PlIcons.Eye, loading = true)
        PlProgress(0.42f, label = "Upload report")
        PlProgress(0.25f, label = "Screens synced", valueLabel = "3 of 12")
        PlProgress(1f, label = "Complete")
        PlSkeletonGroup {
            Row(horizontalArrangement = Arrangement.spacedBy(PlSpacing.space3), verticalAlignment = Alignment.CenterVertically) {
                PlSkeletonCircle(40.dp)
                Column(verticalArrangement = Arrangement.spacedBy(PlSpacing.space2)) {
                    PlSkeleton(width = 160.dp, height = 14.dp)
                    PlSkeleton(width = 100.dp, height = 12.dp)
                }
            }
        }
        PlCard(title = "Recent reports") {
            PlEmpty(
                icon = PlIcons.Search,
                title = "No results",
                description = "Try different keywords or remove a filter.",
                actions = { PlButton("Clear filters", onClick = {}, variant = PlButtonVariant.Outline) },
            )
        }
    }
}

@Composable
private fun Batch6() {
    val c = PlaylogTheme.colors
    Column(
        Modifier.background(c.bg).padding(PlSpacing.space4).width(379.dp),
        verticalArrangement = Arrangement.spacedBy(PlSpacing.space3),
    ) {
        PlSlider(250f, {}, label = "Daily budget", showValue = true, valueRange = 0f..1000f, step = 10f, valueFormatter = { "Rp ${it.toInt()}K" })
        PlRangeSlider(200f..800f, {}, label = "Price range", showValue = true, valueRange = 0f..1000f, step = 50f)
        PlSlider(0.6f, {}, label = "Disabled", showValue = true, enabled = false)
        PlToggleGroup(listOf(PlToggleItem("list", "List", PlIcons.Clipboard), PlToggleItem("grid", "Grid", PlIcons.Browser), PlToggleItem("map", "Map", PlIcons.Location)), setOf("grid"), {})
        PlToggleGroup(listOf(PlToggleItem("day", "Day"), PlToggleItem("week", "Week"), PlToggleItem("month", "Month")), setOf("week"), {}, variant = PlToggleVariant.Plain, expand = true)
        PlToggleGroup(listOf(PlToggleItem("day", "Day"), PlToggleItem("week", "Week"), PlToggleItem("month", "Month", enabled = false)), setOf("day"), {}, spacing = 8.dp)
        PlAccordion(
            initiallyOpen = setOf(0),
            items = listOf(
                PlAccordionItem("How is reach counted?") { Text("Reach is the number of unique devices seen within range of a screen while it was playing.") },
                PlAccordionItem("How often is data updated?") { Text("Every 15 minutes.") },
                PlAccordionItem("Archived question", enabled = false) { Text("Hidden.") },
            ),
        )
        PlCheckbox(checked = false, onCheckedChange = {}, label = "Select all screens", indeterminate = true)
        PlCheckbox(checked = true, onCheckedChange = {}, label = "Sudirman Billboard", modifier = Modifier.padding(start = PlSpacing.space6))
        PlTextField("", {}, label = "Notes", placeholder = "Anything the team should know?", hint = "Grows as you type.", multiline = true)
    }
}

@Composable
private fun Batch7() {
    val c = PlaylogTheme.colors
    val today = java.time.LocalDate.of(2026, 11, 19)
    Column(
        Modifier.background(c.bg).padding(horizontal = PlSpacing.space2, vertical = PlSpacing.space4).width(379.dp),
        verticalArrangement = Arrangement.spacedBy(PlSpacing.space3),
    ) {
        PlRangeCalendar(PlDateRange(java.time.LocalDate.of(2026, 11, 10), java.time.LocalDate.of(2026, 11, 25)), {}, today = today)
        Column(Modifier.padding(horizontal = PlSpacing.space2), verticalArrangement = Arrangement.spacedBy(PlSpacing.space3)) {
            PlDatePicker(today, {}, label = "Start date", hint = "When the campaign goes live.", clearable = true)
            PlDatePicker(null, {}, label = "Invoice date", errorText = "Choose a date.")
            PlDateRangePicker(PlDateRange(today, java.time.LocalDate.of(2026, 11, 26)), {}, label = "Report period")
        }
    }
}
