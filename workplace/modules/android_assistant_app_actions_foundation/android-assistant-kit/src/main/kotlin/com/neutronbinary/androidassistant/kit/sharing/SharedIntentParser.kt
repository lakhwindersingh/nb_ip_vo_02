package com.neutronbinary.androidassistant.kit.sharing

import android.content.Intent
import android.net.Uri
import com.neutronbinary.androidassistant.kit.privacy.BoundedSharedText
import com.neutronbinary.androidassistant.kit.privacy.SharedTextPolicy

data class UserSharedContent(
    val text: BoundedSharedText?,
    val imageUri: Uri?,
)

class SharedContentRejected(message: String) : IllegalArgumentException(message)

object SharedIntentParser {
    fun parse(intent: Intent): UserSharedContent {
        if (intent.action != Intent.ACTION_SEND) throw SharedContentRejected("Only explicit single-item shares are supported")

        val text = (intent.getCharSequenceExtra(Intent.EXTRA_TEXT) ?: intent.getStringExtra(Intent.EXTRA_SUBJECT))
            ?.let(SharedTextPolicy::boundAndRedact)
        @Suppress("DEPRECATION")
        val imageUri = intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)

        if (imageUri != null && imageUri.scheme != "content") {
            throw SharedContentRejected("Shared images must use a content URI")
        }
        if (text == null && imageUri == null) throw SharedContentRejected("The shared item has no supported content")
        return UserSharedContent(text, imageUri)
    }
}