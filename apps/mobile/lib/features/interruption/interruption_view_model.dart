import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/core/bridges/native_bridge_controller.dart';
import 'package:focus_log/core/services/voice_capture_service.dart';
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
  bool _isFinalizing = false;
  bool _captureStarted = false;
  bool _listeningToVoiceService = false;

  void _handleVoiceServiceChanged() {
    if (_captureStarted &&
        _stage == InterruptionStage.capturing &&
        !_isFinalizing &&
        dependencies.voiceCaptureService.status == VoiceCaptureStatus.stopped) {
      unawaited(finishCaptureAndParse());
    }
  }

  Future<void> beginCapture() async {
    _interruptionTimer?.cancel();
    _interruptionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _interruptionElapsedSec += 1;
      notifyListeners();
    });

    _captureStarted = false;
    final started = await dependencies.voiceCaptureService.startCapture(
      maxDurationSec: 15,
    );
    if (!started) {
      _stage = InterruptionStage.micDeniedFallback;
    } else {
      _captureStarted = true;
      _stage = InterruptionStage.capturing;
      if (!_listeningToVoiceService) {
        dependencies.voiceCaptureService.addListener(
          _handleVoiceServiceChanged,
        );
        _listeningToVoiceService = true;
      }
      if (dependencies.voiceCaptureService.status ==
              VoiceCaptureStatus.stopped &&
          !_isFinalizing) {
        unawaited(finishCaptureAndParse());
      }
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
    if (_isFinalizing || _stage == InterruptionStage.parsedBrief) {
      return;
    }
    _isFinalizing = true;
    try {
      _localAudioPath = await dependencies.voiceCaptureService.stopCapture();
      final effectiveTranscript =
          (overrideTranscript ?? _transcriptInput).trim();
      final voiceService = dependencies.voiceCaptureService;
      final captureResult = voiceService is PigeonVoiceCaptureService
          ? voiceService.lastCaptureResult
          : null;
      final effectiveAudioBytes = _stage == InterruptionStage.capturing
          ? (captureResult?.bytesWritten ?? 1024)
          : 0;
      final effectiveMimeType = captureResult?.mimeType ?? 'audio/mp4';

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
        audioMimeType: effectiveMimeType,
        audioBytes: effectiveAudioBytes,
      );

      _selectedCategory = _recorded!.interruptionLog.aiCategory ?? 'other';
      _stage = InterruptionStage.parsedBrief;
      dependencies.syncLifecycleCoordinator.scheduleSync();
      notifyListeners();
    } finally {
      _isFinalizing = false;
    }
  }

  @override
  void dispose() {
    if (_listeningToVoiceService) {
      dependencies.voiceCaptureService.removeListener(
        _handleVoiceServiceChanged,
      );
      _listeningToVoiceService = false;
    }
    _interruptionTimer?.cancel();
    _interruptionTimer = null;
    dependencies.voiceCaptureService.stopCapture();
    super.dispose();
  }
}
