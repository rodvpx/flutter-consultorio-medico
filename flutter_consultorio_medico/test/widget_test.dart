import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flutter_consultorio_medico/core/api_client.dart';
import 'package:flutter_consultorio_medico/main.dart';
import 'package:flutter_consultorio_medico/services/paciente_service.dart';
import 'package:flutter_consultorio_medico/viewmodels/auth_view_model.dart';
import 'package:flutter_consultorio_medico/viewmodels/paciente_view_model.dart';

void main() {
  testWidgets('a tela de login aparece quando não autenticado', (tester) async {
    final api = ApiClient();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ApiClient>.value(value: api),
          ChangeNotifierProvider(create: (_) => AuthViewModel(api)),
          ChangeNotifierProvider(
            create: (_) => PacienteViewModel(PacienteService(api)),
          ),
        ],
        child: const ConsultorioApp(),
      ),
    );

    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });
}
