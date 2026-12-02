import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_view_model.dart';
import '../viewmodels/medico_view_model.dart';
import '../viewmodels/paciente_view_model.dart';
import 'medicos/medico_list_tab.dart';
import 'pacientes/paciente_list_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Carrega a lista uma vez, após o primeiro frame (nunca dentro do build).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pacientes = context.read<PacienteViewModel>();
      pacientes.limpar();
      pacientes.carregar();

      final medicos = context.read<MedicoViewModel>();
      medicos.limpar();
      medicos.carregar();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Consultório'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Sair',
              onPressed: () {
                context.read<PacienteViewModel>().limpar();
                context.read<MedicoViewModel>().limpar();
                context.read<AuthViewModel>().logout();
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.people), text: 'Pacientes'),
              Tab(icon: Icon(Icons.medical_services), text: 'Médicos'),
            ],
          ),
        ),
        body: const TabBarView(children: [PacienteListTab(), MedicoListTab()]),
      ),
    );
  }
}
