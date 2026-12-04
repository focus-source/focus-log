import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const FocusLogApp());
}

class FocusLogApp extends StatelessWidget {
  const FocusLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Focus Log',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F6FEB)),
      ),
      home: const Scaffold(
        body: Center(
          child: Text('Focus Log'),
        ),
      ),
    );
  }
}
