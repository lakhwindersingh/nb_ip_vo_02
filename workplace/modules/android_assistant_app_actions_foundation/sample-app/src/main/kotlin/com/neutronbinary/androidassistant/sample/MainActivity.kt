package com.neutronbinary.androidassistant.sample

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import com.neutronbinary.androidassistant.kit.calendar.CalendarEventDraft
import com.neutronbinary.androidassistant.kit.calendar.CalendarHandoff
import com.neutronbinary.androidassistant.kit.design.CrossPlatformVoiceTheme
import com.neutronbinary.androidassistant.kit.design.ReviewActionCard
import com.neutronbinary.androidassistant.kit.design.StatusCard
import com.neutronbinary.androidassistant.kit.design.StepInstructionCard
import com.neutronbinary.androidassistant.kit.design.VoiceFeedbackState
import com.neutronbinary.androidassistant.kit.design.VoiceStatusPill
import com.neutronbinary.androidassistant.kit.sharing.OnDevicePuzzleOcr
import com.neutronbinary.androidassistant.kit.sharing.SharedContentRejected
import com.neutronbinary.androidassistant.kit.sharing.SharedImageRejected
import com.neutronbinary.androidassistant.kit.sharing.SharedIntentParser
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.launch

class MainActivity : ComponentActivity() {
    private var sharedText by mutableStateOf<String?>(null)
    private var sharedImageUri by mutableStateOf<Uri?>(null)
    private var selectedPuzzleId by mutableStateOf<String?>(null)
    private var shareError by mutableStateOf<String?>(null)
    private var increasedContrast by mutableStateOf(false)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        consumeIntent(intent)
        setContent {
            CrossPlatformVoiceTheme(increasedContrast = increasedContrast) {
                AssistantSampleScreen(
                    sharedText = sharedText,
                    sharedImageUri = sharedImageUri,
                    selectedPuzzleId = selectedPuzzleId,
                    shareError = shareError,
                    increasedContrast = increasedContrast,
                    onIncreasedContrastChange = { increasedContrast = it },
                    onCalendarHandoff = ::openCalendarHandoff,
                )
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        consumeIntent(intent)
    }

    private fun consumeIntent(intent: Intent) {
        shareError = null
        if (intent.action == Intent.ACTION_SEND) {
            selectedPuzzleId = null
            try {
                val shared = SharedIntentParser.parse(intent)
                sharedText = shared.text?.text
                sharedImageUri = shared.imageUri
            } catch (_: SharedContentRejected) {
                shareError = "This shared item is not supported."
                sharedText = null
                sharedImageUri = null
            } catch (_: SecurityException) {
                shareError = "The shared item is no longer available."
                sharedText = null
                sharedImageUri = null
            }
            return
        }

        sharedText = null
        sharedImageUri = null
        val requestedPuzzleId = when {
            intent.data?.scheme == "android-assistant-sample" && intent.data?.host == "puzzle" ->
                intent.data?.lastPathSegment
            else -> intent.getStringExtra("puzzle_feature")
        }
        selectedPuzzleId = requestedPuzzleId?.takeIf { it in SAMPLE_PUZZLE_IDS }
        if (requestedPuzzleId != null && requestedPuzzleId != "HOME_SCREEN" && selectedPuzzleId == null) {
            shareError = "That sample puzzle is not available."
        }
    }

    private fun openCalendarHandoff() {
        val insertIntent = CalendarHandoff.createInsertIntent(CalendarEventDraft("Sample puzzle reminder"))
        try {
            startActivity(insertIntent)
        } catch (_: ActivityNotFoundException) {
            shareError = "No calendar app is available to create this reminder."
        }
    }

    private companion object {
        val SAMPLE_PUZZLE_IDS = setOf("daily_puzzle", "logic_puzzle")
    }
}

@Composable
private fun AssistantSampleScreen(
    sharedText: String?,
    sharedImageUri: Uri?,
    selectedPuzzleId: String?,
    shareError: String?,
    increasedContrast: Boolean,
    onIncreasedContrastChange: (Boolean) -> Unit,
    onCalendarHandoff: () -> Unit,
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val ocr = remember(context) { OnDevicePuzzleOcr(context) }
    var ocrStatus by remember { mutableStateOf<String?>(null) }
    var reminderPromptVisible by remember { mutableStateOf(true) }
    DisposableEffect(ocr) {
        onDispose { ocr.close() }
    }

    Scaffold { insets ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(insets)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp, vertical = 24.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            Text("Android assistant foundation", style = MaterialTheme.typography.headlineMedium)
            VoiceStatusPill(
                state = if (shareError == null) VoiceFeedbackState.IDLE else VoiceFeedbackState.UNAVAILABLE,
            )
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text("Increased contrast", modifier = Modifier.weight(1f))
                Switch(
                    checked = increasedContrast,
                    onCheckedChange = onIncreasedContrastChange,
                    modifier = Modifier.semantics {
                        contentDescription = "Increased contrast"
                        stateDescription = if (increasedContrast) "On" else "Off"
                    },
                )
            }
            StatusCard(
                title = "Quick open",
                value = selectedPuzzleId?.let { "Opened sample screen: $it" } ?: "No sample screen selected",
                supportingText = "Open a known screen with a launcher shortcut or authorized AppFunctions caller.",
            )
            StatusCard(
                title = "User-shared content",
                value = sharedText ?: "Nothing shared",
                supportingText = "Text and images are processed only after you share them with this app.",
            )
            if (sharedImageUri != null) {
                Button(
                    onClick = {
                        scope.launch {
                            ocrStatus = "Reading the shared image on this device…"
                            try {
                                val result = ocr.recognize(sharedImageUri)
                                ocrStatus = if (result.text.text.isBlank()) {
                                    "No readable text was found."
                                } else {
                                    result.text.text
                                }
                            } catch (cancelled: CancellationException) {
                                throw cancelled
                            } catch (_: SharedImageRejected) {
                                ocrStatus = "The shared image is larger than this sample supports."
                            } catch (_: Exception) {
                                ocrStatus = "The shared image could not be processed."
                            }
                        }
                    },
                ) {
                    Text("Process shared image")
                }
            }
            ocrStatus?.let { StatusCard(title = "On-device OCR result", value = it) }
            shareError?.let { StatusCard(title = "Input status", value = it) }
            StepInstructionCard(
                step = 1,
                totalSteps = 2,
                title = "Share a puzzle",
                instruction = "Use the system share sheet to send text or an image to this app.",
            )
            if (reminderPromptVisible) {
                ReviewActionCard(
                    title = "Calendar reminder",
                    summary = "Review the draft in your calendar app before saving it.",
                    confirmLabel = "Prepare calendar reminder",
                    editLabel = "Not now",
                    onConfirm = onCalendarHandoff,
                    onEdit = { reminderPromptVisible = false },
                )
            }
            Text(
                "This sample does not capture the screen or camera, read Messages or Mail, or send shared content to a server.",
                style = MaterialTheme.typography.bodySmall,
            )
        }
    }
}