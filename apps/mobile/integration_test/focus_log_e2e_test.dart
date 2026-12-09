import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/app/focus_log_app.dart';
import 'package:focus_log/core/bridges/native_bridge_controller.dart';
import 'package:focus_log/core/bridges/native_bridges.g.dart';
import 'package:focus_log/core/services/soundscape_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Focus Log Device E2E (Tier A: Real Drift + Pigeon Bridges)', () {
    testWidgets(
      'onboarding -> focus setup -> active session -> early exit -> native bridges',
      (WidgetTester tester) async {
        final deps = AppDependencies.production();
        await deps.db.clearAllLocalData();

        await tester.pumpWidget(FocusLogApp(dependencies: deps));
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // QA-02: Complete onboarding skipping optional permissions.
        expect(find.text('Continue with Google'), findsOneWidget);
        await tester.tap(find.text('Continue with Google'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Continue'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Not Now'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Maybe Later'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Skip for Now'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Skip for Now'));
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Home shell reached and onboarding persisted in real Drift SQLite.
        expect(find.byKey(const Key('settings_gear_btn')), findsOneWidget);
        expect(await deps.profileRepository.isOnboardingComplete(), isTrue);

        // QA-06: Real OS Calendar bridge executes cleanly without throwing.
        final conflicts = await deps.calendarService.fetchUpcomingConflicts(
          start: DateTime.now().toUtc(),
          window: const Duration(hours: 1),
        );
        expect(conflicts, isA<List<Object?>>());

        // QA-14 / QA-15: Real Android PackageManager app list + shield rule bridge.
        if (Platform.isAndroid) {
          final installedApps = await deps.appShieldBridge.listInstalledApps();
          expect(installedApps, isNotEmpty);

          await deps.appShieldBridge.applyShieldRules(<ShieldRulePayload>[
            ShieldRulePayload(
              ruleId: 'e2e_focus_rule',
              label: 'E2E Focus Rule',
              packageTokens: <String>['com.android.settings'],
              mode: 'focus_window',
              keepActiveOnBreak: false,
            ),
            ShieldRulePayload(
              ruleId: 'e2e_break_rule',
              label: 'E2E Break Rule',
              packageTokens: <String>['com.google.android.youtube'],
              mode: 'focus_window',
              keepActiveOnBreak: true,
            ),
          ]);
          await deps.appShieldBridge.clearFocusWindowShields(
            keepBreakShields: true,
          );
          await deps.appShieldBridge.clearFocusWindowShields(
            keepBreakShields: false,
          );
        }

        // QA-05 / QA-07 / QA-12: Start focus window, toggle soundscape, end early.
        final taskField = find.byKey(const Key('task_input_field'));
        expect(taskField, findsOneWidget);
        await tester.enterText(taskField, 'Verify device E2E pipeline');
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.byKey(const Key('propose_plan_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('propose_plan_btn')));
        await tester.pumpAndSettle(const Duration(seconds: 2));

        final startBtn = find.byKey(const Key('start_focus_window_btn'));
        await tester.scrollUntilVisible(
          startBtn,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(startBtn);
        await tester.pump(const Duration(seconds: 1));
        expect(find.byKey(const Key('active_timer_clock')), findsOneWidget);

        // F2: Seamless bundled OGG loop playback & ducking.
        await deps.soundscapeService.select(AmbientSoundscape.brownNoise);
        expect(deps.soundscapeService.isPlaying, isTrue);
        await deps.soundscapeService.pauseForCapture();
        await deps.soundscapeService.resumeAfterCapture();
        await deps.soundscapeService.stop();
        expect(deps.soundscapeService.isPlaying, isFalse);

        // QA-09 / QA-10: Real pre-warmed AudioRecord <300ms when RECORD_AUDIO granted.
        final voice = deps.voiceCaptureService;
        final diagnostics = await deps.appShieldBridge.getDiagnostics();
        if (Platform.isAndroid &&
            voice is PigeonVoiceCaptureService &&
            (diagnostics?.microphoneGranted ?? false)) {
          await voice.prewarm();
          final started = await voice.startCapture(maxDurationSec: 5);
          expect(started, isTrue);
          await Future<void>.delayed(const Duration(milliseconds: 600));
          final audioPath = await voice.stopCapture();
          final result = voice.lastCaptureResult;
          expect(result, isNotNull);
          expect(result!.startLatencyMs, lessThan(300));
          expect(audioPath, isNotNull);
          final file = File(audioPath!);
          expect(await file.exists(), isTrue);
          expect(await file.length(), greaterThan(0));
        }

        // End session early (non-punitive path, QA-12).
        await tester.ensureVisible(find.byKey(const Key('end_complete_btn')));
        await tester.tap(find.byKey(const Key('end_complete_btn')));
        await tester.pump(const Duration(seconds: 1));
        final endBreakOption = find.text('End & Take Break');
        if (endBreakOption.evaluate().isNotEmpty) {
          await tester.tap(endBreakOption);
          await tester.pump(const Duration(seconds: 2));
        }

        // Unmount the app before closing Drift so no screen init races teardown.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 500));
        await deps.dispose();
      },
    );
  });
}
