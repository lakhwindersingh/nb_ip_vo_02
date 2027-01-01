package com.neutronbinary.androidassistant.kit

import com.neutronbinary.androidassistant.kit.actions.ActionRequestIdentity
import com.neutronbinary.androidassistant.kit.actions.InvocationDeduplicator
import com.neutronbinary.androidassistant.kit.actions.RequestDigests
import com.neutronbinary.androidassistant.kit.billing.PurchaseEntitlement
import com.neutronbinary.androidassistant.kit.billing.PurchaseEntitlementGate
import com.neutronbinary.androidassistant.kit.billing.PurchaseVerification
import com.neutronbinary.androidassistant.kit.privacy.SharedImageDescriptor
import com.neutronbinary.androidassistant.kit.privacy.SharedImagePolicy
import com.neutronbinary.androidassistant.kit.privacy.SharedImageValidation
import com.neutronbinary.androidassistant.kit.privacy.SharedTextPolicy
import com.neutronbinary.androidassistant.kit.voice.VoiceDialogRouter
import com.neutronbinary.androidassistant.kit.voice.VoiceDialogState
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class AssistantCoreTest {
    @Test
    fun requestDigestIsStableAcrossMapInsertionOrder() {
        val first = RequestDigests.sha256("openPuzzle", linkedMapOf("stage" to "3", "puzzleId" to "sudoku"))
        val second = RequestDigests.sha256("openPuzzle", linkedMapOf("puzzleId" to "sudoku", "stage" to "3"))

        assertEquals(first, second)
        assertEquals(64, first.length)
        assertNotEquals(first, RequestDigests.sha256("openPuzzle", mapOf("puzzleId" to "other", "stage" to "3")))
    }

    @Test
    fun invocationClaimsAreBoundedAndExpireDeterministically() {
        var now = 100L
        val deduplicator = InvocationDeduplicator(maximumEntries = 2, retentionMillis = 50) { now }
        val digest = RequestDigests.sha256("openPuzzle", mapOf("puzzleId" to "daily"))
        val request = ActionRequestIdentity("invocation-1", digest)

        assertTrue(deduplicator.claim(request))
        assertFalse(deduplicator.claim(request))
        org.junit.Assert.assertThrows(IllegalArgumentException::class.java) {
            deduplicator.claim(request.copy(requestDigest = RequestDigests.sha256("openPuzzle", mapOf("puzzleId" to "other"))))
        }
        now += 50
        assertTrue(deduplicator.claim(request))
    }

    @Test
    fun commonContactPatternsAreRedactedAndTextIsBounded() {
        val result = SharedTextPolicy.boundAndRedact("Contact me at player@example.com or +1 (555) 123-4567")
        val longResult = SharedTextPolicy.boundAndRedact("x".repeat(SharedTextPolicy.maximumCharacters + 1))

        assertTrue("[redacted email]" in result.text)
        assertTrue("[redacted phone]" in result.text)
        assertTrue(longResult.wasTruncated)
        assertEquals(SharedTextPolicy.maximumCharacters, longResult.text.length)
    }

    @Test
    fun sharedImagesRejectOversizeAndMalformedDimensions() {
        assertEquals(
            SharedImageValidation.Valid,
            SharedImagePolicy.validate(SharedImageDescriptor(1_000, 3_000, 4_000)),
        )
        assertEquals(
            SharedImageValidation.TooLarge,
            SharedImagePolicy.validate(SharedImageDescriptor(SharedImagePolicy.maximumBytes + 1, 100, 100)),
        )
        assertEquals(
            SharedImageValidation.Empty,
            SharedImagePolicy.validate(SharedImageDescriptor(100, 0, 100)),
        )
        assertEquals(
            SharedImageValidation.TooManyPixels,
            SharedImagePolicy.validate(SharedImageDescriptor(1_000, 4_096, 4_096)),
        )
    }

    @Test
    fun voiceDialogRequiresExplicitConfirmationAndKnownPuzzle() {
        val router = VoiceDialogRouter(setOf("daily"))

        assertEquals(VoiceDialogState.AwaitingOpenConfirmation("daily"), router.requestOpen("daily"))
        assertEquals(VoiceDialogState.Cancelled, router.confirmOpen(confirmed = false))
        assertEquals(VoiceDialogState.InvalidPuzzle, router.requestOpen("unknown"))
        assertEquals(VoiceDialogState.Idle, router.reset())
    }

    @Test
    fun purchaseGateNeverGrantsPendingOrUnverifiedPurchases() {
        val products = setOf("sample.pro.monthly")

        assertEquals(
            PurchaseEntitlement.PENDING,
            PurchaseEntitlementGate.resolve(
                purchaseIsComplete = false,
                productIds = products,
                verification = PurchaseVerification.VERIFIED,
            ),
        )
        assertEquals(
            PurchaseEntitlement.PENDING,
            PurchaseEntitlementGate.resolve(
                purchaseIsComplete = true,
                productIds = products,
                verification = PurchaseVerification.NOT_CONFIGURED,
            ),
        )
        assertEquals(
            PurchaseEntitlement.GRANTED,
            PurchaseEntitlementGate.resolve(
                purchaseIsComplete = true,
                productIds = products,
                verification = PurchaseVerification.VERIFIED,
            ),
        )
    }
}