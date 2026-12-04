import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_log/core/privacy/privacy_guard.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/data/repositories/block_rule_repository.dart';
import 'package:focus_log/data/repositories/break_session_repository.dart';
import 'package:focus_log/data/repositories/focus_window_repository.dart';
import 'package:focus_log/data/repositories/interruption_repository.dart';
import 'package:focus_log/data/repositories/open_loop_repository.dart';
import 'package:focus_log/data/sync/sync_engine.dart';

class _FakeSyncTransport implements SyncTransport {
  bool shouldFailSync = false;
  int syncCalls = 0;
  int audioUploads = 0;
  final List<Map<String, Object?>> capturedPayloads = <Map<String, Object?>>[];

  @override
  Future<SyncBatchResult> syncBatch(Map<String, Object?> requestPayload) async {
    syncCalls += 1;
    capturedPayloads.add(requestPayload);
    if (shouldFailSync) {
      throw Exception('network_offline');
    }

    List<String> extractIds(String key) {
      final list = requestPayload[key] as List<Object?>? ?? const <Object?>[];
      return list
          .whereType<Map<String, Object?>>()
          .map((e) => e['id'] as String)
          .toList();
    }

    return SyncBatchResult(
      syncedAt: '2026-12-04T12:00:00.000Z',
      acceptedIds: SyncAcceptedIds(
        focusWindows: extractIds('focus_windows'),
        interruptionLogs: extractIds('interruption_logs'),
        openLoops: extractIds('open_loops'),
        breakSessions: extractIds('break_sessions'),
        appBlockRules: extractIds('app_block_rules'),
      ),
      coachingSuggestions: const <SyncCoachingSuggestionDto>[
        SyncCoachingSuggestionDto(
          id: 'sug_1',
          userId: 'usr_1',
          periodStart: '2026-11-28',
          periodEnd: '2026-12-04',
          suggestionType: 'app_block_interval',
          title: 'Shield afternoon distractions',
          description: 'Observed 2 afternoon interruptions in unshielded blocks.',
          rationaleMetrics: <String, Object?>{'interruptions_count': 2},
          recommendedAction: <String, Object?>{'label': 'Afternoon Shield'},
          status: 'proposed',
          createdAt: '2026-12-04T12:00:00.000Z',
          updatedAt: '2026-12-04T12:00:00.000Z',
        ),
      ],
    );
  }

  @override
  Future<AudioUploadResult> uploadInterruptionAudio(
    String interruptionId,
    List<int> bytes,
    String mimeType,
  ) async {
    audioUploads += 1;
    return AudioUploadResult(audioR2Key: 'audio/usr_1/$interruptionId.m4a');
  }

  @override
  Future<EnrichInterruptionResult> enrichInterruption(
    String interruptionId, {
    String? transcript,
    required int remainingFocusSec,
    required int interruptionElapsedSec,
  }) async {
    return const EnrichInterruptionResult(
      aiCategory: 'call_meeting',
      aiSummary: 'Call summary',
      aiReentryBrief: 'Resume task',
    );
  }
}

