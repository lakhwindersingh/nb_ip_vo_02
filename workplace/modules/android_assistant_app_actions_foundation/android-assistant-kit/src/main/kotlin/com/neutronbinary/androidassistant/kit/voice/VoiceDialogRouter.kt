package com.neutronbinary.androidassistant.kit.voice

sealed interface VoiceDialogState {
    data object Idle : VoiceDialogState
    data class AwaitingOpenConfirmation(val puzzleId: String) : VoiceDialogState
    data class ReadyToOpen(val puzzleId: String) : VoiceDialogState
    data object Cancelled : VoiceDialogState
    data object InvalidPuzzle : VoiceDialogState
}

class VoiceDialogRouter(private val availablePuzzleIds: Set<String>) {
    var state: VoiceDialogState = VoiceDialogState.Idle
        private set

    fun requestOpen(puzzleId: String): VoiceDialogState {
        state = if (puzzleId in availablePuzzleIds) {
            VoiceDialogState.AwaitingOpenConfirmation(puzzleId)
        } else {
            VoiceDialogState.InvalidPuzzle
        }
        return state
    }

    fun confirmOpen(confirmed: Boolean): VoiceDialogState {
        val pending = state as? VoiceDialogState.AwaitingOpenConfirmation ?: return state
        state = if (confirmed) {
            VoiceDialogState.ReadyToOpen(pending.puzzleId)
        } else {
            VoiceDialogState.Cancelled
        }
        return state
    }

    fun reset(): VoiceDialogState {
        state = VoiceDialogState.Idle
        return state
    }
}