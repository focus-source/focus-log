import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/data/repositories/interruption_repository.dart';

enum InterruptionStage {
  capturing,
  micDeniedFallback,
  parsedBrief,
}

class InterruptionViewModel extends ChangeNotifier {
  InterruptionViewModel({
    required this.dependencies,
    required this.window,
    required this.remainingFocusSec,
  });

  final AppDependencies dependencies;
  final FocusWindow window;
  final int remainingFocusSec;

  Timer? _interruptionTimer;
  int _interruptionElapsedSec = 0;
  int get interruptionElapsedSec => _interruptionElapsedSec;

  InterruptionStage _stage = InterruptionStage.capturing;
  InterruptionStage get stage => _stage;

  String _transcriptInput = '';
  String get transcriptInput => _transcriptInput;

  String _selectedCategory = 'other';
  String get selectedCategory => _selectedCategory;

  RecordedInterruptionResult? _recorded;
  RecordedInterruptionResult? get recorded => _recorded;

  String? _localAudioPath;

  Future<void> beginCapture() async {
    _interruptionTimer?.cancel();
    _interruptionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _interruptionElapsedSec += 1;
      notifyListeners();
    });

    final started = await dependencies.voiceCaptureService.startCapture(
      maxDurationSec: 15,
    );
    if (!started) {
      _stage = InterruptionStage.micDeniedFallback;
    } else {
      _stage = InterruptionStage.capturing;
    }
    notifyListeners();
  }

  void setTranscriptInput(String value) {
    _transcriptInput = value;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> openOsSettings() async {
    await dependencies.permissionService.openSystemSettings();
  }

  Future<void> finishCaptureAndParse({String? overrideTranscript}) async {
    _localAudioPath = await dependencies.voiceCaptureService.stopCapture();
    final effectiveTranscript =
        (overrideTranscript ?? _transcriptInput).trim();

    _recorded = await dependencies.interruptionRepository.recordInterruption(
      userId: dependencies.currentUserId,
      focusWindowId: window.id,
      taskTitle: window.taskTitle,
      sessionObjective: window.aiSuggestedObjective,
      transcript: effectiveTranscript.isEmpty ? null : effectiveTranscript,
      manualCategory: effectiveTranscript.isEmpty ? _selectedCategory : null,
      durationSec: _interruptionElapsedSec,
      remainingFocusSec: remainingFocusSec,
      resumedSession: false,
      localAudioPath:
          _stage == InterruptionStage.capturing ? _localAudioPath : null,
      audioBytes: _stage == InterruptionStage.capturing ? 1024 : 0,
    );

    _selectedCategory = _recorded!.interruptionLog.aiCategory ?? 'other';
    _stage = InterruptionStage.parsedBrief;
    notifyListeners();
  }

  @override
  void dispose() {
    _interruptionTimer?.cancel();
    _interruptionTimer = null;
    dependencies.voiceCaptureService.stopCapture();
    super.dispose();
  }
}
