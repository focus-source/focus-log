import 'package:flutter_test/flutter_test.dart';
import 'package:focus_log/core/heuristics/local_heuristics.dart';

void main() {
  group('LocalHeuristics', () {
    test('infers cognitive load and sizes focus window with QA-06 conflict warning', () {
      final proposal = LocalHeuristics.proposeWindowLocal(
        rawTaskInput: 'Write Q1 API design spec and architecture notes',
        energyLevel: 'high',
        upcomingCalendarConflicts: const <LocalCalendarConflict>[
          LocalCalendarConflict(
            title: 'Architecture Sync',
            startsAt: '2026-12-04T10:30:00.000Z',
            endsAt: '2026-12-04T11:00:00.000Z',
          ),
        ],
      );

      expect(proposal.cognitiveLoad, equals('deep_creative'));
      expect(proposal.suggestedFocusSec, equals(3000));
      expect(proposal.suggestedBreakSec, equals(600));
      expect(proposal.conflictWarning, contains('Architecture Sync'));
    });

    test('caps suggested focus to available_window_sec and scales down on low completion', () {
      final proposal = LocalHeuristics.proposeWindowLocal(
        rawTaskInput: 'Debug flaky test suite',
        energyLevel: 'medium',
        availableWindowSec: 1200,
        rhythmContext: const LocalRhythmContext(
          recentCompletionRate: 0.4,
          typicalDrainForLoad: 'high',
        ),
      );

      expect(proposal.cognitiveLoad, equals('analytical'));
      expect(proposal.suggestedFocusSec, equals(1200));
      expect(proposal.suggestedBreakSec, greaterThanOrEqualTo(480));
    });

    test('QA-08 break plan recommends longer recovery on high drain and discourages scrolling', () {
      final plan = LocalHeuristics.buildBreakPlanLocal(
        cognitiveLoad: 'deep_creative',
        actualFocusSec: 2700,
        drainRating: 'high',
        interruptionCount: 1,
        proposedBreakSec: 300,
        keepBlocklistActiveOnBreak: false,
      );

      expect(plan.recommendLongerRecovery, isTrue);
      expect(plan.breakSec, greaterThanOrEqualTo(600));
      expect(plan.resetPrompts.length, greaterThanOrEqualTo(2));
      expect(plan.antiScrollNudge.toLowerCase(), contains('scroll'));
    });

    test('QA-11 parses interruption transcript into category, todo, and reentry brief', () {
      final parsed = LocalHeuristics.parseInterruptionLocal(
        transcript: 'Quick call from Sam — need to send retry timeout table today',
        taskTitle: 'Write API retry section',
        sessionObjective: 'Finish error-code table',
        remainingFocusSec: 1200,
        interruptionElapsedSec: 45,
      );

      expect(parsed.aiCategory, equals('call_meeting'));
      expect(parsed.aiExtractedTodos, hasLength(1));
      expect(
        parsed.aiExtractedTodos.first.title.toLowerCase(),
        contains('send retry timeout table'),
      );
      expect(parsed.aiExtractedTodos.first.dueHint, equals('later today'));
      expect(parsed.aiReentryBrief, contains('Finish error-code table'));
      expect(parsed.aiReentryBrief, contains('20m left'));
    });
  });
}
