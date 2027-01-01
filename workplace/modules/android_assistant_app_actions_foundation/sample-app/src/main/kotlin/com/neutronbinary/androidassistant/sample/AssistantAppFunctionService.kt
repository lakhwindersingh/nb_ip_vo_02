package com.neutronbinary.androidassistant.sample

import android.app.PendingIntent
import android.content.Intent
import android.net.Uri
import android.os.Build
import androidx.annotation.RequiresApi
import androidx.appfunctions.AppFunctionDeclaration
import androidx.appfunctions.AppFunctionInvalidArgumentException
import androidx.appfunctions.AppFunctionService
import androidx.appfunctions.AppFunctionServiceEntryPoint
import com.neutronbinary.androidassistant.kit.actions.ActionRequestIdentity
import com.neutronbinary.androidassistant.kit.actions.InvocationDeduplicator
import com.neutronbinary.androidassistant.kit.actions.RequestDigests

@RequiresApi(Build.VERSION_CODES.BAKLAVA)
@AppFunctionServiceEntryPoint(
    serviceName = "AssistantAppFunctionService",
    appFunctionXmlFileName = "assistant_app_function_service",
)
abstract class BaseAssistantAppFunctionService : AppFunctionService() {
    private val deduplicator = InvocationDeduplicator()

    /** Opens a known, non-destructive sample puzzle screen for the user.
     *
     * @param puzzleId Stable identifier of a puzzle screen in this sample app.
     * @param invocationId Optional caller-provided identifier used to suppress duplicate requests.
     * @return An immutable pending intent that the caller can present to the user.
     */
    @AppFunctionDeclaration(isDescribedByKDoc = true)
    suspend fun openPuzzle(
        /** Stable identifier of a puzzle screen in this sample app. */
        puzzleId: String,
        /** Optional unique identifier used to suppress duplicate requests. */
        invocationId: String? = null,
    ): PendingIntent {
        if (puzzleId !in SAMPLE_PUZZLE_IDS) {
            throw AppFunctionInvalidArgumentException("Choose a puzzle listed by the sample app.")
        }
        val digest = RequestDigests.sha256("openPuzzle", mapOf("puzzleId" to puzzleId))
        val effectiveInvocationId = invocationId ?: "openPuzzle-${digest.take(32)}"
        val firstDispatch = try {
            deduplicator.claim(ActionRequestIdentity(effectiveInvocationId, digest))
        } catch (_: IllegalArgumentException) {
            throw AppFunctionInvalidArgumentException("Use a new invocation ID for a different request.")
        }

        val intent = Intent(this, MainActivity::class.java).apply {
            action = Intent.ACTION_VIEW
            data = Uri.parse("android-assistant-sample://puzzle/$puzzleId")
            addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        }
        return PendingIntent.getActivity(
            this,
            puzzleId.hashCode(),
            intent,
            PendingIntent.FLAG_IMMUTABLE or if (firstDispatch) {
                PendingIntent.FLAG_CANCEL_CURRENT
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            },
        )
    }

    private companion object {
        val SAMPLE_PUZZLE_IDS = setOf("daily_puzzle", "logic_puzzle")
    }
}