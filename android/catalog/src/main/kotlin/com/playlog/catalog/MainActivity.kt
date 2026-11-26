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
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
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

        Text("CHECKBOX AND SWITCH", style = PlTypeStyles.eyebrow, color = c.inkMuted)
        PlCheckbox(checked = agreed, onCheckedChange = { agreed = it }, label = "I agree to the terms")
        PlSwitch(checked = notify, onCheckedChange = { notify = it }, label = "Notifications", description = "When a screen goes offline")
    }
}
