import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/core/bridges/native_bridge_controller.dart';
import 'package:focus_log/core/bridges/native_bridges.g.dart';
import 'package:focus_log/core/services/soundscape_service.dart';
import 'package:focus_log/data/db/app_database.dart';

class ActiveSessionViewModel extends ChangeNotifier {
  ActiveSessionViewModel({
    required this.dependencies,
    required this.window,
    required this.keepBlocklistOnBreak,
  }) : _remainingSec = window.suggestedFocusSec;

  final AppDependencies dependencies;
  final FocusWindow window;
  final bool keepBlocklistOnBreak;

  Timer? _timer;
  int _remainingSec;
  int get remainingSec => _remainingSec;

  int _elapsedFocusSec = 0;
  int get elapsedFocusSec => _elapsedFocusSec;

  int _interruptionCount = 0;
  int get interruptionCount => _interruptionCount;

  bool _isPaused = false;
  bool get isPaused => _isPaused;

  AmbientSoundscape get activeSoundscape =>
      dependencies.soundscapeService.active;

  String get loadBadge => switch (window.cognitiveLoad) {
    'deep_creative' => 'Deep',
    'analytical' => 'Analytical',
    _ => 'Routine',
  };

  void startTimer() {
    _timer?.cancel();
    _isPaused = false;
    unawaited(_syncNativeFocusSetup());
    _syncLiveTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (_isPaused) {
        return;
      }
      if (_remainingSec > 0) {
        _remainingSec -= 1;
        _elapsedFocusSec += 1;
        if (_remainingSec % 5 == 0 || _remainingSec == 0) {
          _syncLiveTimer();
        }
        notifyListeners();
      } else {
        t.cancel();
      }
    });
    notifyListeners();
  }

  Future<void> _syncNativeFocusSetup() async {
    final voiceService = dependencies.voiceCaptureService;
    if (voiceService is PigeonVoiceCaptureService) {
      await voiceService.prewarm();
    }

    if (window.blocklistEnabled) {
      final allRules = await dependencies.blockRuleRepository.listActiveRules(
        dependencies.currentUserId,
      );
      final selectedIds =
          (jsonDecode(window.selectedAppRuleIdsJson) as List<Object?>)
              .whereType<String>()
              .toSet();
      final payloads = allRules
          .where(
            (AppBlockRule r) =>
                selectedIds.isEmpty || selectedIds.contains(r.id),
          )
          .map(
            (AppBlockRule r) => ShieldRulePayload(
              ruleId: r.id,
              label: r.label,
              packageTokens: (jsonDecode(r.platformAppTokensJson) as List<Object?>)
                  .whereType<String>()
                  .toList(),
              mode: r.mode,
              keepActiveOnBreak: keepBlocklistOnBreak || r.keepActiveOnBreak,
              endsAtEpochMs: r.endsAt == null
                  ? null
                  : DateTime.tryParse(r.endsAt!)?.millisecondsSinceEpoch,
            ),
          )
          .toList();
      if (payloads.isNotEmpty) {
        await dependencies.appShieldBridge.applyShieldRules(payloads);
      }
    }
  }

  void _syncLiveTimer() {
    unawaited(
      dependencies.liveTimerBridge.startOrUpdateTimer(
        LiveTimerState(
          windowId: window.id,
          objective: window.aiSuggestedObjective ?? window.taskTitle,
          cognitiveLoadLabel: loadBadge,
          remainingSec: _remainingSec,
          isPaused: _isPaused,
          shieldsActive: window.blocklistEnabled,
          isBreak: false,
        ),
      ),
    );
  }

  void pauseForInterruption() {
    _isPaused = true;
    unawaited(dependencies.soundscapeService.pauseForCapture());
    _syncLiveTimer();
    notifyListeners();
  }

  void resumeAfterInterruption({required bool loggedInterruption}) {
    if (loggedInterruption) {
      _interruptionCount += 1;
    }
    _isPaused = false;
    unawaited(dependencies.soundscapeService.resumeAfterCapture());
    _syncLiveTimer();
    notifyListeners();
  }

  Future<void> selectSoundscape(AmbientSoundscape soundscape) async {
    await dependencies.soundscapeService.select(soundscape);
    notifyListeners();
  }

  Future<FocusWindow> finishWindow({required String status}) async {
    _timer?.cancel();
    _timer = null;
    await dependencies.soundscapeService.stop();
    await dependencies.liveTimerBridge.endTimer();
    if (status == 'ended_early') {
      await dependencies.appShieldBridge.clearFocusWindowShields(
        keepBreakShields: false,
      );
    }
    final actual = _elapsedFocusSec > 0
        ? _elapsedFocusSec
        : (window.suggestedFocusSec - _remainingSec).clamp(
            0,
            window.suggestedFocusSec,
          );
    final finished = await dependencies.focusWindowRepository.finishFocusWindow(
      windowId: window.id,
      status: status,
      actualFocusSec: actual,
    );
    dependencies.syncLifecycleCoordinator.scheduleSync();
    return finished;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
