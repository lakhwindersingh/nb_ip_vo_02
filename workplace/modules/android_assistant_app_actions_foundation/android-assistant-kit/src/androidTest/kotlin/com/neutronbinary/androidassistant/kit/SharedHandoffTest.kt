package com.neutronbinary.androidassistant.kit

import android.content.Intent
import android.net.Uri
import android.provider.CalendarContract
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.neutronbinary.androidassistant.kit.calendar.CalendarEventDraft
import com.neutronbinary.androidassistant.kit.calendar.CalendarHandoff
import com.neutronbinary.androidassistant.kit.sharing.SharedContentRejected
import com.neutronbinary.androidassistant.kit.sharing.SharedIntentParser
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class SharedHandoffTest {
    @Test
    fun explicitTextSharesAreBoundedAndRedacted() {
        val intent = Intent(Intent.ACTION_SEND)
            .setType("text/plain")
            .putExtra(Intent.EXTRA_TEXT, "Reach me at player@example.com")

        val shared = SharedIntentParser.parse(intent)

        assertTrue(shared.text?.text?.contains("[redacted email]") == true)
        assertEquals(null, shared.imageUri)
    }

    @Test
    fun fileUrisAndEmptySharesAreRejected() {
        val fileShare = Intent(Intent.ACTION_SEND)
            .putExtra(Intent.EXTRA_STREAM, Uri.fromFile(java.io.File("/tmp/shared-image.png")))
        val emptyShare = Intent(Intent.ACTION_SEND)

        assertThrows(SharedContentRejected::class.java) { SharedIntentParser.parse(fileShare) }
        assertThrows(SharedContentRejected::class.java) { SharedIntentParser.parse(emptyShare) }
    }

    @Test
    fun calendarHandoffCreatesUserConfirmedInsertIntentWithoutAccessFlags() {
        val intent = CalendarHandoff.createInsertIntent(
            CalendarEventDraft("  Puzzle time  ", 1_000, 2_000),
        )

        assertEquals(Intent.ACTION_INSERT, intent.action)
        assertEquals(CalendarContract.Events.CONTENT_URI, intent.data)
        assertEquals("Puzzle time", intent.getStringExtra(CalendarContract.Events.TITLE))
        assertEquals(0, intent.flags and (Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION))
        assertFalse(intent.hasExtra("calendarId"))
    }
}