import 'dart:async';

import 'package:flutter/services.dart';

import 'package:focus_log/core/bridges/native_bridges.g.dart';
import 'package:focus_log/core/heuristics/local_heuristics.dart';
import 'package:focus_log/core/services/calendar_service.dart';
import 'package:focus_log/core/services/permission_service.dart';
import 'package:focus_log/core/services/voice_capture_service.dart';

abstract interface class LiveTimerBridge {
  Future<void> startOrUpdateTimer(LiveTimerState state);
  Future<void> endTimer();
}

abstract interface class AppShieldBridge {
  Future<void> applyShieldRules(List<ShieldRulePayload> rules);
  Future<void> clearFocusWindowShields({required bool keepBreakShields});
  Future<int> getShieldAttemptsCount(String ruleId);
  Future<ShieldDiagnostics?> getDiagnostics();
  Future<List<InstalledAppInfo>> listInstalledApps();
  Future<void> openSystemSettings(String target);
}

bool _isUnregisteredChannelError(PlatformException err) =>
    err.code == 'channel-error';

class PigeonLiveTimerBridge implements LiveTimerBridge {
  PigeonLiveTimerBridge({LiveTimerApi? api}) : _api = api ?? LiveTimerApi();

  final LiveTimerApi _api;

  @override
  Future<void> startOrUpdateTimer(LiveTimerState state) async {
    try {
      await _api.startOrUpdateTimer(state);
    } on MissingPluginException {
      // Host platform does not register native timer.
    } on PlatformException catch (err) {
      if (!_isUnregisteredChannelError(err)) {
        rethrow;
      }
    }
  }

  @override
  Future<void> endTimer() async {
    try {
      await _api.endTimer();
    } on MissingPluginException {
      // No-op on non-mobile host.
    } on PlatformException catch (err) {
      if (!_isUnregisteredChannelError(err)) {
        rethrow;
      }
    }
  }
}

class InMemoryLiveTimerBridge implements LiveTimerBridge {
  final List<LiveTimerState> updates = <LiveTimerState>[];
  int endCalls = 0;

  LiveTimerState? get latestState => updates.isEmpty ? null : updates.last;

  @override
  Future<void> startOrUpdateTimer(LiveTimerState state) async {
    updates.add(state);
  }

  @override
  Future<void> endTimer() async {
    endCalls += 1;
  }
}

class PigeonAppShieldBridge implements AppShieldBridge {
  PigeonAppShieldBridge({AppShieldApi? api}) : _api = api ?? AppShieldApi();

  final AppShieldApi _api;

  @override
  Future<void> applyShieldRules(List<ShieldRulePayload> rules) async {
    try {
      await _api.applyShieldRules(rules);
    } on MissingPluginException {
      // No-op on non-mobile host.
    } on PlatformException catch (err) {
      if (!_isUnregisteredChannelError(err)) {
        rethrow;
      }
    }
  }

  @override
  Future<void> clearFocusWindowShields({required bool keepBreakShields}) async {
    try {
      await _api.clearFocusWindowShields(keepBreakShields);
    } on MissingPluginException {
      // No-op on non-mobile host.
    } on PlatformException catch (err) {
      if (!_isUnregisteredChannelError(err)) {
        rethrow;
      }
    }
  }

  @override
  Future<int> getShieldAttemptsCount(String ruleId) async {
    try {
      return await _api.getShieldAttemptsCount(ruleId);
    } on MissingPluginException {
      return 0;
    } on PlatformException catch (err) {
      if (_isUnregisteredChannelError(err)) {
        return 0;
      }
      rethrow;
    }
  }

