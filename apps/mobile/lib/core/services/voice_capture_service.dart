import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:focus_log/core/services/permission_service.dart';

enum VoiceCaptureStatus {
  idle,
  listening,
  stopped,
  permissionDenied,
}

abstract class VoiceCaptureService extends ChangeNotifier {
  VoiceCaptureStatus get status;
  int get elapsedSec;
  String? get lastAudioPath;
  Future<bool> startCapture({int maxDurationSec = 15});
  Future<String?> stopCapture();
}

/// Simulated <300ms voice capture controller enforcing the 15s max cap (QA-09, QA-10).
/// Replaced/backed by Pigeon `AudioCaptureApi` in Phase 5.
class SimulatedVoiceCaptureService extends VoiceCaptureService {
  SimulatedVoiceCaptureService({
    required this.permissionService,
    this.simulatedAudioPath = 'local://audio/interruption_clip.m4a',
  });

  final AppPermissionService permissionService;
  final String simulatedAudioPath;

  VoiceCaptureStatus _status = VoiceCaptureStatus.idle;
  int _elapsedSec = 0;
  String? _lastAudioPath;
  Timer? _timer;

  @override
  VoiceCaptureStatus get status => _status;

  @override
  int get elapsedSec => _elapsedSec;

  @override
  String? get lastAudioPath => _lastAudioPath;

  @override
  Future<bool> startCapture({int maxDurationSec = 15}) async {
    final permStatus = await permissionService.status(AppPermission.microphone);
    if (permStatus == AppPermissionStatus.denied) {
      _status = VoiceCaptureStatus.permissionDenied;
      notifyListeners();
      return false;
    }
    if (permStatus == AppPermissionStatus.notDetermined) {
      final requested = await permissionService.request(
        AppPermission.microphone,
      );
      if (requested != AppPermissionStatus.granted) {
        _status = VoiceCaptureStatus.permissionDenied;
        notifyListeners();
        return false;
      }
    }

    _timer?.cancel();
    _elapsedSec = 0;
    _lastAudioPath = simulatedAudioPath;
    _status = VoiceCaptureStatus.listening;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _elapsedSec += 1;
      if (_elapsedSec >= maxDurationSec) {
        timer.cancel();
        _status = VoiceCaptureStatus.stopped;
      }
      notifyListeners();
    });

    return true;
  }

  @override
  Future<String?> stopCapture() async {
    _timer?.cancel();
    _timer = null;
    if (_status == VoiceCaptureStatus.listening) {
      _status = VoiceCaptureStatus.stopped;
      notifyListeners();
    }
    return _lastAudioPath;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
