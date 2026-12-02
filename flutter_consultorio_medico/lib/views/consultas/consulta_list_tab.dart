import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../models/consulta.dart';
import '../../models/usuario.dart';
import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/consulta_view_model.dart';
import '../../viewmodels/paciente_view_model.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import 'consulta_form_screen.dart';

class ConsultaListTab extends StatefulWidget {
  const ConsultaListTab({super.key});

  @override
  State<ConsultaListTab> createState() => _ConsultaListTabState();
}

class _ConsultaListTabState extends State<ConsultaListTab> {
  String? _pacienteId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final papel = context.read<AuthViewModel>().usuario!.papel;
      if (papel == Papel.medico || papel == Papel.paciente) {
        context.read<ConsultaViewModel>().carregarMinhas();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthViewModel>().usuario!;
    final papel = usuario.papel;
    final consultas = context.watch<ConsultaViewModel>();
    if (papel == Papel.medico || papel == Papel.paciente) {
      return _consultasPessoais(consultas, papel);
    }

    final pacientes = context.watch<PacienteViewModel>();
    if (pacientes.isLoading) return const LoadingView();
    if (pacientes.errorMessage != null) {
      return ErrorView(
        message: pacientes.errorMessage!,
        onRetry: pacientes.carregar,
      );
    }
    if (pacientes.itens.isEmpty) {
      return const EmptyView(
        message: 'Nenhum paciente disponível para listar consultas.',
      );
    }

    final selecionado = pacientes.itens.any((p) => p.id == _pacienteId)
        ? _pacienteId
        : null;
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: selecionado,
                    decoration: const InputDecoration(
                      labelText: 'Paciente',
                      border: OutlineInputBorder(),
                    ),
                    hint: const Text('Selecione um paciente'),
                    items: pacientes.itens
                        .map(
                          (p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(p.nome),
                          ),
                        )
                        .toList(),
                    onChanged: (id) {
                      if (id == null) return;
                      setState(() => _pacienteId = id);
                      context.read<ConsultaViewModel>().carregar(id);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Atualizar consultas',
                  onPressed: selecionado == null || consultas.isLoading
                      ? null
                      : () => consultas.carregar(selecionado),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          if (papel.podeGerenciarConsultas &&
              papel == Papel.recepcionista &&
              usuario.perfilId == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Não há cadastro de recepcionista associado a esta conta.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child: selecionado == null
                ? const Center(
                    child: Text('Selecione um paciente para listar consultas.'),
                  )
                : _listaConsultas(
                    consultas,
                    papel,
                    pacienteId: selecionado,
                  ),
          ),
        ],
      ),
      floatingActionButton:
          papel.podeGerenciarConsultas &&
              selecionado != null &&
              (papel != Papel.recepcionista || usuario.perfilId != null)
          ? FloatingActionButton(
              tooltip: 'Agendar consulta',
              onPressed: () async {
                final resultado = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ConsultaFormScreen(pacienteId: selecionado),
                  ),
                );
                if (resultado == true && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Consulta agendada com sucesso.'),
                    ),
                  );
                }
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _consultasPessoais(ConsultaViewModel consultas, Papel papel) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    papel == Papel.medico ? 'Minha agenda' : 'Minhas consultas',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Atualizar consultas',
                  onPressed: consultas.isLoading
                      ? null
                      : consultas.carregarMinhas,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          Expanded(child: _listaConsultas(consultas, papel)),
        ],
      ),
    );
  }

  Widget _listaConsultas(
    ConsultaViewModel vm,
    Papel papel, {
    String? pacienteId,
  }) {
    if (vm.isLoading) return const LoadingView();
    if (vm.errorMessage != null) {
      final id = pacienteId;
      return ErrorView(
        message: vm.errorMessage!,
        onRetry: id == null ? vm.carregarMinhas : () => vm.carregar(id),
      );
    }
    if (vm.itens.isEmpty) {
      return EmptyView(
        message: papel == Papel.medico
            ? 'Nenhuma consulta vinculada à sua agenda.'
            : papel == Papel.paciente
            ? 'Você ainda não possui consultas agendadas.'
            : 'Nenhuma consulta encontrada.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
      itemCount: vm.itens.length,
      separatorBuilder: (_, _) => const SizedBox(height: 4),
      itemBuilder: (context, index) => _ConsultaCard(
        consulta: vm.itens[index],
        podeAlterarStatus: papel.podeGerenciarConsultas,
        mostrarPaciente: papel == Papel.medico,
      ),
    );
  }
}

class _ConsultaCard extends StatelessWidget {
  final Consulta consulta;
  final bool podeAlterarStatus;
  final bool mostrarPaciente;

  const _ConsultaCard({
    required this.consulta,
    required this.podeAlterarStatus,
    this.mostrarPaciente = false,
  });

  @override
  Widget build(BuildContext context) {
    final data = Formatters.dataParaTela(consulta.dataHora);
    final hora =
        '${consulta.dataHora.hour.toString().padLeft(2, '0')}:'
        '${consulta.dataHora.minute.toString().padLeft(2, '0')}';
    final detalhes = [
      if (mostrarPaciente) 'Paciente: ${consulta.pacienteNome}',
      'Status: ${consulta.status.label}',
      if (consulta.motivoCancelamento != null)
        'Motivo do cancelamento: ${consulta.motivoCancelamento}',
      if (consulta.observacoes != null)
        'Observações: ${consulta.observacoes}',
    ];
    return Card(
      child: ListTile(
        leading: const Icon(Icons.event),
        title: Text(
          '${mostrarPaciente ? consulta.pacienteNome : consulta.medicoNome} · $data às $hora',
        ),
        subtitle: Text(detalhes.join('\n')),
        isThreeLine: detalhes.length > 1,
        trailing: podeAlterarStatus
            ? PopupMenuButton<StatusConsulta>(
                tooltip: 'Alterar status',
                onSelected: (status) async {
                  final vm = context.read<ConsultaViewModel>();
                  final ok = await vm.alterarStatus(consulta.id, status);
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          vm.formError ?? 'Falha ao alterar o status.',
                        ),
                      ),
                    );
                  }
                },
                itemBuilder: (context) => StatusConsulta.values
                    .where((status) => status != consulta.status)
                    .map(
                      (status) => PopupMenuItem(
                        value: status,
                        child: Text(status.label),
                      ),
                    )
                    .toList(),
              )
            : null,
      ),
    );
  }
}
