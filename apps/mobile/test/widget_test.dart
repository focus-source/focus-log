import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/app/focus_log_app.dart';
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
}
