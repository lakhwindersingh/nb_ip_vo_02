// Generated from the canonical design-token contract; do not edit.
// Contract version: 1.2.0
// Source SHA-256: 3cd38e62c59c8d823b4e5558de990bb03eb49ec9d2f4f48ddc376037d362a64f
package com.neutronbinary.androidassistant.kit.design

import androidx.compose.runtime.Immutable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

@Immutable
data class CrossPlatformVoicePalette(
    val surfacePrimary: Color,
    val surfaceElevated: Color,
    val textPrimary: Color,
    val textSecondary: Color,
    val accentBrand: Color,
    val onAccentBrand: Color,
    val statusPositive: Color,
    val statusAttention: Color,
    val statusNegative: Color,
    val voiceActive: Color,
)

object CrossPlatformVoiceTokens {
    val minimumTouchTarget = 48.dp
    const val defaultTransitionDurationMillis = 220
    const val reducedMotionTransitionDurationMillis = 0

    val standardLight = CrossPlatformVoicePalette(
        surfacePrimary = Color(0xFFFAF9F6),
        surfaceElevated = Color(0xFFFFFFFF),
        textPrimary = Color(0xFF16181D),
        textSecondary = Color(0xFF525866),
        accentBrand = Color(0xFF0F766E),
        onAccentBrand = Color(0xFFFFFFFF),
        statusPositive = Color(0xFF15803D),
        statusAttention = Color(0xFF9A4D00),
        statusNegative = Color(0xFFB91C1C),
        voiceActive = Color(0xFF1D4ED8),
    )

    val standardDark = CrossPlatformVoicePalette(
        surfacePrimary = Color(0xFF121316),
        surfaceElevated = Color(0xFF1C1E24),
        textPrimary = Color(0xFFF4F5F7),
        textSecondary = Color(0xFFA0A8B8),
        accentBrand = Color(0xFF2DD4BF),
        onAccentBrand = Color(0xFF121316),
        statusPositive = Color(0xFF4ADE80),
        statusAttention = Color(0xFFFBBF24),
        statusNegative = Color(0xFFF87171),
        voiceActive = Color(0xFF60A5FA),
    )

    val increasedContrastLight = CrossPlatformVoicePalette(
        surfacePrimary = Color(0xFFFFFFFF),
        surfaceElevated = Color(0xFFFFFFFF),
        textPrimary = Color(0xFF000000),
        textSecondary = Color(0xFF1A1A1A),
        accentBrand = Color(0xFF004C45),
        onAccentBrand = Color(0xFFFFFFFF),
        statusPositive = Color(0xFF004C19),
        statusAttention = Color(0xFF633E00),
        statusNegative = Color(0xFF7F0015),
        voiceActive = Color(0xFF00349B),
    )

    val increasedContrastDark = CrossPlatformVoicePalette(
        surfacePrimary = Color(0xFF000000),
        surfaceElevated = Color(0xFF000000),
        textPrimary = Color(0xFFFFFFFF),
        textSecondary = Color(0xFFF2F2F2),
        accentBrand = Color(0xFF66E3D0),
        onAccentBrand = Color(0xFF000000),
        statusPositive = Color(0xFF8EF0A1),
        statusAttention = Color(0xFFFFD27A),
        statusNegative = Color(0xFFFFB2C0),
        voiceActive = Color(0xFF9BB8FF),
    )

    fun palette(isDark: Boolean, increasedContrast: Boolean): CrossPlatformVoicePalette = when {
        increasedContrast && isDark -> increasedContrastDark
        increasedContrast -> increasedContrastLight
        isDark -> standardDark
        else -> standardLight
    }
}
