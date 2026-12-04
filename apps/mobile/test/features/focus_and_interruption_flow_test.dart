import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/app/focus_log_app.dart';
import 'package:focus_log/core/heuristics/local_heuristics.dart';
import 'package:focus_log/core/services/calendar_service.dart';
import 'package:focus_log/core/services/permission_service.dart';
import 'package:focus_log/core/services/soundscape_service.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/features/focus_setup/focus_setup_screen.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Finder focusSetupScrollable() => find
      .descendant(
        of: find.byType(FocusSetupScreen),
        matching: find.byType(Scrollable),
      )
      .first;

  testWidgets(
    'QA-05, QA-06, F2, QA-11, QA-08: setup overrides, calendar conflict, soundscape, interruption brief, and break coach',
    (WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final now = DateTime.now().toUtc();
      final deps = AppDependencies.forTesting(
        db: db,
        calendarService: InMemoryCalendarService(
          conflicts: <LocalCalendarConflict>[
            LocalCalendarConflict(
              title: 'Architecture Sync',
              startsAt: now.add(const Duration(minutes: 15)).toIso8601String(),
              endsAt: now.add(const Duration(minutes: 45)).toIso8601String(),
            ),
          ],
        ),
        permissionService: InMemoryPermissionService(
          initialStatuses: <AppPermission, AppPermissionStatus>{
            AppPermission.microphone: AppPermissionStatus.granted,
          },
        ),
      );
      addTearDown(() => tester.runAsync(() => deps.dispose()));

      await tester.pumpWidget(
        FocusLogApp(
          dependencies: deps,
          skipOnboarding: true,
        ),
      );
      await tester.pumpAndSettle();

      // QA-05 + QA-06: Propose window with task and verify calendar conflict banner
      await tester.enterText(
        find.byKey(const Key('task_input_field')),
        'Write Q1 product spec',
      );
      await tester.tap(find.byKey(const Key('propose_plan_btn')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('calendar_conflict_banner')),
        findsOneWidget,
      );
      expect(find.textContaining('Architecture Sync'), findsOneWidget);

      // Scroll -5m override button cleanly into view above NavigationBar
      await tester.scrollUntilVisible(
        find.byKey(const Key('focus_minus_5m')),
        150,
        scrollable: focusSetupScrollable(),
      );
      await tester.ensureVisible(find.byKey(const Key('focus_minus_5m')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('focus_minus_5m')));
      await tester.pump();
      expect(find.text('Split: 40m Focus · 10m Break'), findsOneWidget);

      // Start Active Focus Session
      await tester.scrollUntilVisible(
        find.byKey(const Key('start_focus_window_btn')),
        200,
        scrollable: focusSetupScrollable(),
      );
      await tester.tap(find.byKey(const Key('start_focus_window_btn')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('active_timer_clock')), findsOneWidget);

      // F2: Select ambient soundscape
      await tester.tap(find.byKey(const Key('soundscape_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Brown Noise'));
      await tester.pumpAndSettle();
      expect(deps.soundscapeService.active, equals(AmbientSoundscape.brownNoise));

      // QA-09 + QA-11: Tap "I Got Interrupted", record transcript, verify Re-Entry Brief & Resume
      await tester.tap(find.byKey(const Key('got_interrupted_btn')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('interruption_transcript_field')),
        'Sam called about API retry table, need to send timeout doc today',
      );
      await tester.tap(find.byKey(const Key('stop_interruption_capture_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Category: Call / Meeting'), findsOneWidget);
      expect(find.text('Saved to Open Loops:'), findsOneWidget);
      expect(find.text('Re-Entry Brief'), findsOneWidget);

      await tester.tap(find.byKey(const Key('resume_focus_btn')));
      await tester.pumpAndSettle();

      // Complete window -> Break Coach (QA-08)
      await tester.tap(find.byKey(const Key('end_complete_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Restorative Break · Shields Lifted'), findsOneWidget);
      expect(find.byKey(const Key('anti_scroll_nudge')), findsOneWidget);
      expect(find.text('Suggested Non-Screen Resets'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('finish_for_now_btn')),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.byKey(const Key('finish_for_now_btn')));
      await tester.pumpAndSettle();

      // Open Loops tab badge reflects extracted follow-up
      expect(find.text('Open Loops (1)'), findsOneWidget);

      // Verify QA-05 persistence: AI suggested 45m (2700s), user overrode to 40m (2400s)
      final windows = await tester.runAsync(
        () => deps.focusWindowRepository.listWindowsForUser(deps.currentUserId),
      );
      expect(windows, hasLength(1));
      expect(windows!.first.aiSuggestedFocusSec, equals(2700));
      expect(windows.first.suggestedFocusSec, equals(2400));

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'QA-03 & QA-12: denied mic permission falls back to text/category logging and End / Take Break sets ended_early',
    (WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final deps = AppDependencies.forTesting(
        db: db,
        permissionService: InMemoryPermissionService(
          initialStatuses: <AppPermission, AppPermissionStatus>{
            AppPermission.microphone: AppPermissionStatus.denied,
          },
        ),
      );
      addTearDown(() => tester.runAsync(() => deps.dispose()));

      await tester.pumpWidget(
        FocusLogApp(
          dependencies: deps,
          skipOnboarding: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('start_focus_window_btn')),
        200,
        scrollable: focusSetupScrollable(),
      );
      await tester.tap(find.byKey(const Key('start_focus_window_btn')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('got_interrupted_btn')));
      await tester.pumpAndSettle();

      // QA-03: Denied mic fallback UI renders without crashing
      expect(
        find.textContaining('Microphone permission is off'),
        findsOneWidget,
      );
      expect(find.text('Open OS Settings'), findsOneWidget);

      await tester.tap(find.text('Person / Walk-up'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('log_fallback_interruption_btn')));
      await tester.pumpAndSettle();

      // QA-12: End / Take Break closes window cleanly as ended_early
      await tester.tap(find.byKey(const Key('end_take_break_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Restorative Break · Shields Lifted'), findsOneWidget);

      final windows = await tester.runAsync(
        () => deps.focusWindowRepository.listWindowsForUser(deps.currentUserId),
      );
      expect(windows!.first.status, equals('ended_early'));

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
