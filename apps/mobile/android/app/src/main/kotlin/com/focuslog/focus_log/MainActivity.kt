package com.focuslog.focus_log

import com.focuslog.focus_log.audio.PrewarmedAudioRecorder
import com.focuslog.focus_log.calendar.CalendarBridge
import com.focuslog.focus_log.shield.AppShieldManager
import com.focuslog.focus_log.timer.FocusTimerBridge
import com.focuslog.focus_log.timer.FocusTimerForegroundService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

class MainActivity : FlutterActivity() {
  private var audioRecorder: PrewarmedAudioRecorder? = null

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    val messenger = flutterEngine.dartExecutor.binaryMessenger
    val callbackApi = NativeBridgeCallbackApi(messenger)

    val recorder = PrewarmedAudioRecorder(applicationContext, callbackApi)
    audioRecorder = recorder
    val timerBridge = FocusTimerBridge(applicationContext)
    val shieldManager = AppShieldManager(applicationContext, callbackApi)

    FocusTimerForegroundService.onLockScreenInterruptedListener = { windowId ->
      CoroutineScope(Dispatchers.Main).launch {
        try {
          callbackApi.onLockScreenInterrupted(windowId)
        } catch (_: Throwable) {
          // Engine detached.
        }
      }
    }

    AudioCaptureApi.setUp(messenger, recorder)
    LiveTimerApi.setUp(messenger, timerBridge)
    AppShieldApi.setUp(messenger, shieldManager)
    CalendarApi.setUp(messenger, CalendarBridge(applicationContext))
  }

  override fun onDestroy() {
    FocusTimerForegroundService.onLockScreenInterruptedListener = null
    audioRecorder?.releaseRecorder()
    audioRecorder = null
    super.onDestroy()
  }
}
