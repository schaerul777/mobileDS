package com.playlog.ui

import androidx.compose.foundation.layout.Column
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertHeightIsAtLeast
import androidx.compose.ui.test.assertHeightIsEqualTo
import androidx.compose.ui.test.assertIsEnabled
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertIsOff
import androidx.compose.ui.test.assertIsOn
import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasSetTextAction
import androidx.compose.ui.test.click
import androidx.compose.ui.test.centerX
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.unit.dp
import com.playlog.ui.components.PlButton
import com.playlog.ui.components.PlButtonSize
import com.playlog.ui.components.PlCheckbox
import com.playlog.ui.components.PlIconButton
import com.playlog.ui.components.PlSwitch
import com.playlog.ui.components.PlTextField
import com.playlog.ui.icons.PlIcons
import com.playlog.ui.theme.PlaylogTheme
import org.junit.Assert.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class ComponentsTest {
    @get:Rule val compose = createComposeRule()

    @Test fun buttonClicksAndIs48High() {
        var clicks = 0
        compose.setContent { PlaylogTheme { PlButton("Save", onClick = { clicks++ }) } }
        compose.onNodeWithText("Save").assertHeightIsEqualTo(48.dp).performClick()
        assertEquals(1, clicks)
    }

    @Test fun smallButtonKeepsA48TouchTarget() {
        var clicks = 0
        compose.setContent { PlaylogTheme { PlButton("Go", onClick = { clicks++ }, size = PlButtonSize.Sm) } }
        // The semantics node is the whole 48 dp target, although the painted button is 40 dp.
        compose.onNodeWithText("Go").assertHeightIsAtLeast(48.dp)
        // A press in the 4 dp above the painted button still counts.
        compose.onNodeWithText("Go").performTouchInput { click(Offset(centerX, 2f)) }
        assertEquals(1, clicks)
    }

    @Test fun disabledButtonIsAnnouncedAndIgnoresClicks() {
        var clicks = 0
        compose.setContent { PlaylogTheme { PlButton("Save", onClick = { clicks++ }, enabled = false) } }
        compose.onNodeWithText("Save").assertIsNotEnabled().performClick()
        assertEquals(0, clicks)
    }

    @Test fun iconButtonIsNamedForScreenReaders() {
        compose.setContent {
            PlaylogTheme { PlIconButton(PlIcons.Close, contentDescription = "Close", onClick = {}) }
        }
        compose.onNodeWithContentDescription("Close").assertIsEnabled().assertHeightIsEqualTo(48.dp)
    }

    @Test fun textFieldTakesInputAndReportsErrors() {
        compose.setContent {
            PlaylogTheme {
                var text by remember { mutableStateOf("") }
                PlTextField(
                    value = text,
                    onValueChange = { text = it },
                    label = "Email",
                    errorText = if (text.contains("@")) null else "Enter a valid email.",
                )
            }
        }
        // One node: the editable field, named by the label, carrying the error.
        val field = compose.onNode(hasSetTextAction())
        field.assert(hasContentDescription("Email"))
        field.assert(SemanticsMatcher.keyIsDefined(SemanticsProperties.Error))
        field.performTextInput("a@b.co")
        field.assert(SemanticsMatcher.keyNotDefined(SemanticsProperties.Error))
    }

    @Test fun checkboxAndSwitchToggleFromTheirLabels() {
        compose.setContent {
            PlaylogTheme {
                var agreed by remember { mutableStateOf(false) }
                var notify by remember { mutableStateOf(true) }
                Column {
                    PlCheckbox(checked = agreed, onCheckedChange = { agreed = it }, label = "I agree")
                    PlSwitch(checked = notify, onCheckedChange = { notify = it }, label = "Notifications")
                }
            }
        }
        compose.onNodeWithText("I agree").assertIsOff().performClick()
        compose.onNodeWithText("I agree").assertIsOn()
        compose.onNodeWithText("Notifications").assertIsOn().performClick()
        compose.onNodeWithText("Notifications").assertIsOff()
    }

    @Test fun unlabelledCheckboxHasA48Target() {
        compose.setContent {
            PlaylogTheme { PlCheckbox(checked = false, onCheckedChange = {}, contentDescription = "Select row") }
        }
        compose.onNodeWithContentDescription("Select row").assertHeightIsAtLeast(48.dp)
    }
}
