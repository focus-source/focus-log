import 'dart:math';

/// Generates collision-resistant prefixed client IDs using [Random.secure].
final class IdGenerator {
  IdGenerator._();

  static final Random _random = Random.secure();

  static String next(String prefix) {
    final buffer = StringBuffer()
      ..write(prefix)
      ..write('_');
    for (var i = 0; i < 12; i++) {
      final byte = _random.nextInt(256);
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