  @override
  Future<ShieldDiagnostics?> getDiagnostics() async {
    try {
      return await _api.getDiagnostics();
    } on MissingPluginException {
      return null;
    } on PlatformException catch (err) {
      if (_isUnregisteredChannelError(err)) {
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<List<InstalledAppInfo>> listInstalledApps() async {
    try {
      return await _api.listInstalledApps();
    } on MissingPluginException {
      return const <InstalledAppInfo>[];
    } on PlatformException catch (err) {
      if (_isUnregisteredChannelError(err)) {
        return const <InstalledAppInfo>[];
      }
      rethrow;
    }
  }

  @override
  Future<void> openSystemSettings(String target) async {
    try {
      await _api.openSystemSettings(target);
    } on MissingPluginException {
      // No-op on non-mobile host.
    } on PlatformException catch (err) {
      if (!_isUnregisteredChannelError(err)) {
        rethrow;
      }
    }
  }
}

class InMemoryAppShieldBridge implements AppShieldBridge {
  final Map<String, ShieldRulePayload> activeRules =
      <String, ShieldRulePayload>{};
  final Map<String, int> attemptsByRule = <String, int>{};
  final List<String> openedTargets = <String>[];
  List<InstalledAppInfo> installedApps = <InstalledAppInfo>[];

  @override
  Future<void> applyShieldRules(List<ShieldRulePayload> rules) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    for (final rule in rules) {
      final expired =
          rule.endsAtEpochMs != null && rule.endsAtEpochMs! <= nowMs;
      if (rule.packageTokens.isEmpty || expired) {
        activeRules.remove(rule.ruleId);
      } else {
        activeRules[rule.ruleId] = rule;
      }
    }
  }

  int recordAttempt(String ruleId) {
    final next = (attemptsByRule[ruleId] ?? 0) + 1;
    attemptsByRule[ruleId] = next;
    return next;
  }

  @override
  Future<void> clearFocusWindowShields({required bool keepBreakShields}) async {
    activeRules.removeWhere((String _, ShieldRulePayload rule) {
      return rule.mode == 'focus_window' &&
          !(keepBreakShields && rule.keepActiveOnBreak);
    });
  }

  @override
  Future<int> getShieldAttemptsCount(String ruleId) async {
    return attemptsByRule[ruleId] ?? 0;
  }

  @override
  Future<ShieldDiagnostics?> getDiagnostics() async {
    return ShieldDiagnostics(
      usageStatsGranted: true,
      accessibilityEnabled: true,
      notificationsGranted: true,
      microphoneGranted: true,
      batteryOptimizationIgnored: true,
    );
  }

  @override
  Future<List<InstalledAppInfo>> listInstalledApps() async {
    return List<InstalledAppInfo>.unmodifiable(installedApps);
  }

  @override
  Future<void> openSystemSettings(String target) async {
    openedTargets.add(target);
  }
}

/// Pigeon-backed OS calendar reader (Android CalendarContract / iOS EventKit)
/// for QA-06 non-blocking conflict warnings.
class PigeonCalendarService implements CalendarService {
  PigeonCalendarService({CalendarApi? api}) : _api = api ?? CalendarApi();

  final CalendarApi _api;

  @override
  Future<List<LocalCalendarConflict>> fetchUpcomingConflicts({
    required DateTime start,
    required Duration window,
  }) async {
    final startUtc = start.toUtc();
    final endUtc = startUtc.add(window);
    try {
      final events = await _api.listUpcomingEvents(
        startUtc.millisecondsSinceEpoch,
        endUtc.millisecondsSinceEpoch,
      );
      return events
          .map(
            (e) => LocalCalendarConflict(
              title: e.title,
              startsAt: e.startsAtIso,
              endsAt: e.endsAtIso,
            ),
          )
          .toList();
    } on MissingPluginException {
      return const <LocalCalendarConflict>[];
    } on PlatformException catch (err) {
      if (_isUnregisteredChannelError(err)) {
        return const <LocalCalendarConflict>[];
      }
      rethrow;
    }
  }
}

/// Pigeon-backed [VoiceCaptureService] providing <300ms pre-warmed native recording
/// and handling silence/max-duration auto-stop callbacks from Android/iOS.
class PigeonVoiceCaptureService extends VoiceCaptureService
    implements NativeBridgeCallbackApi {
  PigeonVoiceCaptureService({
    AudioCaptureApi? api,
    this.onLockScreenInterruptedEvent,
    this.onShieldAttemptBlockedEvent,
  }) : _api = api ?? AudioCaptureApi();

  final AudioCaptureApi _api;
  final void Function(String windowId)? onLockScreenInterruptedEvent;
  final void Function(String packageName, String ruleId)?
  onShieldAttemptBlockedEvent;

  final StreamController<String> _lockScreenInterruptionController =
      StreamController<String>.broadcast();
  Stream<String> get lockScreenInterruptions =>
      _lockScreenInterruptionController.stream;

  final StreamController<({String packageName, String ruleId})>
  _shieldAttemptController =
      StreamController<({String packageName, String ruleId})>.broadcast();
  Stream<({String packageName, String ruleId})> get shieldAttemptBlocks =>
      _shieldAttemptController.stream;

  VoiceCaptureStatus _status = VoiceCaptureStatus.idle;
  int _elapsedSec = 0;
  String? _lastAudioPath;
  int? _lastStartLatencyMs;
  AudioCaptureResult? _lastCaptureResult;
  Timer? _elapsedTimer;

  @override
  VoiceCaptureStatus get status => _status;

  @override
  int get elapsedSec => _elapsedSec;

  @override
  String? get lastAudioPath => _lastAudioPath;

  int? get lastStartLatencyMs => _lastStartLatencyMs;
  AudioCaptureResult? get lastCaptureResult => _lastCaptureResult;

  void attachCallbacks({BinaryMessenger? binaryMessenger}) {
    NativeBridgeCallbackApi.setUp(this, binaryMessenger: binaryMessenger);
  }

  Future<int?> prewarm() async {
    try {
      return await _api.prewarmRecorder();
    } on PlatformException catch (err) {
      if (err.code == 'MIC_PERMISSION_DENIED') {
        _status = VoiceCaptureStatus.permissionDenied;
        notifyListeners();
        return null;
      }
      if (_isUnregisteredChannelError(err)) {
        return null;
      }
      rethrow;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<bool> startCapture({
    int maxDurationSec = 15,
    int silenceTimeoutMs = 2000,
  }) async {
    try {
      final latencyMs = await _api.startInterruptionCapture(
        maxDurationSec,
        silenceTimeoutMs,
      );
      _lastStartLatencyMs = latencyMs;
      _elapsedSec = 0;
      _status = VoiceCaptureStatus.listening;
      _elapsedTimer?.cancel();
      _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        _elapsedSec += 1;
        notifyListeners();
      });
      notifyListeners();
      return true;
    } on PlatformException catch (err) {
      if (err.code == 'MIC_PERMISSION_DENIED') {
        _status = VoiceCaptureStatus.permissionDenied;
        notifyListeners();
        return false;
      }
      if (_isUnregisteredChannelError(err)) {
        _status = VoiceCaptureStatus.stopped;
        notifyListeners();
        return false;
      }
      rethrow;
    } on MissingPluginException {
      _status = VoiceCaptureStatus.stopped;
      notifyListeners();
      return false;
    }
  }

  @override
  Future<String?> stopCapture() async {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    if (_status != VoiceCaptureStatus.listening) {
      return _lastAudioPath;
    }
    try {
      final result = await _api.stopInterruptionCapture();
      _lastCaptureResult = result;
      _lastAudioPath = result.filePath.isEmpty ? null : result.filePath;
      _status = VoiceCaptureStatus.stopped;
      notifyListeners();
      return _lastAudioPath;
    } on MissingPluginException {
      _status = VoiceCaptureStatus.stopped;
      notifyListeners();
      return _lastAudioPath;
    } on PlatformException catch (err) {
      if (_isUnregisteredChannelError(err)) {
        _status = VoiceCaptureStatus.stopped;
        notifyListeners();
        return _lastAudioPath;
      }
      rethrow;
    }
  }

  @override
  void onAutoCaptureStopped(AudioCaptureResult result) {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    _lastCaptureResult = result;
    _lastAudioPath = result.filePath.isEmpty ? null : result.filePath;
    _status = VoiceCaptureStatus.stopped;
    notifyListeners();
  }

  @override
  void onLockScreenInterrupted(String windowId) {
    if (!_lockScreenInterruptionController.isClosed) {
      _lockScreenInterruptionController.add(windowId);
    }
    onLockScreenInterruptedEvent?.call(windowId);
  }

  @override
  void onShieldAttemptBlocked(String packageName, String ruleId) {
    if (!_shieldAttemptController.isClosed) {
      _shieldAttemptController.add((
        packageName: packageName,
        ruleId: ruleId,
      ));
    }
    onShieldAttemptBlockedEvent?.call(packageName, ruleId);
  }

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    unawaited(_lockScreenInterruptionController.close());
    unawaited(_shieldAttemptController.close());
    unawaited(_releaseSafely());
    super.dispose();
  }

  Future<void> _releaseSafely() async {
    try {
      await _api.releaseRecorder();
    } on MissingPluginException {
      // Ignore on non-mobile hosts.
    } on PlatformException catch (err) {
      if (!_isUnregisteredChannelError(err)) {
        rethrow;
      }
    }
  }
}

/// Permission reader backed by native [AppShieldBridge.getDiagnostics].
class PigeonPermissionService implements AppPermissionService {
  PigeonPermissionService({required this.shieldBridge});

