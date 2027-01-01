package com.neutronbinary.androidassistant.kit.actions

import java.io.ByteArrayOutputStream
import java.io.DataOutputStream
import java.security.MessageDigest

data class ActionRequestIdentity(
    val invocationId: String,
    val requestDigest: String,
)

class InvocationDeduplicator(
    private val maximumEntries: Int = 256,
    private val retentionMillis: Long = 300_000,
    private val nowMillis: () -> Long = System::currentTimeMillis,
) {
    private data class SeenRequest(val digest: String, val timestampMillis: Long)

    private val seen = LinkedHashMap<String, SeenRequest>()

    init {
        require(maximumEntries > 0)
        require(retentionMillis > 0)
    }

    @Synchronized
    fun claim(identity: ActionRequestIdentity): Boolean {
        require(identity.invocationId.isNotBlank() && identity.invocationId.length <= 128)
        require(identity.requestDigest.matches(Regex("[0-9a-f]{64}")))

        val now = nowMillis().coerceAtLeast(0)
        val expired = seen.entries.iterator()
        while (expired.hasNext()) {
            val entry = expired.next()
            if (now >= entry.value.timestampMillis && now - entry.value.timestampMillis >= retentionMillis) {
                expired.remove()
            }
        }

        seen[identity.invocationId]?.let { previous ->
            require(previous.digest == identity.requestDigest) { "Invocation ID was reused for a different request" }
            return false
        }
        seen[identity.invocationId] = SeenRequest(identity.requestDigest, now)
        while (seen.size > maximumEntries) {
            val oldest = seen.entries.iterator()
            if (oldest.hasNext()) {
                oldest.next()
                oldest.remove()
            }
        }
        return true
    }
}

object RequestDigests {
    fun sha256(actionName: String, fields: Map<String, String>): String {
        require(actionName.isNotBlank() && actionName.length <= 128)
        require(fields.size <= 32)
        require(fields.keys.all { it.isNotBlank() && it.length <= 128 })
        require(fields.values.all { it.length <= 4_096 })

        val bytes = ByteArrayOutputStream().use { output ->
            DataOutputStream(output).use { data ->
                data.writeUTF(actionName)
                fields.toSortedMap().forEach { (key, value) ->
                    data.writeUTF(key)
                    data.writeUTF(value)
                }
            }
            output.toByteArray()
        }
        val digest = MessageDigest.getInstance("SHA-256").digest(bytes)
        return buildString(digest.size * 2) {
            digest.forEach { byte ->
                val value = byte.toInt() and 0xff
                append(HEX_DIGITS[value ushr 4])
                append(HEX_DIGITS[value and 0x0f])
            }
        }
    }

    private const val HEX_DIGITS = "0123456789abcdef"
}