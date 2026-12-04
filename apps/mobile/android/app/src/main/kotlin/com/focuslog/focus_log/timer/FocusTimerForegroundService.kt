package com.focuslog.focus_log.timer

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import com.focuslog.focus_log.LiveTimerApi
import com.focuslog.focus_log.LiveTimerState
import com.focuslog.focus_log.MainActivity
import java.util.Locale

class FocusTimerBridge(
  private val context: Context,
) : LiveTimerApi {

  override fun startOrUpdateTimer(state: LiveTimerState) {
    val intent = Intent(context, FocusTimerForegroundService::class.java).apply {
      action = FocusTimerForegroundService.ACTION_UPDATE
      putExtra(FocusTimerForegroundService.EXTRA_WINDOW_ID, state.windowId)
      putExtra(FocusTimerForegroundService.EXTRA_OBJECTIVE, state.objective)
      putExtra(FocusTimerForegroundService.EXTRA_LOAD_LABEL, state.cognitiveLoadLabel)
      putExtra(FocusTimerForegroundService.EXTRA_REMAINING_SEC, state.remainingSec)
      putExtra(FocusTimerForegroundService.EXTRA_IS_PAUSED, state.isPaused)
      putExtra(FocusTimerForegroundService.EXTRA_SHIELDS_ACTIVE, state.shieldsActive)
      putExtra(FocusTimerForegroundService.EXTRA_IS_BREAK, state.isBreak)
    }
    ContextCompat.startForegroundService(context, intent)
  }

  override fun endTimer() {
    val intent = Intent(context, FocusTimerForegroundService::class.java).apply {
      action = FocusTimerForegroundService.ACTION_STOP
    }
    context.startService(intent)
  }
}

/**
 * Persistent foreground notification service exposing remaining focus/break time
 * and a lock-screen "I Got Interrupted" quick action (QA-07, QA-09).
 */
class FocusTimerForegroundService : Service() {

  companion object {
    const val CHANNEL_ID = "focus_log_live_timer"
    const val NOTIFICATION_ID = 4107

    const val ACTION_UPDATE = "com.focuslog.focus_log.ACTION_TIMER_UPDATE"
    const val ACTION_STOP = "com.focuslog.focus_log.ACTION_TIMER_STOP"
    const val ACTION_INTERRUPTED = "com.focuslog.focus_log.ACTION_TIMER_INTERRUPTED"

    const val EXTRA_WINDOW_ID = "window_id"
    const val EXTRA_OBJECTIVE = "objective"
    const val EXTRA_LOAD_LABEL = "load_label"
    const val EXTRA_REMAINING_SEC = "remaining_sec"
    const val EXTRA_IS_PAUSED = "is_paused"
    const val EXTRA_SHIELDS_ACTIVE = "shields_active"
    const val EXTRA_IS_BREAK = "is_break"

    @Volatile
    var onLockScreenInterruptedListener: ((String) -> Unit)? = null
  }

  private var currentWindowId: String = ""

  override fun onBind(intent: Intent?): IBinder? = null

  override fun onCreate() {
    super.onCreate()
    ensureChannel()
  }

  override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
    when (intent?.action) {
      ACTION_STOP -> {
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
        return START_NOT_STICKY
      }
      ACTION_INTERRUPTED -> {
        val windowId = intent.getStringExtra(EXTRA_WINDOW_ID) ?: currentWindowId
        onLockScreenInterruptedListener?.invoke(windowId)
        return START_STICKY
      }
      else -> {
        currentWindowId = intent?.getStringExtra(EXTRA_WINDOW_ID) ?: currentWindowId
        val objective = intent?.getStringExtra(EXTRA_OBJECTIVE) ?: "Focus Window"
        val loadLabel = intent?.getStringExtra(EXTRA_LOAD_LABEL) ?: "Focus"
        val remainingSec = intent?.getLongExtra(EXTRA_REMAINING_SEC, 0L) ?: 0L
        val isPaused = intent?.getBooleanExtra(EXTRA_IS_PAUSED, false) ?: false
        val shieldsActive = intent?.getBooleanExtra(EXTRA_SHIELDS_ACTIVE, false) ?: false
        val isBreak = intent?.getBooleanExtra(EXTRA_IS_BREAK, false) ?: false

        val notification = buildNotification(
          windowId = currentWindowId,
          objective = objective,
          loadLabel = loadLabel,
          remainingSec = remainingSec,
          isPaused = isPaused,
          shieldsActive = shieldsActive,
          isBreak = isBreak,
        )
        startForeground(NOTIFICATION_ID, notification)
        return START_STICKY
      }
    }
  }

  private fun ensureChannel() {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
      val manager = getSystemService(NotificationManager::class.java) ?: return
      val existing = manager.getNotificationChannel(CHANNEL_ID)
      if (existing == null) {
        val channel = NotificationChannel(
          CHANNEL_ID,
          "Focus Timer & Interruption Controls",
          NotificationManager.IMPORTANCE_LOW,
        ).apply {
          description = "Displays active focus/break timer and quick interruption trigger"
          setShowBadge(false)
        }
        manager.createNotificationChannel(channel)
      }
    }
  }

  private fun buildNotification(
    windowId: String,
    objective: String,
    loadLabel: String,
    remainingSec: Long,
    isPaused: Boolean,
    shieldsActive: Boolean,
    isBreak: Boolean,
  ): Notification {
    val mins = (remainingSec / 60L).coerceAtLeast(0L)
    val secs = (remainingSec % 60L).coerceAtLeast(0L)
    val clock = String.format(Locale.US, "%02d:%02d", mins, secs)

    val title = when {
      isPaused -> "Focus Paused · $clock"
      isBreak -> "Restorative Break · $clock"
      else -> "$objective · $clock"
    }
    val shieldText = if (shieldsActive) "Shield Active" else "Shields Off"
    val body = "$loadLabel · $shieldText"

    val openIntent = Intent(this, MainActivity::class.java).apply {
      this.flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
    }
    val openPending = PendingIntent.getActivity(
      this,
      0,
      openIntent,
      PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    val builder = NotificationCompat.Builder(this, CHANNEL_ID)
      .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
      .setContentTitle(title)
      .setContentText(body)
      .setContentIntent(openPending)
      .setOngoing(true)
      .setOnlyAlertOnce(true)
      .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)

    if (!isBreak && !isPaused) {
      val interruptedIntent = Intent(this, FocusTimerForegroundService::class.java).apply {
        action = ACTION_INTERRUPTED
        putExtra(EXTRA_WINDOW_ID, windowId)
      }
      val interruptedPending = PendingIntent.getService(
        this,
        1,
        interruptedIntent,
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
      )
      builder.addAction(
        android.R.drawable.ic_btn_speak_now,
        "I Got Interrupted",
        interruptedPending,
      )
    }

    return builder.build()
  }
}
