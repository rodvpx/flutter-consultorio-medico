import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'services/medico_service.dart';
import 'services/paciente_service.dart';
import 'viewmodels/auth_view_model.dart';
import 'viewmodels/medico_view_model.dart';
import 'viewmodels/paciente_view_model.dart';
import 'views/home_screen.dart';
import 'views/login_screen.dart';

void main() {
  final api = ApiClient();
  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider(create: (_) => AuthViewModel(api)),
        ChangeNotifierProvider(
          create: (_) => PacienteViewModel(PacienteService(api)),
        ),
        ChangeNotifierProvider(
          create: (_) => MedicoViewModel(MedicoService(api)),
        ),
      ],
      child: const ConsultorioApp(),
    ),
  );
}

class ConsultorioApp extends StatelessWidget {
  const ConsultorioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Consultório Médico',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: Consumer<AuthViewModel>(
        builder: (context, auth, _) =>
            auth.isAuthenticated ? const HomeScreen() : const LoginScreen(),
      ),
    );
  }
}
