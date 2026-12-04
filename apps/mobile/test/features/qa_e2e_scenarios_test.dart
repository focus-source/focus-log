import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/core/bridges/native_bridge_controller.dart';
import 'package:focus_log/core/bridges/native_bridges.g.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/features/active_session/active_session_screen.dart';
import 'package:focus_log/features/active_session/active_session_view_model.dart';
import 'package:focus_log/features/break_coach/break_coach_view_model.dart';
import 'package:focus_log/features/interruption/interruption_view_model.dart';
import 'package:focus_log/features/settings/settings_view_model.dart';

class _FakeQaAudioCaptureApi extends AudioCaptureApi {
  _FakeQaAudioCaptureApi({this.startLatencyMs = 42});

  int startLatencyMs;
  bool prewarmed = false;
  int startCalls = 0;
  int stopCalls = 0;
  AudioCaptureResult nextStopResult = AudioCaptureResult(
    filePath: '/tmp/qa_intr_manual.wav',
    durationMs: 2500,
    startLatencyMs: 42,
    stoppedBySilence: false,
    hitMaxDuration: false,
    bytesWritten: 80044,
    mimeType: 'audio/wav',
  );

  @override
  Future<int> prewarmRecorder() async {
    prewarmed = true;
    return 15;
  }

  @override
  Future<int> startInterruptionCapture(
    int maxDurationSec,
    int silenceTimeoutMs,
  ) async {
    startCalls += 1;
    return startLatencyMs;
  }

  @override
  Future<AudioCaptureResult> stopInterruptionCapture() async {
    stopCalls += 1;
    return nextStopResult;
  }

