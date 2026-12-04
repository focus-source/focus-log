import 'package:flutter/foundation.dart';

enum AmbientSoundscape {
  off('Off', 'Silence'),
  brownNoise('Brown Noise', 'Deep low-frequency mask'),
  rain('Steady Rain', 'Soft ambient rain'),
  softCafe('Quiet Study', 'Distant room hum'),
  binauralFocus('Focus Pulse', 'Gentle rhythmic drone');

  const AmbientSoundscape(this.label, this.subtitle);

  final String label;
  final String subtitle;
}

abstract class SoundscapeService extends ChangeNotifier {
  AmbientSoundscape get active;
  bool get isPlaying => active != AmbientSoundscape.off;
  Future<void> select(AmbientSoundscape soundscape);
  Future<void> stop();
}

/// Stateful ambient soundscape controller ready for native audio engine binding.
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
