package com.neutronbinary.androidassistant.kit.design

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.material3.Text
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp

enum class VoiceFeedbackState(val spokenLabel: String) {
    IDLE("Ready"),
    LISTENING("Listening"),
    CONFIRMING("Confirming"),
    WORKING("Working"),
    COMPLETE("Complete"),
    UNAVAILABLE("Unavailable"),
}

private val LocalCrossPlatformVoicePalette = staticCompositionLocalOf {
    CrossPlatformVoiceTokens.standardLight
}

@Composable
fun CrossPlatformVoiceTheme(
    increasedContrast: Boolean = false,
    content: @Composable () -> Unit,
) {
    val isDark = isSystemInDarkTheme()
    val palette = CrossPlatformVoiceTokens.palette(isDark, increasedContrast)
    val scheme = if (isDark) {
        darkColorScheme(
            primary = palette.accentBrand,
            onPrimary = palette.onAccentBrand,
            secondary = palette.voiceActive,
            onSecondary = palette.surfacePrimary,
            background = palette.surfacePrimary,
            onBackground = palette.textPrimary,
            surface = palette.surfaceElevated,
            onSurface = palette.textPrimary,
            surfaceVariant = palette.surfaceElevated,
            onSurfaceVariant = palette.textSecondary,
            error = palette.statusNegative,
            onError = palette.surfacePrimary,
        )
    } else {
        lightColorScheme(
            primary = palette.accentBrand,
            onPrimary = palette.onAccentBrand,
            secondary = palette.voiceActive,
            onSecondary = palette.surfacePrimary,
            background = palette.surfacePrimary,
            onBackground = palette.textPrimary,
            surface = palette.surfaceElevated,
            onSurface = palette.textPrimary,
            surfaceVariant = palette.surfaceElevated,
            onSurfaceVariant = palette.textSecondary,
            error = palette.statusNegative,
            onError = palette.surfacePrimary,
        )
    }
    CompositionLocalProvider(LocalCrossPlatformVoicePalette provides palette) {
        MaterialTheme(colorScheme = scheme, content = content)
    }
}

@Composable
fun VoiceStatusPill(state: VoiceFeedbackState, modifier: Modifier = Modifier) {
    val palette = LocalCrossPlatformVoicePalette.current
    val color = when (state) {
        VoiceFeedbackState.IDLE -> palette.textSecondary
        VoiceFeedbackState.LISTENING -> palette.voiceActive
        VoiceFeedbackState.CONFIRMING -> palette.statusAttention
        VoiceFeedbackState.WORKING -> palette.accentBrand
        VoiceFeedbackState.COMPLETE -> palette.statusPositive
        VoiceFeedbackState.UNAVAILABLE -> palette.statusNegative
    }

    Surface(
        modifier = modifier.semantics(mergeDescendants = true) {
            stateDescription = state.spokenLabel
        },
        color = palette.surfaceElevated,
        shape = RoundedCornerShape(50),
        border = BorderStroke(1.dp, color),
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 12.dp, vertical = 8.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Surface(color = color, shape = CircleShape, modifier = Modifier.size(8.dp)) {}
            Text(state.spokenLabel, color = color, style = MaterialTheme.typography.labelLarge)
        }
    }
}

@Composable
fun StatusCard(
    title: String,
    value: String,
    supportingText: String? = null,
    modifier: Modifier = Modifier,
) {
    val palette = LocalCrossPlatformVoicePalette.current
    Card(
        modifier = modifier.fillMaxWidth(),
        colors = CardDefaults.cardColors(containerColor = palette.surfaceElevated),
        border = BorderStroke(1.dp, palette.textSecondary.copy(alpha = 0.4f)),
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(6.dp),
        ) {
            Text(title, color = palette.textSecondary, style = MaterialTheme.typography.labelLarge)
            Text(value, color = palette.textPrimary, style = MaterialTheme.typography.titleMedium)
            supportingText?.let {
                Text(it, color = palette.textSecondary, style = MaterialTheme.typography.bodyMedium)
            }
        }
    }
}

@Composable
fun ReviewActionCard(
    title: String,
    summary: String,
    confirmLabel: String,
    editLabel: String,
    onConfirm: () -> Unit,
    onEdit: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val palette = LocalCrossPlatformVoicePalette.current
    Card(
        modifier = modifier.fillMaxWidth(),
        colors = CardDefaults.cardColors(containerColor = palette.surfaceElevated),
        border = BorderStroke(1.dp, palette.textSecondary.copy(alpha = 0.4f)),
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Text(title, color = palette.textPrimary, style = MaterialTheme.typography.titleMedium)
            Text(summary, color = palette.textSecondary, style = MaterialTheme.typography.bodyMedium)
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(12.dp),
            ) {
                Button(
                    onClick = onConfirm,
                    modifier = Modifier.weight(1f).defaultMinSize(minHeight = CrossPlatformVoiceTokens.minimumTouchTarget),
                ) {
                    Text(confirmLabel)
                }
                OutlinedButton(
                    onClick = onEdit,
                    modifier = Modifier.weight(1f).defaultMinSize(minHeight = CrossPlatformVoiceTokens.minimumTouchTarget),
                ) {
                    Text(editLabel)
                }
            }
        }
    }
}

@Composable
fun StepInstructionCard(
    step: Int,
    totalSteps: Int,
    title: String,
    instruction: String,
    modifier: Modifier = Modifier,
) {
    require(step > 0 && totalSteps >= step)
    val palette = LocalCrossPlatformVoicePalette.current
    Card(
        modifier = modifier
            .fillMaxWidth()
            .semantics(mergeDescendants = true) {
                contentDescription = "Step $step of $totalSteps. $title. $instruction"
            },
        colors = CardDefaults.cardColors(containerColor = palette.surfaceElevated),
        border = BorderStroke(1.dp, palette.textSecondary.copy(alpha = 0.4f)),
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            horizontalArrangement = Arrangement.spacedBy(12.dp),
            verticalAlignment = Alignment.Top,
        ) {
            Text("$step/$totalSteps", color = palette.accentBrand, style = MaterialTheme.typography.titleMedium)
            Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                Text(title, color = palette.textPrimary, style = MaterialTheme.typography.titleMedium)
                Text(instruction, color = palette.textSecondary, style = MaterialTheme.typography.bodyLarge)
            }
        }
    }
}