  @override
  Future<void> releaseRecorder() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets(
    'QA-07, QA-09, QA-12, QA-13: lock-screen interruption opens capture (<300ms) and early end lifts <15m shields',
    (WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeAudioApi = _FakeQaAudioCaptureApi(startLatencyMs: 36);
      final liveTimer = InMemoryLiveTimerBridge();
      final appShield = InMemoryAppShieldBridge();
      final voiceService = PigeonVoiceCaptureService(api: fakeAudioApi);

      final deps = AppDependencies.forTesting(
        db: db,
        liveTimerBridge: liveTimer,
        appShieldBridge: appShield,
        voiceCaptureService: voiceService,
      );
      addTearDown(() => tester.runAsync(() => deps.dispose()));

      await deps.blockRuleRepository.upsertRule(
        id: 'rule_short_fw',
        userId: deps.currentUserId,
        label: 'Social Media',
        platform: 'android',
        platformAppTokens: const <String>['com.instagram.android'],
        mode: 'focus_window',
        keepActiveOnBreak: false,
      );

      // 10-minute (<15m) focus block (QA-13)
      final window = await deps.focusWindowRepository.startFocusWindow(
        id: 'fw_qa13',
        userId: deps.currentUserId,
        taskTitle: 'Triage staging incident',
        cognitiveLoad: 'analytical',
        energyLevel: 'medium',
        suggestedFocusSec: 600,
        blocklistEnabled: true,
        selectedAppRuleIds: const <String>['rule_short_fw'],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ActiveSessionScreen(
            dependencies: deps,
            window: window,
            keepBlocklistOnBreak: false,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(fakeAudioApi.prewarmed, isTrue);
      expect(appShield.activeRules.containsKey('rule_short_fw'), isTrue);
      expect(liveTimer.latestState?.windowId, equals('fw_qa13'));
      expect(liveTimer.latestState?.isPaused, isFalse);

      // QA-07: Native lock-screen quick-interruption button triggers sheet & pauses timer
      voiceService.onLockScreenInterrupted('fw_qa13');
      await tester.pumpAndSettle();

      expect(liveTimer.latestState?.isPaused, isTrue);
      expect(voiceService.lastStartLatencyMs, isNotNull);
      expect(voiceService.lastStartLatencyMs, lessThan(300));
      expect(
        find.byKey(const Key('stop_interruption_capture_btn')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('interruption_transcript_field')),
        'Quick call from Sam — check alert threshold',
      );
      await tester.tap(find.byKey(const Key('stop_interruption_capture_btn')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Re-Entry Brief'), findsOneWidget);

      // QA-12 & QA-13: End / Take Break sets ended_early and lifts shields immediately
      await tester.tap(find.byKey(const Key('end_take_break_btn')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Restorative Break'), findsOneWidget);
      expect(find.textContaining('Shields Lifted'), findsOneWidget);
      expect(appShield.activeRules.containsKey('rule_short_fw'), isFalse);

      final persistedWindow = await (db.select(
        db.focusWindows,
      )..where((t) => t.id.equals('fw_qa13'))).getSingle();
      expect(persistedWindow.status, equals('ended_early'));
    },
  );

  test(
    'QA-10: manual stop, silence auto-stop, and 15-second max cap transition cleanly without hanging',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeAudioApi = _FakeQaAudioCaptureApi(startLatencyMs: 29);
      final voiceService = PigeonVoiceCaptureService(api: fakeAudioApi);
      final deps = AppDependencies.forTesting(
        db: db,
        voiceCaptureService: voiceService,
      );
      addTearDown(deps.dispose);

      final window = await deps.focusWindowRepository.startFocusWindow(
        id: 'fw_qa10',
        userId: deps.currentUserId,
        taskTitle: 'Implement QA checks',
        cognitiveLoad: 'analytical',
        energyLevel: 'high',
        suggestedFocusSec: 1800,
      );

      // 1. Manual stop
      final vmManual = InterruptionViewModel(
        dependencies: deps,
        window: window,
        remainingFocusSec: 1500,
      );
      await vmManual.beginCapture();
      vmManual.setTranscriptInput('Quick Slack message');
      await vmManual.finishCaptureAndParse();
      // Duplicate call must be a no-op
      await vmManual.finishCaptureAndParse();
      expect(vmManual.stage, equals(InterruptionStage.parsedBrief));
      vmManual.dispose();

      // 2. Native auto-stop on silence
      final vmSilence = InterruptionViewModel(
        dependencies: deps,
        window: window,
        remainingFocusSec: 1400,
      );
      await vmSilence.beginCapture();
      vmSilence.setTranscriptInput('Call from Alex, need to send API spec');
      voiceService.onAutoCaptureStopped(
        AudioCaptureResult(
          filePath: '/tmp/qa_silence.wav',
          durationMs: 3200,
          startLatencyMs: 29,
          stoppedBySilence: true,
          hitMaxDuration: false,
          bytesWritten: 64000,
          mimeType: 'audio/wav',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(vmSilence.stage, equals(InterruptionStage.parsedBrief));
      vmSilence.dispose();

      // 3. Native 15-second max capture cap
      final vmCap = InterruptionViewModel(
        dependencies: deps,
        window: window,
        remainingFocusSec: 1300,
      );
      await vmCap.beginCapture();
      voiceService.onAutoCaptureStopped(
        AudioCaptureResult(
          filePath: '/tmp/qa_15s_cap.wav',
          durationMs: 15000,
          startLatencyMs: 29,
          stoppedBySilence: false,
          hitMaxDuration: true,
          bytesWritten: 480044,
          mimeType: 'audio/wav',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(vmCap.stage, equals(InterruptionStage.parsedBrief));
      vmCap.dispose();

      final logs = await (db.select(
        db.interruptionLogs,
      )..where((t) => t.focusWindowId.equals('fw_qa10'))).get();
      expect(logs, hasLength(3));

      final queuedAudio = await db.select(db.audioUploadQueue).get();
      expect(
        queuedAudio.any((row) => row.bytes == 64000 && row.mimeType == 'audio/wav'),
        isTrue,
      );
      expect(queuedAudio.any((row) => row.bytes == 480044), isTrue);
    },
  );

  test(
    'QA-14 & QA-15: keep_active_on_break preserves tokens, timed intervals survive break lift, and blocked attempts increment',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final liveTimer = InMemoryLiveTimerBridge();
      final appShield = InMemoryAppShieldBridge();
      late final AppDependencies deps;
      final voiceService = PigeonVoiceCaptureService(
        onShieldAttemptBlockedEvent: (String _, String ruleId) {
          unawaited(deps.blockRuleRepository.incrementShieldAttempts(ruleId: ruleId));
        },
      );
      deps = AppDependencies.forTesting(
        db: db,
        liveTimerBridge: liveTimer,
        appShieldBridge: appShield,
        voiceCaptureService: voiceService,
      );
      addTearDown(deps.dispose);

      // Seed focus_window rule with keepActiveOnBreak = false, then toggle via SettingsViewModel
      final fwRule = await deps.blockRuleRepository.upsertRule(
        id: 'rule_qa14',
        userId: deps.currentUserId,
        label: 'Focus Blocklist',
        platform: 'android',
        platformAppTokens: const <String>['com.instagram.android', 'com.reddit.frontpage'],
        mode: 'focus_window',
        keepActiveOnBreak: false,
      );

      final settingsVm = SettingsViewModel(dependencies: deps);
      await settingsVm.load();
      await settingsVm.toggleKeepActiveOnBreak(fwRule, true);

      // Verify platformAppTokens were preserved and native bridge got keepActiveOnBreak: true
      final updatedRule = await (db.select(
        db.appBlockRules,
      )..where((t) => t.id.equals('rule_qa14'))).getSingle();
      expect(updatedRule.keepActiveOnBreak, isTrue);
      expect(updatedRule.platformAppTokensJson, contains('com.instagram.android'));
      expect(appShield.activeRules['rule_qa14']?.keepActiveOnBreak, isTrue);

      // QA-15: Create standalone timed block interval without any active focus window
      await settingsVm.createScheduledInterval(
        label: 'Standalone 90m Interval',
        duration: const Duration(minutes: 90),
      );
      final allRules = await deps.blockRuleRepository.listActiveRules(
        deps.currentUserId,
      );
      final schedRule = allRules.firstWhere(
        (r) => r.mode == 'scheduled_interval',
      );
      expect(appShield.activeRules[schedRule.id]?.mode, equals('scheduled_interval'));

      // Simulate blocked open attempt on standalone scheduled rule
      appShield.recordAttempt(schedRule.id);
      voiceService.onShieldAttemptBlocked('com.instagram.android', schedRule.id);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(
        await appShield.getShieldAttemptsCount(schedRule.id),
        equals(1),
      );
      final updatedSched = await (db.select(
        db.appBlockRules,
      )..where((t) => t.id.equals(schedRule.id))).getSingle();
      expect(updatedSched.shieldAttemptsCount, equals(1));

      // Run focus window with keep_active_on_break = true, transition to BreakCoach
      final window = await deps.focusWindowRepository.startFocusWindow(
        id: 'fw_qa14',
        userId: deps.currentUserId,
        taskTitle: 'Deep architecture spec',
        cognitiveLoad: 'deep_creative',
        energyLevel: 'high',
        suggestedFocusSec: 2700,
        blocklistEnabled: true,
        selectedAppRuleIds: const <String>['rule_qa14'],
      );
      final activeVm = ActiveSessionViewModel(
        dependencies: deps,
        window: window,
        keepBlocklistOnBreak: true,
      )..startTimer();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final finished = await activeVm.finishWindow(status: 'completed');
      activeVm.dispose();

      final breakVm = BreakCoachViewModel(
        dependencies: deps,
        window: finished,
        interruptionCount: 0,
        keepBlocklistOnBreak: true,
      );
      await breakVm.initialize();
      // QA-14: Focus-window rule stays shielded during break when keepActiveOnBreak == true
      expect(appShield.activeRules.containsKey('rule_qa14'), isTrue);
      expect(appShield.activeRules.containsKey(schedRule.id), isTrue);

      // Completing break lifts focus-window shields while preserving standalone scheduled interval
      await breakVm.finishBreak(completed: true);
      breakVm.dispose();
      expect(appShield.activeRules.containsKey('rule_qa14'), isFalse);
      expect(appShield.activeRules.containsKey(schedRule.id), isTrue);

      // Deleting standalone rule removes it from Drift & native shields
      await settingsVm.deleteRule(schedRule.id);
      expect(appShield.activeRules.containsKey(schedRule.id), isFalse);
    },
  );
}
