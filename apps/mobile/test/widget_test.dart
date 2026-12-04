import 'package:flutter_test/flutter_test.dart';
import 'package:focus_log/main.dart';

void main() {
  testWidgets('FocusLogApp renders shell title', (WidgetTester tester) async {
    await tester.pumpWidget(const FocusLogApp());
    expect(find.text('Focus Log'), findsOneWidget);
  });
}
