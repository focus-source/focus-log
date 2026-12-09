package com.focuslog.focus_log.calendar

import android.Manifest
import android.content.ContentUris
import android.content.Context
import android.content.pm.PackageManager
import android.provider.CalendarContract
import androidx.core.content.ContextCompat
import com.focuslog.focus_log.CalendarApi
import com.focuslog.focus_log.CalendarEventPayload
import java.time.Instant

/**
 * Reads upcoming non-all-day calendar events via Android CalendarContract (QA-06).
 * Returns an empty list gracefully if READ_CALENDAR permission has not been granted.
 */
class CalendarBridge(
  private val context: Context,
) : CalendarApi {

  override suspend fun listUpcomingEvents(
    startEpochMs: Long,
    endEpochMs: Long,
  ): List<CalendarEventPayload> {
    val hasPermission = ContextCompat.checkSelfPermission(
      context,
      Manifest.permission.READ_CALENDAR,
    ) == PackageManager.PERMISSION_GRANTED
    if (!hasPermission || endEpochMs <= startEpochMs) {
      return emptyList()
    }

    val builder = CalendarContract.Instances.CONTENT_URI.buildUpon()
    ContentUris.appendId(builder, startEpochMs)
    ContentUris.appendId(builder, endEpochMs)

    val projection = arrayOf(
      CalendarContract.Instances.TITLE,
      CalendarContract.Instances.BEGIN,
      CalendarContract.Instances.END,
      CalendarContract.Instances.ALL_DAY,
      CalendarContract.Instances.SELF_ATTENDEE_STATUS,
    )

    val events = mutableListOf<CalendarEventPayload>()
    val cursor = try {
      context.contentResolver.query(
        builder.build(),
        projection,
        null,
        null,
        "${CalendarContract.Instances.BEGIN} ASC",
      )
    } catch (_: SecurityException) {
      null
    }

    cursor?.use { c ->
      val titleIdx = c.getColumnIndex(CalendarContract.Instances.TITLE)
      val beginIdx = c.getColumnIndex(CalendarContract.Instances.BEGIN)
      val endIdx = c.getColumnIndex(CalendarContract.Instances.END)
      val allDayIdx = c.getColumnIndex(CalendarContract.Instances.ALL_DAY)
      val statusIdx = c.getColumnIndex(CalendarContract.Instances.SELF_ATTENDEE_STATUS)

      while (c.moveToNext()) {
        val isAllDay = allDayIdx >= 0 && c.getInt(allDayIdx) == 1
        val attendeeStatus = if (statusIdx >= 0) c.getInt(statusIdx) else 0
        if (isAllDay || attendeeStatus == CalendarContract.Attendees.ATTENDEE_STATUS_DECLINED) {
          continue
        }
        val title = (if (titleIdx >= 0) c.getString(titleIdx) else null)?.trim()
          .takeUnless { it.isNullOrEmpty() } ?: "Calendar event"
        val beginMs = if (beginIdx >= 0) c.getLong(beginIdx) else startEpochMs
        val endMs = if (endIdx >= 0) c.getLong(endIdx) else beginMs + 1800_000L

        events.add(
          CalendarEventPayload(
            title = title,
            startsAtIso = Instant.ofEpochMilli(beginMs).toString(),
            endsAtIso = Instant.ofEpochMilli(endMs).toString(),
          ),
        )
      }
    }

    return events
  }
}
