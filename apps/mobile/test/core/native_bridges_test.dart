import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/core/bridges/native_bridge_controller.dart';
import 'package:focus_log/core/bridges/native_bridges.g.dart';
import 'package:focus_log/core/services/permission_service.dart';
import 'package:focus_log/core/services/voice_capture_service.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/features/active_session/active_session_view_model.dart';
import 'package:focus_log/features/break_coach/break_coach_view_model.dart';

class _FakeAudioCaptureApi extends AudioCaptureApi {
  _FakeAudioCaptureApi({
    this.simulatedLatencyMs = 42,
  });

  bool throwDenied = false;
  int simulatedLatencyMs;
  bool prewarmed = false;
  bool released = false;

  @override
  Future<int> prewarmRecorder() async {
    if (throwDenied) {
      throw PlatformException(code: 'MIC_PERMISSION_DENIED');
    }
    prewarmed = true;
    return 18;
  }

  @override
  Future<int> startInterruptionCapture(
    int maxDurationSec,
    int silenceTimeoutMs,
  ) async {
    if (throwDenied) {
      throw PlatformException(code: 'MIC_PERMISSION_DENIED');
    }
    return simulatedLatencyMs;
  }

  @override
  Future<AudioCaptureResult> stopInterruptionCapture() async {
    return AudioCaptureResult(
      filePath: '/tmp/intr_test.wav',
      durationMs: 2400,
      startLatencyMs: simulatedLatencyMs,
      stoppedBySilence: false,
      hitMaxDuration: false,
      bytesWritten: 76844,
      mimeType: 'audio/wav',
    );
  }

  @override
  Future<void> releaseRecorder() async {
    released = true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'PigeonVoiceCaptureService supports <300ms capture, auto-stop callback, and mic-denied fallback',
    () async {
      final fakeApi = _FakeAudioCaptureApi(simulatedLatencyMs: 38);
      var lockScreenCalls = 0;
      final service = PigeonVoiceCaptureService(
        api: fakeApi,
        onLockScreenInterruptedEvent: (_) => lockScreenCalls += 1,
      );

      final prewarmMs = await service.prewarm();
      expect(prewarmMs, equals(18));
      expect(fakeApi.prewarmed, isTrue);

      final started = await service.startCapture(maxDurationSec: 15);
      expect(started, isTrue);
      expect(service.status, equals(VoiceCaptureStatus.listening));
      expect(service.lastStartLatencyMs, lessThan(300));

      // Native auto-stop (silence / 15s cap) transitions cleanly
      service.onAutoCaptureStopped(
        AudioCaptureResult(
          filePath: '/tmp/intr_auto.wav',
          durationMs: 15000,
          startLatencyMs: 38,
          stoppedBySilence: false,
          hitMaxDuration: true,
          bytesWritten: 480044,
          mimeType: 'audio/wav',
        ),
      );
      expect(service.status, equals(VoiceCaptureStatus.stopped));
      expect(service.lastAudioPath, equals('/tmp/intr_auto.wav'));
      expect(service.lastCaptureResult?.hitMaxDuration, isTrue);

      service.onLockScreenInterrupted('fw_1');
      expect(lockScreenCalls, equals(1));

      // Denied mic permission transitions to permissionDenied cleanly (QA-03)
      fakeApi.throwDenied = true;
      final deniedStart = await service.startCapture();
      expect(deniedStart, isFalse);
      expect(service.status, equals(VoiceCaptureStatus.permissionDenied));

      service.dispose();
    },
  );

  test(
    'InMemoryAppShieldBridge & PigeonPermissionService enforce QA-13/QA-14/QA-15 shield lifecycles',
    () async {
      final shield = InMemoryAppShieldBridge();
      await shield.applyShieldRules(<ShieldRulePayload>[
        ShieldRulePayload(
          ruleId: 'rule_fw',
          label: 'Focus Social',
          packageTokens: const <String>['com.instagram.android'],
          mode: 'focus_window',
          keepActiveOnBreak: false,
        ),
        ShieldRulePayload(
          ruleId: 'rule_sched',
          label: 'Afternoon Interval',
          packageTokens: const <String>['com.zhiliaoapp.musically'],
          mode: 'scheduled_interval',
          keepActiveOnBreak: false,
        ),
      ]);

      // Lifting focus-window shields preserves standalone scheduled intervals (QA-14, QA-15)
      await shield.clearFocusWindowShields(keepBreakShields: false);
      expect(shield.activeRules.containsKey('rule_fw'), isFalse);
      expect(shield.activeRules.containsKey('rule_sched'), isTrue);

      final perms = PigeonPermissionService(shieldBridge: shield);
      expect(
        await perms.status(AppPermission.microphone),
        equals(AppPermissionStatus.granted),
      );
      expect(
        await perms.status(AppPermission.appBlocking),
        equals(AppPermissionStatus.granted),
      );
    },
  );

  test(
    'Pigeon bridges handle MissingPluginException gracefully and ActiveSession/BreakCoach update native state',
    () async {
      final timerBridge = PigeonLiveTimerBridge();
      final shieldBridge = PigeonAppShieldBridge();
      await timerBridge.startOrUpdateTimer(
        LiveTimerState(
          windowId: 'fw_host',
          objective: 'Test',
          cognitiveLoadLabel: 'Deep',
          remainingSec: 600,
          isPaused: false,
          shieldsActive: true,
          isBreak: false,
        ),
      );
      await timerBridge.endTimer();
      await shieldBridge.clearFocusWindowShields(keepBreakShields: false);
      expect(await shieldBridge.getShieldAttemptsCount('missing'), equals(0));
      expect(await shieldBridge.getDiagnostics(), isNull);

      final db = AppDatabase(NativeDatabase.memory());
      final liveTimer = InMemoryLiveTimerBridge();
      final appShield = InMemoryAppShieldBridge();
      final deps = AppDependencies.forTesting(
        db: db,
        liveTimerBridge: liveTimer,
        appShieldBridge: appShield,
      );

      await deps.blockRuleRepository.upsertRule(
        id: 'rule_1',
        userId: deps.currentUserId,
        label: 'Social',
        platform: 'android',
        platformAppTokens: const <String>['com.instagram.android'],
        mode: 'focus_window',
      );
      final window = await deps.focusWindowRepository.startFocusWindow(
        id: 'fw_bridge_1',
        userId: deps.currentUserId,
        taskTitle: 'Short 10m block',
        cognitiveLoad: 'analytical',
        energyLevel: 'high',
        suggestedFocusSec: 600,
        blocklistEnabled: true,
        selectedAppRuleIds: const <String>['rule_1'],
      );

      final activeVm = ActiveSessionViewModel(
        dependencies: deps,
        window: window,
        keepBlocklistOnBreak: false,
      )..startTimer();

      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(liveTimer.latestState?.windowId, equals('fw_bridge_1'));
      expect(liveTimer.latestState?.isBreak, isFalse);
      expect(appShield.activeRules.containsKey('rule_1'), isTrue);

      final finished = await activeVm.finishWindow(status: 'ended_early');
      activeVm.dispose();
      expect(liveTimer.endCalls, equals(1));

      final breakVm = BreakCoachViewModel(
        dependencies: deps,
        window: finished,
        interruptionCount: 0,
        keepBlocklistOnBreak: false,
      );
      await breakVm.initialize();
      expect(appShield.activeRules.containsKey('rule_1'), isFalse);
      expect(liveTimer.latestState?.isBreak, isTrue);

      await breakVm.finishBreak(completed: true);
      breakVm.dispose();
      await deps.dispose();
    },
  );
}
