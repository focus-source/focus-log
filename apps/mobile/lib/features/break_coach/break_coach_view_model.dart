import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/core/bridges/native_bridges.g.dart';
import 'package:focus_log/core/heuristics/local_heuristics.dart';
import 'package:focus_log/data/db/app_database.dart';

class BreakCoachViewModel extends ChangeNotifier {
  BreakCoachViewModel({
    required this.dependencies,
    required this.window,
    required this.interruptionCount,
    required this.keepBlocklistOnBreak,
  });

  final AppDependencies dependencies;
  final FocusWindow window;
  final int interruptionCount;
  final bool keepBlocklistOnBreak;

  Timer? _timer;
  LocalRestorativeBreakPlan? _plan;
  LocalRestorativeBreakPlan? get plan => _plan;

  BreakSession? _breakSession;
  int _remainingSec = 300;
  int get remainingSec => _remainingSec;

  int _elapsedBreakSec = 0;
  final Set<int> _checkedPromptIndices = <int>{};
  Set<int> get checkedPromptIndices => Set<int>.unmodifiable(_checkedPromptIndices);

  String? _drainRating;
  String? get drainRating => _drainRating;

  Future<void> initialize() async {
    final privacyMode = await dependencies.profileRepository.getPrivacyMode(
      dependencies.currentUserId,
    );
    final loadedPlan = await dependencies.breakSessionRepository.getBreakPlan(
      privacyMode: privacyMode,
      cognitiveLoad: window.cognitiveLoad,
      actualFocusSec: window.actualFocusSec,
      drainRating: _drainRating,
      interruptionCount: interruptionCount,
      proposedBreakSec: window.suggestedBreakSec,
      keepBlocklistActiveOnBreak: keepBlocklistOnBreak,
    );

    _plan = loadedPlan;
    _remainingSec = loadedPlan.breakSec;

    await dependencies.appShieldBridge.clearFocusWindowShields(
      keepBreakShields: keepBlocklistOnBreak,
    );
    await dependencies.liveTimerBridge.startOrUpdateTimer(
      LiveTimerState(
        windowId: window.id,
        objective: 'Restorative Break',
        cognitiveLoadLabel: 'Recovery',
        remainingSec: _remainingSec,
        isPaused: false,
        shieldsActive: keepBlocklistOnBreak,
        isBreak: true,
      ),
    );

    _breakSession = await dependencies.breakSessionRepository.startBreakSession(
      userId: dependencies.currentUserId,
      focusWindowId: window.id,
      suggestedSec: loadedPlan.breakSec,
      promptSelected: loadedPlan.resetPrompts.isNotEmpty
          ? loadedPlan.resetPrompts.first.label
          : null,
    );

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (_remainingSec > 0) {
        _remainingSec -= 1;
        _elapsedBreakSec += 1;
        notifyListeners();
      } else {
        t.cancel();
      }
    });
    notifyListeners();
  }

  void togglePrompt(int index) {
    if (_checkedPromptIndices.contains(index)) {
      _checkedPromptIndices.remove(index);
    } else {
      _checkedPromptIndices.add(index);
    }
    notifyListeners();
  }

  Future<void> setDrainRating(String rating) async {
    _drainRating = rating;
    await dependencies.focusWindowRepository.finishFocusWindow(
      windowId: window.id,
      status: window.status,
      actualFocusSec: window.actualFocusSec,
      drainRating: rating,
    );
    notifyListeners();
  }

  Future<void> finishBreak({required bool completed}) async {
    _timer?.cancel();
    _timer = null;
    await dependencies.appShieldBridge.clearFocusWindowShields(
      keepBreakShields: false,
    );
    await dependencies.liveTimerBridge.endTimer();
    if (_breakSession != null) {
      await dependencies.breakSessionRepository.completeBreakSession(
        breakId: _breakSession!.id,
        actualSec: _elapsedBreakSec,
        completed: completed,
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
