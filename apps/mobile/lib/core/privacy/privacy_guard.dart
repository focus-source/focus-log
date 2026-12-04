/// Canonical client privacy preference synced with `user_rhythm_profiles.privacy_mode`.
enum LocalPrivacyMode {
  onDeviceOnly('on_device_only'),
  onDevicePreferred('on_device_preferred'),
  cloudAssisted('cloud_assisted');

  const LocalPrivacyMode(this.wireValue);

  final String wireValue;

  static LocalPrivacyMode fromWire(String? raw) {
    for (final mode in LocalPrivacyMode.values) {
      if (mode.wireValue == raw) {
        return mode;
      }
    }
    return LocalPrivacyMode.onDevicePreferred;
  }
}

/// Client-side enforcement of QA-04 privacy & telemetry boundaries.
final class PrivacyGuard {
  PrivacyGuard._();

  static const Set<String> _safeTelemetryKeys = <String>{
    'prompttokens',
    'candidatetokens',
    'totaltokens',
  };

  static const Set<String> _sensitiveTextKeys = <String>{
    'transcript',
    'raw_task_input',
    'task_title',
    'reentry_anchor',
    'ai_summary',
    'ai_reentry_brief',
    'session_objective',
    'title',
    'description',
    'prompt',
    'user_prompt',
    'system_prompt',
    'raw_response',
    'raw_text',
  };

  static bool canUploadAudio(LocalPrivacyMode mode) =>
      mode != LocalPrivacyMode.onDeviceOnly;

  static bool canCallCloudAi(LocalPrivacyMode mode) =>
      mode != LocalPrivacyMode.onDeviceOnly;

  static bool shouldPreferOnDeviceStt(LocalPrivacyMode mode) =>
      mode != LocalPrivacyMode.cloudAssisted;

  static Map<String, Object?> sanitizeTelemetry(
    Map<String, Object?> payload,
    LocalPrivacyMode mode,
  ) {
    final strict = mode != LocalPrivacyMode.cloudAssisted;
    final cleaned = <String, Object?>{};

    for (final entry in payload.entries) {
      final lower = entry.key.toLowerCase();
      if (!_safeTelemetryKeys.contains(lower) &&
          (lower.contains('token') ||
              lower.contains('secret') ||
              lower.contains('password') ||
              lower.contains('authorization') ||
              lower.contains('api_key') ||
              lower.contains('x-goog-api-key') ||
              lower.contains('apikey'))) {
        cleaned[entry.key] = '[REDACTED]';
        continue;
      }

      if (strict && _sensitiveTextKeys.contains(lower)) {
        cleaned[entry.key] = '[OMITTED_BY_PRIVACY_MODE]';
        continue;
      }

      cleaned[entry.key] = entry.value;
    }

    return cleaned;
  }
}
