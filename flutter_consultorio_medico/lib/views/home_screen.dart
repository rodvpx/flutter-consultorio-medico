import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_view_model.dart';
import '../viewmodels/paciente_view_model.dart';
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
        body: const TabBarView(
          children: [
            PacienteListTab(),
            _PlaceholderTab(icon: Icons.medical_services, titulo: 'Médicos'),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final IconData icon;
  final String titulo;

  const _PlaceholderTab({required this.icon, required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(titulo, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text('Em construção'),
        ],
      ),
    );
  }
}
