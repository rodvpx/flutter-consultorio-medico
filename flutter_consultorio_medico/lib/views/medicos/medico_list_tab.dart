import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/medico_view_model.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import 'medico_card.dart';
import 'medico_form_screen.dart';

class MedicoListTab extends StatefulWidget {
  const MedicoListTab({super.key});

  @override
  State<MedicoListTab> createState() => _MedicoListTabState();
}

class _MedicoListTabState extends State<MedicoListTab> {
  late final TextEditingController _buscaCtrl;

  @override
  void initState() {
    super.initState();
    _buscaCtrl = TextEditingController();
    // Ao (re)criar a aba, começa sem filtro para mostrar a lista completa.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<MedicoViewModel>();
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
    final podeGerenciar =
        context.watch<AuthViewModel>().usuario?.papel.podeGerenciarMedicos ??
        false;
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
                      labelText: 'Buscar por nome ou CRM',
                      prefixIcon: const Icon(Icons.search),
                      border: const OutlineInputBorder(),
                      suffixIcon: _buscaCtrl.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Limpar busca',
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _buscaCtrl.clear();
                                context.read<MedicoViewModel>().filtrar('');
                                setState(() {});
                              },
                            ),
                    ),
                    onChanged: (texto) {
                      context.read<MedicoViewModel>().filtrar(texto);
                      setState(() {}); // atualiza o botão de limpar
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Atualizar lista',
                  onPressed: () {
                    final vm = context.read<MedicoViewModel>();
                    if (!vm.isLoading) vm.carregar();
                  },
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<MedicoViewModel>(
              builder: (context, vm, _) {
                if (vm.isLoading) return const LoadingView();
                if (vm.errorMessage != null) {
                  return ErrorView(
                    message: vm.errorMessage!,
                    onRetry: vm.carregar,
                  );
                }
                if (vm.itens.isEmpty) {
                  return const EmptyView(message: 'Nenhum médico encontrado.');
                }
                return RefreshIndicator(
                  onRefresh: vm.carregar,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                    itemCount: vm.itens.length,
                    separatorBuilder: (_, _) =>
                        const Divider(thickness: 1, indent: 8, endIndent: 8),
                    itemBuilder: (context, index) => MedicoCard(
                      medico: vm.itens[index],
                      podeGerenciar: podeGerenciar,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: podeGerenciar
          ? FloatingActionButton(
              tooltip: 'Novo médico',
              onPressed: () => abrirFormularioMedico(context),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
