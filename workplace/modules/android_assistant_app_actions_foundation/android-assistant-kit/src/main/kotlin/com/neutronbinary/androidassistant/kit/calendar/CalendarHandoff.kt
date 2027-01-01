package com.neutronbinary.androidassistant.kit.calendar

import android.content.Intent
import android.provider.CalendarContract

data class CalendarEventDraft(
    val title: String,
    val startTimeMillis: Long? = null,
    val endTimeMillis: Long? = null,
)

object CalendarHandoff {
    fun createInsertIntent(draft: CalendarEventDraft): Intent {
        val title = draft.title.trim()
        require(title.isNotEmpty() && title.length <= 160)
        require(draft.startTimeMillis == null || draft.startTimeMillis >= 0)
        require(draft.endTimeMillis == null || draft.endTimeMillis >= 0)
        if (draft.startTimeMillis != null && draft.endTimeMillis != null) {
            require(draft.endTimeMillis > draft.startTimeMillis)
        }

        return Intent(Intent.ACTION_INSERT).apply {
            data = CalendarContract.Events.CONTENT_URI
            putExtra(CalendarContract.Events.TITLE, title)
            draft.startTimeMillis?.let { putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, it) }
            draft.endTimeMillis?.let { putExtra(CalendarContract.EXTRA_EVENT_END_TIME, it) }
        }
    }
}