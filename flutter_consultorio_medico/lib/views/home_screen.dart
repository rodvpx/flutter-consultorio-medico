import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/usuario.dart';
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
    final papel = usuario.papel;
    final cores = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;
    final nome = usuario.nome ?? 'Consultório Médico';

    final tabs = <Tab>[];
    final pages = <Widget>[];
    void adicionarAba(Tab tab, Widget pagina) {
      tabs.add(tab);
      pages.add(pagina);
    }

    // A ordem e as abas visíveis mudam conforme o papel do usuário.
    if (papel == Papel.paciente) {
      adicionarAba(
        const Tab(icon: Icon(Icons.event), text: 'Consultas'),
        const ConsultaListTab(),
      );
      adicionarAba(
        const Tab(icon: Icon(Icons.medical_services), text: 'Médicos'),
        const MedicoListTab(),
      );
    } else if (papel == Papel.medico) {
      adicionarAba(
        const Tab(icon: Icon(Icons.event), text: 'Consultas'),
        const ConsultaListTab(),
      );
      adicionarAba(
        const Tab(icon: Icon(Icons.people), text: 'Pacientes'),
        const PacienteListTab(),
      );
    } else {
      adicionarAba(
        const Tab(icon: Icon(Icons.people), text: 'Pacientes'),
        const PacienteListTab(),
      );
      adicionarAba(
        const Tab(icon: Icon(Icons.medical_services), text: 'Médicos'),
        const MedicoListTab(),
      );
      if (papel.podeGerenciarRecepcionistas) {
        adicionarAba(
          const Tab(icon: Icon(Icons.support_agent), text: 'Recepcionistas'),
          const RecepcionistaListTab(),
        );
      }
      adicionarAba(
        const Tab(icon: Icon(Icons.event), text: 'Consultas'),
        const ConsultaListTab(),
      );
    }

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 76,
          title: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: cores.onPrimary.withValues(alpha: 0.18),
                child: Text(
                  _iniciais(nome),
                  style: TextStyle(
                    color: cores.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textos.titleMedium?.copyWith(
                        color: cores.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${usuario.email} · ${papel.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textos.bodySmall?.copyWith(
                        color: cores.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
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
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: cores.onPrimary,
            labelColor: cores.onPrimary,
            unselectedLabelColor: cores.onPrimary.withValues(alpha: 0.7),
            dividerColor: Colors.transparent,
            tabs: tabs,
          ),
        ),
        body: TabBarView(children: pages),
      ),
    );
  }
}

// Iniciais para o avatar do topo (primeira e última palavra do nome).
String _iniciais(String nome) {
  final partes = nome
      .trim()
      .split(RegExp(r'\s+'))
      .where((parte) => parte.isNotEmpty)
      .toList();
  if (partes.isEmpty) return '?';
  if (partes.length == 1) return partes.first[0].toUpperCase();
  return '${partes.first[0]}${partes.last[0]}'.toUpperCase();
}
