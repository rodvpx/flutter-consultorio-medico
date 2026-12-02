import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/paciente_view_model.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import 'paciente_card.dart';
import 'paciente_form_screen.dart';

class PacienteListTab extends StatefulWidget {
  const PacienteListTab({super.key});

  @override
  State<PacienteListTab> createState() => _PacienteListTabState();
}

class _PacienteListTabState extends State<PacienteListTab> {
  late final TextEditingController _buscaCtrl;

  @override
  void initState() {
    super.initState();
    _buscaCtrl = TextEditingController();
    // Ao (re)criar a aba, começa sem filtro para mostrar a lista completa.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<PacienteViewModel>();
      if (vm.filtro.isNotEmpty) vm.filtrar('');
    });
  }

  @override
  void dispose() {
    _buscaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final papel = context.watch<AuthViewModel>().usuario?.papel;
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _buscaCtrl,
                    decoration: InputDecoration(
                      labelText: 'Buscar por nome ou CPF',
                      prefixIcon: const Icon(Icons.search),
                      border: const OutlineInputBorder(),
                      suffixIcon: _buscaCtrl.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Limpar busca',
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _buscaCtrl.clear();
                                context.read<PacienteViewModel>().filtrar('');
                                setState(() {});
                              },
                            ),
                    ),
                    onChanged: (texto) {
                      context.read<PacienteViewModel>().filtrar(texto);
                      setState(() {}); // atualiza o botão de limpar
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Atualizar lista',
                  onPressed: () {
                    final vm = context.read<PacienteViewModel>();
                    if (!vm.isLoading) vm.carregar();
                  },
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<PacienteViewModel>(
              builder: (context, vm, _) {
                if (vm.isLoading) return const LoadingView();
                if (vm.errorMessage != null) {
                  return ErrorView(
                    message: vm.errorMessage!,
                    onRetry: vm.carregar,
                  );
                }
                if (vm.itens.isEmpty) {
                  return const EmptyView(
                    message: 'Nenhum paciente encontrado.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: vm.carregar,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                    itemCount: vm.itens.length,
                    separatorBuilder: (_, _) =>
                        const Divider(thickness: 1, indent: 8, endIndent: 8),
                    itemBuilder: (context, index) => PacienteCard(
                      paciente: vm.itens[index],
                      podeEditar: papel?.podeCriarOuEditarPacientes ?? false,
                      podeExcluir: papel?.podeExcluirPacientes ?? false,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: papel?.podeCriarOuEditarPacientes == true
          ? FloatingActionButton(
              tooltip: 'Novo paciente',
              onPressed: () => abrirFormularioPaciente(context),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
