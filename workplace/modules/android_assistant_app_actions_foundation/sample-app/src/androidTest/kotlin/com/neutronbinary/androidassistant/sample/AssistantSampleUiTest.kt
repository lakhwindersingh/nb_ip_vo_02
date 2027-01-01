package com.neutronbinary.androidassistant.sample

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsOn
import androidx.compose.ui.test.junit4.v2.createAndroidComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollTo
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.neutronbinary.androidassistant.kit.design.CrossPlatformVoiceTokens
import org.junit.Assert.assertTrue
import org.junit.Assert.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import androidx.compose.ui.unit.dp

@RunWith(AndroidJUnit4::class)
class AssistantSampleUiTest {
    @get:Rule
    val composeRule = createAndroidComposeRule<MainActivity>()

    @Test
    fun sampleScreenExplainsPrivacyAndExposesExplicitActions() {
        composeRule.onNodeWithText("Android assistant foundation").assertIsDisplayed()
        composeRule.onNodeWithText("Ready").assertIsDisplayed()
        composeRule.onNodeWithText("Increased contrast").assertIsDisplayed()
        val contrastToggle = composeRule.onNodeWithContentDescription("Increased contrast")
        contrastToggle.performClick().assertIsOn()
        composeRule.onNodeWithText("Prepare calendar reminder").performScrollTo().assertIsDisplayed()
        assertTrue(composeRule.onAllNodesWithText("Process shared image").fetchSemanticsNodes().isEmpty())
        assertEquals(48.dp, CrossPlatformVoiceTokens.minimumTouchTarget)
        assertTrue(
            composeRule.onAllNodesWithText(
                "This sample does not capture the screen or camera, read Messages or Mail, or send shared content to a server.",
            ).fetchSemanticsNodes().isNotEmpty(),
        )
    }
}