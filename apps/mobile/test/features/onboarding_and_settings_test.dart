import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/app/focus_log_app.dart';
import 'package:focus_log/core/privacy/privacy_guard.dart';
import 'package:focus_log/core/services/permission_service.dart';
import 'package:focus_log/data/db/app_database.dart';

void main() {
  testWidgets(
    'QA-02 & QA-01: skippable onboarding lands on Home and Settings supports provider linking, QA-04 privacy, and QA-18 deletion',
    (WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final deps = AppDependencies.forTesting(
        db: db,
        permissionService: InMemoryPermissionService(
          denyOnRequest: <AppPermission>{AppPermission.microphone},
        ),
      );
      addTearDown(() => tester.runAsync(() => deps.dispose()));

      await tester.pumpWidget(FocusLogApp(dependencies: deps));
      await tester.pumpAndSettle();

      // Step 0: Sign in with Google
      expect(find.text('Continue with Google'), findsOneWidget);
      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();

      // Step 1: Privacy selection -> Continue
      expect(
        find.text('Choose how Focus Log processes voice notes and coaching.'),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 2: Skip Microphone ("Not Now") -> Step 3
      expect(find.text('Not Now'), findsOneWidget);
      await tester.tap(find.text('Not Now'));
      await tester.pumpAndSettle();

      // Step 3: Skip Notifications ("Maybe Later") -> Step 4
      expect(find.text('Maybe Later'), findsOneWidget);
      await tester.tap(find.text('Maybe Later'));
      await tester.pumpAndSettle();

      // Step 4: Skip App Blocklist ("Skip for Now") -> HomeShell
      await tester.ensureVisible(find.text('Skip for Now'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip for Now'));
      await tester.pumpAndSettle();

      expect(find.text('What are you focusing on?'), findsOneWidget);

      // Open Settings via gear icon
      await tester.tap(find.byKey(const Key('settings_gear_btn')));
      await tester.pumpAndSettle();

      // QA-01: Link secondary Apple provider
      expect(find.text('Linked providers: google'), findsOneWidget);
      await tester.tap(find.text('Link Apple'));
      await tester.pumpAndSettle();
      expect(find.text('Linked providers: google, apple'), findsOneWidget);

      // QA-04: Switch privacy_mode to on_device_only
      await tester.scrollUntilVisible(
        find.text('On-Device Only'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('On-Device Only'));
      await tester.pumpAndSettle();
      final mode = await tester.runAsync(
        () => deps.profileRepository.getPrivacyMode(deps.currentUserId),
      );
      expect(mode, equals(LocalPrivacyMode.onDeviceOnly));

      // QA-18: Delete Account & Data returns to Onboarding and purges Drift
      await tester.scrollUntilVisible(
        find.text('Delete Account & Data'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Delete Account & Data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Continue with Apple'), findsOneWidget);
      final tokens = await tester.runAsync(() => deps.tokenStore.readTokens());
      expect(tokens, isNull);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
