import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/app/focus_log_app.dart';
import 'package:focus_log/app/theme.dart';
import 'package:focus_log/core/ui/earth_components.dart';
import 'package:focus_log/data/db/app_database.dart';

void main() {
  testWidgets('FocusLogApp renders HomeShell when onboarding is skipped', (
    WidgetTester tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final deps = AppDependencies.forTesting(db: db);
    addTearDown(() => tester.runAsync(() => deps.dispose()));

    await tester.pumpWidget(
      FocusLogApp(
        dependencies: deps,
        skipOnboarding: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Focus Log'), findsOneWidget);
    expect(find.text('What are you focusing on?'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('start_focus_window_btn')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Start Focus Window'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('FocusLogTheme switches between Warm Parchment and Warm Loam', (
    WidgetTester tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final deps = AppDependencies.forTesting(db: db);
    final themeCtrl = FocusLogThemeController(ThemeMode.light);
    addTearDown(() {
      themeCtrl.dispose();
      return tester.runAsync(() => deps.dispose());
    });

    await tester.pumpWidget(
      FocusLogApp(
        dependencies: deps,
        skipOnboarding: true,
        themeController: themeCtrl,
      ),
    );
    await tester.pumpAndSettle();

    // Open Settings and toggle Warm Loam dark mode
    await tester.tap(find.byKey(const Key('settings_gear_btn')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('theme_mode_dark')), findsOneWidget);
    await tester.tap(find.byKey(const Key('theme_mode_dark')));
    await tester.pumpAndSettle();

    expect(themeCtrl.mode, ThemeMode.dark);
    final scaffoldCtx = tester.element(find.byType(Scaffold).last);
    expect(
      FocusLogPalette.of(scaffoldCtx).canvas,
      FocusLogPalette.dark.canvas,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('BreathingFocusRing and VoiceWaveform honor disableAnimations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: FocusLogTheme.light(),
          home: const Scaffold(
            body: Column(
              children: <Widget>[
                BreathingFocusRing(
                  progress: 0.75,
                  centerChild: Text('38:15'),
                ),
                VoiceWaveformVisualizer(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('38:15'), findsOneWidget);
    expect(find.byType(VoiceWaveformVisualizer), findsOneWidget);
  });
}