void main() {
  late AppDatabase db;
  late _FakeSyncTransport transport;
  late SyncEngine syncEngine;
  late FocusWindowRepository windowRepo;
  late InterruptionRepository intrRepo;
  late OpenLoopRepository loopRepo;
  late BlockRuleRepository ruleRepo;
  late BreakSessionRepository breakRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    transport = _FakeSyncTransport();
    syncEngine = SyncEngine(db: db, transport: transport);
    windowRepo = FocusWindowRepository(db: db);
    intrRepo = InterruptionRepository(db: db);
    loopRepo = OpenLoopRepository(db: db);
    ruleRepo = BlockRuleRepository(db: db);
    breakRepo = BreakSessionRepository(db: db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'QA-16 & QA-04: captures offline flow, deduplicates LWW outbox, survives sync failure, and respects privacy audio upload',
    () async {
      final rule = await ruleRepo.upsertRule(
        id: 'rule_1',
        userId: 'usr_1',
        label: 'Social',
        platform: 'android',
        platformAppTokens: const <String>['com.instagram.android'],
        mode: 'focus_window',
      );

      final startedWindow = await windowRepo.startFocusWindow(
        id: 'fw_1',
        userId: 'usr_1',
        taskTitle: 'Write API retry section',
        cognitiveLoad: 'deep_creative',
        energyLevel: 'high',
        suggestedFocusSec: 2700,
        suggestedBreakSec: 600,
        blocklistEnabled: true,
        selectedAppRuleIds: <String>[rule.id],
        startedAt: DateTime.utc(2026, 12, 4, 9, 0),
      );

      final intrRes = await intrRepo.recordInterruption(
        id: 'int_1',
        userId: 'usr_1',
        focusWindowId: startedWindow.id,
        taskTitle: startedWindow.taskTitle,
        transcript: 'Sam called about Q3 latency, need to send p99 chart today',
        durationSec: 45,
        remainingFocusSec: 1200,
        resumedSession: true,
        localAudioPath: '/tmp/int_1.m4a',
        audioBytes: 4,
        createdAt: DateTime.utc(2026, 12, 4, 9, 20),
      );

      expect(intrRes.createdOpenLoops, hasLength(1));
      expect(intrRes.reentryBrief, contains('Write API retry section'));

      await loopRepo.updateStatus(
        loopId: intrRes.createdOpenLoops.first.id,
        status: 'resolved',
        updatedAt: DateTime.utc(2026, 12, 4, 9, 30),
      );

      await windowRepo.finishFocusWindow(
        windowId: startedWindow.id,
        status: 'completed',
        actualFocusSec: 2700,
        drainRating: 'medium',
        endedAt: DateTime.utc(2026, 12, 4, 9, 45),
      );

      final brk = await breakRepo.startBreakSession(
        id: 'brk_1',
        userId: 'usr_1',
        focusWindowId: startedWindow.id,
        suggestedSec: 600,
        startedAt: DateTime.utc(2026, 12, 4, 9, 45),
      );
      await breakRepo.completeBreakSession(
        breakId: brk.id,
        actualSec: 600,
        completed: true,
        promptSelected: 'Walk outside',
        endedAt: DateTime.utc(2026, 12, 4, 9, 55),
      );

      // Simulate offline/transient sync failure first.
      transport.shouldFailSync = true;
      final failedRun = await syncEngine.syncNow(
        userId: 'usr_1',
        privacyMode: LocalPrivacyMode.cloudAssisted,
      );
      expect(failedRun.ok, isFalse);

      final failedRows = await db.select(db.syncOutbox).get();
      expect(failedRows, isNotEmpty);
      expect(failedRows.every((r) => r.status == 'failed' && r.attempts == 1), isTrue);

      // Reconnect and replay: LWW deduplicates fw_1, loop, and brk_1 to 1 entry each.
      transport.shouldFailSync = false;
      final okRun = await syncEngine.syncNow(
        userId: 'usr_1',
        privacyMode: LocalPrivacyMode.cloudAssisted,
      );
      expect(okRun.ok, isTrue);
      expect(okRun.syncedEntities, equals(5));
      expect(okRun.syncedAt, equals('2026-12-04T12:00:00.000Z'));

      final lastPayload = transport.capturedPayloads.last;
      expect(lastPayload['focus_windows'], hasLength(1));
      expect(lastPayload['open_loops'], hasLength(1));
      expect(lastPayload['break_sessions'], hasLength(1));

      // Outbox drained, syncedAt populated, coaching suggestions stored.
      expect(await db.select(db.syncOutbox).get(), isEmpty);
      expect(await syncEngine.getLastSyncedAt('usr_1'), equals('2026-12-04T12:00:00.000Z'));

      final syncedWindow = await (db.select(db.focusWindows)
            ..where((t) => t.id.equals('fw_1')))
          .getSingle();
      expect(syncedWindow.syncedAt, equals('2026-12-04T12:00:00.000Z'));
      expect(syncedWindow.status, equals('completed'));

      final suggestions = await db.select(db.coachingSuggestions).get();
      expect(suggestions, hasLength(1));
      expect(suggestions.first.id, equals('sug_1'));

      // QA-04: on_device_only skips cloud audio upload; cloud_assisted uploads.
      final skippedUploads = await syncEngine.processAudioQueue(
        privacyMode: LocalPrivacyMode.onDeviceOnly,
        readFileBytes: (_) async => <int>[1, 2, 3, 4],
      );
      expect(skippedUploads, equals(0));
      expect(transport.audioUploads, equals(0));

      final uploaded = await syncEngine.processAudioQueue(
        privacyMode: LocalPrivacyMode.cloudAssisted,
        readFileBytes: (_) async => <int>[1, 2, 3, 4],
      );
      expect(uploaded, equals(1));
      expect(transport.audioUploads, equals(1));

      final updatedIntr = await (db.select(db.interruptionLogs)
            ..where((t) => t.id.equals('int_1')))
          .getSingle();
      expect(updatedIntr.audioR2Key, equals('audio/usr_1/int_1.m4a'));
    },
  );
}
