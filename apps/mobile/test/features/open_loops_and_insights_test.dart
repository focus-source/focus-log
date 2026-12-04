import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/app/focus_log_app.dart';
import 'package:focus_log/data/db/app_database.dart';

void main() {
  testWidgets(
    'QA-11 & QA-17: resolves open loops and applies grounded coaching suggestion creating a scheduled block rule',
    (WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final deps = AppDependencies.forTesting(db: db);
      addTearDown(() => tester.runAsync(() => deps.dispose()));

      await tester.runAsync(() async {
        final w = await deps.focusWindowRepository.startFocusWindow(
          id: 'fw_ui_1',
          userId: deps.currentUserId,
          taskTitle: 'Draft API spec',
          cognitiveLoad: 'deep_creative',
          energyLevel: 'high',
          suggestedFocusSec: 2700,
        );
        await deps.focusWindowRepository.finishFocusWindow(
          windowId: w.id,
          status: 'completed',
          actualFocusSec: 2700,
        );
        await deps.interruptionRepository.recordInterruption(
          id: 'int_ui_1',
          userId: deps.currentUserId,
          focusWindowId: w.id,
          taskTitle: w.taskTitle,
          transcript: 'Sam asked to send retry timeout table today',
          durationSec: 60,
          remainingFocusSec: 1200,
        );
        await deps.coachingRepository.seedSuggestion(
          id: 'sug_ui_1',
          userId: deps.currentUserId,
          periodStart: '2026-11-28',
          periodEnd: '2026-12-04',
          suggestionType: 'app_block_interval',
          title: 'Enable Social Block 2:00-4:30 PM',
          description: 'Based on 6 afternoon sessions with 50% early exits.',
          rationaleMetrics: <String, Object?>{
            'afternoon_sessions': 6,
            'early_exit_rate': 0.5,
          },
          recommendedAction: <String, Object?>{
            'label': 'Afternoon Social Block',
            'platform': 'all',
            'platform_app_tokens': <String>['Instagram', 'X'],
            'keep_active_on_break': false,
          },
        );
      });

      await tester.pumpWidget(
        FocusLogApp(
          dependencies: deps,
          skipOnboarding: true,
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Open Loops tab and resolve item
      expect(find.text('Open Loops (1)'), findsOneWidget);
      await tester.tap(find.text('Open Loops (1)'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Send retry timeout table'), findsOneWidget);
      await tester.tap(find.text('Resolve'));
      await tester.pumpAndSettle();
      expect(find.text('Open Loops (0)'), findsOneWidget);

      // Switch to Insights tab and apply coaching suggestion (QA-17)
      await tester.tap(find.text('Insights'));
      await tester.pumpAndSettle();

      expect(find.text('Enable Social Block 2:00-4:30 PM'), findsOneWidget);
      expect(find.text('afternoon_sessions: 6'), findsOneWidget);

      await tester.tap(find.byKey(const Key('apply_suggestion_sug_ui_1')));
      await tester.pumpAndSettle();

      expect(find.text('applied'), findsOneWidget);
      final rules = await tester.runAsync(
        () => deps.blockRuleRepository.listActiveRules(deps.currentUserId),
      );
      expect(rules, hasLength(1));
      expect(rules!.first.mode, equals('scheduled_interval'));

      // Check CSV export dialog
      await tester.scrollUntilVisible(
        find.byKey(const Key('export_csv_btn')),
        200,
      );
      await tester.tap(find.byKey(const Key('export_csv_btn')));
      await tester.pumpAndSettle();
      expect(find.text('CSV Export'), findsOneWidget);
      expect(find.textContaining('Draft API spec'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
