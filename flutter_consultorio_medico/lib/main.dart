import 'package:material_ui/material_ui.dart';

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
      home: const Scaffold(
        body: Center(
          child: Text('Consultório Médico', style: TextStyle(fontSize: 24)),
        ),
      ),
    );
  }
}
