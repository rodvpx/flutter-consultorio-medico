import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_view_model.dart';
import '../viewmodels/consulta_view_model.dart';
import '../viewmodels/medico_view_model.dart';
import '../viewmodels/paciente_view_model.dart';
import '../viewmodels/recepcionista_view_model.dart';
import 'consultas/consulta_list_tab.dart';
import 'medicos/medico_list_tab.dart';
import 'pacientes/paciente_list_tab.dart';
import 'recepcionistas/recepcionista_list_tab.dart';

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
      final usuario = context.read<AuthViewModel>().usuario!;
      if (usuario.papel.podeListarPacientes) {
        final pacientes = context.read<PacienteViewModel>();
        pacientes.limpar();
        pacientes.carregar();
      }

      final medicos = context.read<MedicoViewModel>();
      medicos.limpar();
      medicos.carregar();

      if (usuario.papel.podeGerenciarRecepcionistas) {
        final recepcionistas = context.read<RecepcionistaViewModel>();
        recepcionistas.limpar();
        recepcionistas.carregar();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthViewModel>().usuario!;
    final tabs = <Tab>[];
    final pages = <Widget>[];
    if (usuario.papel.podeListarPacientes) {
      tabs.add(const Tab(icon: Icon(Icons.people), text: 'Pacientes'));
      pages.add(const PacienteListTab());
    }
    tabs.add(const Tab(icon: Icon(Icons.medical_services), text: 'Médicos'));
    pages.add(const MedicoListTab());
    if (usuario.papel.podeGerenciarRecepcionistas) {
      tabs.add(
        const Tab(icon: Icon(Icons.support_agent), text: 'Recepcionistas'),
      );
      pages.add(const RecepcionistaListTab());
    }
    if (usuario.papel.podeListarConsultas) {
      tabs.add(const Tab(icon: Icon(Icons.event), text: 'Consultas'));
      pages.add(const ConsultaListTab());
    }

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(usuario.nome ?? 'Consultório'),
              Text(
                '${usuario.email} · ${usuario.papel.apiValue}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Sair',
              onPressed: () {
                context.read<PacienteViewModel>().limpar();
                context.read<MedicoViewModel>().limpar();
                context.read<RecepcionistaViewModel>().limpar();
                context.read<ConsultaViewModel>().limpar();
                context.read<AuthViewModel>().logout();
              },
            ),
          ],
          bottom: TabBar(isScrollable: true, tabs: tabs),
        ),
        body: TabBarView(children: pages),
      ),
    );
  }
}
