import 'package:material_ui/material_ui.dart';

import 'views/smoke_test_screen.dart';

void main() {
  runApp(const ConsultorioApp());
}

class ConsultorioApp extends StatelessWidget {
  const ConsultorioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Consultório Médico',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const SmokeTestScreen(),
    );
  }
}
