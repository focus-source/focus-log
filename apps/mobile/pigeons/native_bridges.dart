import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/core/bridges/native_bridges.g.dart',
    dartOptions: DartOptions(),
    kotlinOut:
        'android/app/src/main/kotlin/com/focuslog/focus_log/NativeBridges.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.focuslog.focus_log',
    ),
    swiftOut: 'ios/Runner/NativeBridges.g.swift',
    swiftOptions: SwiftOptions(),
  ),
)
class AudioCaptureResult {
  AudioCaptureResult({
    required this.filePath,
    required this.durationMs,
    required this.startLatencyMs,
    required this.stoppedBySilence,
    required this.hitMaxDuration,
    required this.bytesWritten,
    required this.mimeType,
  });

  String filePath;
  int durationMs;
  int startLatencyMs;
  bool stoppedBySilence;
  bool hitMaxDuration;
  int bytesWritten;
  String mimeType;
}

class LiveTimerState {
  LiveTimerState({
    required this.windowId,
    required this.objective,
    required this.cognitiveLoadLabel,
    required this.remainingSec,
    required this.isPaused,
    required this.shieldsActive,
    required this.isBreak,
  });

  String windowId;
  String objective;
  String cognitiveLoadLabel;
  int remainingSec;
  bool isPaused;
  bool shieldsActive;
  bool isBreak;
}

class ShieldRulePayload {
  ShieldRulePayload({
    required this.ruleId,
    required this.label,
    required this.packageTokens,
    required this.mode,
    required this.keepActiveOnBreak,
    this.endsAtEpochMs,
  });

  String ruleId;
  String label;
  List<String> packageTokens;
  String mode;
  bool keepActiveOnBreak;
  int? endsAtEpochMs;
}

class ShieldDiagnostics {
  ShieldDiagnostics({
    required this.usageStatsGranted,
    required this.accessibilityEnabled,
    required this.notificationsGranted,
    required this.microphoneGranted,
    required this.batteryOptimizationIgnored,
  });

  bool usageStatsGranted;
  bool accessibilityEnabled;
  bool notificationsGranted;
  bool microphoneGranted;
  bool batteryOptimizationIgnored;
}

class InstalledAppInfo {
  InstalledAppInfo({
    required this.packageName,
    required this.displayName,
    required this.isSystemApp,
  });

  String packageName;
  String displayName;
  bool isSystemApp;
}

class CalendarEventPayload {
  CalendarEventPayload({
    required this.title,
    required this.startsAtIso,
    required this.endsAtIso,
  });

  String title;
  String startsAtIso;
  String endsAtIso;
}

@HostApi()
abstract class AudioCaptureApi {
  @async
  int prewarmRecorder();

  @async
  int startInterruptionCapture(int maxDurationSec, int silenceTimeoutMs);

  @async
  AudioCaptureResult stopInterruptionCapture();

  void releaseRecorder();
}

@HostApi()
abstract class LiveTimerApi {
  void startOrUpdateTimer(LiveTimerState state);

  void endTimer();
}

@HostApi()
abstract class AppShieldApi {
  void applyShieldRules(List<ShieldRulePayload> rules);

  void clearFocusWindowShields(bool keepBreakShields);

  int getShieldAttemptsCount(String ruleId);

  @async
  ShieldDiagnostics getDiagnostics();

  @async
  List<InstalledAppInfo> listInstalledApps();

  void openSystemSettings(String target);
}

@HostApi()
abstract class CalendarApi {
  @async
  List<CalendarEventPayload> listUpcomingEvents(
    int startEpochMs,
    int endEpochMs,
  );
}

@FlutterApi()
abstract class NativeBridgeCallbackApi {
  void onLockScreenInterrupted(String windowId);

  void onAutoCaptureStopped(AudioCaptureResult result);

  void onShieldAttemptBlocked(String packageName, String ruleId);
}
