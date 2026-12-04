import 'package:flutter_test/flutter_test.dart';
import 'package:focus_log/core/privacy/privacy_guard.dart';

void main() {
  group('PrivacyGuard (QA-04)', () {
    test('enforces cloud audio and AI gates per privacy_mode', () {
      expect(PrivacyGuard.canUploadAudio(LocalPrivacyMode.onDeviceOnly), isFalse);
      expect(PrivacyGuard.canCallCloudAi(LocalPrivacyMode.onDeviceOnly), isFalse);
      expect(PrivacyGuard.shouldPreferOnDeviceStt(LocalPrivacyMode.onDeviceOnly), isTrue);

      expect(PrivacyGuard.canUploadAudio(LocalPrivacyMode.onDevicePreferred), isTrue);
      expect(PrivacyGuard.canCallCloudAi(LocalPrivacyMode.onDevicePreferred), isTrue);
      expect(PrivacyGuard.shouldPreferOnDeviceStt(LocalPrivacyMode.onDevicePreferred), isTrue);

      expect(PrivacyGuard.canUploadAudio(LocalPrivacyMode.cloudAssisted), isTrue);
      expect(PrivacyGuard.canCallCloudAi(LocalPrivacyMode.cloudAssisted), isTrue);
      expect(PrivacyGuard.shouldPreferOnDeviceStt(LocalPrivacyMode.cloudAssisted), isFalse);
    });

    test('redacts auth secrets always and strips sensitive text outside cloud_assisted', () {
      final payload = <String, Object?>{
        'userId': 'usr_1',
        'access_token': 'secret-jwt',
        'promptTokens': 120,
        'transcript': 'Confidential M&A call with ACME Corp',
        'raw_task_input': 'Draft secret board deck',
        'session_objective': 'Complete confidential slides',
      };

      final preferred = PrivacyGuard.sanitizeTelemetry(
        payload,
        LocalPrivacyMode.onDevicePreferred,
      );
      expect(preferred['userId'], equals('usr_1'));
      expect(preferred['access_token'], equals('[REDACTED]'));
      expect(preferred['promptTokens'], equals(120));
      expect(preferred['transcript'], equals('[OMITTED_BY_PRIVACY_MODE]'));
      expect(preferred['raw_task_input'], equals('[OMITTED_BY_PRIVACY_MODE]'));
      expect(preferred['session_objective'], equals('[OMITTED_BY_PRIVACY_MODE]'));

      final cloud = PrivacyGuard.sanitizeTelemetry(
        payload,
        LocalPrivacyMode.cloudAssisted,
      );
      expect(cloud['access_token'], equals('[REDACTED]'));
      expect(cloud['transcript'], equals('Confidential M&A call with ACME Corp'));
    });
  });
}