  final AppShieldBridge shieldBridge;

  @override
  Future<AppPermissionStatus> status(AppPermission permission) async {
    final diagnostics = await shieldBridge.getDiagnostics();
    if (diagnostics == null) {
      return AppPermissionStatus.notDetermined;
    }
    final granted = switch (permission) {
      AppPermission.microphone => diagnostics.microphoneGranted,
      AppPermission.notifications => diagnostics.notificationsGranted,
      AppPermission.appBlocking =>
        diagnostics.usageStatsGranted && diagnostics.accessibilityEnabled,
      AppPermission.calendar => false,
    };
    return granted ? AppPermissionStatus.granted : AppPermissionStatus.denied;
  }

  @override
  Future<AppPermissionStatus> request(AppPermission permission) async {
    final current = await status(permission);
    if (current == AppPermissionStatus.granted) {
      return current;
    }
    final target = switch (permission) {
      AppPermission.microphone => 'app_details',
      AppPermission.notifications => 'notifications',
      AppPermission.appBlocking => 'accessibility',
      AppPermission.calendar => 'app_details',
    };
    await shieldBridge.openSystemSettings(target);
    return status(permission);
  }

  @override
  Future<bool> openSystemSettings() async {
    await shieldBridge.openSystemSettings('app_details');
    return true;
  }
}
