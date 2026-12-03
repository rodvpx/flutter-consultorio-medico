import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'services/consulta_service.dart';
import 'services/medico_service.dart';
import 'services/paciente_service.dart';
import 'services/recepcionista_service.dart';
import 'viewmodels/auth_view_model.dart';
import 'viewmodels/consulta_view_model.dart';
import 'viewmodels/medico_view_model.dart';
import 'viewmodels/paciente_view_model.dart';
import 'viewmodels/recepcionista_view_model.dart';
import 'views/home_screen.dart';
import 'views/login_screen.dart';

void main() {
  final api = ApiClient();
  final pacientes = PacienteViewModel(PacienteService(api));
  final medicos = MedicoViewModel(MedicoService(api));
  final recepcionistas = RecepcionistaViewModel(RecepcionistaService(api));
  final consultas = ConsultaViewModel(ConsultaService(api));
  final auth = AuthViewModel(
    api,
    onSessionExpired: () {
      pacientes.limpar();
      medicos.limpar();
      recepcionistas.limpar();
      consultas.limpar();
    },
  );
  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: pacientes),
        ChangeNotifierProvider.value(value: medicos),
        ChangeNotifierProvider.value(value: recepcionistas),
        ChangeNotifierProvider.value(value: consultas),
      ],
      child: const ConsultorioApp(),
    ),
  );
}

class ConsultorioApp extends StatelessWidget {
  const ConsultorioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final cores = ColorScheme.fromSeed(seedColor: Colors.teal);
    return MaterialApp(
      title: 'Consultório Médico',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: cores,
        appBarTheme: AppBarTheme(
          backgroundColor: cores.primary,
          foregroundColor: cores.onPrimary,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: cores.surfaceContainerLow,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: cores.outlineVariant),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cores.surfaceContainerHighest.withValues(alpha: 0.35),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: cores.primary,
            foregroundColor: cores.onPrimary,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: cores.primary,
          foregroundColor: cores.onPrimary,
        ),
      ),
      home: Consumer<AuthViewModel>(
        builder: (context, auth, _) =>
            auth.isAuthenticated ? const HomeScreen() : const LoginScreen(),
      ),
    );
  }
}
