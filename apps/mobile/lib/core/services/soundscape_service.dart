import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

enum AmbientSoundscape {
  off('Off', 'Silence', null),
  brownNoise('Brown Noise', 'Deep low-frequency mask', 'assets/audio/brown_noise.ogg'),
  rain('Steady Rain', 'Soft ambient rain', 'assets/audio/steady_rain.ogg'),
  softCafe('Quiet Study', 'Distant room hum', 'assets/audio/quiet_study.ogg'),
  binauralFocus('Focus Pulse', 'Gentle rhythmic drone', 'assets/audio/focus_pulse.ogg');

  const AmbientSoundscape(this.label, this.subtitle, this.assetPath);

  final String label;
  final String subtitle;
  final String? assetPath;
}

abstract class SoundscapeService extends ChangeNotifier {
  AmbientSoundscape get active;
  bool get isPlaying => active != AmbientSoundscape.off;
  Future<void> select(AmbientSoundscape soundscape);
  Future<void> stop();
  Future<void> pauseForCapture() async {}
  Future<void> resumeAfterCapture() async {}
}

/// Production ambient soundscape service backed by bundled seamless OGG loops
/// played via `just_audio` with `LoopMode.one` and automatic capture ducking.
class JustAudioSoundscapeService extends SoundscapeService {
  JustAudioSoundscapeService({AudioPlayer? player})
    : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  AmbientSoundscape _active = AmbientSoundscape.off;
  bool _pausedForCapture = false;

  @override
  AmbientSoundscape get active => _active;

  @override
  Future<void> select(AmbientSoundscape soundscape) async {
    if (_active == soundscape) {
      return;
    }
    _active = soundscape;
    _pausedForCapture = false;
    notifyListeners();

    final assetPath = soundscape.assetPath;
    if (assetPath == null) {
      await _safeStop();
      return;
    }

    try {
      await _player.setAsset(assetPath);
      await _player.setLoopMode(LoopMode.one);
      await _player.setVolume(0.65);
      unawaited(_player.play());
    } catch (_) {
      // Gracefully tolerate headless / unsupported audio host environments.
    }
  }

  @override
  Future<void> stop() async {
    _pausedForCapture = false;
    if (_active != AmbientSoundscape.off) {
      _active = AmbientSoundscape.off;
      notifyListeners();
    }
    await _safeStop();
  }

  @override
  Future<void> pauseForCapture() async {
    if (_active == AmbientSoundscape.off) {
      return;
    }
    _pausedForCapture = true;
    try {
      await _player.pause();
    } catch (_) {
      // Ignore on unsupported hosts.
    }
  }

  @override
  Future<void> resumeAfterCapture() async {
    if (!_pausedForCapture || _active == AmbientSoundscape.off) {
      return;
    }
    _pausedForCapture = false;
    try {
      unawaited(_player.play());
    } catch (_) {
      // Ignore on unsupported hosts.
    }
  }

  Future<void> _safeStop() async {
    try {
      await _player.stop();
    } catch (_) {
      // Ignore on unsupported hosts.
    }
  }

  @override
  void dispose() {
    unawaited(_player.dispose());
    super.dispose();
  }
}

/// Lightweight in-memory soundscape controller for unit & widget tests.
class LocalSoundscapeService extends SoundscapeService {
  AmbientSoundscape _active = AmbientSoundscape.off;

  @override
  AmbientSoundscape get active => _active;

  @override
  Future<void> select(AmbientSoundscape soundscape) async {
    if (_active == soundscape) {
      return;
    }
    _active = soundscape;
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    await select(AmbientSoundscape.off);
  }
}
