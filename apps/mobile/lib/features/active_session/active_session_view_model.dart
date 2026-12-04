import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:focus_log/app/app_dependencies.dart';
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
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (_isPaused) {
        return;
      }
      if (_remainingSec > 0) {
        _remainingSec -= 1;
        _elapsedFocusSec += 1;
        notifyListeners();
      } else {
        t.cancel();
      }
    });
    notifyListeners();
  }

  void pauseForInterruption() {
    _isPaused = true;
    notifyListeners();
  }

  void resumeAfterInterruption({required bool loggedInterruption}) {
    if (loggedInterruption) {
      _interruptionCount += 1;
    }
    _isPaused = false;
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
    final actual = _elapsedFocusSec > 0
        ? _elapsedFocusSec
        : (window.suggestedFocusSec - _remainingSec).clamp(
            0,
            window.suggestedFocusSec,
          );
    return dependencies.focusWindowRepository.finishFocusWindow(
      windowId: window.id,
      status: status,
      actualFocusSec: actual,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
