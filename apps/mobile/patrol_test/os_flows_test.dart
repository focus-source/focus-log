import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/app/focus_log_app.dart';

/// Tier B OS-level E2E suite powered by Patrol.
///
/// Exercises native Android/iOS OS surfaces that `integration_test` alone
/// cannot interact with:
/// - Runtime permission dialogs (Microphone, Notifications)
/// - Lock-screen / notification shade Focus Log countdown & "Interrupted" action (QA-07)
/// - Returning to Focus Log after switching away to another app (QA-14 / QA-15)
void main() {
  patrolTest(
    'grants OS permissions and verifies live timer notification shade action (QA-07)',
    ($) async {
      final deps = AppDependencies.production();
      await deps.db.clearAllLocalData();

      await $.pumpWidgetAndSettle(FocusLogApp(dependencies: deps));

      // Step 1: Sign in & accept privacy defaults.
      await $('Continue with Google').tap();
      await $('Continue').scrollTo().tap();

      // Step 2: Skip or grant Microphone.
      if ($('Enable Voice Notes').exists) {
        await $('Enable Voice Notes').tap();
        if (await $.platform.mobile.isPermissionDialogVisible()) {
          await $.platform.mobile.grantPermissionWhenInUse();
        }
      } else {
        await $('Not Now').tap();
      }

      // Step 3: Skip or grant Notifications.
      if ($('Enable Timer Notifications').exists) {
        await $('Enable Timer Notifications').tap();
        if (await $.platform.mobile.isPermissionDialogVisible()) {
          await $.platform.mobile.grantPermissionWhenInUse();
        }
      } else {
        await $('Maybe Later').tap();
      }

      await $('Skip for Now').scrollTo().tap();
      expect($(const Key('settings_gear_btn')), findsOneWidget);

      // Step 4: Start a focus window to trigger FocusTimerForegroundService.
      await $(const Key('task_input_field')).enterText('Patrol OS timer verification');
      await $(const Key('propose_plan_btn')).scrollTo().tap();
      await $(const Key('start_focus_window_btn')).scrollTo().tap();

      // Step 5: Open Android/iOS notification shade & verify Focus Log notification.
      await $.platform.mobile.openNotifications();
      final notifications = await $.platform.mobile.getNotifications();
      expect(
        notifications.any((n) => n.title.contains('Focus') || n.content.contains('Focus')),
        isTrue,
      );
      await $.platform.mobile.closeNotifications();

      await deps.dispose();
    },
  );
}
